void setBonusAttackAganistType(int p = -1, int sourceUnitType = -1, int targetUnitType = -1, float delta = 1.0){
    trModifyProtounitActionUnitType(kbProtoUnitGetName(sourceUnitType), "HandAttack", kbUnitTypeGetName(targetUnitType), p, cXSActionProtoEffectDamageBonus, delta, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(sourceUnitType), "RangedAttack", kbUnitTypeGetName(targetUnitType), p, cXSActionProtoEffectDamageBonus, delta, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(sourceUnitType), "FlyingUnitAttack", kbUnitTypeGetName(targetUnitType), p, cXSActionProtoEffectDamageBonus, delta, cXSRelativityAssign);
    trModifyProtounitActionUnitType(kbProtoUnitGetName(sourceUnitType), "LightningAttack", kbUnitTypeGetName(targetUnitType), p, cXSActionProtoEffectDamageBonus, delta, cXSRelativityAssign);
}