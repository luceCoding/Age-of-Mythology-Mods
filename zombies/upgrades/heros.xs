int addMutateToHeroCommand(int p = -1, int row = 0, int col = 0, float cost = 0.0, int targetType = cUnitTypeVillagerAtlanteanHero){
    int plantType = addCommand(p, targetType, row, col, cost, 0.01, "Wood",
        "To Arms!",
        "Transforms to a warrior",
        "resources\\nature\\relics\\relic_chinese_sword_icon.png",
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            int playerId = g_playerIds[p];
            selectSingle(playerId);
            int heroType = g_playerCurrentHeroType[p];
            trUnitMutate(kbProtoUnitGetName(heroType), false);
            playSoundForPlayer(p, "BirthMilitary", SOUND_SET);
        });
    if (plantType == -1) {
        return -1;
    }
    trProtoUnitMovementType(kbProtoUnitGetName(plantType), p, "Water");
    setupForCommands(targetType, plantType, p);
    return plantType;
}

int addMutateToVillagerCommand(int p = -1, int row = 0, int col = 0, float cost = 0.0, int targetType = cUnitTypeVillagerAtlanteanHero){
    int plantType = addCommand(p, targetType, row, col, cost, 0.01, "Wood",
        "To Work!",
        "Transforms to a villager",
        "resources\\nature\\relics\\relic_tools_icon.png",
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            int playerId = g_playerIds[p];
            selectSingle(playerId);
            trUnitMutate(kbProtoUnitGetName(cUnitTypeVillagerAtlanteanHero), false);
            playSoundForPlayer(p, "BirthVillager", SOUND_SET);
        });
    if (plantType == -1) {
        return -1;
    }
    setupForCommands(targetType, plantType, p);

    return plantType;
}

int[] g_heroSkillNodes = default;
int[] g_heroIndexBySkillNode = default;
int[] g_playerReturnToVillagerPlant = default;

void initializeHeroSkillTree() {
    initializeSkillTree();
    g_heroSkillNodes = new int(g_humanHeroTypes.size(), -1);
    g_heroIndexBySkillNode = new int(MAX_SKILL_TREE_NODES, -1);
    g_playerReturnToVillagerPlant = new int(cNumberPlayers + 1, -1);

    if (g_humanHeroTypes.size() == 0) {
        errorLog("Cannot initialize the hero skill tree without a starting hero.");
        return;
    }
    if (g_humanHeroTypes.size() > MAX_SKILL_TREE_NODES) {
        errorLog("Too many heroes for the skill tree.");
        return;
    }

    for (int i = 0; i < g_humanHeroTypes.size(); i++) {
        int heroType = g_humanHeroTypes[i];
        int col = 4;
        if (i % 2 == 0) {
            col = 5;
        }
        int heroTier = 0;
        for (int treeIndex = i + 1; treeIndex > 1; treeIndex = treeIndex / 2) {
            heroTier++;
        }
        int nodeId = registerSkillTreeNode(
            "hero_" + i,
            "Upgrade to " + kbProtoUnitGetDisplayName(0, heroType),
            "Upgrade hero to " + kbProtoUnitGetDisplayName(0, heroType),
            kbProtoUnitGetIconPath(0, heroType),
            "Gold", pow(humanBaseGoldCost, heroTier + 3), 0, col,
            [](int unitId = -1) -> void {
                int p = kbUnitGetPlayerID(unitId);
                int heroIndex = g_heroIndexBySkillNode[g_playerCurrentSkillNode[p]];
                int previousType = g_playerCurrentHeroType[p];
                int heroType = g_humanHeroTypes[heroIndex];
                g_playerCurrentHeroIndex[p] = heroIndex;
                g_playerCurrentHeroType[p] = heroType;
                g_playerTargetType[p] = heroType;

                int returnPlant = g_playerReturnToVillagerPlant[p];
                if (returnPlant != -1) {
                    string plantName = kbProtoUnitGetName(returnPlant);
                    trProtounitRemoveTrain(kbProtoUnitGetName(previousType), p, plantName);
                    trProtounitAddTrain(kbProtoUnitGetName(heroType), p, plantName, 3, 5);
                    setupForCommands(heroType, returnPlant, p);
                    g_PlantAllocator.setTarget(p, returnPlant, heroType);
                }
                for (int slot = 0; slot < MAX_COMMANDS_PER_LEVEL; slot++) {
                    int plantType = g_playerSkillCommandPlants[p * MAX_COMMANDS_PER_LEVEL + slot];
                    if (plantType != -1) {
                        setupForCommands(heroType, plantType, p);
                    }
                }
                selectSingle(g_playerIds[p]);
                trUnitMutate(kbProtoUnitGetName(heroType), false);
                trUnitApplyEffectProtoUnit(cOnHitEffectAttach, 5.0, p, kbProtoUnitGetName(cUnitTypeVFXLastStand));
                playSoundForPlayer(p, "BirthHero", SOUND_SET);
            }
        );
        if (nodeId == -1) {
            errorLog("Cannot register hero skill tree node " + i);
            return;
        }
        g_heroSkillNodes[i] = nodeId;
        g_heroIndexBySkillNode[nodeId] = i;
        if (i > 0) {
            addChildNode(g_heroSkillNodes[(i - 1) / 2], nodeId);
        }
    }
}

void addHeroCommands(int p = -1, int targetType = -1) {
    if (p < 1 || p > cNumberPlayers || g_heroSkillNodes.size() == 0 || g_heroSkillNodes[0] == -1) {
        errorLog("Cannot initialize hero commands for player " + p);
        return;
    }
    int heroType = g_humanHeroTypes[0];
    if (targetType != heroType) {
        errorLog("Hero skill tree target does not match the starting hero for player " + p);
        return;
    }
    g_playerCurrentHeroIndex[p] = 0;
    g_playerCurrentHeroType[p] = heroType;
    if (addMutateToHeroCommand(p, 3, 5, 0.0, cUnitTypeVillagerAtlanteanHero) == -1) {
        return;
    }
    g_playerReturnToVillagerPlant[p] = addMutateToVillagerCommand(p, 3, 5, 0.0, heroType);
    if (g_playerReturnToVillagerPlant[p] == -1) {
        return;
    }
    initializeSkillTreeForPlayer(p, g_heroSkillNodes[0], heroType);
    for (int slot = 0; slot < MAX_COMMANDS_PER_LEVEL; slot++) {
        int plantType = g_playerSkillCommandPlants[p * MAX_COMMANDS_PER_LEVEL + slot];
        if (plantType != -1) {
            setupForCommands(heroType, plantType, p);
        }
    }
}
