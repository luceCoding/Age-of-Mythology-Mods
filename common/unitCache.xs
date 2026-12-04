void setUpUnitCache(int protoUnitID = -1, int p = 0, int resourceID = cResourceFavor){
    if (protoUnitID < 0 || p < 0 || p > cNumberPlayers) {
        return;
    }
    trModifyProtounitResource(kbProtoUnitGetName(protoUnitID), kbGetResourceName(resourceID), p, cXSPUResourceEffectCarryCapacity, cMaxInt, cXSRelativityAssign);
}

void setUnitCacheValue(int unitID = -1, float value = 0, int resourceID = cResourceFavor){
    if (unitID < 0) {
        return;
    }
    selectSingle(unitID);
    trUnitModifyResourceInventory(resourceID, value, cXSRelativityAssign);
}

float getUnitCacheValue(int unitID = -1, int resourceID = cResourceFavor){
    if (unitID < 0) {
        return 0.0;
    }
    return kbUnitGetResourceAmount(unitID, resourceID);
}