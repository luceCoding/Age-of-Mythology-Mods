class RoomType {
    int weight = 0;
    int minimumRooms = 0;
    int maximumRooms = cMaxInt;
    bool isRoot = false;
    int minimumTreeDepth = 0;
    Tile[] tileTypes = default;

    void configure(int roomWeight = 0,
                   int minRooms = 0,
                   int maxRooms = cMaxInt,
                   bool rootRoom = false,
                   int minTreeDepth = 0) {
        weight = roomWeight;
        minimumRooms = minRooms;
        maximumRooms = maxRooms;
        isRoot = rootRoom;
        minimumTreeDepth = minTreeDepth;
    }

    void setTileTypes(ref Tile[] roomTileTypes) {
        tileTypes = roomTileTypes;
    }
};

class DungeonRoom {
    int roomIndex = -1;
    int roomTypeIndex = -1;
    int parentRoomIndex = -1;
    int treeDepth = -1;
    bool isRoot = false;
    int[] connectedRoomIndices = default;
    int[] unitIds = default;

    void configure(int index = -1, int typeIndex = -1,
                   bool rootRoom = false) {
        roomIndex = index;
        roomTypeIndex = typeIndex;
        isRoot = rootRoom;
        parentRoomIndex = -1;
        treeDepth = -1;
        connectedRoomIndices = new int(0, -1);
        unitIds = new int(0, -1);
    }

    void addConnectedRoom(int connectedRoomIndex = -1) {
        for (int index = 0; index < connectedRoomIndices.size();
             index = index + 1) {
            if (connectedRoomIndices[index] == connectedRoomIndex) return;
        }
        connectedRoomIndices.add(connectedRoomIndex);
    }

    void addUnitId(int unitId = -1) {
        unitIds.add(unitId);
    }
};

DungeonRoom[] g_dungeonRooms = default;
int g_dungeonRootRoomIndex = -1;

DungeonRoom createDungeonRoom(int roomIndex = -1, int roomTypeIndex = -1,
                              bool isRoot = false) {
    DungeonRoom room;
    room.configure(roomIndex, roomTypeIndex, isRoot);
    return room;
}

void resetDungeonRooms() {
    g_dungeonRooms = new DungeonRoom(0);
    g_dungeonRootRoomIndex = -1;
}

void initializeDungeonRooms(ref int[] roomTypeByRoom, int rootRoomIndex = -1) {
    resetDungeonRooms();
    for (int roomIndex = 0; roomIndex < roomTypeByRoom.size();
         roomIndex = roomIndex + 1) {
        g_dungeonRooms.add(createDungeonRoom(
            roomIndex, roomTypeByRoom[roomIndex], roomIndex == rootRoomIndex));
    }
    g_dungeonRootRoomIndex = rootRoomIndex;
}

bool addDungeonRoomConnection(int firstRoomIndex = -1,
                              int secondRoomIndex = -1) {
    if (firstRoomIndex < 0 || firstRoomIndex >= g_dungeonRooms.size()
        || secondRoomIndex < 0 || secondRoomIndex >= g_dungeonRooms.size()
        || firstRoomIndex == secondRoomIndex) {
        errorLog("Cannot connect invalid dungeon room indices.");
        return false;
    }

    DungeonRoom firstRoom = g_dungeonRooms[firstRoomIndex];
    firstRoom.addConnectedRoom(secondRoomIndex);
    g_dungeonRooms[firstRoomIndex] = firstRoom;

    DungeonRoom secondRoom = g_dungeonRooms[secondRoomIndex];
    secondRoom.addConnectedRoom(firstRoomIndex);
    g_dungeonRooms[secondRoomIndex] = secondRoom;
    return true;
}

bool addDungeonRoomUnitId(int roomIndex = -1, int unitId = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size() || unitId < 0) {
        errorLog("Cannot record an invalid unit ID for a dungeon room.");
        return false;
    }

    DungeonRoom room = g_dungeonRooms[roomIndex];
    room.addUnitId(unitId);
    g_dungeonRooms[roomIndex] = room;
    return true;
}

bool rootDungeonRoomGraph() {
    int roomCount = g_dungeonRooms.size();
    if (g_dungeonRootRoomIndex < 0
        || g_dungeonRootRoomIndex >= roomCount) {
        errorLog("Dungeon room graph has no valid root room.");
        return false;
    }

    bool[] visited = new bool(roomCount, false);
    int[] queue = new int(0, -1);
    DungeonRoom rootRoom = g_dungeonRooms[g_dungeonRootRoomIndex];
    rootRoom.treeDepth = 0;
    g_dungeonRooms[g_dungeonRootRoomIndex] = rootRoom;
    visited[g_dungeonRootRoomIndex] = true;
    queue.add(g_dungeonRootRoomIndex);
    int queueIndex = 0;

    while (queueIndex < queue.size()) {
        int roomIndex = queue[queueIndex];
        queueIndex = queueIndex + 1;
        DungeonRoom room = g_dungeonRooms[roomIndex];
        for (int connectionIndex = 0;
             connectionIndex < room.connectedRoomIndices.size();
             connectionIndex = connectionIndex + 1) {
            int connectedRoomIndex = room.connectedRoomIndices[connectionIndex];
            if (connectedRoomIndex < 0 || connectedRoomIndex >= roomCount) {
                errorLog("Dungeon room graph contains an invalid connection.");
                return false;
            }
            if (visited[connectedRoomIndex]) continue;

            DungeonRoom connectedRoom = g_dungeonRooms[connectedRoomIndex];
            connectedRoom.parentRoomIndex = roomIndex;
            connectedRoom.treeDepth = room.treeDepth + 1;
            g_dungeonRooms[connectedRoomIndex] = connectedRoom;
            visited[connectedRoomIndex] = true;
            queue.add(connectedRoomIndex);
        }
    }

    if (queue.size() != roomCount) {
        errorLog("Not all dungeon rooms are connected to the tomb room.");
        return false;
    }
    return true;
}

int getDungeonRoomCount() {
    return g_dungeonRooms.size();
}

int getDungeonRootRoomIndex() {
    if (g_dungeonRootRoomIndex < 0
        || g_dungeonRootRoomIndex >= g_dungeonRooms.size()) {
        errorLog("Dungeon room graph has no valid root room.");
        return -1;
    }
    return g_dungeonRootRoomIndex;
}

int getDungeonRoomTypeIndex(int roomIndex = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size()) {
        errorLog("Cannot get the type of an invalid dungeon room.");
        return -1;
    }
    DungeonRoom room = g_dungeonRooms[roomIndex];
    return room.roomTypeIndex;
}

bool setDungeonRoomTypeIndex(int roomIndex = -1, int roomTypeIndex = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size()
        || roomTypeIndex < 0) {
        errorLog("Cannot set the type for an invalid dungeon room.");
        return false;
    }
    DungeonRoom room = g_dungeonRooms[roomIndex];
    room.roomTypeIndex = roomTypeIndex;
    g_dungeonRooms[roomIndex] = room;
    return true;
}

int getDungeonRoomParentIndex(int roomIndex = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size()) {
        errorLog("Cannot get the parent of an invalid dungeon room.");
        return -1;
    }
    DungeonRoom room = g_dungeonRooms[roomIndex];
    return room.parentRoomIndex;
}

int getDungeonRoomTreeDepth(int roomIndex = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size()) {
        errorLog("Cannot get the tree depth of an invalid dungeon room.");
        return -1;
    }
    DungeonRoom room = g_dungeonRooms[roomIndex];
    return room.treeDepth;
}

int[] getDungeonRoomConnectedRoomIndices(int roomIndex = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size()) {
        errorLog("Cannot get connections for an invalid dungeon room.");
        return new int(0, -1);
    }
    DungeonRoom room = g_dungeonRooms[roomIndex];
    return room.connectedRoomIndices;
}

int[] getDungeonRoomUnitIds(int roomIndex = -1) {
    if (roomIndex < 0 || roomIndex >= g_dungeonRooms.size()) {
        errorLog("Cannot get unit IDs for an invalid dungeon room.");
        return new int(0, -1);
    }
    DungeonRoom room = g_dungeonRooms[roomIndex];
    return room.unitIds;
}
