const int configMapTileX = 159;
const int configMapTileZ = 159;
const int configMapBaseHeight = 4;

//// common/nottud.xs
//// common/schedulers.xs
//// common/collections/hashMap.xs
//// common/collections/hashSet.xs

void generate()
{
    // common/shuffle.xs

    // zombies/upgrades/godPowerData.xs
    // zombies/upgrades/trainableUnitData.xs
    // common/math.xs
    // zombies/globals.xs
    // zombies/mutables.xs
    // zombies/players/teams.xs

    // common/utils.xs
    // common/logs.xs
    // common/uuid.xs
    // common/strings.xs
    // common/sound.xs
    // common/kbQueries.xs
    // common/proto/proto.xs
    // common/balance/balanceMath.xs

    createTypedScheduler("highFreqScheduler", buildStringTypeArray(), 25, 32);
    defineHashMapDefinition("int", "int", "cMinInt", "cMinInt");
    // common/listeners/onCreationListener.xs

    // common/commands/plantAllocator.xs
    // common/commands/commands.xs

    createTypedScheduler("midFreqSchedulerWithInt", buildStringTypeArray("Int"), 250, 512);

    createTypedScheduler("lowFreqScheduler", buildStringTypeArray(), 1000, 256);
    createTypedScheduler("lowFreqSchedulerWithIntInt", buildStringTypeArray("Int", "Int"), 1000, 256);

    rmTriggerAddScriptLine("class IntUnitDeletionTracker {");
        rmTriggerAddScriptLine("int[] controlUnits = default;");
        rmTriggerAddScriptLine("int[] units = default;");
    rmTriggerAddScriptLine("};");
    createTypedScheduler("highFreqSchedulerWithIntUnitDeletionTracker", buildStringTypeArray("IntUnitDeletionTracker"), 25, 2);

    // common/ui/ui1.xs
    createTypedScheduler("highFreqSchedulerWithParameters", buildStringTypeArray("Parameters"), 25, 2);
    //// common/ui/ui2.xs
    // common/ui/ui3.xs
    // common/ui/ui4.xs

    // zombies/upgrades/utils.xs
    // zombies/proto/utils.xs

    // common/pickups/pickupManager.xs

    // zombies/mapGen/sockets.xs
    // zombies/mapGen/tile.xs
    // zombies/mapGen/room.xs
    // zombies/mapGen/map.xs
    // zombies/mapGen/waveFunctionCollapse.xs
    // zombies/mapGen/bsp.xs
    // zombies/mapGen/tiles/dungeonDefaultTile.xs
    // zombies/mapGen/tiles/tombTiles.xs
    // zombies/mapGen/tiles/vaultTile.xs
    // zombies/mapGen/tiles/obsidianTile.xs
    // zombies/mapGen/tiles/swampTile.xs
    // zombies/mapGen/tileFactory.xs
    // zombies/mapGen/dungeon.xs

    // zombies/director/buildingTracker.xs
    // zombies/director/director.xs

    // zombies/skills/skills.xs

    // common/commands/skillTreeFactory.xs

    // zombies/upgrades/heros.xs
    // zombies/players/humans.xs
    // zombies/players/zombies.xs
    // zombies/players/balance.xs
    // zombies/vote/vote.xs
    // zombies/dayCycle/dayAndNightCycles.xs

    rmSetProgress(0.0);

    rmSetMapSize(configMapTileX, configMapTileZ);
    rmInitializeLand(cTerrainHadesRoad2, configMapBaseHeight);

    // zombies/proto/pickups.xs
    // zombies/proto/protoUnits.xs
    // zombies/proto/interactables.xs
    // zombies/upgrades/upgrades.xs
    // zombies/triggers.xs

    rmSetProgress(1.0);
}