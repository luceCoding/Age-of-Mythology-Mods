bool spawnDungeonContentUnitAtCell(ref Map map, int roomIndex = -1,
                                   int cellIndex = -1, int unitType = -1) {
    if (cellIndex < 0 || cellIndex >= map.width * map.height
        || unitType < 0) {
        errorLog("Cannot spawn dungeon content at an invalid map cell.");
        return false;
    }

    int x = cellIndex % map.width;
    int z = cellIndex / map.width;
    float worldX = map.originX + (xsIntToFloat(x) * map.cellSpacing)
        + (map.cellSpacing * 0.5) + map.unitOffsetX[cellIndex];
    float worldZ = map.originZ + (xsIntToFloat(z) * map.cellSpacing)
        + (map.cellSpacing * 0.5) + map.unitOffsetZ[cellIndex];
    int heading = xsRandInt(0, 359);
    int unitId = trUnitCreateForced(
        kbProtoUnitGetName(unitType), worldX, map.getHeightAt(x, z),
        worldZ, xsIntToFloat(heading), 0);
    if (unitId < 0) {
        errorLog("Failed to place generated dungeon content.");
        return false;
    }
    if (map.setUnitAt(
            x, z, unitType, heading, 0,
            map.unitOffsetX[cellIndex], map.unitOffsetZ[cellIndex]) == false) {
        errorLog("Failed to record generated dungeon content.");
        return false;
    }
    return addDungeonRoomUnitId(roomIndex, unitId);
}

bool spawnDungeonContentByRoomDepth() {
    int roomCount = getDungeonRoomCount();
    int miniBossCount = g_miniBossUnitTypes.size();
    if (roomCount == 0 || miniBossCount == 0) {
        errorLog("Cannot spawn dungeon content without rooms and mini-boss types.");
        return false;
    }
    if (minibossSpawnChance < 0.0 || minibossSpawnChance > 1.0
        || lootSpawnChance < 0.0 || lootSpawnChance > 1.0) {
        errorLog("Dungeon content spawn chances must be between zero and one.");
        return false;
    }
    if (lootSpawnChance > 0.0 && g_dungeonLootUnitTypes.size() == 0) {
        errorLog("Cannot spawn dungeon loot without loot unit types.");
        return false;
    }

    int maximumTreeDepth = 0;
    for (int roomIndex = 0; roomIndex < roomCount;
         roomIndex = roomIndex + 1) {
        int treeDepth = getDungeonRoomTreeDepth(roomIndex);
        if (treeDepth < 0) {
            errorLog("Dungeon room graph has an invalid tree depth.");
            return false;
        }
        if (treeDepth > maximumTreeDepth) maximumTreeDepth = treeDepth;
    }

    for (int roomIndex = 0; roomIndex < roomCount;
         roomIndex = roomIndex + 1) {
        int treeDepth = getDungeonRoomTreeDepth(roomIndex);
        int maximumMiniBossIndex = 0;
        if (maximumTreeDepth > 0 && miniBossCount > 1) {
            maximumMiniBossIndex = (treeDepth * (miniBossCount - 1))
                / maximumTreeDepth;
        }

        int[] candidateCells = new int(0, -1);
        for (int z = 0; z < g_generatedMap.height; z = z + 1) {
            for (int x = 0; x < g_generatedMap.width; x = x + 1) {
                if (g_generatedMap.getRoomIndexAt(x, z) != roomIndex
                    || g_generatedMap.getUnitTypeAt(x, z) != -1
                    || g_generatedMap.isPassableAt(x, z) == false
                    || g_generatedMap.isReservedAt(x, z)) {
                    continue;
                }
                candidateCells.add(g_generatedMap.getCellIndex(x, z));
            }
        }
        if (candidateCells.size() == 0) continue;

        for (int candidateIndex = 0;
             candidateIndex < candidateCells.size();
             candidateIndex = candidateIndex + 1) {
            int miniBossCellIndex = candidateCells[candidateIndex];
            if (xsRandFloat(0.0, 1.0) < minibossSpawnChance) {
                int miniBossIndex = xsRandInt(0, maximumMiniBossIndex);
                int miniBossType = g_miniBossUnitTypes[miniBossIndex];
                if (spawnDungeonContentUnitAtCell(
                        g_generatedMap, roomIndex, miniBossCellIndex,
                        miniBossType) == false) {
                    return false;
                }
            }
        }

        for (int candidateIndex = 0;
             candidateIndex < candidateCells.size();
             candidateIndex = candidateIndex + 1) {
            int lootCellIndex = candidateCells[candidateIndex];
            int lootCellX = lootCellIndex % g_generatedMap.width;
            int lootCellZ = lootCellIndex / g_generatedMap.width;
            if (g_generatedMap.getUnitTypeAt(lootCellX, lootCellZ) != -1
                || xsRandFloat(0.0, 1.0) >= lootSpawnChance) {
                continue;
            }
            int lootTypeIndex = xsRandInt(
                0, g_dungeonLootUnitTypes.size() - 1);
            int lootType = g_dungeonLootUnitTypes[lootTypeIndex];
            if (spawnDungeonContentUnitAtCell(
                    g_generatedMap, roomIndex, lootCellIndex,
                    lootType) == false) {
                return false;
            }
        }
    }
    return true;
}
