void handlePickup(int pickupId = -1, int pickerId = -1){
    if (pickupId < 0 || pickerId < 0) {
        return;
    }
    int picker = kbUnitGetPlayerID(pickerId);
    int pickupType = kbUnitGetProtoUnitID(pickupId);
    switch(pickupType){
        case cUnitTypeDigPile: {
            trPlayerGrantResources(picker, "Gold", xsRandInt(1, xsFloatToInt(xsIntToFloat(cNumberPlayers) * cGoldPickupMultiplier)));
            break;
        }
    }
    trSoundsetPlayPlayer(picker, "TributeReceived");
}

void registerPickupPicker(int unitId = -1){
    if (unitId < 0) {
        return;
    }
    g_PickupManager.registerPicker(unitId, handlePickup);
}

void setPickups(){

    //trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWoodPileLarge), 0, cXSProtoEffectObstructionRadiusX, 1, cXSRelativityAssign);
    //trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWoodPileLarge), 0, cXSProtoEffectObstructionRadiusZ, 1, cXSRelativityAssign);

    g_OnCreationListener.register(0, cUnitTypeOsirisPieceBox, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            trUnitConvert(cHumanAIPlayer);
            trUnitChangeName("Treasure Chest");
            // vector v = kbUnitGetTruePosition(unitId);
            // int nJars = xsRandInt(0, 3);
            // for (int i = 0; i < nJars; i++){
            //     float jitterX = xsRandFloat(1, 3.0);
            //     float jitterZ = xsRandFloat(1, 3.0);
            //     trUnitCreateForced(kbProtoUnitGetName(cUnitTypeCanopicJars), v.x + jitterX, v.y, v.z + jitterZ, xsRandFloat(0, 359), 0, true);
            // }
            if (xsRandInt(0, 3) == 0) { trUnitSetHeading(xsRandInt(0, 30)); }
            // if (xsRandInt(0, 5) == 0) { trUnitDestroy(); }
            if (trUnitAlive()){
                g_treasureChestObjects.add(unitId);
            }
        }
    );

    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeSpiderEgg), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeHadesShade), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeMinion), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeLargeScorpion), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeSerpent), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeAutomaton), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeChanequeIdol), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeHamadryad), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeKappa), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);

    trProtounitModifySpawnData(kbProtoUnitGetName(cUnitTypeObsidianShard), 0, kbProtoUnitGetName(cUnitTypeRelic), 0, 1.0, cXSRelativityAssign, -1, -1);

    for (int i = 0; i < g_bossTileUnitTypes.size(); i++){
        int unitType = g_bossTileUnitTypes[i];
        trProtounitModifySpawnData(kbProtoUnitGetName(unitType), 0, kbProtoUnitGetName(cUnitTypeRelic), 0, 1.0, cXSRelativityAssign, -1, -1);
        trProtounitModifySpawnData(kbProtoUnitGetName(unitType), 0, kbProtoUnitGetName(cUnitTypeDigPile), 0, 1.0, cXSRelativityAssign, -1, -1);
        trModifyProtounitData(kbProtoUnitGetName(unitType), 0, cXSProtoEffectHitpoints, (cNumberPlayers / 3), cXSRelativityPercent);
    }

    g_OnCreationListener.register(0, cUnitTypeDigPile, false, [](int unitId = -1) -> void {
            onPickupCreated(unitId, 0.5);
            selectSingle(unitId);
            trUnitSetShading(cShaderGold, 100.0);
            trUnitSetVariation(7);
        }
    );

    // Any human or zombie unit created for any player becomes a picker automatically.
    for (int p = 1; p <= cNumberPlayers-1; p++){
        g_OnCreationListener.register(p, g_humanUnitTypes[0], false, [](int unitId = -1) -> void {
            registerPickupPicker(unitId);
        });
        for (int h = 0; h < g_humanHeroTypes.size(); h++){
            g_OnCreationListener.register(p, g_humanHeroTypes[h], false, [](int unitId = -1) -> void {
                registerPickupPicker(unitId);
            });
        }
        for (int z = 0; z < g_zombieOverlordUnitTypes.size(); z++){
            g_OnCreationListener.register(p, g_zombieOverlordUnitTypes[z], false, [](int unitId = -1) -> void {
                registerPickupPicker(unitId);
            });
        }
    }
}