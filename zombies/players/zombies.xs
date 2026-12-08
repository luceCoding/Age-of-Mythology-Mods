// Counts human players on team 1 who are not defeated/resigned and whose human unit is still alive.
int countLivingHumanPlayers(){
    int count = 0;
    for (int i = 0; i < g_humanUnitIDs.size(); i++){
        int unitId = g_humanUnitIDs[i];
        selectSingle(unitId);
        if (trUnitAlive() == false){
            g_humanUnitIDs[i] = g_humanUnitIDs[g_humanUnitIDs.size() - 1];
            g_humanUnitIDs.removeIndex(g_humanUnitIDs.size() - 1);
            i--;
            continue;
        }
        int p = kbUnitGetPlayerID(unitId);
        if (g_finalTeams[p] != 1 || trPlayerIsDefeatedOrResigned(p)){
            continue;
        }
        count++;
    }
    return count;
}

void addTrainBuilding(string targetProto = "", int cUnitType = -1, int p = -1, int row = 0, int col = 0, int buildLimit = 1){
    if (targetProto == "" || cUnitType < 0 || p < 0 || p > cNumberPlayers) {
        return;
    }
    trProtounitAddTrain(targetProto, p, kbProtoUnitGetName(cUnitType), row, col);
    trModifyProtounitActionUnitType(targetProto, "Build", kbUnitTypeGetName(cUnitTypeBuilding), p, cXSActionProtoEffectWorkRate, 1.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitType), p, cXSProtoEffectBuildLimit, buildLimit, cXSRelativityAssign);
    trUnforbidProtounit(p, kbProtoUnitGetName(cUnitType));
}

void applyForAllZombies(int p = -1, int zombieType = -1){
    if (p < 0 || p > cNumberPlayers || zombieType < 0) {
        return;
    }
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidShiftingSandsTarget), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeAbstractSiegeShip), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeLogicalTypeDivineImmunity), false);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeShip), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidBloodPactTarget), true);

    trModifyProtounitActionUnitType(kbProtoUnitGetName(zombieType), "HandAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(zombieType), "RangedAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(zombieType), "FlyingUnitAttack", "Ship", p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);

    trProtoUnitSetFlag(p, kbProtoUnitGetName(zombieType), "KnockoutDeath", false);
    trModifyProtounitResource(kbProtoUnitGetName(zombieType), "Gold", p, cXSPUResourceEffectKillReward, trashZombieKillRewardGold, cXSRelativityAssign);
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(zombieType), p, "Pickup", false);
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(zombieType), p, "Build", false);
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(zombieType), p, "Repair", false);
}

void setupTrainableZombies(int p = -1, ref TrainableUnitData[] trainables, float scaleFactor = 1.0) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    for (int i = 0; i < trainables.size(); i++) {
        TrainableUnitData unitData = trainables[i];
        trModifyProtounitData(kbProtoUnitGetName(unitData.unitType), p, cXSProtoEffectHitpoints, scaleFactor, cXSRelativityPercent);
        applyForAllZombies(p, unitData.unitType);
    }
}

void setupZombiePlayerPost(int p = -1, float scaleFactor = 1.0) {
    if (p < 1 || p >= cNumberPlayers || g_finalTeams[p] != 2) {
        return;
    }

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, cXSProtoEffectBuildPoints, 30.0, cXSRelativityAssign);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeWellOfUrd), "AbstractTemple", true);
    trModifyProtounitUnitType(kbProtoUnitGetName(cUnitTypeWellOfUrd), "Unit", p, cXSPUUnitTypeEffectAddNotContainType, 0.0, cXSRelativityAssign);
    trModifyProtounitUnitType(kbProtoUnitGetName(cUnitTypeWellOfUrd), "LogicalTypePickable", p, cXSPUUnitTypeEffectAddContainType, g_trashZombieTypes.size()-1, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, cXSProtoEffectMaxContained, g_trashZombieTypes.size()-1, cXSRelativityAssign);
    trProtounitAddCommand(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, "Delete", 3, 5);
    trProtoUnitSetFlag(p, kbProtoUnitGetName(cUnitTypeWellOfUrd), "Deleteable", true);
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, "Tomb of the Dead",
        "Periodically spawns zombies. Capture relics to upgrade the tomb. Gain an extra Tomb of the Dead every night.",
        "Periodically spawns zombies. Capture relics to upgrade the tomb. Gain an extra Tomb of the Dead every night.");

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeDwarvenArmory), p, cXSProtoEffectBuildPoints, 60.0, cXSRelativityAssign);
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeDwarvenArmory), p, "", "Used to purchase special zombies.", "Used to purchase special zombies.");

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMonumentToGods), p, cXSProtoEffectBuildPoints, 60.0, cXSRelativityAssign);
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeMonumentToGods), p, "", "Used to purchase zombie god powers.", "Used to purchase zombie god powers.");

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeNoblesHut), p, cXSProtoEffectBuildPoints, 60.0, cXSRelativityAssign);
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeNoblesHut), p, "", "Used to purchase zombie upgrades.", "Used to purchase zombie upgrades.");
    trProtounitRemoveCommand(kbProtoUnitGetName(cUnitTypeNoblesHut), p, "Eject");
    trProtounitRemoveCommand(kbProtoUnitGetName(cUnitTypeNoblesHut), p, "SetGatherPoint");

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeOnmoraki), p, cXSProtoEffectHitpoints, 0.4, cXSRelativityPercent);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeNidhogg), p, cXSProtoEffectHitpoints, 0.2, cXSRelativityPercent);

    trGodPowerRedefine(p, "MeteorSPC", "resources\egyptian\static_color\god_powers\meteor_icon.png", "Comet", "Rains down a single meteor. Does bonus damage to walls.");
    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", p, cXSActionEffectDamageDivine, 0, cXSRelativityAssign);
    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", p, cXSActionEffectDamageCrush, 580, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cUnitTypeWallShort), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cUnitTypeWallMedium), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cUnitTypeWallLong), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cUnitTypeWallGate), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeWall), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeWall2), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeMeteorSPC), "HandAttack", kbUnitTypeGetName(cDefaultcUnitTypeWall3), p, cXSActionProtoEffectDamageBonus, 2.5, cXSRelativityAssign);

    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), "SelfDestructAttack", p, cXSActionEffectDamageDivine, 10, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(cUnitTypeArgusAcidBlobDamage), "SelfDestructAttack", kbUnitTypeGetName(cUnitTypeHero), p, cXSActionProtoEffectDamageBonus, 1.0, cXSRelativityAssign);

    trModifyProtounitAction(kbProtoUnitGetName(cUnitTypeCarnivora), "HandAttack", p, cXSActionEffectDamageCrush, 25, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeCarnivora), p, cXSProtoEffectArmorPierce, 0.9, cXSRelativityAssign);

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeInfestedDen), p, cXSProtoEffectLifespan, cMaxFloat, cXSRelativityAssign);

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeMictlantecuhtli), p, cXSProtoEffectTrainPoints, 45.0, cXSRelativityAssign);

    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeNidhogg), p, cXSProtoEffectPopulationCount, 4.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeNidhogg), p, cXSProtoEffectTrainPoints, 45.0, cXSRelativityAssign);

    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeMinion), p, "Zombie", "Brains!", "Brains!");
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeTlacanexquimilliSPC), p, "Zombie", "More brains!", "More brains!");
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeTartarianSpawn), p, "Zombie", "Smooth brains?!?!", "Smooth brains?!?!");
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeTzitzimitl), p, "Zombie", "Smoother brains!", "Smoother brains!");
    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeMummy), p, "Zombie", "Smoothest brains!!!", "Smoothest brains!!!");

    trProtoUnitChangeName(kbProtoUnitGetName(cUnitTypeShadeSPC), p, "Spirit Walker", "Cannot attack but can phase through walls", "Cannot attack but can phase through walls");
    trProtoUnitMovementType(kbProtoUnitGetName(cUnitTypeShadeSPC), p, "air");
    trProtoUnitActionSetEnabled(kbProtoUnitGetName(cUnitTypeShadeSPC), p, "HandAttack", false);
    trProtoUnitSetFlag(p, kbProtoUnitGetName(cUnitTypeShadeSPC), "Invulnerable", false);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeShadeSPC), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAutoAttack), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeShadeSPC), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAutoAttack), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeShadeSPC), kbUnitTypeGetName(cUnitTypeLogicalTypeHandUnitsAttack), true);
    trProtoUnitSetUnitType(p, kbProtoUnitGetName(cUnitTypeShadeSPC), kbUnitTypeGetName(cUnitTypeLogicalTypeRangedUnitsAttack), true);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeShadeSPC), p, cXSProtoEffectHitpoints, g_baseT1ZombieHP / 2, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeShadeSPC), p, cXSProtoEffectArmorHack, 0.2, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeShadeSPC), p, cXSProtoEffectArmorPierce, 0.2, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeShadeSPC), p, cXSProtoEffectUnitRegenRate, -1.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeShadeSPC), p, cXSProtoEffectSpeed, 2.0, cXSRelativityAssign);

    for (int i = 0; i < g_zombieOverlordUnitTypes.size(); i++) {
        int zombieType = g_zombieOverlordUnitTypes[i];

        applyForAllZombies(p, zombieType);

        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectPopCapAddition, xsIntToFloat((xsIntToFloat(max(g_humanUnitCount, 1)) / xsIntToFloat(g_zombieUnitCount)) * 30.0), cXSRelativityAssign);
        trProtounitModifySpawnData(kbProtoUnitGetName(zombieType), p, kbProtoUnitGetName(cUnitTypeCinematicBlockSpawnPoint), 0, 1.0, cXSRelativityAssign, -1, -1);
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, g_humanUnitCount+1, cXSRelativityPercent);
        trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectRange, 10.0, cXSRelativityAssign);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(zombieType), p, "RangedAttackMyth", false);
        trModifyProtounitResource(kbProtoUnitGetName(zombieType), "Gold", p, cXSPUResourceEffectKillReward, cNumberPlayers, cXSRelativityAssign);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidShiftingSandsTarget), false);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(zombieType), p, "Pickup", true);
        trProtoUnitSetUnitType(p, kbProtoUnitGetName(zombieType), kbUnitTypeGetName(cUnitTypeLogicalTypeValidBloodPactTarget), false);
    }
    for (int i = 0; i < g_zombieOverlordUnitTypes.size(); i++) {
        int zombieType = g_zombieOverlordUnitTypes[i];
        addTrainBuilding(kbProtoUnitGetName(zombieType), cUnitTypeWellOfUrd, p, 0, 2, 0);
        addTrainBuilding(kbProtoUnitGetName(zombieType), cUnitTypeDwarvenArmory, p, 0, 3, 1);
        addTrainBuilding(kbProtoUnitGetName(zombieType), cUnitTypeMonumentToGods, p, 0, 4, 1);
        addTrainBuilding(kbProtoUnitGetName(zombieType), cUnitTypeNoblesHut, p, 0, 5, 1);
        trProtoUnitActionSetEnabled(kbProtoUnitGetName(zombieType), p, "Build", true);
    }
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(cUnitTypeNoblesHut), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAssign);

    float hp = g_baseT1ZombieHP;
    float attack = g_baseT1ZombieAttack;
    float hackArmor = g_baseT1ZombieHackArmor;
    float pierceArmor = g_baseT1ZombiePierceArmor;

    for (int i = 0; i < g_trashZombieTypes.size(); i++) {
        int zombieType = g_trashZombieTypes[i];
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, hp, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectArmorHack, hackArmor, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectArmorPierce, pierceArmor, cXSRelativityAssign);

        trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamageHack, attack, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamagePierce, attack, cXSRelativityAssign);
        hp = hp * 1.2;
        attack = attack * 1.2;

        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectPopulationCount, 0, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectLifespan, cMaxFloat, cXSRelativityAssign);
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, scaleFactor, cXSRelativityPercent);
        trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamageCrush, i * 2, cXSRelativityAssign);
        trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamageCrush, i * 2, cXSRelativityAssign);
        applyForAllZombies(p, zombieType);
    }

    setupTrainableZombies(p, g_zombieT1Trainables, scaleFactor);
    setupTrainableZombies(p, g_zombieT2Trainables, scaleFactor);
    setupTrainableZombies(p, g_zombieT3Trainables, scaleFactor);
    setupTrainableZombies(p, g_zombieT4Trainables, scaleFactor);
    for (int i = 0; i < g_otherZombieTypes.size(); i++) {
        int zombieType = g_otherZombieTypes[i];
        trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, scaleFactor, cXSRelativityPercent);
        applyForAllZombies(p, zombieType);
    }

    for (int i = 0; i < g_zombieT1GodPowers.size(); i++) {
        GodPowerData godPower = g_zombieT1GodPowers[i];
        godPower.redefineGodPower(p);
    }
    for (int i = 0; i < g_zombieT2GodPowers.size(); i++) {
        GodPowerData godPower = g_zombieT2GodPowers[i];
        godPower.redefineGodPower(p);
    }
    for (int i = 0; i < g_zombieT3GodPowers.size(); i++) {
        GodPowerData godPower = g_zombieT3GodPowers[i];
        godPower.redefineGodPower(p);
    }
    for (int i = 0; i < g_zombieT4GodPowers.size(); i++) {
        GodPowerData godPower = g_zombieT4GodPowers[i];
        godPower.redefineGodPower(p);
    }

    addZombieAutoAttackSkill(p);
}

void setupZombiesPost(){
    float scaleFactor = g_director.getTeamSizeScale(g_zombieUnitCount, g_humanUnitCount);
    for (int p = 1; p <= cNumberPlayers-1; p++){
        if (g_finalTeams[p] == 2) {
            setupZombiePlayerPost(p, scaleFactor);
        }
    }
}

int spawnZombieLord(int p = -1, vector v = cInvalidVector){
    if (p < 0 || p > cNumberPlayers || g_zombieOverlordUnitTypes.size() == 0) {
        return -1;
    }
    int zombieId = trUnitCreateForced(
        kbProtoUnitGetName(g_zombieOverlordUnitTypes[0]),
        v.x, v.y, v.z,
        0, p);
    if (zombieId < 0) {
        return -1;
    }
    trModifyProtounitData(kbProtoUnitGetName(g_zombieOverlordUnitTypes[0]), p, cXSProtoEffectHitpoints, 1.1, cXSRelativityPercent);
    selectSingle(zombieId);
    trUnitMakeInvulnerable(true);
    lowFreqSchedulerWithIntInt.add(120000, zombieId, 0, [](int iteration = 0, int unitID = 0, int _ = 0) -> bool {
        selectSingle(unitID);
        trUnitMakeInvulnerable(false);
        return trUnitAlive();
    });
    trUnitChangeName("Necromancer");
    g_zombieUnitIDs.add(zombieId);
    if (trCurrentPlayer() == p){
        cameraLookAt(v, 60.0, 45.0, 45.0);
    }
    return zombieId;
}

int createZombieLord(int p = -1, vector v = cInvalidVector){
    if (p < 0 || p > cNumberPlayers) {
        return -1;
    }
    int zombieId = spawnZombieLord(p, v);
    if (zombieId < 0) {
        return -1;
    }
    convertCommandsToZombie(p);
    return zombieId;
}

void permaBuffAZombie(int zombieType = -1, int p = -1, float finalHPBuff = 0){
    if (zombieType < 0 || p < 0 || p > cNumberPlayers) {
        return;
    }
    // trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectLifespan, 10.0, cXSRelativityAbsolute);
    trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, finalHPBuff, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamageHack, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamagePierce, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamageCrush, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamageDivine, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamageHack, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamagePierce, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamageCrush, 1.01, cXSRelativityPercent);
    trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamageDivine, 1.01, cXSRelativityPercent);
}

void permaBuffTrainableZombies(int p = -1, ref TrainableUnitData[] trainables, float finalHPBuff = 0.0) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    for (int i = 0; i < trainables.size(); i++) {
        TrainableUnitData unitData = trainables[i];
        permaBuffAZombie(unitData.unitType, p, finalHPBuff);
    }
}

void permaDailyBuffZombies(){

    int createdCount = g_director.getTotalHumanBuildingsCreatedThisRotation();
    int aliveCount = g_director.getTotalHumanBuildingsAliveThisRotation();
    int destroyedCount = createdCount - aliveCount;
    float finalHPBuff = max(g_director.processEndOfDay(), g_minZombieDailyBuff);
    log(-1, "Daily zombie buff multiplier: " + finalHPBuff
        + " | buildings created: " + createdCount
        + ", destroyed: " + destroyedCount
        + ", still alive: " + aliveCount);
    for (int p = 1; p < cNumberPlayers; p++) {
        if (g_finalTeams[p] == 2){
            trModifyProtounitData(kbProtoUnitGetName(cUnitTypeWellOfUrd), p, cXSProtoEffectBuildLimit, 1, cXSRelativityAbsolute);
            for (int i = 0; i < g_trashZombieTypes.size(); i++) {
                permaBuffAZombie(g_trashZombieTypes[i], p, finalHPBuff);
            }
            permaBuffTrainableZombies(p, g_zombieT1Trainables, finalHPBuff);
            permaBuffTrainableZombies(p, g_zombieT2Trainables, finalHPBuff);
            permaBuffTrainableZombies(p, g_zombieT3Trainables, finalHPBuff);
            permaBuffTrainableZombies(p, g_zombieT4Trainables, finalHPBuff);
            for (int i = 0; i < g_zombieOverlordUnitTypes.size(); i++) {
                int zombieType = g_zombieOverlordUnitTypes[i];
                trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, finalHPBuff, cXSRelativityPercent);
                trModifyProtounitAction(kbProtoUnitGetName(zombieType), "HandAttack", p, cXSActionEffectDamageDivine, max(1, g_humanUnitCount), cXSRelativityAbsolute);
                trModifyProtounitAction(kbProtoUnitGetName(zombieType), "RangedAttack", p, cXSActionEffectDamageDivine, max(1, g_humanUnitCount), cXSRelativityAbsolute);
            }
            for (int i = 0; i < g_otherZombieTypes.size(); i++) {
                int zombieType = g_otherZombieTypes[i];
                trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectHitpoints, finalHPBuff, cXSRelativityPercent);
            }
        }
    }
}

void setTrainableZombieRegen(int p = -1, ref TrainableUnitData[] trainables, float regen = 0.0) {
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    for (int i = 0; i < trainables.size(); i++) {
        TrainableUnitData unitData = trainables[i];
        trModifyProtounitData(kbProtoUnitGetName(unitData.unitType), p, cXSProtoEffectUnitRegenRate, regen, cXSRelativityAssign);
    }
}

void onDayStartZombies(){
    for (int p = 1; p <= cNumberPlayers-1; p++){
        for (int i = 0; i < g_trashZombieTypes.size(); i++) {
            int zombieType = g_trashZombieTypes[i];
            trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectUnitRegenRate, -g_dayNumber*2, cXSRelativityAssign);
        }
        setTrainableZombieRegen(p, g_zombieT1Trainables, -g_dayNumber*2);
        setTrainableZombieRegen(p, g_zombieT2Trainables, -g_dayNumber*2);
        setTrainableZombieRegen(p, g_zombieT3Trainables, -g_dayNumber*2);
        setTrainableZombieRegen(p, g_zombieT4Trainables, -g_dayNumber*2);
        for (int i = 0; i < g_otherZombieTypes.size(); i++) {
            int zombieType = g_otherZombieTypes[i];
            if (zombieType == cUnitTypeShadeSPC) { 
                trModifyProtounitData(kbProtoUnitGetName(cUnitTypeShadeSPC), p, cXSProtoEffectUnitRegenRate, -1.0, cXSRelativityAbsolute);
                continue; 
            }
            trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectUnitRegenRate, -g_dayNumber*2, cXSRelativityAssign);
        }
    }
}

void onNightStartZombies(){
    if (g_dayNumber > 1){
        permaDailyBuffZombies();
    } else {
        g_director.startBuildingRotation();
    }
    for (int p = 1; p <= cNumberPlayers-1; p++){
        for (int i = 0; i < g_trashZombieTypes.size(); i++) {
            int zombieType = g_trashZombieTypes[i];
            trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectUnitRegenRate, 0, cXSRelativityAssign);
        }
        setTrainableZombieRegen(p, g_zombieT1Trainables, 0);
        setTrainableZombieRegen(p, g_zombieT2Trainables, 0);
        setTrainableZombieRegen(p, g_zombieT3Trainables, 0);
        setTrainableZombieRegen(p, g_zombieT4Trainables, 0);
        for (int i = 0; i < g_otherZombieTypes.size(); i++) {
            int zombieType = g_otherZombieTypes[i];
            if (zombieType == cUnitTypeShadeSPC) { continue; }
            trModifyProtounitData(kbProtoUnitGetName(zombieType), p, cXSProtoEffectUnitRegenRate, 0, cXSRelativityAssign);
        }
    }
}

// Returns a random living human unit, or -1 if none (dead ones are pruned).
int getRandomLivingHumanPlayer(){
    while (g_humanUnitIDs.size() > 0) {
        int rdmIdx = xsRandInt(0, g_humanUnitIDs.size() - 1);
        int humanID = g_humanUnitIDs[rdmIdx];
        selectSingle(humanID);
        if (trUnitAlive() == false){
            g_humanUnitIDs[rdmIdx] = g_humanUnitIDs[g_humanUnitIDs.size() - 1];
            g_humanUnitIDs.removeIndex(g_humanUnitIDs.size() - 1);
            continue;
        }
        return kbUnitGetPlayerID(humanID);
    }
    return -1;
}

int getRandomAliveBuilding(){
    int p = getRandomLivingHumanPlayer();
    return g_towerTracker.getRandomPlayerBuildingId(p);
}

// Spawns a minion at the zombie unit's position, owned by the zombie's player.
int createTrashMinion(int unitID = -1, int minionTier = 0){
    if (unitID < 0) {
        return -1;
    }
    if (g_isNight == false && g_dayNumber == 1) {
        return -1;
    }

    int p = kbUnitGetPlayerID(unitID);
    vector zombiePos = kbUnitGetTruePosition(unitID);
    int minionType = g_trashZombieTypes[xsFloatToInt(max(0, min(minionTier, g_trashZombieTypes.size() - 1)))];
    int minionId = trUnitCreate(kbProtoUnitGetName(minionType), zombiePos.x, zombiePos.y, zombiePos.z, xsRandInt(0, 359), p);
    if (minionId < 0) {
        return -1;
    }
    if (g_isNight == true && (g_dayNumber % bloodMoonCycle == 0)){
        float duration = g_nightDurationMS / 1000;
        selectSingle(minionId);
        trUnitAddModifier(cModifyTypeDamage, cXSDamageTypeHack, 2, duration);
        trUnitAddModifier(cModifyTypeDamage, cXSDamageTypePierce, 2, duration);
        trUnitAddModifier(cModifyTypeDamage, cXSDamageTypeCrush, 2, duration);
        trUnitAddModifier(cModifyTypeDamage, cXSDamageTypeDivine, 2, duration);
        trUnitAddModifier(cModifyTypeArmor, 0, 1.5, duration);
        trUnitApplyEffectProtoUnit(cOnHitEffectAttach, duration, kbUnitGetPlayerID(minionId), kbProtoUnitGetName(cUnitTypeVFXAbsorbSoulTargetRed));
    }
    return minionId;
}

void orderToAutoAttackUnit(int minionId = -1, int unitId = -1){
    if (minionId < 0 || unitId < 0) { return; }
    vector unitPos = kbUnitGetTruePosition(unitId);
    selectSingle(minionId);
    trUnitMoveToPoint(unitPos.x, unitPos.y, unitPos.z, -1, true, false, 1.0);
}

void endGameAllWin(){
    int[] winners = new int(0, -1);
    for (int p = 1; p <= cNumberPlayers - 1; p++){
        if (kbPlayerIsHuman(p) == true){
            winners.add(p);
        }
    }
    trSetVictoryPlayers(winners);
    trEndGame();
}

void endGameTeamOneWin(){
    int[] winners = new int(0, -1);
    for (int p = 1; p <= cNumberPlayers - 1; p++){
        if (g_finalTeams[p] == 1){
            winners.add(p);
        }
    }
    trSetVictoryPlayers(winners);
    trEndGame();
}

void endGameTeamTwoWin(){
    int[] winners = new int(0, -1);
    for (int p = 1; p <= cNumberPlayers - 1; p++){
        if (g_finalTeams[p] == 2){
            winners.add(p);
        }
    }
    trSetVictoryPlayers(winners);
    trEndGame();
}

void registerZombieRespawn(int player = -1){
    if (player < 0 || player > cNumberPlayers) {
        return;
    }
    g_OnCreationListener.register(player, cUnitTypeCinematicBlockSpawnPoint, true, [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            if (p < 1 || p >= g_finalTeams.size()) {
                errorLog("Cannot handle zombie respawn for an invalid player.");
                return;
            }
            if (trPlayerIsDefeatedOrResigned(p)) {
                return;
            }
            if (g_finalTeams[p] == 1){
                trChatSend(0, kbPlayerGetName(p) + " has been infected!\n" + toForwardSlash(displayCompensatedIcon(128, 128, "resources/egyptian/static_color/abilities/mummy_ability_icon.png")));
                g_humanUnitCount = g_humanUnitCount - 1;
                g_zombieUnitCount = g_zombieUnitCount + 1;
                trPlayerKillAllBuildings(p);
                trPlayerKillAllGodPowers(p);
                switchPlayerToZombieTeam(p);
                int zombieLordId = createZombieLord(p, g_bspZombieSpawnLocation);
                setupZombiePlayerPost(p, g_director.getTeamSizeScale(g_zombieUnitCount, g_humanUnitCount));
                if (zombieLordId < 0) {
                    errorLog("Failed to convert player " + p + " by spawning a zombie lord.");
                }
                if (countLivingHumanPlayers() == 0) {
                    endGameTeamTwoWin();
                }
                playSound("aotg\barks\kronos\wt_vortex\AOTG_BARK_KRONOS_WORLD_TWIST_05.wav", SOUND_FN);
            }
            else{
                spawnZombieLord(p, g_bspZombieSpawnLocation);
            }
        }
    );
}

void initializeZombies(){

    for (int p = 1; p <= cNumberPlayers-1; p++){
        for (int i = 0; i < g_zombieOverlordUnitTypes.size(); i = i + 1) {
            int zombieOverlordType = g_zombieOverlordUnitTypes[i];
            g_OnCreationListener.register(p, zombieOverlordType, false, [](int unitId = -1) -> void {
                lowFreqSchedulerWithIntInt.add(cTrashZombieSpawnTimer, unitId, 0, [](int iteration = 0, int unitID = 0, int _ = 0) -> bool {
                    int p = kbUnitGetPlayerID(unitID);
                    selectSingle(unitID);
                    if (trUnitDead() || trPlayerIsDefeatedOrResigned(p)) {
                        return false;
                    }

                    int minionId = createTrashMinion(unitID, g_dayNumber-1);
                    if (minionId != -1 && g_isZombieAutoAttack[p]){
                        int buildingId = getRandomAliveBuilding();
                        orderToAutoAttackUnit(minionId, buildingId);
                    }

                    return true;
                });
            });
        }
        g_OnCreationListener.register(p, cUnitTypeWellOfUrd, false, [](int unitId = -1) -> void {
            lowFreqSchedulerWithIntInt.add(cTrashZombieSpawnTimer, unitId, 0, [](int iteration = 0, int unitID = 0, int _ = 0) -> bool {
                selectSingle(unitID);
                if (trUnitPercentComplete() < 100){
                    return true;
                }

                int p = kbUnitGetPlayerID(unitID);
                if (trUnitDead() || trPlayerIsDefeatedOrResigned(p)) {
                    return false;
                }

                int minionId = createTrashMinion(unitID, kbUnitGetNumberContained(unitID));
                if (minionId != -1 && g_isZombieAutoAttack[p]){
                    int buildingId = getRandomAliveBuilding();
                    orderToAutoAttackUnit(minionId, buildingId);
                }

                return true;
            });
        });
    }

    for (int sidePosition = 0; sidePosition < 2;
         sidePosition = sidePosition + 1) {
        float sideOffset = (xsIntToFloat(sidePosition) * 6.0) - 3.0;
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeWallJail),
            g_bspZombieSpawnLocation.x + sideOffset,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z - 6.0,
            0.0, cHumanAIPlayer);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeWallJail),
            g_bspZombieSpawnLocation.x + sideOffset,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + 6.0,
            0.0, cHumanAIPlayer);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeWallJail),
            g_bspZombieSpawnLocation.x - 6.0,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + sideOffset,
            90.0, cHumanAIPlayer);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeWallJail),
            g_bspZombieSpawnLocation.x + 6.0,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + sideOffset,
            90.0, cHumanAIPlayer);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeRugs),
            g_bspZombieSpawnLocation.x + sideOffset,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z - 9.0,
            0.0, 0);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeRugs),
            g_bspZombieSpawnLocation.x + sideOffset,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + 9.0,
            0.0, 0);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeRugs),
            g_bspZombieSpawnLocation.x - 9.0,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + sideOffset,
            90.0, 0);
        trUnitCreateForced(
            kbProtoUnitGetName(cUnitTypeRugs),
            g_bspZombieSpawnLocation.x + 9.0,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + sideOffset,
            90.0, 0);
    }

    if (g_zombieOverlordUnitTypes.size() == 0) {
        errorLog("Cannot spawn the zombie players: no zombie unit types are configured.");
        return;
    }

    int spawnIndex = 0;
    for (int p = 1; p < cHumanAIPlayer; p++) {
        if (g_finalTeams[p] != 2 || kbPlayerIsHuman(p) == false) {
            continue;
        }
        g_zombieUnitCount = g_zombieUnitCount + 1;

        float offsetX = (xsIntToFloat(spawnIndex % 4) - 1.5) * 2.0;
        float offsetZ = xsIntToFloat(spawnIndex / 4) * 2.0;
        createZombieLord(p, vector(
            g_bspZombieSpawnLocation.x + offsetX,
            g_bspZombieSpawnLocation.y,
            g_bspZombieSpawnLocation.z + offsetZ));
        registerZombieRespawn(p);
        spawnIndex = spawnIndex + 1;
    }
    trPaintTerrainCircularBySubtypeName("Hades Cracked 1", g_bspZombieSpawnLocation, 15.0, true);
}