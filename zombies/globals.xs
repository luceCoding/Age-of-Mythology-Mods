const int configMapTileX = 159;
const int configMapTileZ = 159;
const int configMapBaseHeight = 4;

int roundRobinIndex = 0;

const int cHumanAIPlayer = cNumberPlayers;

const int cDefaultcUnitTypeWall = cUnitTypeWallConnector;
const int cDefaultcUnitTypeWall2 = cUnitTypeWallShort;
const int cDefaultcUnitTypeWall3 = cUnitTypeGreatWallConnector;
const int cDefaultcUnitTypeGate = cUnitTypeWallGate;
const int cDefaultcUnitTypeGate2 = cUnitTypeWallGate;

const int cStartingWood = 50;
const int cStartingGold = 0;
const float cGoldPickupMultiplier = 1.5;
const int cGaiaBaseGateHealth = 1000;
const int cGaiaBaseWallHealth = 4000;
const int cBaseJailWallHealth = 100000;
const float cBaseHumanLOS = 10.0;
const float cHumanWallHealthMultiplier = 2.0;
const float cBaseHumanBuildPoints = 5.0;

const int VOTE_DURATION_MS = 60000;
int g_dayDurationMS = 90000;
int g_nightDurationMS = 240000;
bool g_isNight = false;
bool g_dayCycleActive = false;
int g_phaseEndTimeMS = 0;
int g_dayNumber = 1;
int g_daysToSurvive = 7;
int bloodMoonCycle = 7;

const int cTrashZombieSpawnTimer = 10000;
const float dailyZombiePermaHPBuffPercent = 1.00;
const float dailyZombiePermaLifespanBuff = 5.0;

vector g_bspZombieSpawnLocation = cInvalidVector;
int[] g_humanSpawnPoints = default;
int[] g_humanUnitIDs = default;
int[] g_zombieUnitIDs = default;
int g_humanUnitCount = 0;
int g_zombieUnitCount = 0;

const float trashZombieKillRewardWood = 2.0;
const float trashZombieKillRewardGold = 1.0;
const float zombieBaseWoodCost = 2.0;
const float zombieBaseGoldCost = 2.0;
const float baseWellOfUrdWoodCost = 45.0;

const float humanBuildingsKillRewardWood = 2.0;
const float humanBuildingsKillRewardGold = 1.0;
const float humanBaseWoodCost = 2.0;
const float humanBaseGoldCost = 2.0;

const float g_alphaSensitivity = 2.5; // Responsiveness weight for zombie performance adjustments
const float g_exponentK = 0.7; // Sub-linear team size exponent
const float g_targetZombieDestruction = 0.2;
const float g_minDailyBuff = 1.02;
const float g_maxDailyBuff = 1.25;

const float g_baseT1ZombieHP = 200.0;
const float g_baseT1ZombieAttack = 10.0;
const float g_baseT1ZombieHackArmor = 0.35;
const float g_baseT1ZombiePierceArmor = 0.40;

const int woodEvery20Seconds = 10;
const int goldEvery20Seconds = 1;

int[] g_humanInteractableTypes = default;
int[] g_humanInteractableObjects = default;
int[] g_treasureChestObjects = default;
int[] g_humanUnitTypes = default;
int[] g_humanHeroTypes = default;
int[] g_zombieOverlordUnitTypes = default;
int[] g_placeHolderUnitTypes = default;
int[] g_lootDrops = default;
int[] g_upgradeableHumanBuildings = default;
int[] g_trashZombieTypes = default;

int[] g_otherHumanBuildings = default;
int[] g_otherZombieTypes = default;

bool[] g_isZombieAutoAttack = default;

TrainableUnitData[] g_zombieT1Trainables = default;
TrainableUnitData[] g_zombieT2Trainables = default;
TrainableUnitData[] g_zombieT3Trainables = default;
TrainableUnitData[] g_zombieT4Trainables = default;

GodPowerData[] g_humanT1GodPowers = default;
GodPowerData[] g_humanT2GodPowers = default;
GodPowerData[] g_humanT3GodPowers = default;
GodPowerData[] g_humanT4GodPowers = default;

GodPowerData[] g_zombieT1GodPowers = default;
GodPowerData[] g_zombieT2GodPowers = default;
GodPowerData[] g_zombieT3GodPowers = default;
GodPowerData[] g_zombieT4GodPowers = default;

int[] g_bossTileIds = default;
int[] g_bossTileUnitTypes = default;

int[] g_playerIds = default;
int[] g_playerCurrentHeroType = default;
int[] g_playerCurrentHeroIndex = default;

void initializeGlobals(){

    g_playerIds = new int(cNumberPlayersPlusNature, -1);
    g_playerCurrentHeroType = new int(cNumberPlayersPlusNature, cUnitTypeOracleHero);
    g_playerCurrentHeroIndex = new int(cNumberPlayersPlusNature, 0);

    g_humanInteractableTypes.add(cUnitTypeArmory);
    g_humanInteractableTypes.add(cUnitTypeSiegeWorks);
    g_humanInteractableTypes.add(cUnitTypeEconomicGuild);
    g_humanInteractableTypes.add(cUnitTypeLighthouse);
    g_humanInteractableTypes.add(cUnitTypeToriiGate);
    g_humanInteractableTypes.add(cUnitTypeShrine);
    g_humanInteractableTypes.add(cUnitTypeArmory);
    g_humanInteractableTypes.add(cUnitTypeSiegeWorks);
    g_humanInteractableTypes.add(cUnitTypeEconomicGuild);
    IntFisherYatesShuffle(g_humanInteractableTypes);

    g_humanUnitTypes.add(cUnitTypeVillagerAtlanteanHero);
    g_humanUnitTypes.add(cUnitTypeVillagerChineseClay);

    // Binary tree skill tree for human heroes
    g_humanHeroTypes.add(cUnitTypeOracleHero);
    g_humanHeroTypes.add(cUnitTypeFanaticHero);
    g_humanHeroTypes.add(cUnitTypeArcusHero);
    g_humanHeroTypes.add(cUnitTypeAchilles);
    g_humanHeroTypes.add(cUnitTypeHeracles);
    g_humanHeroTypes.add(cUnitTypeHippolyta);
    g_humanHeroTypes.add(cUnitTypeTeixiptlaQuetz);
    g_humanHeroTypes.add(cUnitTypeIztaccihuatl);
    g_humanHeroTypes.add(cUnitTypeChironSPC);
    g_humanHeroTypes.add(cUnitTypeMidas);
    g_humanHeroTypes.add(cUnitTypePerseus);
    g_humanHeroTypes.add(cUnitTypeLiJing);
    g_humanHeroTypes.add(cUnitTypeOdysseusSPC);
    g_humanHeroTypes.add(cUnitTypeCirce);
    g_humanHeroTypes.add(cUnitTypeYasuko);

    g_zombieOverlordUnitTypes.add(cUnitTypeSetna);

    g_placeHolderUnitTypes.add(cUnitTypeGoldPile);
    g_placeHolderUnitTypes.add(cUnitTypeGoldPile);
    g_placeHolderUnitTypes.add(cUnitTypeBonePileSmallWhite);
    g_placeHolderUnitTypes.add(cUnitTypeBonePileMediumWhite);
    g_placeHolderUnitTypes.add(cUnitTypeSpiderEgg);
    g_placeHolderUnitTypes.add(cUnitTypeCracks);
    g_placeHolderUnitTypes.add(cUnitTypeCocoon);
    g_placeHolderUnitTypes.add(cUnitTypeTreeHades);
    g_placeHolderUnitTypes.add(cUnitTypeObsidianShard);
    g_placeHolderUnitTypes.add(cUnitTypeMinion);
    g_placeHolderUnitTypes.add(cUnitTypeHadesShade);
    // g_placeHolderUnitTypes.add(cUnitTypeCanopicJars);
    g_placeHolderUnitTypes.add(cUnitTypeOsirisPieceBox);
    g_placeHolderUnitTypes.add(cUnitTypeLargeScorpion);
    g_placeHolderUnitTypes.add(cUnitTypeSerpent);
    g_placeHolderUnitTypes.add(cUnitTypeBuildingRubble1x1);
    g_placeHolderUnitTypes.add(cUnitTypeBuildingRubble2x2);
    g_placeHolderUnitTypes.add(cUnitTypeRunestone);

    g_lootDrops.add(cUnitTypeGoldPile);
    g_lootDrops.add(cUnitTypeGoldPile);
    g_lootDrops.add(cUnitTypeGoldPile);
    g_lootDrops.add(cUnitTypeGoldPile);
    g_lootDrops.add(cUnitTypeGoldPile);
    g_lootDrops.add(cUnitTypeWoodPileLarge);

    g_upgradeableHumanBuildings.add(cUnitTypeWallShort);
    g_upgradeableHumanBuildings.add(cUnitTypeWallMedium);
    g_upgradeableHumanBuildings.add(cUnitTypeWallLong);
    g_upgradeableHumanBuildings.add(cUnitTypeWallConnector);
    g_upgradeableHumanBuildings.add(cUnitTypeWallGate);
    g_upgradeableHumanBuildings.add(cUnitTypeObelisk);
    g_upgradeableHumanBuildings.add(cUnitTypeSmokeTrap);
    g_upgradeableHumanBuildings.add(cUnitTypeSkyPassage);
    g_upgradeableHumanBuildings.add(cUnitTypeSentryTower);
    g_upgradeableHumanBuildings.add(cUnitTypeMirrorTower);
    g_upgradeableHumanBuildings.add(cUnitTypeRockGiant);
    g_upgradeableHumanBuildings.add(cUnitTypeWanyudo);
    g_upgradeableHumanBuildings.add(cUnitTypeSpikeTrap);
    g_upgradeableHumanBuildings.add(cUnitTypeHillFort);
    g_upgradeableHumanBuildings.add(cUnitTypeMonumentToVillagers);
    g_upgradeableHumanBuildings.add(cUnitTypeMonolithOfTlaloc);
    g_upgradeableHumanBuildings.add(cUnitTypeStatueOfLightning);
    g_upgradeableHumanBuildings.add(cUnitTypeSentinel);
    g_upgradeableHumanBuildings.add(cUnitTypeToriiGate);

    g_bossTileUnitTypes.add(cUnitTypeMinotaur);
    // g_bossTileUnitTypes.add(cUnitTypeAutomaton);
    g_bossTileUnitTypes.add(cUnitTypeDraugr);
    g_bossTileUnitTypes.add(cUnitTypeTroll);
    g_bossTileUnitTypes.add(cUnitTypeScorpionMan);
    g_bossTileUnitTypes.add(cUnitTypeSoulGuide);
    g_bossTileUnitTypes.add(cUnitTypeArgus);
    g_bossTileUnitTypes.add(cUnitTypeCentimanus);

    g_trashZombieTypes.add(cUnitTypeMinion);
    g_trashZombieTypes.add(cUnitTypeTlacanexquimilliSPC);
    g_trashZombieTypes.add(cUnitTypeTartarianSpawn);
    g_trashZombieTypes.add(cUnitTypeTzitzimitl);
    g_trashZombieTypes.add(cUnitTypeMummy);

    g_otherZombieTypes.add(cUnitTypeCarnivora);
    g_otherZombieTypes.add(cUnitTypeInfestedDen);
    g_otherZombieTypes.add(cUnitTypeLargeScorpion);

    g_zombieT1Trainables.add(createTrainableUnitData(cUnitTypeHuskarl, pow(zombieBaseGoldCost, 1)));
    g_zombieT1Trainables.add(createTrainableUnitData(cUnitTypeFireArcher, pow(zombieBaseGoldCost, 2)));
    g_zombieT1Trainables.add(createTrainableUnitData(cUnitTypeDestroyer, pow(zombieBaseGoldCost, 2)));
    g_zombieT1Trainables.add(createTrainableUnitData(cUnitTypeShinobi, pow(zombieBaseGoldCost, 2)));
    g_zombieT1Trainables.add(createTrainableUnitData(cUnitTypeOtontin, pow(zombieBaseGoldCost, 3)));
    g_zombieT1Trainables.add(createTrainableUnitData(cUnitTypeWarElephant, pow(zombieBaseGoldCost, 4)));

    g_zombieT2Trainables.add(createTrainableUnitData(cUnitTypeAnubite, pow(zombieBaseGoldCost, 2)));
    g_zombieT2Trainables.add(createTrainableUnitData(cUnitTypeEinheri, pow(zombieBaseGoldCost, 3)));
    g_zombieT2Trainables.add(createTrainableUnitData(cUnitTypeCyclops, pow(zombieBaseGoldCost, 4)));
    g_zombieT2Trainables.add(createTrainableUnitData(cUnitTypeMountainGiant, pow(zombieBaseGoldCost, 5)));
    g_zombieT2Trainables.add(createTrainableUnitData(cUnitTypePetsuchos, pow(zombieBaseGoldCost, 5)));

    g_zombieT3Trainables.add(createTrainableUnitData(cUnitTypeColossus, pow(zombieBaseGoldCost, 6)));
    g_zombieT3Trainables.add(createTrainableUnitData(cUnitTypeFireGiant, pow(zombieBaseGoldCost, 6)));
    g_zombieT3Trainables.add(createTrainableUnitData(cUnitTypeOnmyoji, pow(zombieBaseGoldCost, 7)));
    g_zombieT3Trainables.add(createTrainableUnitData(cUnitTypeQuinametzin, pow(zombieBaseGoldCost, 8)));

    // g_zombieT4Trainables.add(createTrainableUnitData(cUnitTypeQiongQi, pow(zombieBaseGoldCost, 3)));
    g_zombieT4Trainables.add(createTrainableUnitData(cUnitTypeOnmoraki, pow(zombieBaseGoldCost, 6)));
    g_zombieT4Trainables.add(createTrainableUnitData(cUnitTypePolyphemus, pow(zombieBaseGoldCost, 6)));
    g_zombieT4Trainables.add(createTrainableUnitData(cUnitTypeNidhogg, pow(zombieBaseGoldCost, 7)));
    g_zombieT4Trainables.add(createTrainableUnitData(cUnitTypeMictlantecuhtli, pow(zombieBaseGoldCost, 7)));

    g_isZombieAutoAttack = new bool(cNumberPlayers, false);

    g_humanT1GodPowers.add(createGodPowerData(
                            cProtoPowerSentinel,
                            "Sentinel",
                            "Summons five stone guardians",
                            "resources\greek\static_color\god_powers\sentinel_icon.png",
                            60)
                        );

    g_humanT1GodPowers.add(createGodPowerData(
                            cProtoPowerSolarShield,
                            "Solar Shield",
                            "Targeted unit becomes temporarily nearly invulnerable and heals rapidly",
                            "resources\japanese\static_color\god_powers\solar_shield_icon.png",
                            60)
                        );

    g_humanT1GodPowers.add(createGodPowerData(
                            cProtoPowerTailwind,
                            "Tailwind",
                            "Improves the speed of ally units in an area",
                            "aztec\static_color\god_powers\tailwind_icon.png",
                            60)
                        );

    g_humanT1GodPowers.add(createGodPowerData(
                            cProtoPowerLullaby,
                            "Lullaby",
                            "Puts units to sleep",
                            "aztec\static_color\god_powers\lullaby_icon.png",
                            60)
                        );

    g_humanT1GodPowers.add(createGodPowerData(
                            cProtoPowerBolt,
                            "Bolt",
                            "Strikes a unit dealing 10,000 damage",
                            "greek\static_color\god_powers\bolt_icon.png",
                            60)
                        );

    g_humanT1GodPowers.add(createGodPowerData(
                            cProtoPowerLightningWeapons,
                            "Lightning Towers",
                            "Empowers units and buildings with a chance to stun and deal extra divine damage",
                            "chinese\static_color\god_powers\lightning_weapons_icon.png",
                            60)
                        );

    g_humanT2GodPowers.add(createGodPowerData(
                            cProtoPowerRestoration,
                            "Restoration",
                            "Heals friendly units and buildings",
                            "resources\greek\static_color\god_powers\restoration_icon.png",
                            120)
                        );

    g_humanT2GodPowers.add(createGodPowerData(
                            cProtoPowerBronze,
                            "Bronze",
                            "Increases the armor of ally units and buildings",
                            "resources\greek\static_color\god_powers\bronze_icon.png",
                            120)
                        );

    g_humanT2GodPowers.add(createGodPowerData(
                            cProtoPowerVanish,
                            "Vanish",
                            "Makes units invisible",
                            "resources\chinese\static_color\god_powers\vanish_icon.png",
                            120)
                        );

    g_humanT2GodPowers.add(createGodPowerData(
                            cProtoPowerForestProtection,
                            "Forest Protection",
                            "Protects a building by rooting nearby enemies in place and healing allies",
                            "chinese\static_color\god_powers\forest_protection_icon.png",
                            120)
                        );

    g_humanT2GodPowers.add(createGodPowerData(
                            cProtoPowerDivineSlash,
                            "Divine Slash",
                            "Damages enemy units and buildings in a line",
                            "resources\japanese\static_color\god_powers\divine_slash_icon.png",
                            120)
                        );

    g_humanT3GodPowers.add(createGodPowerData(
                            cProtoPowerShiftingSands,
                            "Shifting Sands",
                            "Instantly transports all friendly and allied units from target area of 10 to a new target location on the map",
                            "egyptian\static_color\god_powers\shifting_sands_icon.png",
                            180)
                        );

    g_humanT3GodPowers.add(createGodPowerData(
                            cProtoPowerThunderBurst,
                            "Thunder Burst",
                            "Creates expanding shockwaves that damage and throw enemy units within range",
                            "japanese\static_color\god_powers\thunder_burst_icon.png",
                            180)
                        );
    g_humanT3GodPowers.add(createGodPowerData(
                            cProtoPowerCreation,
                            "Creation",
                            "Summons two clay peasants to aid in building",
                            "chinese\static_color\god_powers\creation_icon.png",
                            180)
                        );

    g_humanT4GodPowers.add(createGodPowerData(
                            cProtoPowerFrost,
                            "Frost",
                            "Freezes enemy units",
                            "norse\static_color\god_powers\frost_icon.png",
                            240)
                        );

    g_humanT4GodPowers.add(createGodPowerData(
                            cProtoPowerPurge,
                            "Purge",
                            "Kills units of a type in an area",
                            "aztec\static_color\god_powers\purge_icon.png",
                            240)
                        );

    g_zombieT1GodPowers.add(createGodPowerData(
                            cProtoPowerCarnivora,
                            "Zombie Carnivora",
                            "Summon a Zombie Carnivora which deals moderate crush damage",
                            "resources\atlantean\player_color\units\carnivora_icon.png",
                            60)
                        );

    g_zombieT1GodPowers.add(createGodPowerData(
                            cProtoPowerDeconstruction,
                            "Deconstruction",
                            "Deconstructs enemy walls, buildings and treasure chests",
                            "atlantean\static_color\god_powers\deconstruction_icon.png",
                            60)
                        );

    g_zombieT1GodPowers.add(createGodPowerData(
                            cProtoPowerInfestation,
                            "Zombie Infestation",
                            "Summon a permanent Infested Nest which periodically spawns Large Scorpions",
                            "resources\aztec\static_color\god_powers\infestation_icon.png",
                            60)
                        );

    g_zombieT1GodPowers.add(createGodPowerData(
                            cProtoPowerVision,
                            "Vision",
                            "Reveals the target area for a short period of time",
                            "egyptian\static_color\god_powers\vision_icon.png",
                            60)
                        );

    g_zombieT1GodPowers.add(createGodPowerData(
                            cProtoPowerBloodPact,
                            "Blood Pact",
                            "Target unit gains movement speed, damage and max hitpoints then is sacrificed",
                            "aztec\static_color\god_powers\blood_pact_icon.png",
                            60)
                        );

    g_zombieT2GodPowers.add(createGodPowerData(
                            cProtoPowerDroughtLand,
                            "Drought Land",
                            "Makes enemy buildings and land units vulnerable and prevents building construction",
                            "resources\chinese\static_color\god_powers\drought_land_icon.png",
                            120)
                        );

    g_zombieT2GodPowers.add(createGodPowerData(
                            cProtoPowerAncestors,
                            "Ancestors",
                            "Summons zombies",
                            "resources\egyptian\static_color\god_powers\ancestors_icon.png",
                            120)
                        );

    g_zombieT2GodPowers.add(createGodPowerData(
                            cProtoPowerEclipse,
                            "Eclipse",
                            "Buffs myth units damage, abilities, speed and armor for a duration",
                            "resources\egyptian\static_color\god_powers\eclipse_icon.png",
                            120)
                        );

    g_zombieT2GodPowers.add(createGodPowerData(
                            cProtoPowerMeteorSPC,
                            "Comet",
                            "Rain down a single meteor that does bonus damage to walls",
                            "resources\egyptian\static_color\god_powers\meteor_icon.png",
                            120)
                        );

    g_zombieT3GodPowers.add(createGodPowerData(
                            cProtoPowerSmitingGust,
                            "Smiting Gust",
                            "Blows away units in the chosen direction",
                            "resources\japanese\static_color\god_powers\smiting_gust_icon.png",
                            180)
                        );

    g_zombieT3GodPowers.add(createGodPowerData(
                            cProtoPowerFlamingWeapons,
                            "Feeding Frenzy",
                            "Increases attack of all zombies by 60%",
                            "resources\atlantean\static_color\abilities\battle_frenzy_ability_icon.png",
                            180)
                        );

    g_zombieT3GodPowers.add(createGodPowerData(
                            cProtoPowerWither,
                            "Wither",
                            "Slows enemies and damages buildings and walls",
                            "resources\greek_demeter\static_color\god_powers\wither_icon.png",
                            180)
                        );
}