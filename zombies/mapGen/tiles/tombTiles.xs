Tile[] createTombTileTypes() {
    Tile[] tileTypes = new Tile(0);

    {
        Tile openTile;
        openTile.setUnits(
            -2, -2, -2,
            -2, cUnitTypeOsirisPieceBox, -2,
            -2, -2, -2);
        openTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        openTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketTypeAny, cSocketTypeAny,
            3);
        tileTypes.add(openTile);
    }

    {
        Tile obeliskTile;
        obeliskTile.setUnits(
            -2, -2, -2,
            cUnitTypeRugs, cUnitTypeRugs, cUnitTypeRugs,
            cUnitTypeRugs, cUnitTypeObeliskProp, cUnitTypeRugs);
        obeliskTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        obeliskTile.setSocketsAndWeight(
            cSocketObelisk, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            1);
        tileTypes.add(obeliskTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            obeliskTile = rotateMapTileClockwise(obeliskTile);
            tileTypes.add(obeliskTile);
        }
    }

    {
        Tile rugTile;
        rugTile.setUnits(
            -2, -2, -2,
            -2, cUnitTypeRugs, -2,
            -2, -2, -2);
        rugTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        rugTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny,
            cSocketTypeAny, cSocketTypeAny,
            1);
        tileTypes.add(rugTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            rugTile = rotateMapTileClockwise(rugTile);
            tileTypes.add(rugTile);
        }
    }

    {
        Tile placeholderTile;
        placeholderTile.setUnits(
            -2, -2, -2,
            -2, -2, -2,
            -2, cUnitTypeSpiderEgg, -2);
        placeholderTile.setPassability(
            true, true, true,
            true, true, true,
            true, true, true);
        placeholderTile.setSocketsAndWeight(
            cSocketTypeAny, cSocketTypeAny, cSocketWall, cSocketTypeAny, 
            2);
        tileTypes.add(placeholderTile);
        for (int rotation = 0; rotation < 3; rotation = rotation + 1) {
            Tile rotatedTile = rotateMapTileClockwise(placeholderTile);
            tileTypes.add(rotatedTile);
            placeholderTile = rotatedTile;
        }
    }

    {
        Tile tombTile;
        tombTile.setUnits(
            -2, -2, -2,
            -2, cUnitTypeYanFeifengTomb, -2,
            -2, -2, -2);
        tombTile.setPassability(
            true, true, true,
            true, false, true,
            true, true, true);
        tombTile.setSocketsAndWeight(
            cSocketTomb, cSocketTomb, cSocketTomb, cSocketTomb,
            1);
        tombTile.setForceAtRoomCenter();
        tombTile.setOnlyOncePerRoom();
        tileTypes.add(tombTile);
    }

    return tileTypes;
}