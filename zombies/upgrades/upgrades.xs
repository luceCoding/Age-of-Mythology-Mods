IntToIntcMinIntHashMap cPlantToCooldownHashMap;
IntToIntcMinIntHashMap cPlantToUnitTypeHashMap;
IntToIntcMinIntHashMap g_unitTypeToCostHashMap;
IntToIntcMinIntHashMap g_spiritUnitIdToProtounitIdHashMap;

int getCommadCostKey(int p = 1, int protoId = -1) {
    if (p < 0 || p > cNumberPlayers || protoId < 0) {
        return -1;
    }
    return p * cNumberProtoUnits + protoId;
}

int addCommandWrapper(int p = 1, int targetProtoType = -1, int row = 0, int col = 0,
                    float initialCost = 0.0, float buildPoints = 0.01,
                    string resource = "", string name = "", string description = "", string icon = "",
                    bool isTimeShift = false,
                    void(int) event = [](int unitId = -1) -> void {}) {
                        if (p < 0 || p > cNumberPlayers || targetProtoType < 0 || row < 0 || col < 0) {
                            return -1;
                        }
                        if (isTimeShift && row == 3 && col >= 2){
                            col = col + 1; // Timeshift workaround
                        }
                        int plantType = addCommand(p, targetProtoType, row, col, initialCost, buildPoints, resource, name, description, icon, event);
                        if (plantType == -1) {
                            return -1;
                        }
                        trProtoUnitMovementType(kbProtoUnitGetName(plantType), p, "Water");
                        g_unitTypeToCostHashMap.put(getCommadCostKey(p, plantType), initialCost);
                        setupForCommands(targetProtoType, plantType, p);
                        return plantType;
                    }

// Raises the stored cost of the command for this player and applies it to the protounit.
void increaseCommandCost(int unitId = -1, float increment = 1.0) {
    if (unitId < 0) {
        return;
    }
    int p = kbUnitGetPlayerID(unitId);
    int protoId = kbUnitGetProtoUnitID(unitId);
    int key = getCommadCostKey(p, protoId);
    int newCost = g_unitTypeToCostHashMap.get(key) + increment;
    g_unitTypeToCostHashMap.put(key, newCost);
    trModifyProtounitResource(kbProtoUnitGetName(protoId), "Gold", p, cXSPUResourceEffectCost, newCost, cXSRelativityAssign);
    playSoundForPlayer(p, "ResearchComplete", SOUND_SET);
}

void applyActionUpgradeToAllHumanBuildings(int unitId = -1, int actionEffect = cXSActionEffectDamagePierce, float delta = 1.0, int relativity = cXSRelativityAbsolute) {
    if (unitId < 0) {
        return;
    }
    int p = kbUnitGetPlayerID(unitId);
    for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++) {
        int buildingType = g_upgradeableHumanBuildings[i];
        if (actionEffect != cXSActionEffectRange){
            trModifyProtounitAction(kbProtoUnitGetName(buildingType), "HandAttack", p, actionEffect, delta, relativity);
        }
        trModifyProtounitAction(kbProtoUnitGetName(buildingType), "RangedAttack", p, actionEffect, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(buildingType), "LightningAttack", p, actionEffect, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(buildingType), "BeamAttack", p, actionEffect, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(buildingType), "MonolithStrike", p, actionEffect, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(buildingType), "AreaHeal", p, actionEffect, delta, relativity);
    }
}

void applyDataUpgradeToAllHumanBuildings(int unitId = -1, int puField = cXSProtoEffectHitpoints, float delta = 1.0, int relativity = cXSRelativityAbsolute) {
    if (unitId < 0) {
        return;
    }
    int p = kbUnitGetPlayerID(unitId);
    for (int i = 0; i < g_upgradeableHumanBuildings.size(); i++) {
        int buildingType = g_upgradeableHumanBuildings[i];
        trModifyProtounitData(kbProtoUnitGetName(buildingType), p, puField, delta, relativity);
    }
    if (puField == cXSProtoEffectLOS){
        trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, cXSProtoEffectGodPowerBlockRadius, delta, cXSRelativityPercent);
    }
}

void applyDataUpgradeToAllHumanTypes(int unitId = -1, int puField = cXSProtoEffectHitpoints, float delta = 1.0, int relativity = cXSRelativityAbsolute) {
    if (unitId < 0) {
        return;
    }
    int p = kbUnitGetPlayerID(unitId);
    for (int i = 0; i < g_humanUnitTypes.size(); i++) {
        int unitType = g_humanUnitTypes[i];
        trModifyProtounitData(kbProtoUnitGetName(unitType), p, puField, delta, relativity);
    }
    for (int i = 0; i < g_humanHeroTypes.size(); i++) {
        int unitType = g_humanHeroTypes[i];
        trModifyProtounitData(kbProtoUnitGetName(unitType), p, puField, delta, relativity);
    }
}

void applyActionDataUpgradeToAllHumanTypes(int unitId = -1, int puField = cXSActionEffectRange, float delta = 1.0, int relativity = cXSRelativityAbsolute) {
    if (unitId < 0) {
        return;
    }
    int p = kbUnitGetPlayerID(unitId);
    for (int i = 0; i < g_humanUnitTypes.size(); i++) {
        int unitType = g_humanUnitTypes[i];
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "HandAttack", p, puField, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "RangedAttackFlying", p, puField, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "LightningAttack", p, puField, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "BeamAttack", p, puField, delta, relativity);
    }
    for (int i = 0; i < g_humanHeroTypes.size(); i++) {
        int unitType = g_humanHeroTypes[i];
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "HandAttack", p, puField, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "RangedAttackFlying", p, puField, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "LightningAttack", p, puField, delta, relativity);
        trModifyProtounitAction(kbProtoUnitGetName(unitType), "BeamAttack", p, puField, delta, relativity);
    }
}

void addArmoryCommands(int p = -1){
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addCommandWrapper(p, cUnitTypeArmory, 0, 0, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Attack for All Buildings",
                "+5% Attack for All Buildings",
                "resources\\in_game\\stat_pierce_dmg.png",
                false,
                [](int unitId = -1) -> void {
                    applyActionUpgradeToAllHumanBuildings(unitId, cXSActionEffectDamageHack, 1.05, cXSRelativityPercent);
                    applyActionUpgradeToAllHumanBuildings(unitId, cXSActionEffectDamagePierce, 1.05, cXSRelativityPercent);
                    applyActionUpgradeToAllHumanBuildings(unitId, cXSActionEffectDamageCrush, 1.05, cXSRelativityPercent);
                    applyActionUpgradeToAllHumanBuildings(unitId, cXSActionEffectDamageDivine, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 2.0);
                }
            );
    addCommandWrapper(p, cUnitTypeArmory, 0, 1, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "-2% Rate of Fire for All Buildings",
                "-2% Rate of Fire for All Buildings",
                "resources\\in_game\\stat_rof.png",
                false,
                [](int unitId = -1) -> void {
                    applyActionUpgradeToAllHumanBuildings(unitId, cXSActionEffectROF, 0.98, cXSRelativityPercent);
                    increaseCommandCost(unitId, 2.0);
                }
            );
    addCommandWrapper(p, cUnitTypeArmory, 0, 2, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+2% Range for All Buildings",
                "+2% Range for All Buildings",
                "resources\\in_game\\stat_range.png",
                false,
                [](int unitId = -1) -> void {
                    applyActionUpgradeToAllHumanBuildings(unitId, cXSActionEffectRange, 1.02, cXSRelativityPercent);
                    applyDataUpgradeToAllHumanBuildings(unitId, cXSProtoEffectLOS, 1.02, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeArmory, 1, 0, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Hack Armor for All Buildings",
                "+5% Hack Armor for All Buildings",
                "resources\\in_game\\stat_hack_armor.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanBuildings(unitId, cXSProtoEffectArmorHack, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeArmory, 1, 1, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Pierce Armor for All Buildings",
                "+5% Pierce Armor for All Buildings",
                "resources\\in_game\\stat_pierce_armor.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanBuildings(unitId, cXSProtoEffectArmorPierce, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeArmory, 1, 2, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Crush Armor for All Buildings",
                "+5% Crush Armor for All Buildings",
                "resources\\in_game\\stat_crush_armor.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanBuildings(unitId, cXSProtoEffectArmorCrush, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeArmory, 1, 3, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Health for All Buildings",
                "+5% Health for All Buildings",
                "resources\\in_game\\stat_hp.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanBuildings(unitId, cXSProtoEffectHitpoints, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
}

void addSiegeCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addCommandWrapper(p, cUnitTypeSiegeWorks, 0, 0, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+1 Watch Tower",
                "Standard defensive tower. Does not increase in cost. Does not increase in cost with each purchase.",
                "resources\\shared\\static_color\\buildings\\sentry_tower_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeSentryTower));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSentryTower), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 0.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 0, 1, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+1 Smoke Trap",
                "Reduces enemy visibility and speed. Does not increase in cost with each purchase.",
                "resources\\aztec\\static_color\\buildings\\smoke_trap_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeSmokeTrap));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSmokeTrap), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 0.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 0, 2, pow(humanBaseGoldCost, 2), 0.01, "Gold",
                "+1 Laser Tower",
                "Good against walls and buildings. Increases in cost with each purchase.",
                "resources\\atlantean\\static_color\\buildings\\mirror_tower_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeMirrorTower));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMirrorTower), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 1, 0, pow(humanBaseGoldCost, 3), 0.01, "Gold",
                "+1 Sky Passage",
                "Allows units to travel between sky passages. Increases in cost with each purchase.",
                "resources\\atlantean\\static_color\\buildings\\sky_passage_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeSkyPassage));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSkyPassage), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 1, 1, pow(humanBaseGoldCost, 3), 0.01, "Gold",
                "+1 Spike Trap",
                "Damages and stuns nearby enemies. Increases in cost with each purchase.",
                "resources\\aztec\\static_color\\buildings\\spike_trap_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeSpikeTrap));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeSpikeTrap), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 1, 2, pow(humanBaseGoldCost, 3), 0.01, "Gold",
                "+1 Rock Tower",
                "High health defensive melee tower, applies taunt to nearby enemies. Increases in cost with each purchase.",
                "resources\\norse_freyr\\player_color\\units\\rock_giant_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeRockGiant));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeRockGiant), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 1, 3, pow(humanBaseGoldCost, 3), 0.01, "Gold",
                "+1 Flame Tower",
                "Short ranged AOE tower, applies burning onto its targets. Increases in cost with each purchase.",
                "resources\\japanese\\player_color\\units\\wanyudo_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeWanyudo));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWanyudo), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 2, 0, pow(humanBaseGoldCost, 4), 0.01, "Gold",
                "+1 Frost fort",
                "Long ranged fort, applies freeze onto its targets. Increases in cost with each purchase.",
                "resources\\norse_freyr\\static_color\\buildings\\asgardian_hill_fort_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeHillFort));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeHillFort), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 2, 1, pow(humanBaseGoldCost, 4), 0.01, "Gold",
                "+1 Lightning tower",
                "Good against myth units, attacks bounce up to three times. Increases in cost with each purchase.",
                "resources\\spc\\static_color\\buildings\\statue_major_god_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeStatueOfLightning));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeStatueOfLightning), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 2, 2, pow(humanBaseGoldCost, 4), 0.01, "Gold",
                "+1 Ward tower",
                "Blocks god powers. Increases in cost with each purchase.",
                "resources\\egyptian\\static_color\\buildings\\monument_to_villagers_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeMonumentToVillagers));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToVillagers), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 2, 3, pow(humanBaseGoldCost, 4), 0.01, "Gold",
                "+1 Torii Gate",
                "Heals nearby units and buildings.",
                "resources\\japanese\\static_color\\buildings\\torii_gate_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeToriiGate));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeToriiGate), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeSiegeWorks, 3, 0, pow(humanBaseGoldCost, 5), 0.01, "Gold",
                "+1 Water tower",
                "Moderate ranged tower, applies AOE stun onto its targets. Increases in cost with each purchase.",
                "resources\\aztec\\static_color\\god_powers\\pillar_of_tlalocan_icon.png",
                false,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc));
                    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonolithOfTlaloc), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 1.0);
                }
            );
}

void addEconomicGuildCommands(int p = -1){
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addCommandWrapper(p, cUnitTypeEconomicGuild, 0, 0, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Attack Damage for self",
                "+5% Attack Damage for self",
                "resources\\shared\\static_color\\technologies\\bronze_weapons_icon.png",
                false,
                [](int unitId = -1) -> void {
                    applyActionDataUpgradeToAllHumanTypes(unitId, cXSActionEffectDamageHack, 1.05, cXSRelativityPercent);
                    applyActionDataUpgradeToAllHumanTypes(unitId, cXSActionEffectDamagePierce, 1.05, cXSRelativityPercent);
                    applyActionDataUpgradeToAllHumanTypes(unitId, cXSActionEffectDamageCrush, 1.05, cXSRelativityPercent);
                    applyActionDataUpgradeToAllHumanTypes(unitId, cXSActionEffectDamageDivine, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 0, 1, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+2% Rate of Fire for self",
                "+2% Rate of Fire for self",
                "resources\\in_game\\stat_rof.png",
                false,
                [](int unitId = -1) -> void {
                    applyActionDataUpgradeToAllHumanTypes(unitId, cXSActionEffectROF, 0.98, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 0, 2, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Build Speed for self",
                "+5% Build Speed for self",
                "resources\\shared/hud\\command\\military_camp_build_right_icon.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanBuildings(unitId, cXSProtoEffectBuildPoints, 0.95, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 0, 3, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+2% Movement Speed for self",
                "+2% Movement Speed for self",
                "resources\\in_game\\stat_speed.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanTypes(unitId, cXSProtoEffectSpeed, 1.02, cXSRelativityPercent);
                    increaseCommandCost(unitId, 2.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 0, 4, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+0.1 HP regen for self",
                "+0.1 HP regen for self",
                "resources\\atlantean\\static_color\\technologies\\heart_of_the_titans_icon.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanTypes(unitId, cXSProtoEffectUnitRegenRate, 0.1, cXSRelativityAbsolute);
                    increaseCommandCost(unitId, 2.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 1, 0, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+2% Hack Armor for self",
                "+2% Hack Armor for self",
                "resources\\in_game\\stat_hack_armor.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanTypes(unitId, cXSProtoEffectArmorHack, 1.02, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 1, 1, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+2% Pierce Armor for self",
                "+2% Pierce Armor for self",
                "resources\\in_game\\stat_pierce_armor.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanTypes(unitId, cXSProtoEffectArmorPierce, 1.02, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 1, 2, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Crush Armor for self",
                "+5% Crush Armor for self",
                "resources\\in_game\\stat_crush_armor.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanTypes(unitId, cXSProtoEffectArmorCrush, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
    addCommandWrapper(p, cUnitTypeEconomicGuild, 1, 3, pow(humanBaseGoldCost, 1), 0.01, "Gold",
                "+5% Health for self",
                "+5% Health for self",
                "resources\\in_game\\stat_hp.png",
                false,
                [](int unitId = -1) -> void {
                    applyDataUpgradeToAllHumanTypes(unitId, cXSProtoEffectHitpoints, 1.05, cXSRelativityPercent);
                    increaseCommandCost(unitId, 1.0);
                }
            );
}

void addGodPowerTierCommands(int p = -1, int building = -1, ref GodPowerData[] powers, int row = 0, int initialCost = 10) {
    if (p < 0 || p > cNumberPlayers || building < 0 || row < 0) {
        return;
    }
    for (int i = 0; i < powers.size(); i++) {
        GodPowerData gpData = powers[i];
        int protoPower = gpData.protoPower;
        string powerName = gpData.name;
        if (powerName == "") {
            powerName = kbGodPowerGetName(protoPower);
        }
        if (gpData.cooldown < 0) {
            errorLog("Missing cooldown for god power " + powerName);
            continue;
        }
        int plantType = addCommandWrapper(p, building, row, i, initialCost, 0.01, "Gold",
                    "+1 " + powerName + " God Power", gpData.description, gpData.icon,
                    true,
                    [](int unitId = -1) -> void {
                        int p = kbUnitGetPlayerID(unitId);
                        int key = getCommadCostKey(p, kbUnitGetProtoUnitID(unitId));
                        int power = cPlantToUnitTypeHashMap.get(key);
                        trGodPowerGrant(p, kbGodPowerGetName(power), 1, cPlantToCooldownHashMap.get(key));
                        increaseCommandCost(unitId, 1.0);
                    }
                );
        if (plantType != -1) {
            int key = getCommadCostKey(p, plantType);
            cPlantToUnitTypeHashMap.put(key, protoPower);
            cPlantToCooldownHashMap.put(key, gpData.cooldown);
        }
    }
}

void addTempleCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addGodPowerTierCommands(p, cUnitTypeShrine, g_humanT1GodPowers, 0, pow(humanBaseGoldCost, 3));
    addGodPowerTierCommands(p, cUnitTypeShrine, g_humanT2GodPowers, 1, pow(humanBaseGoldCost, 4));
    addGodPowerTierCommands(p, cUnitTypeShrine, g_humanT3GodPowers, 2, pow(humanBaseGoldCost, 5));
    addGodPowerTierCommands(p, cUnitTypeShrine, g_humanT4GodPowers, 3, pow(humanBaseGoldCost, 6));
}

int zombieTrainableRowCapacity(int row = 0) {
    // The Well of Urd's Delete command occupies the last slot of row 3.
    if (row == 3) {
        return 5;
    }
    return 6;
}

void addWellOfUrdTierCommands(int p = -1, ref TrainableUnitData[] trainables, int row = 0) {
    if (p < 0 || p > cNumberPlayers || row < 0) {
        return;
    }
    for (int i = 0; i < trainables.size(); i++) {
        if (i >= zombieTrainableRowCapacity(row)) {
            errorLog("Too many zombie trainables for the Well of Urd row " + row);
            break;
        }
        TrainableUnitData unitData = trainables[i];
        string zombieName = kbProtoUnitGetName(unitData.unitType);
        int col = i;
        if (row == 3 && col >= 2){
            col = col + 1; // Timeshift workaround
        }
        trProtounitAddTrain(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, zombieName, row, col);
        trUnforbidProtounit(p, zombieName);
    }
}

void addWellOfUrdCommands(int p = 0) {
    addWellOfUrdTierCommands(p, g_zombieT1Trainables, 0);
    addWellOfUrdTierCommands(p, g_zombieT2Trainables, 1);
    addWellOfUrdTierCommands(p, g_zombieT3Trainables, 2);
    addWellOfUrdTierCommands(p, g_zombieT4Trainables, 3);
}

// Each command raises the build limit of its zombie type by one.
void addZombieArmoryTierCommands(int p = -1, ref TrainableUnitData[] trainables, int row = 0) {
    if (p < 0 || p > cNumberPlayers || row < 0) {
        return;
    }
    for (int i = 0; i < trainables.size(); i++) {
        if (i >= zombieTrainableRowCapacity(row)) {
            errorLog("Too many zombie trainables for the zombie armory row " + row);
            break;
        }
        TrainableUnitData unitData = trainables[i];
        int zombieType = unitData.unitType;
        string zombieName = kbProtoUnitGetName(zombieType);
        trModifyProtounitData(zombieName, p, cXSProtoEffectBuildLimit, 0, cXSRelativityAssign);
        int plantType = addCommandWrapper(p, cUnitTypeDwarvenArmory, row, i, unitData.initialCost, 0.01, "Gold",
                    unitData.name,
                    unitData.description,
                    unitData.icon,
                    true,
                    [](int unitId = -1) -> void {
                        int p = kbUnitGetPlayerID(unitId);
                        int key = getCommadCostKey(p, kbUnitGetProtoUnitID(unitId));
                        string zombieName = kbProtoUnitGetName(cPlantToUnitTypeHashMap.get(key));
                        trUnforbidProtounit(p, zombieName);
                        trModifyProtounitData(zombieName, p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
                        increaseCommandCost(unitId, 1.0);
                    }
                );
        if (plantType != -1) {
            cPlantToUnitTypeHashMap.put(getCommadCostKey(p, plantType), zombieType);
        }
    }
}

void configureSpiritWalkForTrainables(
        int p = -1, int plantType = -1,
        ref TrainableUnitData[] trainables) {
    if (p < 0 || p > cNumberPlayers || plantType < 0) {
        errorLog("Cannot configure Spirit Walk for invalid player or plant.");
        return;
    }

    for (int i = 0; i < trainables.size(); i++) {
        TrainableUnitData trainable = trainables[i];
        configureCommand(
            p, trainable.unitType, plantType, 0, 5, 1, "Gold",
            "Spirit Walk", "Transform into spirit form",
            "resources\spc\player_color\units\shade_spc_icon.png");
        setupForCommands(trainable.unitType, plantType, p);
    }
}

void addNobleHutCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }

    addCommandWrapper(p, cUnitTypeNoblesHut, 0, 0, pow(zombieBaseGoldCost, 4), 30.0, "Gold",
        "Pandemic",
        "Increase your population limit by 20.",
        "resources\shared\static_color\buildings\house_icon.png",
        true,
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeNoblesHut), p, kbProtoUnitGetName(kbUnitGetProtoUnitID(unitId)));
            playSoundForPlayer(p, "ResearchComplete", SOUND_SET);

            for (int i = 0; i < g_zombieOverlordUnitTypes.size(); i++) {
                int zombieType = g_zombieOverlordUnitTypes[i];
                trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectPopCapAddition, 20.0, cXSRelativityAbsolute);
            }
        }
    );

    addCommandWrapper(p, cUnitTypeNoblesHut, 1, 0, pow(zombieBaseGoldCost, 5), 45.0, "Gold",
        "Rigor Mortis",
        "Your zombies apply a 30% slow on hit for 3 seconds.",
        "resources\chinese\static_color\abilities\kuafu_ability_b_icon.png",
        true,
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeNoblesHut), p, kbProtoUnitGetName(kbUnitGetProtoUnitID(unitId)));
            playSoundForPlayer(p, "ResearchComplete", SOUND_SET);

            for (int i = 0; i < g_trashZombieTypes.size(); i++){
                int zombieType = g_trashZombieTypes[i];
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
            }
            for (int i = 0; i < g_otherZombieTypes.size(); i++){
                int zombieType = g_otherZombieTypes[i];
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
            }
            for (int i = 0; i < g_zombieT1Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT1Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
            }
            for (int i = 0; i < g_zombieT2Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT2Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
            }
            for (int i = 0; i < g_zombieT3Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT3Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
            }
            for (int i = 0; i < g_zombieT4Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT4Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
                trProtounitActionSpecialEffect(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectSnare, "All", -1, 3.0, 0.7);
            }
        }
    );

    addCommandWrapper(p, cUnitTypeNoblesHut, 2, 0, pow(zombieBaseGoldCost, 6), 60.0, "Gold",
        "Contagion",
        "Spawn another zombie on kill.",
        "resources\egyptian\static_color\abilities\deathly_donative_ability_icon.png",
        true,
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeNoblesHut), p, kbProtoUnitGetName(kbUnitGetProtoUnitID(unitId)));
            playSoundForPlayer(p, "ResearchComplete", SOUND_SET);

            for (int i = 0; i < g_trashZombieTypes.size(); i++){
                int zombieType = g_trashZombieTypes[i];
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
            }
            for (int i = 0; i < g_otherZombieTypes.size(); i++){
                int zombieType = g_otherZombieTypes[i];
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
            }
            for (int i = 0; i < g_zombieT1Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT1Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
            }
            for (int i = 0; i < g_zombieT2Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT2Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
            }
            for (int i = 0; i < g_zombieT3Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT3Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
            }
            for (int i = 0; i < g_zombieT4Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT4Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "HandAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
                trProtounitActionSpecialEffectProtoUnit(kbProtoUnitGetName(zombieType), "RangedAttack", p, cOnHitEffectReincarnation, "All", kbProtoUnitGetName(cUnitTypeMinionReincarnated), 1.0, 0.0);
            }
        }
    );

    addCommandWrapper(p, cUnitTypeNoblesHut, 2, 1, pow(zombieBaseGoldCost, 6), 60.0, "Gold",
        "Putrid Bile",
        "When your zombies die, they release putrid bile that damages nearby enemies.",
        "resources\atlantean\static_color\abilities\argus_ability_icon.png",
        true,
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeNoblesHut), p, kbProtoUnitGetName(kbUnitGetProtoUnitID(unitId)));
            playSoundForPlayer(p, "ResearchComplete", SOUND_SET);

            for (int i = 0; i < g_trashZombieTypes.size(); i++){
                int zombieType = g_trashZombieTypes[i];
                trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), cSpawnEventTypeDead, 1.0, cXSRelativityAbsolute, -1.0, -1.0);
            }
            for (int i = 0; i < g_otherZombieTypes.size(); i++){
                int zombieType = g_otherZombieTypes[i];
                trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), cSpawnEventTypeDead, 1.0, cXSRelativityAbsolute, -1.0, -1.0);
            }
            for (int i = 0; i < g_zombieT1Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT1Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), cSpawnEventTypeDead, 1.0, cXSRelativityAbsolute, -1.0, -1.0);
            }
            for (int i = 0; i < g_zombieT2Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT2Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), cSpawnEventTypeDead, 1.0, cXSRelativityAbsolute, -1.0, -1.0);
            }
            for (int i = 0; i < g_zombieT3Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT3Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), cSpawnEventTypeDead, 1.0, cXSRelativityAbsolute, -1.0, -1.0);
            }
            for (int i = 0; i < g_zombieT4Trainables.size(); i++){
                TrainableUnitData trainable = g_zombieT4Trainables[i];
                int zombieType = trainable.unitType;
                trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), cSpawnEventTypeDead, 1.0, cXSRelativityAbsolute, -1.0, -1.0);
            }
        }
    );

    addCommandWrapper(p, cUnitTypeNoblesHut, 2, 2, pow(zombieBaseGoldCost, 6), 60.0, "Gold",
        "Shifting Graves",
        "Your buildings can be shifted to new locations.",
        "resources\atlantean\static_color\technologies\temporal_chaos_icon.png",
        true,
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeNoblesHut), p, kbProtoUnitGetName(kbUnitGetProtoUnitID(unitId)));
            playSoundForPlayer(p, "ResearchComplete", SOUND_SET);

            trPlayerEnableTimeshift(p, true);
            trPlayerTimeshiftAddEntry(p, kbProtoUnitGetName(cUnitTypeWellOfUrd), 0.5, 1.0);
            trPlayerTimeshiftAddEntry(p, kbProtoUnitGetName(cUnitTypeDwarvenArmory), 0.5, 1.0);
            trPlayerTimeshiftAddEntry(p, kbProtoUnitGetName(cUnitTypeMonumentToGods), 0.5, 1.0);
            trPlayerTimeshiftAddEntry(p, kbProtoUnitGetName(cUnitTypeNoblesHut), 0.5, 1.0);
        }
    );

    addCommandWrapper(p, cUnitTypeNoblesHut, 3, 0, pow(zombieBaseGoldCost, 7), 75.0, "Gold",
        "Spectral Passage",
        "Your zombies gain the ability to transform between physical and spirit forms. While in spirit form, they cannot attack, are weaker and lose hp over time but can pass through obstacles.",
        "resources\spc\player_color\units\shade_spc_icon.png",
        true,
        [](int unitId = -1) -> void {
            int plantType = kbUnitGetProtoUnitID(unitId);
            int p = kbUnitGetPlayerID(unitId);
            trProtounitRemoveTrain(kbProtoUnitGetName(cUnitTypeNoblesHut), p, kbProtoUnitGetName(kbUnitGetProtoUnitID(unitId)));
            playSoundForPlayer(p, "ResearchComplete", SOUND_SET);

            g_OnCreationListener.deregisterAll(p, plantType);
            if (g_trashZombieTypes.size() == 0) {
                errorLog("Cannot register Spirit Walk without trash zombie types.");
                return;
            }

            int firstTargetProtoType = g_trashZombieTypes[0];
            addCommandWithPlant(
                p, firstTargetProtoType, plantType, 0, 5, 1, 0.01, "Gold",
                "Spirit Walk", "Transform into spirit form",
                "resources\spc\player_color\units\shade_spc_icon.png",
                [](int commandUnitId = -1) -> void {
                    vector v = kbUnitGetTruePosition(commandUnitId);
                    int p = kbUnitGetPlayerID(commandUnitId);
                    int[] unitIds = getUnitsInArea(v, 0.5, p);
                    if (unitIds.size() == 1) {
                        int unitId2 = unitIds[0];
                        int protoId = kbUnitGetProtoUnitID(unitId2);
                        selectSingle(unitId2);
                        trUnitMutate(kbProtoUnitGetName(cUnitTypeShadeSPC));
                        trUnitCreateForced(kbProtoUnitGetName(cUnitTypeVFXDissappear), v.x, v.y, v.z, xsRandInt(0, 359), p);
                        playUnitSound(unitId2, "UFOBirth", SOUND_SET);
                        g_spiritUnitIdToProtounitIdHashMap.put(unitId2, protoId);
                    }
                });

            setupForCommands(firstTargetProtoType, plantType, p);
            for (int i = 1; i < g_trashZombieTypes.size(); i++){
                int targetProtoType = g_trashZombieTypes[i];
                configureCommand(
                    p, targetProtoType, plantType, 0, 5, 1, "Gold",
                    "Spirit Walk", "Transform into spirit form",
                    "resources\spc\player_color\units\shade_spc_icon.png");
                setupForCommands(targetProtoType, plantType, p);
            }
            configureSpiritWalkForTrainables(
                p, plantType, g_zombieT1Trainables);
            configureSpiritWalkForTrainables(
                p, plantType, g_zombieT2Trainables);
            configureSpiritWalkForTrainables(
                p, plantType, g_zombieT3Trainables);
            configureSpiritWalkForTrainables(
                p, plantType, g_zombieT4Trainables);

            addCommandWrapper(p, cUnitTypeShadeSPC, 0, 4, 0, 0.01, "Gold",
                "Physical Form",
                "Transform into physical form",
                "resources\atlantean\player_color\units\promethean_icon.png",
                true,
                [](int unitId = -1) -> void {
                    int p = kbUnitGetPlayerID(unitId);
                    vector v = kbUnitGetTruePosition(unitId);
                    int[] unitIds = getUnitsInArea(v, 0.5, p);
                    if (unitIds.size() == 1) {
                        int unitId2 = unitIds[0];
                        int protoId = g_spiritUnitIdToProtounitIdHashMap.get(unitId2);
                        if (protoId > 0){
                            selectSingle(unitId2);
                            trUnitMutate(kbProtoUnitGetName(protoId));
                            trUnitCreateForced(kbProtoUnitGetName(cUnitTypeVFXDissappear), v.x, v.y, v.z, xsRandInt(0, 359), p);
                            playUnitSound(unitId2, "UFOBirth", SOUND_SET);
                            g_spiritUnitIdToProtounitIdHashMap.remove(unitId2);
                        }
                        else{
                            errorLog("Could not find original protounit for spirit unit " + unitId2);
                        }
                    }
                }
            );

            selectSingle(unitId);
            trUnitDestroy();
        }
    );

}

// Frees this player's command plants (listeners and train slots) so zombie commands can reuse them.
void deregisterHumanCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    g_PlantAllocator.releaseAll(p);
}

void addZombieArmoryCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addZombieArmoryTierCommands(p, g_zombieT1Trainables, 0);
    addZombieArmoryTierCommands(p, g_zombieT2Trainables, 1);
    addZombieArmoryTierCommands(p, g_zombieT3Trainables, 2);
    addZombieArmoryTierCommands(p, g_zombieT4Trainables, 3);
}


void addZombieGodPowerCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addGodPowerTierCommands(p, cUnitTypeMonumentToGods, g_zombieT1GodPowers, 0, pow(humanBaseGoldCost, 3));
    addGodPowerTierCommands(p, cUnitTypeMonumentToGods, g_zombieT2GodPowers, 1, pow(humanBaseGoldCost, 4));
    addGodPowerTierCommands(p, cUnitTypeMonumentToGods, g_zombieT3GodPowers, 2, pow(humanBaseGoldCost, 5));
    addGodPowerTierCommands(p, cUnitTypeMonumentToGods, g_zombieT4GodPowers, 3, pow(humanBaseGoldCost, 6));
}

void convertCommandsToZombie(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    deregisterHumanCommands(p);
    addZombieArmoryCommands(p);
    addZombieGodPowerCommands(p);
    addWellOfUrdCommands(p);
    addNobleHutCommands(p);
}

void addAllInteractableCommands(int p = -1) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    addArmoryCommands(p);
    addSiegeCommands(p);
    addEconomicGuildCommands(p);
    addTempleCommands(p);
}
