const int cOpenTileWeight = 64;
const int cSingleWallTileWeight = 128;
const int cCornerWeight = 16;
const int ctBoneWallTileWeight = 32;
const int cCrossTileWeight = 32;
const int cLargeOpenTileWeight = 32;
const int cInteractableWeight = 32;
const int cLootTileWeight = 32;
const int cMiniBossTileWeight = 16;
const int cEdgeTileWeight = 16;
const int cTrapTileWeight = 8;
const int cLargeWallTileWeight = 8;

Tile[] createDungeonDefaultTileTypes() {
    Tile[] tileTypes = new Tile(0);

    {
        Tile openTile;
        openTile.setUnits(
            -1, -1, -1,
            -1, -1, -1,
            -1, -1, -1);
        openTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        openTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketTypeAny, cSocketTypeAny,
            cOpenTileWeight);
        tileTypes.add(openTile);
    }

    {
        Tile lootTile;
        lootTile.setUnits(
            -1, -1, -1,
            -1, lootPlaceholderType, -1,
            -1, -1, -1);
        lootTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        lootTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketTypeAny, cSocketTypeAny,
            cLootTileWeight);
        tileTypes.add(lootTile);
    }

    {
        Tile miniBossTile;
        miniBossTile.setUnits(
            -1, -1, -1,
            -1, miniBossPlaceholderType, -1,
            -1, -1, -1);
        miniBossTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        miniBossTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketTypeAny, cSocketTypeAny,
            cMiniBossTileWeight);
        tileTypes.add(miniBossTile);
    }

    {
        Tile trapTile;
        trapTile.setUnits(
            -1, -1, -1,
            -1, lootPlaceholderType, -1,
            -1, cUnitTypeStatueChimera, -1);
        trapTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        trapTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            cTrapTileWeight);
        tileTypes.add(trapTile);
        // Tile rotatedTile = rotateMapTileClockwise(trapTile); // TODO: Fix heading for cUnitTypeQiLin
        // tileTypes.add(rotatedTile);
    }

    {
        Tile trapTile;
        trapTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeSpikeTrap, -1,
            -1, -1, -1);
        trapTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        trapTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            cTrapTileWeight);
        tileTypes.add(trapTile);
    }

    {
        Tile edgeTile;
        edgeTile.setUnits(
            -1, -1, -1,
            -1, lootPlaceholderType, -1,
            -1, cDefaultcUnitTypeWall, -1);
        edgeTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        edgeTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            cEdgeTileWeight / 4);
        tileTypes.add(edgeTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(edgeTile);
            tileTypes.add(rotatedTile);
            edgeTile = rotatedTile;
        }
    }

    {
        Tile miniBossEdgeTile;
        miniBossEdgeTile.setUnits(
            -1, -1, -1,
            -1, miniBossPlaceholderType, -1,
            -1, cDefaultcUnitTypeWall, -1);
        miniBossEdgeTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        miniBossEdgeTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            cMiniBossTileWeight / 4);
        tileTypes.add(miniBossEdgeTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(miniBossEdgeTile);
            tileTypes.add(rotatedTile);
            miniBossEdgeTile = rotatedTile;
        }
    }

    {
        Tile lootTile;
        lootTile.setUnits(
            -1, -1, -1,
            -1, -1, -1,
            -1, lootPlaceholderType, -1);
        lootTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        lootTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            cLootTileWeight / 4);
        tileTypes.add(lootTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(lootTile);
            tileTypes.add(rotatedTile);
            lootTile = rotatedTile;
        }
    }

    {
        Tile miniBossTile;
        miniBossTile.setUnits(
            -1, -1, -1,
            -1, -1, -1,
            -1, miniBossPlaceholderType, -1);
        miniBossTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        miniBossTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            cMiniBossTileWeight / 4);
        tileTypes.add(miniBossTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(miniBossTile);
            tileTypes.add(rotatedTile);
            miniBossTile = rotatedTile;
        }
    }

    {
        Tile singleWallTile;
        singleWallTile.setUnits(
            -1, -1, -1,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall2, cDefaultcUnitTypeWall,
            -1, -1, -1);
        singleWallTile.setPassability(
            true, true, true,
            false, false, false,
            true, true, true);
        singleWallTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketOpen, cSocketWall,
            cSingleWallTileWeight / 2);
        tileTypes.add(singleWallTile);
        Tile rotatedTile = rotateMapTileClockwise(singleWallTile);
        tileTypes.add(rotatedTile);
    }

    {
        Tile largeWallTile;
        largeWallTile.setUnits(
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall);
        largeWallTile.setPassability(
            false, false, false,
            false, false, false,
            false, false, false);
        largeWallTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cLargeWallTileWeight);
        tileTypes.add(largeWallTile);
    }

    {
        Tile tBoneWallTile;
        tBoneWallTile.setUnits(
            -1, -1, -1,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            lootPlaceholderType, cDefaultcUnitTypeWall, lootPlaceholderType);
        tBoneWallTile.setPassability(
            true, true, true,
            false, false, false,
            true, false, true);
        tBoneWallTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketWall,
            ctBoneWallTileWeight / 4);
        tileTypes.add(tBoneWallTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(tBoneWallTile);
            tileTypes.add(rotatedTile);
            tBoneWallTile = rotatedTile;
        }
    }

    {
        Tile tBoneWallMiniBossTile;
        tBoneWallMiniBossTile.setUnits(
            -1, -1, -1,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            miniBossPlaceholderType, cDefaultcUnitTypeWall, miniBossPlaceholderType);
        tBoneWallMiniBossTile.setPassability(
            true, true, true,
            false, false, false,
            true, false, true);
        tBoneWallMiniBossTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketWall,
            cMiniBossTileWeight / 4);
        tileTypes.add(tBoneWallMiniBossTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(tBoneWallMiniBossTile);
            tileTypes.add(rotatedTile);
            tBoneWallMiniBossTile = rotatedTile;
        }
    }

    {
        Tile cornerTile;
        cornerTile.setUnits(
            -1, -1, -1,
            -1, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            -1, cDefaultcUnitTypeWall, lootPlaceholderType);
        cornerTile.setPassability(
            true, true, true,
            true, false, false,
            true, false, true);
        cornerTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketOpen,
            cCornerWeight / 4);
        tileTypes.add(cornerTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(cornerTile);
            tileTypes.add(rotatedTile);
            cornerTile = rotatedTile;
        }
    }

    {
        Tile cornerMiniBossTile;
        cornerMiniBossTile.setUnits(
            -1, -1, -1,
            -1, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            -1, cDefaultcUnitTypeWall,  miniBossPlaceholderType);
        cornerMiniBossTile.setPassability(
            true, true, true,
            true, false, false,
            true, false, true);
        cornerMiniBossTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketOpen,
            cMiniBossTileWeight / 4);
        tileTypes.add(cornerMiniBossTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(cornerMiniBossTile);
            tileTypes.add(rotatedTile);
            cornerMiniBossTile = rotatedTile;
        }
    }

    {
        Tile largeOpenTile;
        largeOpenTile.setUnits(
            -1, -1, -1,
            -1, -1, -1,
            -1, -1, -1);
        largeOpenTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        largeOpenTile.setSocketsAndWeight(
            cSocketOpen, cSocketOpen, cSocketOpen, cSocketOpen,
            cLargeOpenTileWeight);
        tileTypes.add(largeOpenTile);
    }

    {
        Tile crossTile;
        crossTile.setUnits(
            -1, cDefaultcUnitTypeWall, -1,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            -1, cDefaultcUnitTypeWall, -1);
        crossTile.setPassability(
            true, false, true,
            false, false, false,
            true, false, true);
        crossTile.setSocketsAndWeight(
            cSocketWall, cSocketWall,
            cSocketWall, cSocketWall,
            cCrossTileWeight);
        tileTypes.add(crossTile);
    }

    {
        Tile interactableTile;
        interactableTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeCinematicBlockEndPoint, -1,
            -1, -1, -1);
        interactableTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        interactableTile.setSocketsAndWeight(
            cSocketInteractable, cSocketInteractable,
            cSocketInteractable, cSocketInteractable,
            cInteractableWeight / 4);
        interactableTile.setPlayerUnit(4, cHumanAIPlayer);
        tileTypes.add(interactableTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(interactableTile);
            tileTypes.add(rotatedTile);
            interactableTile = rotatedTile;
        }
    }

    return tileTypes;
}