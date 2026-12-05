const int cOpenTileWeight = 128;
const int cSingleWallTileWeight = 256;
const int cCornerWeight = 32;
const int ctBoneWallTileWeight = 32;
const int cCrossTileWeight = 32;
const int cLargeOpenTileWeight = 16;
const int cInteractableWeight = 32;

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
        Tile openTile2;
        openTile2.setUnits(
            -1, -1, -1,
            -1, cUnitTypeCinematicBlockArea, -1,
            -1, -1, -1);
        openTile2.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        openTile2.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketTypeAny, cSocketTypeAny,
            cOpenTileWeight);
        tileTypes.add(openTile2);
    }

    {
        Tile trapTile;
        trapTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeCinematicBlockArea, -1,
            -1, cUnitTypeStatueChimera, -1);
        trapTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        trapTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            cOpenTileWeight * 0.05);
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
            cOpenTileWeight * 0.05);
        tileTypes.add(trapTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(trapTile);
            tileTypes.add(rotatedTile);
            trapTile = rotatedTile;
        }
    }

    {
        Tile edgeTile;
        edgeTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeCinematicBlockArea, -1,
            -1, cDefaultcUnitTypeWall, -1);
        edgeTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        edgeTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            cSingleWallTileWeight * 0.2);
        tileTypes.add(edgeTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(edgeTile);
            tileTypes.add(rotatedTile);
            edgeTile = rotatedTile;
        }
    }

    {
        Tile placeholderTile;
        placeholderTile.setUnits(
            -1, -1, -1,
            -1, -1, -1,
            -1, cUnitTypeCinematicBlockArea, -1);
        placeholderTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        placeholderTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            cSingleWallTileWeight * 0.2);
        tileTypes.add(placeholderTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(placeholderTile);
            tileTypes.add(rotatedTile);
            placeholderTile = rotatedTile;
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
            cSocketOpen, cSocketWall, cSingleWallTileWeight);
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
            cSocketTypeAny, cSocketTypeAny, cSingleWallTileWeight / 4);
        tileTypes.add(largeWallTile);
    }

    {
        Tile tBoneWallTile;
        tBoneWallTile.setUnits(
            -1, -1, -1,
            cDefaultcUnitTypeWall, cDefaultcUnitTypeWall, cDefaultcUnitTypeWall,
            cUnitTypeCinematicBlockArea, cDefaultcUnitTypeWall, cUnitTypeCinematicBlockArea);
        tBoneWallTile.setPassability(
            true, true, true,
            false, false, false,
            true, false, true);
        tBoneWallTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketWall, ctBoneWallTileWeight);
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
            -1, cDefaultcUnitTypeWall, cUnitTypeCinematicBlockArea);
        cornerTile.setPassability(
            true, true, true,
            true, false, false,
            true, false, true);
        cornerTile.setSocketsAndWeight(
            cSocketOpen, cSocketWall,
            cSocketWall, cSocketOpen, cCornerWeight);
        tileTypes.add(cornerTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(cornerTile);
            tileTypes.add(rotatedTile);
            cornerTile = rotatedTile;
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
            cSocketWall, cSocketWall, cCrossTileWeight);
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
            cSocketInteractable, cSocketInteractable, cInteractableWeight);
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