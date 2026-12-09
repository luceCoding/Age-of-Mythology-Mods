const float cDungeonTileSize = 9.0;
const int cDungeonConnectivityAttempts = 1000;
const int cDungeonMinimumReachablePercent = 80;
const int cBSPRoomWFCAttempts = 20;

RoomType[] g_dungeonRoomTypes = default;

Tile[] createDungeonTileTypes() {
    return createDungeonDefaultTileTypes();
}

RoomType createDungeonRoomType(ref Tile[] tileTypes, int weight = 0,
                               int minimumRooms = 0,
                               int maximumRooms = cMaxInt,
                               bool isRoot = false,
                               int minimumTreeDepth = 0) {
    RoomType roomType;
    roomType.configure(
        weight, minimumRooms, maximumRooms, isRoot, minimumTreeDepth);
    roomType.setTileTypes(tileTypes);
    return roomType;
}

void initializeDungeonRoomTypes() {
    g_dungeonRoomTypes = new RoomType(0);

    Tile[] defaultTiles = createDungeonDefaultTileTypes();
    g_dungeonRoomTypes.add(createDungeonRoomType(
        defaultTiles, 64, 0, cMaxInt));

    Tile[] tombTiles = createTombTileTypes();
    g_dungeonRoomTypes.add(createDungeonRoomType(
        tombTiles, 16, 1, 1, true));

    Tile[] vaultTiles = createVaultTileTypes();
    g_dungeonRoomTypes.add(createDungeonRoomType(
        vaultTiles, 16, 0, 1, false, 2));

    Tile[] obsidianTiles = createObsidianTileTypes();
    g_dungeonRoomTypes.add(createDungeonRoomType(
        obsidianTiles, 16, 0, 1, false, 2));

    Tile[] swampTiles = createSwampTileTypes();
    g_dungeonRoomTypes.add(createDungeonRoomType(
        swampTiles, 16, 0, 2, false, 2));
}

int chooseDungeonRoomType(ref int[] roomCounts, int treeDepth = 0) {
    int totalWeight = 0;
    for (int roomTypeIndex = 0; roomTypeIndex < g_dungeonRoomTypes.size();
         roomTypeIndex = roomTypeIndex + 1) {
        RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
        if (roomType.minimumTreeDepth <= treeDepth
            && roomType.weight > 0
            && roomCounts[roomTypeIndex] < roomType.maximumRooms) {
            totalWeight = totalWeight + roomType.weight;
        }
    }
    if (totalWeight <= 0) {
        errorLog("No dungeon room types have remaining capacity and positive weight.");
        return -1;
    }

    int roll = xsRandInt(1, totalWeight);
    int cumulativeWeight = 0;
    for (int roomTypeIndex = 0; roomTypeIndex < g_dungeonRoomTypes.size();
         roomTypeIndex = roomTypeIndex + 1) {
        RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
        if (roomType.minimumTreeDepth > treeDepth
            || roomType.weight <= 0
            || roomCounts[roomTypeIndex] >= roomType.maximumRooms) continue;
        cumulativeWeight = cumulativeWeight + roomType.weight;
        if (roll <= cumulativeWeight) return roomTypeIndex;
    }
    return -1;
}

void writeTileToMap(ref Map map, ref Tile tile,
                    int startX = 0, int startZ = 0,
                    bool placeUnitsOnReservedCells = false,
                    int roomIndex = -1) {
    int headingRotation = (4 - tile.rotation) % 4;
    int heading = headingRotation * 90;
    for (int position = 0; position < 9; position = position + 1) {
        int unitType = tile.getUnitAt(position);
        int column = position % 3;
        int row = position / 3;
        int x = startX + column;
        int z = startZ + row;
        bool isReserved = map.isReservedAt(x, z);
        if (isReserved
            && (placeUnitsOnReservedCells == false || unitType < 0)) {
            continue;
        }

        if (isReserved == false) {
            map.setPassableAt(x, z, tile.isPassableAt(position));
            if (roomIndex >= 0) map.setRoomIndexAt(x, z, roomIndex);
        }
        if (unitType == -2) {
            // Preserve empty cells that must not receive generated content.
            map.setUnitAt(x, z, -2);
            continue;
        }
        if (unitType < 0) continue;
        int unitHeading = (headingRotation + tile.getUnitRotation(position)) % 4;
        map.setUnitAt(
            x, z, unitType, unitHeading * 90, tile.getPlayerUnitAt(position),
            tile.getUnitOffsetX(position), tile.getUnitOffsetZ(position));
        if (roomIndex >= 0) map.setRoomIndexAt(x, z, roomIndex);
    }
}

bool tileContainsEntranceSocket(ref Map map, int startX = 0, int startZ = 0) {
    for (int z = startZ; z < startZ + 3; z = z + 1) {
        for (int x = startX; x < startX + 3; x = x + 1) {
            if (map.getDataAt(x, z) == cMapDataEntranceSocket) return true;
        }
    }
    return false;
}

bool isDungeonPositionPassable(ref int[] tileMap, ref Tile[] tileTypes,
                               int tilesWide = 0, int microX = 0, int microY = 0) {
    int tileX = microX / 3;
    int tileY = microY / 3;
    int mapIndex = tileY * tilesWide + tileX;
    int tileIndex = tileMap[mapIndex];
    if (tileIndex < 0 || tileIndex >= tileTypes.size()) return false;

    Tile tile = tileTypes[tileIndex];
    int localX = microX - (tileX * 3);
    int localY = microY - (tileY * 3);
    int position = (localY * 3) + localX;
    return tile.isPassableAt(position);
}

bool filterDungeonLayoutConnectivity(ref int[] tileMap, ref Tile[] tileTypes,
                                      int tilesWide = 0, int tilesHigh = 0,
                                      int solidWallTileIndex = -1) {
    int microWidth = tilesWide * 3;
    int microHeight = tilesHigh * 3;
    int microCellCount = microWidth * microHeight;
    int originalPassableCellCount = -1;

    while (true) {
        bool[] visited = new bool(microCellCount, false);
        int[] queue = new int(0, -1);
        int startCell = -1;
        int passableCellCount = 0;

        for (int microY = 0; microY < microHeight; microY = microY + 1) {
            for (int microX = 0; microX < microWidth; microX = microX + 1) {
                if (isDungeonPositionPassable(tileMap, tileTypes, tilesWide, microX, microY)) {
                    int cell = (microY * microWidth) + microX;
                    if (startCell == -1) startCell = cell;
                    passableCellCount = passableCellCount + 1;
                }
            }
        }

        if (startCell == -1) return false;
        if (originalPassableCellCount == -1) {
            originalPassableCellCount = passableCellCount;
        }

        visited[startCell] = true;
        queue.add(startCell);
        int reachableCellCount = 1;
        int queuePosition = 0;

        while (queuePosition < queue.size()) {
            int cell = queue[queuePosition];
            queuePosition = queuePosition + 1;
            int x = cell % microWidth;
            int y = cell / microWidth;

            for (int direction = cSocketNorth; direction <= cSocketWest;
                 direction = direction + 1) {
                int neighborX = x;
                int neighborY = y;
                if (direction == cSocketNorth) neighborY = neighborY - 1;
                if (direction == cSocketEast) neighborX = neighborX + 1;
                if (direction == cSocketSouth) neighborY = neighborY + 1;
                if (direction == cSocketWest) neighborX = neighborX - 1;
                if (neighborX < 0 || neighborX >= microWidth
                    || neighborY < 0 || neighborY >= microHeight) continue;

                int neighbor = (neighborY * microWidth) + neighborX;
                if (visited[neighbor]) continue;
                if (isDungeonPositionPassable(
                        tileMap, tileTypes, tilesWide, neighborX, neighborY) == false) continue;

                visited[neighbor] = true;
                queue.add(neighbor);
                reachableCellCount = reachableCellCount + 1;
            }
        }

        if (reachableCellCount * 100
            < originalPassableCellCount * cDungeonMinimumReachablePercent) return false;

        bool[] isolatedTiles = new bool(tilesWide * tilesHigh, false);
        bool foundIsolatedTile = false;
        for (int tileY = 0; tileY < tilesHigh; tileY = tileY + 1) {
            for (int tileX = 0; tileX < tilesWide; tileX = tileX + 1) {
                int mapIndex = (tileY * tilesWide) + tileX;
                bool hasPassablePosition = false;
                bool hasUnreachablePosition = false;

                for (int localY = 0; localY < 3; localY = localY + 1) {
                    for (int localX = 0; localX < 3; localX = localX + 1) {
                        int microX = (tileX * 3) + localX;
                        int microY = (tileY * 3) + localY;
                        if (isDungeonPositionPassable(
                                tileMap, tileTypes, tilesWide, microX, microY) == false) continue;

                        hasPassablePosition = true;
                        int cell = (microY * microWidth) + microX;
                        if (visited[cell] == false) hasUnreachablePosition = true;
                    }
                }

                if (hasPassablePosition && hasUnreachablePosition) {
                    isolatedTiles[mapIndex] = true;
                    foundIsolatedTile = true;
                }
            }
        }

        if (foundIsolatedTile == false) return true;

        for (int mapIndex = 0; mapIndex < isolatedTiles.size();
             mapIndex = mapIndex + 1) {
            if (isolatedTiles[mapIndex]) tileMap[mapIndex] = solidWallTileIndex;
        }
    }
    return false;
}

Tile createDungeonSolidWallTile() {
    Tile solidWallTile;
    solidWallTile.setUnits(
        cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall);
    solidWallTile.setPassability(
        false, false, false, false, false, false, false, false, false);
    solidWallTile.setSocketsAndWeight(
        cSocketWall, cSocketWall, cSocketWall, cSocketWall, 1);
    return solidWallTile;
}

int getRoomCenterTileIndex(ref Tile[] tileTypes) {
    int centerTileIndex = 0;
    bool foundCenterTile = false;
    for (int tileIndex = 0; tileIndex < tileTypes.size();
         tileIndex = tileIndex + 1) {
        Tile tile = tileTypes[tileIndex];
        if (tile.forceAtRoomCenter == false) continue;
        if (foundCenterTile) {
            errorLog("A room type cannot have multiple center-forced tiles.");
            return -1;
        }
        centerTileIndex = tileIndex;
        foundCenterTile = true;
    }
    return centerTileIndex;
}

void removeDuplicateRoomTiles(ref int[] tileMap, ref Tile[] tileTypes,
                              int centerMapIndex = -1) {
    for (int tileIndex = 0; tileIndex < tileTypes.size();
         tileIndex = tileIndex + 1) {
        Tile tile = tileTypes[tileIndex];
        if (tile.onlyOncePerRoom == false) continue;

        int keptMapIndex = -1;
        if (centerMapIndex >= 0 && tileMap[centerMapIndex] == tileIndex) {
            keptMapIndex = centerMapIndex;
        }
        for (int mapIndex = 0; mapIndex < tileMap.size();
             mapIndex = mapIndex + 1) {
            if (mapIndex == keptMapIndex || tileMap[mapIndex] != tileIndex) {
                continue;
            }
            if (keptMapIndex < 0) {
                keptMapIndex = mapIndex;
            } else {
                tileMap[mapIndex] = 0;
            }
        }
    }
}

bool generateRoomLayout(ref Map map,
                        ref Tile[] tileTypes, ref Tile[] validationTileTypes,
                        int roomLeft = 0, int roomTop = 0,
                        int roomRight = 0, int roomBottom = 0,
                        int roomCenterX = 0, int roomCenterZ = 0,
                        int solidWallTileIndex = -1,
                        int roomIndex = -1) {
    int roomWidth = roomRight - roomLeft;
    int roomHeight = roomBottom - roomTop;
    int tilesWide = roomWidth / 3;
    int tilesHigh = roomHeight / 3;
    if (tilesWide <= 0 || tilesHigh <= 0) return false;
    int requestedCenterTileIndex = getRoomCenterTileIndex(tileTypes);
    if (requestedCenterTileIndex < 0) return false;

    int coveredWidth = tilesWide * 3;
    int coveredHeight = tilesHigh * 3;
    int startGridX = roomLeft + ((roomWidth - coveredWidth) / 2);
    int startGridZ = roomTop + ((roomHeight - coveredHeight) / 2);
    if (roomLeft == 0) {
        startGridX = 0;
    } else if (roomRight == map.width) {
        startGridX = roomRight - coveredWidth;
    }
    if (roomTop == 0) {
        startGridZ = 0;
    } else if (roomBottom == map.height) {
        startGridZ = roomBottom - coveredHeight;
    }
    int centerX = (roomCenterX - startGridX) / 3;
    int centerY = (roomCenterZ - startGridZ) / 3;
    if (centerX < 0) centerX = 0;
    if (centerX >= tilesWide) centerX = tilesWide - 1;
    if (centerY < 0) centerY = 0;
    if (centerY >= tilesHigh) centerY = tilesHigh - 1;
    int centerMapIndex = (centerY * tilesWide) + centerX;

    WaveFunctionCollapse solver;
    if (solver.configure(
            tilesWide, tilesHigh, tileTypes, cSocketRoomEdge,
            centerMapIndex, requestedCenterTileIndex) == false) {
        return false;
    }
    if (startGridX == 0) {
        solver.setBoundarySocket(cSocketWest, -1);
    }
    if (startGridZ == 0) {
        solver.setBoundarySocket(cSocketNorth, -1);
    }
    if (startGridX + coveredWidth == map.width) {
        solver.setBoundarySocket(cSocketEast, -1);
    }
    if (startGridZ + coveredHeight == map.height) {
        solver.setBoundarySocket(cSocketSouth, -1);
    }
    int[] tileMap = new int(tilesWide * tilesHigh, -1);
    bool layoutFound = false;

    for (int attempt = 0; attempt < cBSPRoomWFCAttempts;
         attempt = attempt + 1) {
        if (solver.solve(100) == false) continue;

        for (int y = 0; y < tilesHigh; y = y + 1) {
            for (int x = 0; x < tilesWide; x = x + 1) {
                int mapIndex = (y * tilesWide) + x;
                int tileGridX = startGridX + (x * 3);
                int tileGridZ = startGridZ + (y * 3);
                if (tileContainsEntranceSocket(map, tileGridX, tileGridZ)) {
                    tileMap[mapIndex] = 0;
                } else {
                    tileMap[mapIndex] = solver.getTileIndexAt(x, y);
                }
            }
        }

        tileMap[centerMapIndex] = requestedCenterTileIndex;
        removeDuplicateRoomTiles(tileMap, tileTypes, centerMapIndex);

        if (filterDungeonLayoutConnectivity(
                tileMap, validationTileTypes,
                tilesWide, tilesHigh, solidWallTileIndex)) {
            if (tileMap[centerMapIndex] != requestedCenterTileIndex) continue;
            layoutFound = true;
            break;
        }
    }
    if (layoutFound == false) {
        errorLog("Wave-function-collapse exhausted retries for BSP room; using an open layout.");
        for (int mapIndex = 0; mapIndex < tileMap.size();
             mapIndex = mapIndex + 1) {
            tileMap[mapIndex] = 0;
        }
        tileMap[centerMapIndex] = requestedCenterTileIndex;
        removeDuplicateRoomTiles(tileMap, tileTypes, centerMapIndex);
        if (filterDungeonLayoutConnectivity(
                tileMap, validationTileTypes,
                tilesWide, tilesHigh, solidWallTileIndex) == false
            || tileMap[centerMapIndex] != requestedCenterTileIndex) {
            errorLog("Requested BSP room center tile does not preserve room connectivity.");
            return false;
        }
    }

    for (int y = 0; y < tilesHigh; y = y + 1) {
        for (int x = 0; x < tilesWide; x = x + 1) {
            int mapIndex = (y * tilesWide) + x;
            int tileIndex = tileMap[mapIndex];
            if (tileIndex < 0 || tileIndex >= validationTileTypes.size()) {
                return false;
            }

            Tile tile = validationTileTypes[tileIndex];
            int tileGridX = startGridX + (x * 3);
            int tileGridZ = startGridZ + (y * 3);
            bool isForcedCenterTile = mapIndex == centerMapIndex
                && tile.forceAtRoomCenter;
            writeTileToMap(
                map, tile, tileGridX, tileGridZ,
                isForcedCenterTile, roomIndex);
        }
    }
    return true;
}

int g_bspTileRoomIndex = 0;
int[] g_bspRoomTypeByRoom = default;
bool g_bspTileGenerationComplete = false;

bool initializeDungeonRoomGraph(ref int[] roomTypeByRoom) {
    int rootRoomTypeIndex = -1;
    for (int roomTypeIndex = 0;
         roomTypeIndex < g_dungeonRoomTypes.size();
         roomTypeIndex = roomTypeIndex + 1) {
        RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
        if (roomType.isRoot == false) continue;
        if (rootRoomTypeIndex >= 0) {
            errorLog("Dungeon room types define more than one root type.");
            return false;
        }
        rootRoomTypeIndex = roomTypeIndex;
    }
    if (rootRoomTypeIndex < 0) {
        errorLog("Dungeon room types do not define a root type.");
        return false;
    }

    int rootRoomIndex = -1;
    for (int roomIndex = 0; roomIndex < roomTypeByRoom.size();
         roomIndex = roomIndex + 1) {
        if (roomTypeByRoom[roomIndex] != rootRoomTypeIndex) continue;
        if (rootRoomIndex >= 0) {
            errorLog("Dungeon root room type was assigned to multiple rooms.");
            return false;
        }
        rootRoomIndex = roomIndex;
    }
    if (rootRoomIndex < 0) {
        errorLog("Dungeon root room type was not assigned to a room.");
        return false;
    }

    initializeDungeonRooms(roomTypeByRoom, rootRoomIndex);
    for (int hallwayIndex = 0; hallwayIndex < g_bspHallways.size();
         hallwayIndex = hallwayIndex + 1) {
        Hallway hallway = g_bspHallways[hallwayIndex];
        if (addDungeonRoomConnection(
                hallway.fromRoomIndex, hallway.toRoomIndex) == false) {
            return false;
        }
    }
    return rootDungeonRoomGraph();
}

bool beginWaveFunctionCollapseToBSPRooms(ref Cell[] cells) {
    initializeDungeonRoomTypes();
    if (cells.size() == 0) {
        errorLog("Cannot assign room types when there are no BSP rooms.");
        return false;
    }

    int[] roomCounts = new int(g_dungeonRoomTypes.size(), 0);
    int[] guaranteedRoomsRemaining = new int(g_dungeonRoomTypes.size(), 0);
    int rootRoomTypeIndex = -1;
    int minimumGuaranteedRooms = 0;
    for (int roomTypeIndex = 0;
         roomTypeIndex < g_dungeonRoomTypes.size();
         roomTypeIndex = roomTypeIndex + 1) {
        RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
        if (roomType.minimumRooms < 0 || roomType.maximumRooms < 0
            || roomType.minimumRooms > roomType.maximumRooms
            || roomType.minimumTreeDepth < 0) {
            errorLog("Dungeon room-type limits and minimum tree depth must be nonnegative, and minimum cannot exceed maximum.");
            return false;
        }
        if (roomType.isRoot) {
            if (rootRoomTypeIndex >= 0) {
                errorLog("Dungeon room types define more than one root type.");
                return false;
            }
            rootRoomTypeIndex = roomTypeIndex;
        }
        minimumGuaranteedRooms = minimumGuaranteedRooms
            + roomType.minimumRooms;
    }
    if (rootRoomTypeIndex < 0) {
        errorLog("Dungeon room types do not define a root type.");
        return false;
    }
    RoomType rootRoomType = g_dungeonRoomTypes[rootRoomTypeIndex];
    if (rootRoomType.maximumRooms < 1 || rootRoomType.minimumTreeDepth != 0) {
        errorLog("Dungeon root room type must allow a room at tree depth zero.");
        return false;
    }
    if (minimumGuaranteedRooms > cells.size()) {
        errorLog("Guaranteed dungeon room counts exceed the available BSP rooms.");
        return false;
    }

    g_bspRoomTypeByRoom = new int(cells.size(), -1);
    int rootRoomIndex = xsRandInt(0, cells.size() - 1);
    g_bspRoomTypeByRoom[rootRoomIndex] = rootRoomTypeIndex;
    roomCounts[rootRoomTypeIndex] = 1;
    if (initializeDungeonRoomGraph(g_bspRoomTypeByRoom) == false) {
        return false;
    }

    int maximumTreeDepth = 0;
    for (int roomIndex = 0; roomIndex < cells.size();
         roomIndex = roomIndex + 1) {
        int treeDepth = getDungeonRoomTreeDepth(roomIndex);
        if (treeDepth > maximumTreeDepth) maximumTreeDepth = treeDepth;
    }

    int remainingGuaranteedRooms = 0;
    for (int roomTypeIndex = 0;
         roomTypeIndex < g_dungeonRoomTypes.size();
         roomTypeIndex = roomTypeIndex + 1) {
        RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
        int remaining = roomType.minimumRooms - roomCounts[roomTypeIndex];
        if (remaining < 0) remaining = 0;
        guaranteedRoomsRemaining[roomTypeIndex] = remaining;
        remainingGuaranteedRooms = remainingGuaranteedRooms + remaining;
    }

    while (remainingGuaranteedRooms > 0) {
        int selectedRoomTypeIndex = -1;
        int selectedMinimumDepth = -1;
        for (int roomTypeIndex = 0;
             roomTypeIndex < g_dungeonRoomTypes.size();
             roomTypeIndex = roomTypeIndex + 1) {
            if (guaranteedRoomsRemaining[roomTypeIndex] <= 0) continue;
            RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
            if (roomType.minimumTreeDepth > selectedMinimumDepth) {
                selectedRoomTypeIndex = roomTypeIndex;
                selectedMinimumDepth = roomType.minimumTreeDepth;
            }
        }
        if (selectedRoomTypeIndex < 0) {
            errorLog("Failed to select a guaranteed dungeon room type.");
            return false;
        }

        int eligibleRoomCount = 0;
        for (int roomIndex = 0; roomIndex < cells.size();
             roomIndex = roomIndex + 1) {
            if (g_bspRoomTypeByRoom[roomIndex] >= 0) continue;
            if (getDungeonRoomTreeDepth(roomIndex) >= selectedMinimumDepth) {
                eligibleRoomCount = eligibleRoomCount + 1;
            }
        }
        if (eligibleRoomCount <= 0) {
            errorLog("A dungeon room type minimum count cannot be met at its minimum tree depth.");
            return false;
        }

        int roomChoice = xsRandInt(0, eligibleRoomCount - 1);
        int assignedRoomIndex = -1;
        for (int roomIndex = 0; roomIndex < cells.size();
             roomIndex = roomIndex + 1) {
            if (g_bspRoomTypeByRoom[roomIndex] >= 0) continue;
            if (getDungeonRoomTreeDepth(roomIndex) < selectedMinimumDepth) {
                continue;
            }
            if (roomChoice == 0) {
                assignedRoomIndex = roomIndex;
                break;
            }
            roomChoice = roomChoice - 1;
        }
        if (assignedRoomIndex < 0) {
            errorLog("Failed to assign a guaranteed dungeon room type at a valid tree depth.");
            return false;
        }
        g_bspRoomTypeByRoom[assignedRoomIndex] = selectedRoomTypeIndex;
        roomCounts[selectedRoomTypeIndex] =
            roomCounts[selectedRoomTypeIndex] + 1;
        guaranteedRoomsRemaining[selectedRoomTypeIndex] =
            guaranteedRoomsRemaining[selectedRoomTypeIndex] - 1;
        remainingGuaranteedRooms = remainingGuaranteedRooms - 1;
    }

    for (int treeDepth = 0; treeDepth <= maximumTreeDepth;
         treeDepth = treeDepth + 1) {
        for (int roomIndex = 0; roomIndex < cells.size();
             roomIndex = roomIndex + 1) {
            if (g_bspRoomTypeByRoom[roomIndex] >= 0
                || getDungeonRoomTreeDepth(roomIndex) != treeDepth) continue;
            int roomTypeIndex = chooseDungeonRoomType(roomCounts, treeDepth);
            if (roomTypeIndex < 0) {
                errorLog("Dungeon room-type depth and maximum limits leave a room without an available type.");
                return false;
            }
            g_bspRoomTypeByRoom[roomIndex] = roomTypeIndex;
            roomCounts[roomTypeIndex] = roomCounts[roomTypeIndex] + 1;
        }
    }

    for (int roomIndex = 0; roomIndex < cells.size();
         roomIndex = roomIndex + 1) {
        if (setDungeonRoomTypeIndex(
                roomIndex, g_bspRoomTypeByRoom[roomIndex]) == false) {
            return false;
        }
    }

    g_bspTileRoomIndex = 0;
    g_bspTileGenerationComplete = cells.size() == 0;
    return true;
}

bool generateNextBSPRoomLayout(ref Cell[] cells, ref Map map) {
    if (g_bspTileGenerationComplete) return true;

    int roomIndex = g_bspTileRoomIndex;
    Cell cell = cells[roomIndex];
    int roomTypeIndex = g_bspRoomTypeByRoom[roomIndex];
    if (roomTypeIndex < 0) return false;
    if (roomTypeIndex >= g_dungeonRoomTypes.size()) return false;
    RoomType roomType = g_dungeonRoomTypes[roomTypeIndex];
    Tile[] tileTypes = roomType.tileTypes;
    if (tileTypes.size() == 0) {
        errorLog("Dungeon room type " + roomTypeIndex + " has no tiles.");
        return false;
    }
    Tile[] validationTileTypes = new Tile(0);
    for (int tileIndex = 0; tileIndex < tileTypes.size();
         tileIndex = tileIndex + 1) {
        Tile tile = tileTypes[tileIndex];
        validationTileTypes.add(tile);
    }
    int solidWallTileIndex = validationTileTypes.size();
    Tile solidWallTile = createDungeonSolidWallTile();
    validationTileTypes.add(solidWallTile);
    if (generateRoomLayout(
            map, tileTypes, validationTileTypes,
            cell.roomLeft, cell.roomTop, cell.roomRight, cell.roomBottom,
            cell.roomX, cell.roomZ, solidWallTileIndex,
            roomIndex) == false) {
        errorLog("Wave-function-collapse failed for BSP room " + roomIndex + ".");
        return false;
    }
    placeBSPRoomWalls(cell, map, roomIndex);

    g_bspTileRoomIndex = g_bspTileRoomIndex + 1;
    g_bspTileGenerationComplete = g_bspTileRoomIndex >= cells.size();
    if (g_bspTileGenerationComplete) {
        if (placeBSPHallwayGates(map) == false) {
            errorLog("Failed to place BSP hallway gates.");
            return false;
        }
        map.placeAll();
    }
    return true;
}

bool generateDungeonMap() {
    float mapWidth = configMapTileX * 2.0;
    float mapHeight = configMapTileZ * 2.0;
    int tilesWide = xsFloatToInt(mapWidth / cDungeonTileSize);
    int tilesHigh = xsFloatToInt(mapHeight / cDungeonTileSize);
    if (tilesWide <= 0 || tilesHigh <= 0) return false;

    Tile[] tileTypes = createDungeonTileTypes();
    WaveFunctionCollapse solver;
    if (solver.configure(tilesWide, tilesHigh, tileTypes) == false) return false;

    int solidWallTileIndex = tileTypes.size();
    Tile solidWallTile;
    solidWallTile.setUnits(
        cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
        cDefaultcUnitTypeWall);
    solidWallTile.setPassability(false, false, false, false, false, false, false, false, false);
    solidWallTile.setSocketsAndWeight(
        cSocketWall, cSocketWall,
        cSocketWall, cSocketWall, 1);
    tileTypes.add(solidWallTile);

    bool connectedLayoutFound = false;
    int[] tileMap = new int(tilesWide * tilesHigh, -1);
    for (int attempt = 0; attempt < cDungeonConnectivityAttempts;
         attempt = attempt + 1) {
        if (solver.solve() == false) continue;
        for (int y = 0; y < tilesHigh; y = y + 1) {
            for (int x = 0; x < tilesWide; x = x + 1) {
                int mapIndex = (y * tilesWide) + x;
                tileMap[mapIndex] = solver.getTileIndexAt(x, y);
            }
        }
        if (filterDungeonLayoutConnectivity(
                tileMap, tileTypes, tilesWide, tilesHigh, solidWallTileIndex)) {
            connectedLayoutFound = true;
            log(-1, "Dungeon generation found after " + xsIntToString((attempt + 1)) + " attempts.");
            break;
        }
    }
    if (connectedLayoutFound == false) {
        errorLog("Dungeon generation failed to find a connected layout after " + cDungeonConnectivityAttempts + " attempts. Unlucky, please rehost.");
        return false;
    }

    float offsetX = (mapWidth - (tilesWide * cDungeonTileSize)) * 0.5;
    float offsetZ = (mapHeight - (tilesHigh * cDungeonTileSize)) * 0.5;
    Map generatedMap;
    if (generatedMap.initialize(
            tilesWide * 3, tilesHigh * 3, 3.0, offsetX, offsetZ,
            configMapBaseHeight) == false) {
        return false;
    }
    for (int y = 0; y < tilesHigh; y = y + 1) {
        for (int x = 0; x < tilesWide; x = x + 1) {
            int mapIndex = (y * tilesWide) + x;
            int tileIndex = tileMap[mapIndex];
            if (tileIndex < 0) continue;

            Tile tile = tileTypes[tileIndex];
            writeTileToMap(generatedMap, tile, x * 3, y * 3);
        }
    }
    generatedMap.placeAll();
    return true;
}