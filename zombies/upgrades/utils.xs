void registerRemovalOfRelicMisc(int p = -1){
    g_OnCreationListener.register(p, cUnitTypeRelicMonkey, true, [](int unitId = -1) -> void {});
    g_OnCreationListener.register(p, cUnitTypePegasus, true, [](int unitId = -1) -> void {});
    g_OnCreationListener.register(p, cUnitTypeRelicGoldenLion, true, [](int unitId = -1) -> void {});
}

void setupForCommands(int unitType = -1, int plantType = -1, int p = 0){
    trModifyProtounitUnitType(kbProtoUnitGetName(unitType), kbUnitTypeGetName(plantType), p, cXSPUUnitTypeEffectAddContainType, 1.0, cXSRelativityAssign);
    trModifyProtounitData(kbProtoUnitGetName(unitType), p, cXSProtoEffectMaxContained, 1, cXSRelativityAssign);
}