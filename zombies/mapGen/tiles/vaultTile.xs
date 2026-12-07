const int cTreasureTileWeight = 16;

Tile[] createVaultTileTypes() {
    Tile[] tileTypes = createDungeonDefaultTileTypes();

    {
        Tile centerTreasureTile;
        centerTreasureTile.setUnits(
            -1, cUnitTypeAutomaton, -1,
            cUnitTypeAutomaton, cUnitTypeOsirisPieceBox, cUnitTypeAutomaton,
            -1, cUnitTypeAutomaton, -1);
        centerTreasureTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        centerTreasureTile.setSocketsAndWeight(
            cSocketOpen, cSocketOpen, cSocketOpen, cSocketOpen,
            1);
        centerTreasureTile.setForceAtRoomCenter();
        centerTreasureTile.setOnlyOncePerRoom();
        tileTypes.add(centerTreasureTile);
    }

    {
        Tile treasureTile;
        treasureTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeOsirisPieceBox, -1,
            -1, -1, -1);
        treasureTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        treasureTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cTreasureTileWeight);
        tileTypes.add(treasureTile);
    }

    {
        Tile treasureTile;
        treasureTile.setUnits(
            -1, -1, -1,
            cUnitTypeAutomaton, cUnitTypeOsirisPieceBox, cUnitTypeAutomaton,
            -1, -1, -1);
        treasureTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        treasureTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cTreasureTileWeight / 2);
        tileTypes.add(treasureTile);
        treasureTile = rotateMapTileClockwise(treasureTile);
        tileTypes.add(treasureTile);
    }

    {
        Tile automatonTile;
        automatonTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeAutomaton, -1,
            -1, -1, -1);
        automatonTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        automatonTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cTreasureTileWeight);
        tileTypes.add(automatonTile);
    }

    return tileTypes;
}
