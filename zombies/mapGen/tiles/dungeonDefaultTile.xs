const int cOpenTileWeight = 64;
const int cSingleWallTileWeight = 128;
const int cCornerWeight = 16;
const int ctBoneWallTileWeight = 32;
const int cCrossTileWeight = 32;
const int cInteractableWeight = 32;
const int cLootTileWeight = 32;
const int cMiniBossTileWeight = 16;
const int cEdgeTileWeight = 16;
const int cTrapTileWeight = 8;
const int cLargeWallTileWeight = 8;
const int cPrisonTileWeight = 4;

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
            cOpenTileWeight + cLootTileWeight + cMiniBossTileWeight);
        tileTypes.add(openTile);
    }

    {
        Tile trapTile;
        trapTile.setUnits(
            -1, -1, -1,
            -1, -1, -1,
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
            -1, -1, -1,
            -1, cDefaultcUnitTypeWall, -1);
        edgeTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        edgeTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            (cEdgeTileWeight + cMiniBossTileWeight) / 4);
        tileTypes.add(edgeTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(edgeTile);
            tileTypes.add(rotatedTile);
            edgeTile = rotatedTile;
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
        Tile diagonalWallTile;
        diagonalWallTile.setUnits(
            -1, -1, -1,
            cDefaultcUnitTypeWall, -1, -1,
            -1, cDefaultcUnitTypeWall, -1);
        diagonalWallTile.setPassability(
            true, true, true,
            false, true, true,
            true, false, false);
        diagonalWallTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketTypeAny, cSocketWall,
            cSingleWallTileWeight / 4);
        tileTypes.add(diagonalWallTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(diagonalWallTile);
            tileTypes.add(rotatedTile);
            diagonalWallTile = rotatedTile;
        }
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
            -1, cDefaultcUnitTypeWall, -1);
        tBoneWallTile.setPassability(
            true, true, true,
            false, false, false,
            true, false, true);
        tBoneWallTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketWall,
            (ctBoneWallTileWeight + cMiniBossTileWeight) / 4);
        tileTypes.add(tBoneWallTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(tBoneWallTile);
            tileTypes.add(rotatedTile);
            tBoneWallTile = rotatedTile;
        }
    }

    {
        Tile cornerTile;
        cornerTile.setUnits(
            -1, -1, -1,
            -1, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            -1, cDefaultcUnitTypeWall, -1);
        cornerTile.setPassability(
            true, true, true,
            true, false, false,
            true, false, true);
        cornerTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketOpen,
            (cCornerWeight + cMiniBossTileWeight) / 4);
        tileTypes.add(cornerTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(cornerTile);
            tileTypes.add(rotatedTile);
            cornerTile = rotatedTile;
        }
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

    {
        Tile prisonTreasureTile;
        prisonTreasureTile.setUnits(
            -1, cUnitTypeWallJail, -1,
            cUnitTypeWallJail, cUnitTypeOsirisPieceBox, cUnitTypeWallJail,
            -1, cUnitTypeWallJail, -1);
        prisonTreasureTile.setUnitRotation(3, 1);
        prisonTreasureTile.setUnitRotation(5, 1);
        prisonTreasureTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        prisonTreasureTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cPrisonTileWeight / 2);
        tileTypes.add(prisonTreasureTile);
        Tile rotatedTile = rotateMapTileClockwise(prisonTreasureTile);
        tileTypes.add(rotatedTile);
    }

    {
        Tile prisonShardTile;
        prisonShardTile.setUnits(
            -1, cUnitTypeWallJail, -1,
            cUnitTypeWallJail, cUnitTypeObsidianShard, cUnitTypeWallJail,
            -1, cUnitTypeWallJail, -1);
        prisonShardTile.setUnitRotation(3, 1);
        prisonShardTile.setUnitRotation(5, 1);
        prisonShardTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        prisonShardTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cPrisonTileWeight / 2);
        tileTypes.add(prisonShardTile);
        Tile rotatedTile = rotateMapTileClockwise(prisonShardTile);
        tileTypes.add(rotatedTile);
    }

    return tileTypes;
}