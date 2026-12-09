class Tile {
    int topLeftUnit = -1;
    int topCenterUnit = -1;
    int topRightUnit = -1;
    int middleLeftUnit = -1;
    int centerUnit = -1;
    int middleRightUnit = -1;
    int bottomLeftUnit = -1;
    int bottomCenterUnit = -1;
    int bottomRightUnit = -1;
    int topLeftUnitRotation = 0;
    int topCenterUnitRotation = 0;
    int topRightUnitRotation = 0;
    int middleLeftUnitRotation = 0;
    int centerUnitRotation = 0;
    int middleRightUnitRotation = 0;
    int bottomLeftUnitRotation = 0;
    int bottomCenterUnitRotation = 0;
    int bottomRightUnitRotation = 0;
    float topLeftUnitOffsetX = 0.0;
    float topLeftUnitOffsetZ = 0.0;
    float topCenterUnitOffsetX = 0.0;
    float topCenterUnitOffsetZ = 0.0;
    float topRightUnitOffsetX = 0.0;
    float topRightUnitOffsetZ = 0.0;
    float middleLeftUnitOffsetX = 0.0;
    float middleLeftUnitOffsetZ = 0.0;
    float centerUnitOffsetX = 0.0;
    float centerUnitOffsetZ = 0.0;
    float middleRightUnitOffsetX = 0.0;
    float middleRightUnitOffsetZ = 0.0;
    float bottomLeftUnitOffsetX = 0.0;
    float bottomLeftUnitOffsetZ = 0.0;
    float bottomCenterUnitOffsetX = 0.0;
    float bottomCenterUnitOffsetZ = 0.0;
    float bottomRightUnitOffsetX = 0.0;
    float bottomRightUnitOffsetZ = 0.0;
    int topLeftPlayer = 0;
    int topCenterPlayer = 0;
    int topRightPlayer = 0;
    int middleLeftPlayer = 0;
    int centerPlayer = 0;
    int middleRightPlayer = 0;
    int bottomLeftPlayer = 0;
    int bottomCenterPlayer = 0;
    int bottomRightPlayer = 0;
    bool topLeftPassable = false;
    bool topCenterPassable = false;
    bool topRightPassable = false;
    bool middleLeftPassable = false;
    bool centerPassable = false;
    bool middleRightPassable = false;
    bool bottomLeftPassable = false;
    bool bottomCenterPassable = false;
    bool bottomRightPassable = false;
    int northSocket = 0;
    int eastSocket = 0;
    int southSocket = 0;
    int westSocket = 0;
    int weight = 1;
    int rotation = 0;
    bool forceAtRoomCenter = false;
    bool onlyOncePerRoom = false;

    void setUnits(int topLeft = -1, int topCenter = -1, int topRight = -1,
                  int middleLeft = -1, int center = -1, int middleRight = -1,
                  int bottomLeft = -1, int bottomCenter = -1, int bottomRight = -1) {
        topLeftUnit = topLeft;
        topCenterUnit = topCenter;
        topRightUnit = topRight;
        middleLeftUnit = middleLeft;
        centerUnit = center;
        middleRightUnit = middleRight;
        bottomLeftUnit = bottomLeft;
        bottomCenterUnit = bottomCenter;
        bottomRightUnit = bottomRight;
    }

    void setUnitRotation(int position = 0, int rotationValue = 0) {
        int normalizedRotation = rotationValue % 4;
        if (position == 0) topLeftUnitRotation = normalizedRotation;
        if (position == 1) topCenterUnitRotation = normalizedRotation;
        if (position == 2) topRightUnitRotation = normalizedRotation;
        if (position == 3) middleLeftUnitRotation = normalizedRotation;
        if (position == 4) centerUnitRotation = normalizedRotation;
        if (position == 5) middleRightUnitRotation = normalizedRotation;
        if (position == 6) bottomLeftUnitRotation = normalizedRotation;
        if (position == 7) bottomCenterUnitRotation = normalizedRotation;
        if (position == 8) bottomRightUnitRotation = normalizedRotation;
    }

    int getUnitRotation(int position = 0) {
        if (position == 0) return topLeftUnitRotation;
        if (position == 1) return topCenterUnitRotation;
        if (position == 2) return topRightUnitRotation;
        if (position == 3) return middleLeftUnitRotation;
        if (position == 4) return centerUnitRotation;
        if (position == 5) return middleRightUnitRotation;
        if (position == 6) return bottomLeftUnitRotation;
        if (position == 7) return bottomCenterUnitRotation;
        if (position == 8) return bottomRightUnitRotation;
        return 0;
    }

    void setUnitOffset(int position = 0,
                       float offsetX = 0.0, float offsetZ = 0.0) {
        if (position == 0) {
            topLeftUnitOffsetX = offsetX;
            topLeftUnitOffsetZ = offsetZ;
        }
        if (position == 1) {
            topCenterUnitOffsetX = offsetX;
            topCenterUnitOffsetZ = offsetZ;
        }
        if (position == 2) {
            topRightUnitOffsetX = offsetX;
            topRightUnitOffsetZ = offsetZ;
        }
        if (position == 3) {
            middleLeftUnitOffsetX = offsetX;
            middleLeftUnitOffsetZ = offsetZ;
        }
        if (position == 4) {
            centerUnitOffsetX = offsetX;
            centerUnitOffsetZ = offsetZ;
        }
        if (position == 5) {
            middleRightUnitOffsetX = offsetX;
            middleRightUnitOffsetZ = offsetZ;
        }
        if (position == 6) {
            bottomLeftUnitOffsetX = offsetX;
            bottomLeftUnitOffsetZ = offsetZ;
        }
        if (position == 7) {
            bottomCenterUnitOffsetX = offsetX;
            bottomCenterUnitOffsetZ = offsetZ;
        }
        if (position == 8) {
            bottomRightUnitOffsetX = offsetX;
            bottomRightUnitOffsetZ = offsetZ;
        }
    }

    float getUnitOffsetX(int position = 0) {
        if (position == 0) return topLeftUnitOffsetX;
        if (position == 1) return topCenterUnitOffsetX;
        if (position == 2) return topRightUnitOffsetX;
        if (position == 3) return middleLeftUnitOffsetX;
        if (position == 4) return centerUnitOffsetX;
        if (position == 5) return middleRightUnitOffsetX;
        if (position == 6) return bottomLeftUnitOffsetX;
        if (position == 7) return bottomCenterUnitOffsetX;
        if (position == 8) return bottomRightUnitOffsetX;
        return 0.0;
    }

    float getUnitOffsetZ(int position = 0) {
        if (position == 0) return topLeftUnitOffsetZ;
        if (position == 1) return topCenterUnitOffsetZ;
        if (position == 2) return topRightUnitOffsetZ;
        if (position == 3) return middleLeftUnitOffsetZ;
        if (position == 4) return centerUnitOffsetZ;
        if (position == 5) return middleRightUnitOffsetZ;
        if (position == 6) return bottomLeftUnitOffsetZ;
        if (position == 7) return bottomCenterUnitOffsetZ;
        if (position == 8) return bottomRightUnitOffsetZ;
        return 0.0;
    }

    void setPlayerUnit(int position = 0, int player = 0) {
        if (position == 0) topLeftPlayer = player;
        if (position == 1) topCenterPlayer = player;
        if (position == 2) topRightPlayer = player;
        if (position == 3) middleLeftPlayer = player;
        if (position == 4) centerPlayer = player;
        if (position == 5) middleRightPlayer = player;
        if (position == 6) bottomLeftPlayer = player;
        if (position == 7) bottomCenterPlayer = player;
        if (position == 8) bottomRightPlayer = player;
    }

    void setPassability(bool topLeft = false, bool topCenter = false, bool topRight = false,
                        bool middleLeft = false, bool center = false, bool middleRight = false,
                        bool bottomLeft = false, bool bottomCenter = false, bool bottomRight = false) {
        topLeftPassable = topLeft;
        topCenterPassable = topCenter;
        topRightPassable = topRight;
        middleLeftPassable = middleLeft;
        centerPassable = center;
        middleRightPassable = middleRight;
        bottomLeftPassable = bottomLeft;
        bottomCenterPassable = bottomCenter;
        bottomRightPassable = bottomRight;
    }

    void setSocketsAndWeight(int northSocketValue = 0, int eastSocketValue = 0,
                             int southSocketValue = 0, int westSocketValue = 0,
                             int tileWeight = 1) {
        northSocket = northSocketValue;
        eastSocket = eastSocketValue;
        southSocket = southSocketValue;
        westSocket = westSocketValue;
        weight = tileWeight;
    }

    void setForceAtRoomCenter(bool force = true) {
        forceAtRoomCenter = force;
    }

    void setOnlyOncePerRoom(bool onlyOnce = true) {
        onlyOncePerRoom = onlyOnce;
    }

    int getUnitAt(int position = 0) {
        if (position == 0) return topLeftUnit;
        if (position == 1) return topCenterUnit;
        if (position == 2) return topRightUnit;
        if (position == 3) return middleLeftUnit;
        if (position == 4) return centerUnit;
        if (position == 5) return middleRightUnit;
        if (position == 6) return bottomLeftUnit;
        if (position == 7) return bottomCenterUnit;
        if (position == 8) return bottomRightUnit;
        return -1;
    }

    int getPlayerUnitAt(int position = 0) {
        if (position == 0) return topLeftPlayer;
        if (position == 1) return topCenterPlayer;
        if (position == 2) return topRightPlayer;
        if (position == 3) return middleLeftPlayer;
        if (position == 4) return centerPlayer;
        if (position == 5) return middleRightPlayer;
        if (position == 6) return bottomLeftPlayer;
        if (position == 7) return bottomCenterPlayer;
        if (position == 8) return bottomRightPlayer;
        return 0;
    }

    bool isPassableAt(int position = 0) {
        if (position == 0) return topLeftPassable;
        if (position == 1) return topCenterPassable;
        if (position == 2) return topRightPassable;
        if (position == 3) return middleLeftPassable;
        if (position == 4) return centerPassable;
        if (position == 5) return middleRightPassable;
        if (position == 6) return bottomLeftPassable;
        if (position == 7) return bottomCenterPassable;
        if (position == 8) return bottomRightPassable;
        return false;
    }

    int getSocket(int direction = cSocketNorth) {
        if (direction == cSocketNorth) return northSocket;
        if (direction == cSocketEast) return eastSocket;
        if (direction == cSocketSouth) return southSocket;
        if (direction == cSocketWest) return westSocket;
        return -1;
    }
};

Tile rotateMapTileClockwise(ref Tile source) {
    Tile tile;
    tile.setUnits(
        source.getUnitAt(6), source.getUnitAt(3), source.getUnitAt(0),
        source.getUnitAt(7), source.getUnitAt(4), source.getUnitAt(1),
        source.getUnitAt(8), source.getUnitAt(5), source.getUnitAt(2));
    tile.setUnitRotation(0, source.getUnitRotation(6));
    tile.setUnitRotation(1, source.getUnitRotation(3));
    tile.setUnitRotation(2, source.getUnitRotation(0));
    tile.setUnitRotation(3, source.getUnitRotation(7));
    tile.setUnitRotation(4, source.getUnitRotation(4));
    tile.setUnitRotation(5, source.getUnitRotation(1));
    tile.setUnitRotation(6, source.getUnitRotation(8));
    tile.setUnitRotation(7, source.getUnitRotation(5));
    tile.setUnitRotation(8, source.getUnitRotation(2));
    tile.setUnitOffset(
        0, -source.getUnitOffsetZ(6), source.getUnitOffsetX(6));
    tile.setUnitOffset(
        1, -source.getUnitOffsetZ(3), source.getUnitOffsetX(3));
    tile.setUnitOffset(
        2, -source.getUnitOffsetZ(0), source.getUnitOffsetX(0));
    tile.setUnitOffset(
        3, -source.getUnitOffsetZ(7), source.getUnitOffsetX(7));
    tile.setUnitOffset(
        4, -source.getUnitOffsetZ(4), source.getUnitOffsetX(4));
    tile.setUnitOffset(
        5, -source.getUnitOffsetZ(1), source.getUnitOffsetX(1));
    tile.setUnitOffset(
        6, -source.getUnitOffsetZ(8), source.getUnitOffsetX(8));
    tile.setUnitOffset(
        7, -source.getUnitOffsetZ(5), source.getUnitOffsetX(5));
    tile.setUnitOffset(
        8, -source.getUnitOffsetZ(2), source.getUnitOffsetX(2));
    tile.setPlayerUnit(0, source.getPlayerUnitAt(6));
    tile.setPlayerUnit(1, source.getPlayerUnitAt(3));
    tile.setPlayerUnit(2, source.getPlayerUnitAt(0));
    tile.setPlayerUnit(3, source.getPlayerUnitAt(7));
    tile.setPlayerUnit(4, source.getPlayerUnitAt(4));
    tile.setPlayerUnit(5, source.getPlayerUnitAt(1));
    tile.setPlayerUnit(6, source.getPlayerUnitAt(8));
    tile.setPlayerUnit(7, source.getPlayerUnitAt(5));
    tile.setPlayerUnit(8, source.getPlayerUnitAt(2));
    tile.setPassability(
        source.isPassableAt(6), source.isPassableAt(3), source.isPassableAt(0),
        source.isPassableAt(7), source.isPassableAt(4), source.isPassableAt(1),
        source.isPassableAt(8), source.isPassableAt(5), source.isPassableAt(2));
    tile.setSocketsAndWeight(
        source.getSocket(cSocketWest), source.getSocket(cSocketNorth),
        source.getSocket(cSocketEast), source.getSocket(cSocketSouth), source.weight);
    tile.rotation = (source.rotation + 1) % 4;
    tile.onlyOncePerRoom = source.onlyOncePerRoom;
    return tile;
}
