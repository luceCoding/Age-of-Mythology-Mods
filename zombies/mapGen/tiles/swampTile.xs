const int cSwampTileWeight = 16;
const int cAmbushTileWeight = 16;

Tile[] createSwampTileTypes() {
    Tile[] tileTypes = createDungeonDefaultTileTypes();

    {
        Tile swampTile;
        swampTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeKappa, -1,
            -1, -1, -1);
        swampTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        swampTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cSwampTileWeight);
        tileTypes.add(swampTile);
    }

    {
        Tile swampTile;
        swampTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeHamadryad, -1,
            -1, -1, -1);
        swampTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        swampTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cSwampTileWeight);
        tileTypes.add(swampTile);
    }

    {
        Tile swampTile;
        swampTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeTreeHades, -1,
            -1, -1, -1);
        swampTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        swampTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cSwampTileWeight);
        tileTypes.add(swampTile);
    }

    {
        Tile ambushTile;
        ambushTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeHamadryad, -1,
            -1, cDefaultcUnitTypeWall, -1);
        ambushTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        ambushTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            cAmbushTileWeight / 4);
        tileTypes.add(ambushTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(ambushTile);
            tileTypes.add(rotatedTile);
            ambushTile = rotatedTile;
        }
    }

    {
        Tile ambushTile;
        ambushTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeKappa, -1,
            -1, cDefaultcUnitTypeWall, -1);
        ambushTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        ambushTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            cAmbushTileWeight / 4);
        tileTypes.add(ambushTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(ambushTile);
            tileTypes.add(rotatedTile);
            ambushTile = rotatedTile;
        }
    }

    {
        Tile ambushTile;
        ambushTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeTreeHades, -1,
            -1, cDefaultcUnitTypeWall, -1);
        ambushTile.setPassability(
            true, true, true,
            true, true, true,
            true, false, true);
        ambushTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketWall, cSocketTypeAny, 
            cAmbushTileWeight / 4);
        tileTypes.add(ambushTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(ambushTile);
            tileTypes.add(rotatedTile);
            ambushTile = rotatedTile;
        }
    }

    return tileTypes;
}