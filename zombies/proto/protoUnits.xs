void initializeBuildingForGarrison(int p = 0, int cUnitTypeBuildingType = -1){
    if (p < 0 || p > cNumberPlayers || cUnitTypeBuildingType < 0) {
        return;
    }
    string building = kbProtoUnitGetName(cUnitTypeBuildingType);

    if (p == cHumanAIPlayer){
        trProtoUnitSetFlag(p, building, "InitialGarrisonOnly", false);
        trProtoUnitSetFlag(p, building, "AllowAutoGarrison", true);
        trProtoUnitSetFlag(p, building, "HideGarrisonFlag", true);
        trProtoUnitSetFlag(p, building, "HasLOS", false);
        //trProtoUnitSetFlag(p, building, "KnockoutDeath", true);
        trProtoUnitSetFlag(p, building, "InitialGarrisonOnly", false);
        trProtoUnitSetFlag(p, building, "AllowAutoGarrison", true);
        trProtoUnitSetFlag(p, building, "PrayableTo", false);
        trModifyProtounitUnitType(building, "LogicalTypePickable", p, cXSPUUnitTypeEffectAddContainType, 0.0, cXSRelativityAssign);
        trModifyProtounitUnitType(building, "Unit", p, cXSPUUnitTypeEffectAddContainType, 1.0, cXSRelativityAssign);
        trModifyProtounitData(building, p, cXSProtoEffectMaxContained, 1.0, cXSRelativityAssign);
    }
    trModifyProtounitData(building, p, cXSProtoEffectObstructionRadiusX, 1.5, cXSRelativityAssign);
    trModifyProtounitData(building, p, cXSProtoEffectObstructionRadiusZ, 1.5, cXSRelativityAssign);
    trProtounitRemoveCommand(building, p, "Delete");
    trProtounitRemoveCommand(building, p, "Eject");
    trProtounitRemoveCommand(building, p, "SetGatherPoint");
    trProtounitRemoveCommand(building, p, "FlareAtUnit");
    trProtounitRemoveCommand(building, p, "SetVillagerToGather");
    trModifyProtounitResource(building, "Gold", p, cXSPUResourceEffectKillReward, cNumberPlayers, cXSRelativityAssign);
}

void preModifyPlayerData(){

    // All players
    for(int p = 0; p <= cNumberPlayers; p++) {

        int food = kbGetResourceAmount(p, kbGetResourceID("Food"));
        int wood = kbGetResourceAmount(p, kbGetResourceID("Wood"));
        int gold = kbGetResourceAmount(p, kbGetResourceID("Gold"));
        int favor = kbGetResourceAmount(p, kbGetResourceID("Favor"));
        trPlayerGrantResources(p, "Food", -food);
        trPlayerGrantResources(p, "Wood", -wood);
        trPlayerGrantResources(p, "Gold", -gold);
        trPlayerGrantResources(p, "Favor", -favor);

        for (int cUnitType = 0; cUnitType < cNumberProtoUnits; cUnitType++) {
            string protoName = kbProtoUnitGetName(cUnitType);
            trForbidProtounit(p, protoName);
            // trModifyProtounitResource(protoName, "Food", p, cXSPUResourceEffectKillReward, 0, cXSRelativityAssign);
            // trModifyProtounitResource(protoName, "Wood", p, cXSPUResourceEffectKillReward, 0, cXSRelativityAssign);
            // trModifyProtounitResource(protoName, "Gold", p, cXSPUResourceEffectKillReward, 0, cXSRelativityAssign);
            // trModifyProtounitResource(protoName, "Favor", p, cXSPUResourceEffectKillReward, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Food", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Wood", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Gold", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Favor", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
            trModifyProtounitData(protoName, p, cXSProtoEffectBuildLimit, -1, cXSRelativityAssign);

            trModifyProtounitResource(protoName, "Food", p, cXSPUResourceEffectResourceReturn, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Food", p, cXSPUResourceEffectResourceReturnRate, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Wood", p, cXSPUResourceEffectResourceReturn, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Wood", p, cXSPUResourceEffectResourceReturnRate, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Gold", p, cXSPUResourceEffectResourceReturn, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Gold", p, cXSPUResourceEffectResourceReturnRate, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Favor", p, cXSPUResourceEffectResourceReturn, 0, cXSRelativityAssign);
            trModifyProtounitResource(protoName, "Favor", p, cXSPUResourceEffectResourceReturnRate, 0, cXSRelativityAssign);
        }

        for (int cTech = 0; cTech < cNumberTechs; cTech++) {
            if (cTech == cTechStoneWall 
                || cTech == cTechFortifiedWall 
                // || cTech == cTechGreatWall 
                // || cTech == cTechCitadelWall 
                // || cTech == cTechBronzeWall
                // || cTech == cTechIronWall
                // || cTech == cTechOrichalcumWall
                ){ 
                    trTechSetStatus(p, cTech, cTechStatusObtainable);
                    trTechModifyCost(cTech, p, cResourceWood, 0, cXSRelativityAssign);
                    trTechModifyCost(cTech, p, cResourceFood, 0, cXSRelativityAssign);
                    trTechModifyCost(cTech, p, cResourceFavor, 0, cXSRelativityAssign);
                    trTechModifyCost(cTech, p, cResourceGold, 0.1, cXSRelativityPercent);
                    continue; 
                }
            else {
                trTechSetStatus(p, cTech, cTechStatusUnobtainable);
            }
        }

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechCopperWeapons);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechCopperArmor);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechCopperShields);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechBallistics);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechBurningPitch);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechFlintWeapons);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechFeatheredArmor);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeArmory), cTechFeatheredShields);

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechCopperWeapons);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechCopperArmor);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechCopperShields);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechBallistics);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechBurningPitch);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechFlintWeapons);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechFeatheredArmor);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), cTechFeatheredShields);

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeEconomicGuild), cTechHusbandry);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeEconomicGuild), cTechPlow);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeEconomicGuild), cTechHuntingEquipment);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeEconomicGuild), cTechHandAxe);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeEconomicGuild), cTechPickaxe);

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeShrine), cTechOlympianParentage);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeShrine), cTechOmniscience);

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSiegeWorks), cTechDraftHorses);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSiegeWorks), cTechEngineers);

        trProtounitRemoveCommand(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, "SetGatherPoint");
        trProtounitRemoveCommand(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, "Eject");
        trProtounitRemoveCommand(kbProtoUnitGetName(cUnitTypeDwarvenArmory), p, "SetGatherPoint");

        trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeShrine), p, kbProtoUnitGetName(cUnitTypeRockGiant));
        trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeShrine), p, kbProtoUnitGetName(cUnitTypeWanyudo));

        g_OnCreationListener.register(p, cUnitTypeTonalli, true, [](int unitId = -1) -> void {});

        for (int i = 0; i < g_humanInteractableTypes.size(); i++){
            initializeBuildingForGarrison(p, g_humanInteractableTypes[i]);
            if (p != cHumanAIPlayer){
                trModifyProtounitData(kbProtoUnitGetName(g_humanInteractableTypes[i]), p, cXSProtoEffectMaxContained, 0.0, cXSRelativityAssign);
            }
        }
    }

    // All real players
    for (int p = 1; p <= cNumberPlayers-1; p++){

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeObelisk), cTechSignalFires);

        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSentryTower), cTechSignalFires);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSentryTower), cTechCrenellations);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSentryTower), cTechBoilingOil);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSentryTower), cTechGuardTower);
        trTechRemove(p, kbProtoUnitGetName(cUnitTypeSentryTower), cTechTemiminaloyanTrials);

        trPlayerAllowBonusUnitSpawning(p, false);
        trPlayerEnableCombatXP(p, false);
        trPlayerAllowShades(p, false);
        trPlayerAllowStartingUnitsSpawning(p, false);
        trPlayerEnableTimeshift(p, false);
        trPlayerEnablePartisans(p, false);
        trPlayerEnableBuildingChain(p, false);
        trPlayerKillAllGodPowers(p);

        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeSentryTower));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeWallShort));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeWallMedium));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeWallLong));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeWallConnector));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeWallGate));

        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallConnector), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallConnector), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallGate), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallGate), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallShort), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallShort), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallMedium), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallMedium), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallLong), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWallLong), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);

        g_OnCreationListener.register(p, cUnitTypeWallLong, false, [](int unitId = -1) -> void {
                selectSingle(unitId);
                lowFreqSchedulerWithIntInt.add(500, unitId, 0, [](int iteration = 0, int unitId = 0, int _ = 0) -> bool {
                    selectSingle(unitId);
                    if (trUnitDead()){
                        return false;
                    }
                    if (trUnitPercentComplete() >= 100){
                        trUnitChangeProtoUnit(kbProtoUnitGetName(cUnitTypeWallGate));
                        return false;
                    }
                    return true;
                });
            }
        );

        for (int i = 0; i < g_humanUnitTypes.size(); i++){
            int unitType = g_humanUnitTypes[i];
            if (unitType == cUnitTypeVillagerAtlanteanHero){
                g_OnCreationListener.register(p, unitType, false, [](int unitId = -1) -> void {
                        int p = kbUnitGetPlayerID(unitId);
                        g_playerIds[p] = unitId;
                    }
                );
            }
        }

        for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++){
            int unitType = g_upgradeableHumanBuildings[i];
            trModifyProtounitResource(kbProtoUnitGetName(unitType), "Wood", p, cXSPUResourceEffectKillReward, humanBuildingsKillRewardWood, cXSRelativityAssign);
            trModifyProtounitResource(kbProtoUnitGetName(unitType), "Gold", p, cXSPUResourceEffectKillReward, humanBuildingsKillRewardGold, cXSRelativityAssign);
            trModifyProtounitResource(kbProtoUnitGetName(unitType), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 1), cXSRelativityAssign);
            trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectPopulationCount, 0, cXSRelativityAssign);
            trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectPopCapAddition, 0, cXSRelativityAssign);
            trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectLOS, cBaseHumanLOS, cXSRelativityAssign);
            trProtoUnitSetFlag(cHumanAIPlayer, kbProtoUnitGetName(unitType), "Repairable", true);
            trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectArmorHack, 0.8, cXSRelativityPercent);
            trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectArmorPierce, 0.7, cXSRelativityPercent);
            if (unitType == cUnitTypeWanyudo){
                trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectArmorCrush, 0.6, cXSRelativityPercent);
            }
            else if (unitType != cUnitTypeRockGiant){
                trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectArmorCrush, 2.0, cXSRelativityPercent);
            }

            trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);
            trProtoUnitSetFlag(p, kbProtoUnitGetName(unitType), "WitherDoesDamage", true);
        }

        // Buildings
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallShort), p, cXSProtoEffectLOS, 1.0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallMedium), p, cXSProtoEffectLOS, 1.0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallLong), p, cXSProtoEffectLOS, 1.0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallConnector), p, cXSProtoEffectLOS, 1.0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallGate), p, cXSProtoEffectLOS, 1.0, cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeObelisk), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSmokeTrap), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSpikeTrap), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallShort), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallMedium), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallLong), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallConnector), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallGate), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints, cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSentryTower), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 2, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeSentryTower), "RangedAttack", p, cXSActionEffectMinRange, 0.0, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeSentryTower), "RangedAttack", p, cXSActionEffectRange, cBaseHumanLOS, cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMirrorTower), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 2, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMirrorTower), "BeamAttack", p, cXSActionEffectDamagePierce, 0, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMirrorTower), "BeamAttack", p, cXSActionEffectDamageCrush, 50, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMirrorTower), "BeamAttack", p, cXSActionEffectRange, cBaseHumanLOS, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMirrorTower), "BeamAttack", kbUnitTypeGetName(cUnitTypeBuilding), p, cXSActionProtoEffectDamageBonus, 5, cXSRelativityAssign);

        trProtounitActionSetFlag(p, kbProtoUnitGetName(cUnitTypeSmokeTrap), "HandAttack", "SelfDestruct", false);
        trProtounitActionSetFlag(p, kbProtoUnitGetName(cUnitTypeSpikeTrap), "HandAttack", "SelfDestruct", false);

        trProtoUnitSetFlag(p, kbProtoUnitGetName(cUnitTypeRockGiant), "RotateInPlace", true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeRockGiant), kbUnitTypeGetName(cUnitTypeBuilding), true);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeRockGiant), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 4, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeRockGiant), p, cXSProtoEffectSpeed, 0.0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeRockGiant), p, cXSProtoEffectHitpoints, 4, cXSRelativityPercent);

        trProtoUnitSetFlag(p, kbProtoUnitGetName(cUnitTypeWanyudo), "RotateInPlace", true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWanyudo), kbUnitTypeGetName(cUnitTypeBuilding), true);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWanyudo), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 4, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWanyudo), p, cXSProtoEffectSpeed, 0.0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWanyudo), p, cXSProtoEffectHitpoints, 2, cXSRelativityPercent);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeWanyudo), "RangedAttack", p, cXSActionEffectDamageCrush, 0.0, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeWanyudo), "RangedAttack", p, cXSActionEffectDamagePierce, 0.0, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeWanyudo), "RangedAttack", p, cXSActionEffectDamageHack, 15.0, cXSRelativityAssign);

        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeSmokeTrap));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeObelisk));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeMirrorTower));
        trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeMonumentToVillagers));
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeObelisk), p, cXSProtoEffectLOS, 25.0, cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, cXSProtoEffectLOS, cBaseHumanLOS * 1.5, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, cXSProtoEffectGodPowerBlockRadius, cBaseHumanLOS * 1.5, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 5, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), "AutoGather", "Favor", p, cXSActionProtoEffectWorkRate, 0, cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeHillFort), p, cXSProtoEffectLOS, cBaseHumanLOS * 1.5, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeHillFort), "RangedAttack", p, cXSActionEffectRange, cBaseHumanLOS * 1.5, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeHillFort), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 5, cXSRelativityAssign);
        trProtounitActionSpecialEffect(kbProtoUnitGetName(cUnitTypeHillFort), "RangedAttack", p, cOnHitEffectProgFreeze, "All", xsFloatToInt(2.0 * 1000.0), 1.0, 0.2);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeHillFort), "RangedAttack", p, cXSActionEffectMinRange, 0, cXSRelativityAssign);

        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeStatueOfLightning), "LightningAttack", p, cXSActionEffectRange, cBaseHumanLOS * 1.1, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeStatueOfLightning), p, cXSProtoEffectLOS, cBaseHumanLOS * 1.1, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeStatueOfLightning), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 5, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeStatueOfLightning), "LightningAttack", p, cXSActionEffectDamageDivine, 10.0, cXSRelativityAssign);

        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), "MonolithStrike", p, cXSActionEffectRange, cBaseHumanLOS * 1.25, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), p, cXSProtoEffectLOS, cBaseHumanLOS * 1.25, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), p, cXSProtoEffectBuildPoints, cBaseHumanBuildPoints * 6, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), p, cXSProtoEffectHitpoints, 0.5, cXSRelativityPercent);

        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeSmokeTrap), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 1), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeSentryTower), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 2), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeMirrorTower), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 2), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeSkyPassage), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 3), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeSpikeTrap), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 3), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeRockGiant), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 3), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeWanyudo), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 3), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeHillFort), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 4), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 4), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 5), cXSRelativityAssign);
        trModifyProtounitResource(kbProtoUnitGetName(cUnitTypeStatueOfLightning), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 5), cXSRelativityAssign);

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSmokeTrap), p, cXSProtoEffectBuildLimit, 3, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSentryTower), p, cXSProtoEffectBuildLimit, 100, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMirrorTower), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSkyPassage), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeRockGiant), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWanyudo), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSpikeTrap), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeHillFort), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeStatueOfLightning), p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
    }

    setPickups();

    // Human AI Only
    for (int i = 0; i < g_humanInteractableTypes.size(); i++){
        int interactableType = g_humanInteractableTypes[i];
        trProtoUnitSetUnitType(cHumanAIPlayer, kbProtoUnitGetName(interactableType), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);
        trProtoUnitSetFlag(cHumanAIPlayer, kbProtoUnitGetName(interactableType), "WitherDoesDamage", true);
        g_OnCreationListener.register(cHumanAIPlayer, interactableType, false, [](int unitId = -1) -> void {
                selectSingle(unitId);
                if (kbUnitGetProtoUnitID(unitId) != cUnitTypeToriiGate && kbUnitGetProtoUnitID(unitId) != cUnitTypeShrine){
                    trUnitSetScale(0.5, 0.5, 0.5);
                }
                g_humanInteractableObjects.add(unitId);
            }
        );
    }

    g_OnCreationListener.register(cHumanAIPlayer, cUnitTypeCinematicBlockEndPoint, true, [](int unitId = -1) -> void {
            int interactableType = g_humanInteractableTypes[roundRobinIndex % g_humanInteractableTypes.size()];
            roundRobinIndex = (roundRobinIndex + 1) % g_humanInteractableTypes.size();
            vector v = kbUnitGetTruePosition(unitId);
            trUnitCreate(kbProtoUnitGetName(interactableType), v.x, v.y, v.z, xsRandFloat(0, 359), cHumanAIPlayer, true);
        }
    );

    trPlayerSetCiv(cHumanAIPlayer, "Zeus");
    trProtoUnitSetFlag(cHumanAIPlayer, kbProtoUnitGetName(cUnitTypeOsirisPieceBox), "HasLOS", false);
    trProtoUnitSetFlag(cHumanAIPlayer, kbProtoUnitGetName(cUnitTypeOsirisPieceBox), "Repairable", false);
    trModifyProtounitUnitType(kbProtoUnitGetName(cUnitTypeOsirisPieceBox), "LogicalTypePickable", cHumanAIPlayer, cXSPUUnitTypeEffectAddContainType, 1.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeOsirisPieceBox), cHumanAIPlayer, cXSProtoEffectMaxContained, 1.0, cXSRelativityAssign);
    trProtoUnitSetUnitType(cHumanAIPlayer, kbProtoUnitGetName(cUnitTypeOsirisPieceBox), "AbstractTemple", true);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeOsirisPieceBox), cHumanAIPlayer, cXSProtoEffectObstructionRadiusX, 1.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeOsirisPieceBox), cHumanAIPlayer, cXSProtoEffectObstructionRadiusZ, 1.0, cXSRelativityAssign);
    trProtoUnitSetUnitType(cHumanAIPlayer, kbProtoUnitGetName(cUnitTypeOsirisPieceBox), kbUnitTypeGetName(cUnitTypeLogicalTypeTartarianGateValidOverlapPlacement), true);

    trProtoUnitSetUnitType(cHumanAIPlayer, kbProtoUnitGetName(cUnitTypeWallJail), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
    trProtoUnitSetUnitType(cHumanAIPlayer, kbProtoUnitGetName(cUnitTypeWallJail), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);

    // Gaia Only
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeYanFeifengTomb), "Collideable", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeYanFeifengTomb), "Invulnerable", true);
    g_OnCreationListener.register(0, cUnitTypeYanFeifengTomb, false, [](int unitId = -1) -> void {
            vector v = kbUnitGetTruePosition(unitId);
            g_bspZombieSpawnLocation = v;
        }
    );
    g_OnCreationListener.register(0, cUnitTypeRugs, false, [](int unitId = -1) -> void {
            g_humanSpawnPoints.add(unitId);
        }
    );
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeSentinelBase), "Collideable", false);
    g_OnCreationListener.register(0, cUnitTypeSentinelBase, false, [](int unitId = -1) -> void {
            g_bossTileIds.add(unitId);
        }
    );

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMinion), 0, cXSProtoEffectLifespan, cMaxFloat, cXSRelativityAssign);

    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeGate), 0, cXSProtoEffectObstructionRadiusX, 7.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeGate), 0, cXSProtoEffectObstructionRadiusZ, 3.0, cXSRelativityAssign);

    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall), 0, cXSProtoEffectObstructionRadiusX, 1.5, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall), 0, cXSProtoEffectObstructionRadiusZ, 1.5, cXSRelativityAssign);
    g_OnCreationListener.register(0, cDefaultcUnitTypeWall, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            trUnitSetScale(1.35, 0.75, 1.35);
            trUnitSetShading(cShaderBurning, xsRandFloat(75.0, 100.0));
        }
    );

    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall2), 0, cXSProtoEffectObstructionRadiusX, 1.5, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall2), 0, cXSProtoEffectObstructionRadiusZ, 1.5, cXSRelativityAssign);
    g_OnCreationListener.register(0, cDefaultcUnitTypeWall2, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            trUnitSetScale(1.35, 0.75, 1.35);
            trUnitSetShading(cShaderBurning, xsRandFloat(75.0, 100.0));
        }
    );

    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall3), 0, cXSProtoEffectObstructionRadiusX, 4.75, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall3), 0, cXSProtoEffectObstructionRadiusZ, 4.75, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall3), 0, cXSProtoEffectArmorHack, 0.6, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall3), 0, cXSProtoEffectArmorPierce, 0.9, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall3), 0, cXSProtoEffectArmorCrush, 0.05, cXSRelativityAssign);
    g_OnCreationListener.register(0, cDefaultcUnitTypeWall3, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            trUnitSetScale(2.45, 0.35, 2.45);
            trUnitSetShading(cShaderBurning, xsRandFloat(25.0, 50.0));
        }
    );

    trProtoUnitSetUnitType(0, kbProtoUnitGetName(cDefaultcUnitTypeWall), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);
    trProtoUnitSetUnitType(0, kbProtoUnitGetName(cDefaultcUnitTypeWall2), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);
    trProtoUnitSetUnitType(0, kbProtoUnitGetName(cDefaultcUnitTypeWall3), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);
    trProtoUnitSetUnitType(0, kbProtoUnitGetName(cDefaultcUnitTypeGate), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);
    trProtoUnitSetUnitType(0, kbProtoUnitGetName(cDefaultcUnitTypeGate2), kbUnitTypeGetName(cUnitTypeLogicalTypeWitherable), true);

    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeWall), "WitherDoesDamage", true);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeWall2), "WitherDoesDamage", true);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeWall3), "WitherDoesDamage", true);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeGate), "WitherDoesDamage", true);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeGate2), "WitherDoesDamage", true);

    g_OnCreationListener.register(0, cUnitTypeObeliskProp, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            trUnitSetVariation(0);
            vector v = kbUnitGetTruePosition(unitId);
            int nJars = xsRandInt(1, 3);
            for (int i = 0; i < nJars; i++){
                float jitterX = xsRandFloat(1, 3.0);
                float jitterZ = xsRandFloat(1, 3.0);
                trUnitCreate(kbProtoUnitGetName(cUnitTypeCanopicJars), v.x + jitterX, v.y, v.z + jitterZ, xsRandFloat(0, 359), 0, true);
            }
        }
    );

    g_OnCreationListener.register(0, cUnitTypeCocoon, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            trUnitMutate(kbProtoUnitGetName(cUnitTypeSpiderEgg));
            if (xsRandBool()){
                vector v = kbUnitGetTruePosition(unitId);
                float jitterX = xsRandFloat(0, 3.0);
                float jitterZ = xsRandFloat(0, 3.0);
                trUnitCreate(kbProtoUnitGetName(cUnitTypeSpiderEgg), v.x + jitterX, v.y, v.z + jitterZ, xsRandFloat(0, 359), 0, true);
            }
        }
    );

    // Placeholder decorations
    g_OnCreationListener.register(0, cUnitTypeCinematicBlockArea, true, [](int unitId = -1) -> void {
            vector v = kbUnitGetTruePosition(unitId);
            float jitterMax = 3.0;
            float jitterX = xsRandFloat(0, jitterMax);
            float jitterZ = xsRandFloat(0, jitterMax);
            int unitType = g_placeHolderUnitTypes[xsRandInt(0, g_placeHolderUnitTypes.size()-1)];
            trUnitCreate(kbProtoUnitGetName(unitType), v.x + jitterX, v.y, v.z + jitterZ, xsRandFloat(0, 359), 0, true);
        }
    );

    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeQiLin), "OnlyInEditor", true);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeQiLin), "Immoveable", true);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeQiLin), "Collideable", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeQiLin), "CollidesWithProjectiles", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeQiLin), "ShowOnMiniMap", false);
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(cUnitTypeQiLin), 0, "HandAttack", false);
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(cUnitTypeQiLin), 0, "AreaHeal", false);
    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeQiLin), "ChargedRangedAttack", 0, cXSActionEffectRange, 2.0, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeQiLin), "ChargedRangedAttack", kbUnitTypeGetName(cUnitTypeHero), 0, cXSActionProtoEffectDamageBonus, 2.0, cXSRelativityAssign);
    g_OnCreationListener.register(0, cUnitTypeStatueChimera, false, [](int unitId = -1) -> void {
            selectSingle(unitId);
            int heading = trUnitGetHeading();
            float headingRadians = heading * cPi / 180.0;
            vector v = kbUnitGetTruePosition(unitId);
            float forwardX = sin(headingRadians) * -1.0;
            float forwardZ = cos(headingRadians) * -1.0;
            int createdUnitID = trUnitCreateForced(
                kbProtoUnitGetName(cUnitTypeQiLin),
                v.x + forwardX, v.y, v.z + forwardZ, heading, 0, true);
            if (createdUnitID < 0) {
                return;
            }
            selectSingle(createdUnitID);
            trUnitSetHeading(heading);
            trUnitMakeInvulnerable(true);
        }
    );

    trTechSetStatus(0, cTechStoneWall, cTechStatusActive);
}

void postModifyPlayerData(){

    for (int p = 1; p <= cNumberPlayers; p++){
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallGate), p, cXSProtoEffectHitpoints, max(cHumanWallHealthMultiplier, 1), cXSRelativityPercent);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallConnector), p, cXSProtoEffectHitpoints, max(cHumanWallHealthMultiplier, 1), cXSRelativityPercent);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallShort), p, cXSProtoEffectHitpoints, max(cHumanWallHealthMultiplier, 1), cXSRelativityPercent);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallMedium), p, cXSProtoEffectHitpoints, max(cHumanWallHealthMultiplier, 1), cXSRelativityPercent);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallLong), p, cXSProtoEffectHitpoints, max(cHumanWallHealthMultiplier, 1), cXSRelativityPercent);

        trTechSetStatus(p, cTechWatchTower, cTechStatusActive);
        trTechSetStatus(p, cTechTzompantliWatchTower, cTechStatusActive);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
        setBonusAttackAganistType(p, cUnitTypeCirce, cUnitTypeMythUnit, 3.0);

        for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++){
            int unitType = g_upgradeableHumanBuildings[i];
            trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidSentinelTarget), true);
            trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeLogicalTypeAffectedByRestoration), true);
            trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeLogicalTypeTartarianGateValidOverlapPlacement), true);
            trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeAbstractWarship), true);
        }
    }

    setBonusAttackAganistType(0, cUnitTypeSerpent, cUnitTypeAbstractVillager, 0.25);
    setBonusAttackAganistType(0, cUnitTypeSerpent, cUnitTypeHero, 0.5);
    setBonusAttackAganistType(0, cUnitTypeLargeScorpion, cUnitTypeAbstractVillager, 0.25);
    setBonusAttackAganistType(0, cUnitTypeLargeScorpion, cUnitTypeHero, 0.5);
    setBonusAttackAganistType(0, cUnitTypeHadesShade, cUnitTypeAbstractVillager, 0.25);
    setBonusAttackAganistType(0, cUnitTypeHadesShade, cUnitTypeHero, 1.0);
    setBonusAttackAganistType(0, cUnitTypeMinion, cUnitTypeAbstractVillager, 0.25);
    setBonusAttackAganistType(0, cUnitTypeMinion, cUnitTypeHero, 0.5);
    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeChanequeIdol), "BeamAttack", 0, cXSActionEffectRange, 10.0, cXSRelativityAssign);
    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeChanequeIdol), "BeamAttack", 0, cXSActionEffectDamageDivine, 0.0, cXSRelativityAssign);

    trProtoUnitSetFlag(0, kbProtoUnitGetName(cUnitTypeAutomaton), "RecoverableDeathHeal", false);
    setBonusAttackAganistType(0, cUnitTypeAutomaton, cUnitTypeHero, 1.0);

    for (int i = 0; i < g_bossTileUnitTypes.size(); i++){
        int bossType = g_bossTileUnitTypes[i];
        setBonusAttackAganistType(0, bossType, cUnitTypeHero, 1.0);
    }

    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall), 0, cXSProtoEffectHitpoints, cGaiaBaseWallHealth * max(1, (g_zombieUnitCount)), cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall2), 0, cXSProtoEffectHitpoints, cGaiaBaseWallHealth * max(1, (g_zombieUnitCount)), cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeWall3), 0, cXSProtoEffectHitpoints, cGaiaBaseWallHealth * max(1, (g_zombieUnitCount)) * 3, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeGate), 0, cXSProtoEffectHitpoints, cGaiaBaseGateHealth * (g_zombieUnitCount+1), cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cDefaultcUnitTypeGate2), 0, cXSProtoEffectHitpoints, cGaiaBaseGateHealth * (g_zombieUnitCount+1), cXSRelativityAssign);

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallJail), cHumanAIPlayer, cXSProtoEffectHitpoints, cBaseJailWallHealth, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWallJail), cHumanAIPlayer, cXSProtoEffectLifespan, g_dayDurationMS / 1000, cXSRelativityAssign);

    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeWall), "KBTracked", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeWall2), "KBTracked", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeWall3), "KBTracked", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeGate), "KBTracked", false);
    trProtoUnitSetFlag(0, kbProtoUnitGetName(cDefaultcUnitTypeGate2), "KBTracked", false);

    setupHumansPost();
    setupZombiesPost();
    registerRemovalOfRelicMisc(cHumanAIPlayer);
}