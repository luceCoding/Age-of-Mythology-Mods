const int cObsidianTileWeight = 16;

Tile[] createObsidianTileTypes() {
    Tile[] tileTypes = createDungeonDefaultTileTypes();

    {
        Tile centerObsidianTile;
        centerObsidianTile.setUnits(
            -1, cUnitTypeChanequeIdol, -1,
            cUnitTypeChanequeIdol, cUnitTypeObsidianShard, cUnitTypeChanequeIdol,
            -1, cUnitTypeChanequeIdol, -1);
        centerObsidianTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        centerObsidianTile.setSocketsAndWeight(
            cSocketOpen, cSocketOpen, cSocketOpen, cSocketOpen,
            1);
        centerObsidianTile.setForceAtRoomCenter();
        centerObsidianTile.setOnlyOncePerRoom();
        tileTypes.add(centerObsidianTile);
    }

    {
        Tile ObsidianTile;
        ObsidianTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeObsidianShard, -1,
            -1, -1, -1);
        ObsidianTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        ObsidianTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cObsidianTileWeight);
        tileTypes.add(ObsidianTile);
    }

    {
        Tile ObsidianTile;
        ObsidianTile.setUnits(
            -1, -1, -1,
            cUnitTypeChanequeIdol, cUnitTypeObsidianShard, cUnitTypeChanequeIdol,
            -1, -1, -1);
        ObsidianTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        ObsidianTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cObsidianTileWeight);
        tileTypes.add(ObsidianTile);
        ObsidianTile = rotateMapTileClockwise(ObsidianTile);
        tileTypes.add(ObsidianTile);
    }

    {
        Tile chanequeTile;
        chanequeTile.setUnits(
            -1, -1, -1,
            -1, cUnitTypeChanequeIdol, -1,
            -1, -1, -1);
        chanequeTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        chanequeTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            cObsidianTileWeight);
        tileTypes.add(chanequeTile);
    }

    return tileTypes;
}