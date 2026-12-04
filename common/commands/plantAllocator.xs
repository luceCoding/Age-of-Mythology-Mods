// Hands out plant protounits as command carriers.
// Each player gets their own sequence; releasing a player's plants lets zombie commands reuse the same set.
// Ranges: GreekBush..AtlanteanFern, ChineseBush..ChineseFern, then JapaneseBush..JapaneseFern.
class PlantAllocator {
    int m_primaryPlants = 0;
    int m_chinesePlants = 0;
    int m_japanesePlants = 0;
    int m_maxPlants = 0;
    int[] m_counts = default;
    int[] m_targets = default; // Building each allocated plant was added to, indexed by p * m_maxPlants + slot

    void ensureInitialised() {
        if (m_counts.size() == 0) {
            m_primaryPlants = cUnitTypePlantAtlanteanFern - cUnitTypePlantGreekBush + 1;
            m_chinesePlants = cUnitTypePlantChineseFern - cUnitTypePlantChineseBush + 1;
            m_japanesePlants = cUnitTypePlantJapaneseFern - cUnitTypePlantJapaneseBush + 1;
            m_maxPlants = m_primaryPlants + m_chinesePlants + m_japanesePlants;
            m_counts = new int(cNumberPlayers + 1, 0);
            m_targets = new int((cNumberPlayers + 1) * m_maxPlants, -1);
        }
    }

    int getPlantType(int slot = -1) {
        if (slot < 0 || slot >= m_maxPlants) {
            return -1;
        }
        if (slot < m_primaryPlants) {
            return cUnitTypePlantGreekBush + slot;
        }
        if (slot < m_primaryPlants + m_chinesePlants) {
            return cUnitTypePlantChineseBush + slot - m_primaryPlants;
        }
        return cUnitTypePlantJapaneseBush + slot - m_primaryPlants - m_chinesePlants;
    }

    int getSlot(int plantType = -1) {
        if (plantType < 0) {
            return -1;
        }
        if (plantType >= cUnitTypePlantGreekBush && plantType <= cUnitTypePlantAtlanteanFern) {
            return plantType - cUnitTypePlantGreekBush;
        }
        if (plantType >= cUnitTypePlantChineseBush && plantType <= cUnitTypePlantChineseFern) {
            return m_primaryPlants + plantType - cUnitTypePlantChineseBush;
        }
        if (plantType >= cUnitTypePlantJapaneseBush && plantType <= cUnitTypePlantJapaneseFern) {
            return m_primaryPlants + m_chinesePlants + plantType - cUnitTypePlantJapaneseBush;
        }
        return -1;
    }

    int allocate(int p = 1, int targetProtoType = -1) {
        ensureInitialised();
        if (p < 0 || p > cNumberPlayers || targetProtoType < 0) {
            return -1;
        }
        int slot = m_counts[p];
        if (slot >= m_maxPlants) {
            errorLog("No free command plants left for player " + p);
            return -1;
        }
        m_targets[p * m_maxPlants + slot] = targetProtoType;
        m_counts[p] = slot + 1;
        return getPlantType(slot);
    }

    void setTarget(int p = 1, int plantType = -1, int targetProtoType = -1) {
        int slot = getSlot(plantType);
        if (p < 0 || p > cNumberPlayers || slot < 0 || slot >= m_counts[p]) {
            errorLog("Cannot update command plant target for player " + p);
            return;
        }
        m_targets[p * m_maxPlants + slot] = targetProtoType;
    }

    // Removes the listeners and train slots of every plant allocated to this player and frees them.
    void releaseAll(int p = 1) {
        ensureInitialised();
        if (p < 0 || p > cNumberPlayers) {
            return;
        }
        for (int slot = 0; slot < m_counts[p]; slot++) {
            int plantType = getPlantType(slot);
            g_OnCreationListener.deregisterAll(p, plantType);
            trProtounitRemoveTrain(kbProtoUnitGetName(m_targets[p * m_maxPlants + slot]), p, kbProtoUnitGetName(plantType));
        }
        m_counts[p] = 0;
    }
};

PlantAllocator g_PlantAllocator;