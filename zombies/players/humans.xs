void applyForAllHumanBuildings(int p = 0){
    for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++) {
        int buildingType = g_upgradeableHumanBuildings[i];
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "HandAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "RangedAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "FlyingUnitAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "LightningAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "BeamAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "MonolithStrike", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeEconomicUnit), true); // For SmitingGust
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeLogicalTypeHealed), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidShiftingSandsTarget), false);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeBuilding), true);
        trProtoUnitSetFlag(p, kbProtoUnitGetName(buildingType), "Deleteable", true);
        trProtounitAddCommand(kbProtoUnitGetName(buildingType), p, "Delete", 3, 5);
    }
    for (int i = 0; i < g_otherHumanBuildings.size(); i++) {
        int buildingType = g_otherHumanBuildings[i];
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "HandAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "RangedAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "FlyingUnitAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "LightningAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "BeamAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(buildingType), "MonolithStrike", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeEconomicUnit), true); // For SmitingGust
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeLogicalTypeHealed), true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidShiftingSandsTarget), false);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(buildingType), kbUnitTypeGetName(cUnitTypeBuilding), true);
        trProtoUnitSetFlag(p, kbProtoUnitGetName(buildingType), "Deleteable", true);
        trProtounitAddCommand(kbProtoUnitGetName(buildingType), p, "Delete", 3, 5);
    }
}

void applyForHumanUnit(int p = 0, int unitType = -1){
    if (p < 0 || p > cNumberPlayers || unitType < 0) {
        return;
    }

    trProtoUnitActionSetEnabled(kbProtoUnitGetName(unitType), p, "Pickup", true);
    trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectLOS, cBaseHumanLOS, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectHitpoints, 2.0, cXSRelativityPercent);
    trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectPopCapAddition, 10.0, cXSRelativityAssign);
    trProtoUnitSetIcon(kbProtoUnitGetName(unitType), p, "", "ui\minimap\minimap_hero_spc");
    trProtoUnitSetFlag(p, kbProtoUnitGetName(unitType), "Deleteable", false);
    trProtoUnitSetFlag(p, kbProtoUnitGetName(unitType), "KnockoutDeath", false);
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(unitType), p, "Pickup", true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidShiftingSandsTarget), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeEconomicUnit), true); // For SmitingGust
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(unitType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidBloodPactTarget), false);
    trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectUnitRegenRate, 0.0, cXSRelativityAssign);

    if (unitType != cUnitTypeVillagerChineseClay){
        trProtounitModifySpawnData(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeCinematicBlockSpawnPoint), 0, 1.0, cXSRelativityAssign, -1, -1);
    }
}

void applyForAllHumanUnits(int p = -1){
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    for (int i = 0; i < g_humanUnitTypes.size(); i++) {
        int heroType = g_humanUnitTypes[i];
        applyForHumanUnit(p, heroType);
    }
    setBonusAttackAganistType(p, g_humanUnitTypes[0], cUnitTypeMythUnit, 1.5);
    for (int i = 0; i < g_humanHeroTypes.size(); i++) {
        int heroType = g_humanHeroTypes[i];
        applyForHumanUnit(p, heroType);
    }
}

void setupHumansPost(){
    initializeHeroSkillTree();
    for (int p = 1; p < cHumanAIPlayer; p++) {

        if (g_finalTeams[p] != 1) { continue; }

        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", p, cXSActionEffectDamageCrush, 1000, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", kbUnitTypeGetName(cUnitTypeBuilding), p, cXSActionProtoEffectDamageBonus, 3.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeWall), p, cXSActionProtoEffectDamageBonus, 10.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeWall2), p, cXSActionProtoEffectDamageBonus, 10.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeWall3), p, cXSActionProtoEffectDamageBonus, 10.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeGate), p, cXSActionProtoEffectDamageBonus, 10.0, cXSRelativityAssign);
        trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeDivineSlashDamage), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeGate2), p, cXSActionProtoEffectDamageBonus, 10.0, cXSRelativityAssign);

        if (g_humanHeroTypes.size() > 0) {
            addHeroCommands(p, g_humanHeroTypes[0]);
        }
        applyForAllHumanBuildings(p);
        applyForAllHumanUnits(p);

        // trPlayerEnableTimeshift(p, true);

        // for (int i = 0; i < g_humanInteractableTypes.size(); i++) {
        //     int interactableType = g_humanInteractableTypes[i];
        //     trModifyProtounitResource(kbProtoUnitGetName(interactableType), "Food", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
        //     trModifyProtounitResource(kbProtoUnitGetName(interactableType), "Wood", p, cXSPUResourceEffectCost, pow(humanBaseWoodCost, 3), cXSRelativityAssign);
        //     trModifyProtounitResource(kbProtoUnitGetName(interactableType), "Favor", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
        //     trModifyProtounitResource(kbProtoUnitGetName(interactableType), "Gold", p, cXSPUResourceEffectCost, 0, cXSRelativityAssign);
        //     trPlayerTimeshiftAddEntry(p, kbProtoUnitGetName(interactableType), 0.5, 0.25);
        // }

        // for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++) {
        //     int buildingType = g_upgradeableHumanBuildings[i];
        //     trPlayerTimeshiftAddEntry(p, kbProtoUnitGetName(buildingType), 0.5, 2.0);
        // }

        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSmokeTrap), p, cXSProtoEffectHitpoints, 600.0 * 0.25, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSpikeTrap), p, cXSProtoEffectHitpoints, 600.0 * 0.5, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeSpikeTrap), "HandAttack", p, cXSActionEffectROF, 2.0, cXSRelativityPercent);

        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), "MonolithStrike", p, cXSActionEffectDamageDivine, 0.0, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), "MonolithStrike", p, cXSActionEffectROF, 2.0, cXSRelativityPercent);

        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeToriiGate), "AreaHeal", p, cXSActionEffectRange, cBaseHumanLOS * 1.5, cXSRelativityAssign);

        for (int i = 0; i < g_humanUnitTypes.size(); i++){
            int unitType = g_humanUnitTypes[i];
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeSmokeTrap), 0, 0);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeSpikeTrap), 0, 1);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeSkyPassage), 0, 2);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeObelisk), 0, 5);

            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeMonumentToVillagers), 1, 0);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeRockGiant), 1, 1);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeWanyudo), 1, 2);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeToriiGate), 1, 3);

            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeHillFort), 2, 3);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeStatueOfLightning), 2, 0);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeMirrorTower), 2, 4);
            trProtounitAddTrain(kbProtoUnitGetName(unitType), p, kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), 2, 5);
        }

        for (int i = 0; i < g_humanHeroTypes.size(); i++){
            int unitType = g_humanHeroTypes[i];
            float attackMultiplier = 1.5;
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "HandAttack", p, cXSActionEffectDamageHack, attackMultiplier, cXSRelativityPercent);
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "HandAttack", p, cXSActionEffectDamagePierce, attackMultiplier, cXSRelativityPercent);
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "HandAttack", p, cXSActionEffectDamageCrush, attackMultiplier, cXSRelativityPercent);
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "HandAttack", p, cXSActionEffectDamageDivine, attackMultiplier, cXSRelativityPercent);

            trModifyProtounitAction(kbProtoUnitGetName(unitType), "RangedAttackFlying", p, cXSActionEffectDamageHack, attackMultiplier, cXSRelativityPercent);
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "RangedAttackFlying", p, cXSActionEffectDamagePierce, attackMultiplier, cXSRelativityPercent);
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "RangedAttackFlying", p, cXSActionEffectDamageCrush, attackMultiplier, cXSRelativityPercent);
            trModifyProtounitAction(kbProtoUnitGetName(unitType), "RangedAttackFlying", p, cXSActionEffectDamageDivine, attackMultiplier, cXSRelativityPercent);

            trModifyProtounitAction(kbProtoUnitGetName(unitType), "LightningAttack", p, cXSActionEffectDamageDivine, attackMultiplier, cXSRelativityPercent);
        }

        // Heros
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeTeixiptlaQuetz), p, cXSProtoEffectLifespan, cMaxFloat, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeTeixiptlaQuetz), "LightningAttack", p, cXSActionEffectNumBounces, 1, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeCirce), "LightningAttack", p, cXSActionEffectDamageDivine, 20, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeCirce), "LightningAttack", p, cXSActionEffectNumBounces, 3, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeYasuko), "LightningAttack", p, cXSActionEffectDamageDivine, 10, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMidas), p, cXSProtoEffectRechargeTime, 3.0, cXSRelativityPercent);

        for (int i = 0; i < g_humanT1GodPowers.size(); i++) {
            GodPowerData godPower = g_humanT1GodPowers[i];
            godPower.redefineGodPower(p);
        }
        for (int i = 0; i < g_humanT2GodPowers.size(); i++) {
            GodPowerData godPower = g_humanT2GodPowers[i];
            godPower.redefineGodPower(p);
        }
        for (int i = 0; i < g_humanT3GodPowers.size(); i++) {
            GodPowerData godPower = g_humanT3GodPowers[i];
            godPower.redefineGodPower(p);
        }
        for (int i = 0; i < g_humanT4GodPowers.size(); i++) {
            GodPowerData godPower = g_humanT4GodPowers[i];
            godPower.redefineGodPower(p);
        }
        
        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeSentryTower), p, 
            "Watch Tower", 
            "Standard defensive tower",
            "Standard defensive tower");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeMirrorTower), p, 
            "Laser Tower", 
            "Good against walls and buildings",
            "Good against walls and buildings");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeRockGiant), p, 
            "Rock Tower", 
            "High health defensive melee tower, applies taunt to nearby enemies",
            "High health defensive melee tower, applies taunt to nearby enemies");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeWanyudo), p, 
            "Flame Tower", 
            "Short ranged AOE tower, applies burning onto its targets",
            "Short ranged AOE tower, applies burning onto its targets");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeHillFort), p, 
            "Frost fort", 
            "Long ranged fort, applies freeze onto its targets",
            "Long ranged fort, applies freeze onto its targets");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeStatueOfLightning), p, 
            "Lightning tower", 
            "Good against myth units, attacks bounce up to three times",
            "Good against myth units, attacks bounce up to three times");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), p, 
            "Water tower", 
            "Moderate ranged tower, applies AOE stun onto its targets",
            "Moderate ranged tower, applies AOE stun onto its targets");

        trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, 
            "Ward tower", 
            "Blocks god powers",
            "Blocks god powers");
        addAllInteractableCommands(p);
    }
}

void initializeHumans(){
    if (g_humanUnitTypes.size() == 0) {
        errorLog("Cannot spawn the human players: no human unit types are configured.");
        return;
    }

    int totalHumans = 0;
    for (int p = 1; p < cHumanAIPlayer; p++) {
        if (g_finalTeams[p] == 1 && kbPlayerIsHuman(p) == true) {
            totalHumans = totalHumans + 1;
        }
    }

    if (totalHumans == 0) {
        return;
    }

    for (int i = 0; i < g_humanSpawnPoints.size(); i++) {
        selectSingle(g_humanSpawnPoints[i]);
        if (trUnitAlive() == false) {
            g_humanSpawnPoints[i] = g_humanSpawnPoints[g_humanSpawnPoints.size() - 1];
            g_humanSpawnPoints.removeIndex(g_humanSpawnPoints.size() - 1);
            i--;
        }
    }
    if (g_humanSpawnPoints.size() == 0) {
        errorLog("Cannot spawn the human players: no living human spawn points are available.");
        return;
    }

    for (int p = 1; p < cNumberPlayers; p++) {
        if (g_finalTeams[p] != 1 || kbPlayerIsHuman(p) == false) {
            continue;
        }

        trPlayerGrantResources(p, "Gold", cStartingGold);

        int rdmSpawnPointID = xsRandInt(0, g_humanSpawnPoints.size() - 1);
        vector v = kbUnitGetTruePosition(g_humanSpawnPoints[rdmSpawnPointID]);

        int unitType = g_humanUnitTypes[0];
        int unitID = trUnitCreateForced(
            kbProtoUnitGetName(unitType),
            v.x,
            v.y,
            v.z,
            0, p);
        if (unitID < 0) {
            errorLog("Failed to create human hero for player " + p);
            continue;
        }

        g_humanUnitIDs.add(unitID);
        g_humanUnitCount = g_humanUnitCount + 1;
        if (trCurrentPlayer() == p){
            cameraLookAt(v, 60.0, 45.0, 45.0);
        }

        registerZombieRespawn(p);
    }
}

void disableAttackForHumanBuildings(int p = 0){
    for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++) {
        int buildingType = g_upgradeableHumanBuildings[i];
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "HandAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "RangedAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "LightningAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "BeamAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "MonolithStrike", false);
        trProtoUnitSetFlag(p, kbProtoUnitGetName(buildingType), "HasLOS", false);
        trProtoUnitSetFlag(p, kbProtoUnitGetName(buildingType), "Invulnerable", false);
    }
    for (int i = 0; i < g_otherHumanBuildings.size(); i++) {
        int buildingType = g_otherHumanBuildings[i];
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "HandAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "RangedAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "LightningAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "BeamAttack", false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(buildingType), p, "MonolithStrike", false);
        trProtoUnitSetFlag(p, kbProtoUnitGetName(buildingType), "HasLOS", false);
        trProtoUnitSetFlag(p, kbProtoUnitGetName(buildingType), "Invulnerable", false);
    }
}