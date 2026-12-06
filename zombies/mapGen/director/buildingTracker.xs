class BuildingTracker
{
   int m_maxPlayers = cNumberPlayers+1;
   int m_maxBuildingsPerPlayer = 1024;
   int[] m_counts = default;
   int[] m_rotationCreatedCounts = default;
   int[] m_rotationAliveCounts = default;
   int[] m_unitIds = default;
   bool[] m_inCurrentRotation = default;

   void ensureInitialised(){
      if (m_counts.size() == 0) {
         m_counts = new int(m_maxPlayers, 0);
         m_rotationCreatedCounts = new int(m_maxPlayers, 0);
         m_rotationAliveCounts = new int(m_maxPlayers, 0);
         m_unitIds = new int(m_maxPlayers * m_maxBuildingsPerPlayer, -1);
         m_inCurrentRotation = new bool(m_maxPlayers * m_maxBuildingsPerPlayer, false);
      }
   }

   // Pop and swap: overwrite slot with the last tracked building.
   void removeAt(int p = -1, int index = 0){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers || index < 0 || index >= m_counts[p]) {
         return;
      }
      int base = p * m_maxBuildingsPerPlayer;
      int last = m_counts[p] - 1;
      if (m_inCurrentRotation[base + index]) {
         m_rotationAliveCounts[p] = m_rotationAliveCounts[p] - 1;
      }
      m_unitIds[base + index] = m_unitIds[base + last];
      m_inCurrentRotation[base + index] = m_inCurrentRotation[base + last];
      m_unitIds[base + last] = -1;
      m_inCurrentRotation[base + last] = false;
      m_counts[p] = last;
   }

   // Single pass; a swapped-in building is rechecked at the same index.
   void pruneDeadBuildings(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return;
      }
      int base = p * m_maxBuildingsPerPlayer;
      int i = 0;
      while (i < m_counts[p]) {
         selectSingle(m_unitIds[base + i]);
         if (trUnitDead()) {
            removeAt(p, i);
         } else {
            i++;
         }
      }
   }

   void startNewRotation(){
      ensureInitialised();
      for (int p = 0; p < m_maxPlayers; p++) {
         int base = p * m_maxBuildingsPerPlayer;
         for (int i = 0; i < m_counts[p]; i++) {
            m_inCurrentRotation[base + i] = false;
         }
         m_rotationCreatedCounts[p] = 0;
         m_rotationAliveCounts[p] = 0;
      }
   }

   int getRotationCreatedPlayerBuildingCount(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return 0;
      }
      return m_rotationCreatedCounts[p];
   }

   int getRotationAlivePlayerBuildingCount(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return 0;
      }
      pruneDeadBuildings(p);
      return m_rotationAliveCounts[p];
   }

   void addBuilding(int unitId = -1){
      if (unitId < 0) {
         return;
      }
      ensureInitialised();
      int p = kbUnitGetPlayerID(unitId);
      if (p < 0 || p >= m_maxPlayers) {
         return;
      }
      if (m_counts[p] >= m_maxBuildingsPerPlayer) {
         pruneDeadBuildings(p);
         if (m_counts[p] >= m_maxBuildingsPerPlayer) {
            errorLog("Building tracker is full for player " + p);
            return;
         }
      }
      int index = p * m_maxBuildingsPerPlayer + m_counts[p];
      m_unitIds[index] = unitId;
      m_inCurrentRotation[index] = true;
      m_counts[p] = m_counts[p] + 1;
      m_rotationCreatedCounts[p] = m_rotationCreatedCounts[p] + 1;
      m_rotationAliveCounts[p] = m_rotationAliveCounts[p] + 1;
   }

   int getAlivePlayerBuildingCount(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return 0;
      }
      pruneDeadBuildings(p);
      return m_counts[p];
   }

   int getRandomPlayerBuildingId(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return -1;
      }
      int base = p * m_maxBuildingsPerPlayer;
      while (m_counts[p] > 0) {
         int index = xsRandInt(0, m_counts[p] - 1);
         int unitId = m_unitIds[base + index];
         selectSingle(unitId);
         if (trUnitDead() == false) {
            return unitId;
         }
         removeAt(p, index);
      }
      return -1;
   }

   int[] getAllPlayerBuildings(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return new int(0, -1);
      }
      pruneDeadBuildings(p);
      int count = m_counts[p];
      int[] buildings = new int(count, -1);
      for (int i = 0; i < count; i++) {
         buildings[i] = m_unitIds[p * m_maxBuildingsPerPlayer + i];
      }
      return buildings;
   }

   // Stops tracking every building of this player.
   void removeAllPlayerBuildings(int p = -1){
      ensureInitialised();
      if (p < 0 || p >= m_maxPlayers) {
         return;
      }
      m_counts[p] = 0;
      m_rotationAliveCounts[p] = 0;
   }
};

BuildingTracker g_towerTracker;

void registerBuildingTracker(){
   for (int p = 1; p < cNumberPlayers; p++) {
      if (g_finalTeams[p] == 2) continue;
      for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++){
         int buildingType = g_upgradeableHumanBuildings[i];
         if (buildingType >= cUnitTypeWallShort && buildingType <= cUnitTypeWallGate) {
            continue;
         }
         else {
            g_OnCreationListener.register(p, buildingType, false, [](int unitId = -1) -> void {
                  g_towerTracker.addBuilding(unitId);
               }
            );
         }
      }
   }
}