void selectSingle(int unitId = -1){
    trUnitSelectClear();
    if (unitId < 0) {
        return;
    }
    trUnitSelectByID(unitId);
}