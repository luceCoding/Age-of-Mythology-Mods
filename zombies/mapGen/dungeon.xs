bool assignDungeonMiniBossesByRoomDepth() {
    int roomCount = getDungeonRoomCount();
    int miniBossCount = g_miniBossUnitTypes.size();
    if (roomCount == 0 || miniBossCount == 0) {
        errorLog("Cannot assign room mini-bosses without rooms and mini-boss types.");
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
        int[] unitIds = getDungeonRoomUnitIds(roomIndex);
        for (int unitIndex = 0; unitIndex < unitIds.size();
             unitIndex = unitIndex + 1) {
            int unitId = unitIds[unitIndex];
            int unitType = kbUnitGetProtoUnitID(unitId);
            if (unitType < 0) {
                errorLog("Dungeon room contains an invalid placed unit ID.");
                continue;
            }
            if (unitType != miniBossPlaceholderType) continue;

            int miniBossIndex = xsRandInt(0, maximumMiniBossIndex);
            int miniBossType = g_miniBossUnitTypes[miniBossIndex];
            selectSingle(unitId);
            trUnitMutate(kbProtoUnitGetName(miniBossType));
            trUnitRotateY(xsRandInt(0, 359));
        }
    }
    return true;
}