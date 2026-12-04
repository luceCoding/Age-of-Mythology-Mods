const int SOUND_NORMAL = 0;
const int SOUND_SET = 1;
const int SOUND_DIALOG = 2;
const int SOUND_FN = 3;

void playSound(string sound = "", int soundType = SOUND_NORMAL){
    switch(soundType){
        case SOUND_NORMAL: {trSoundPlayPaused(sound); break;}
        case SOUND_SET: {trSoundsetPlay(sound); break;}
        case SOUND_DIALOG: {trSoundPlayDialogue(0, "", "", "", sound); break;}
        case SOUND_FN: {trSoundPlayFN(sound, -1, "", ""); break;}
    }
}

void playSoundForPlayer(int p = 0, string sound = "", int soundType = SOUND_NORMAL){
    if (p < 0 || p > cNumberPlayers) {
        return;
    }
    if(p == trCurrentPlayer()){
        playSound(sound, soundType);
    }
}

void playUnitSound(int unitId = -1, string sound = "", int soundType = SOUND_NORMAL){
    if (unitId < 0) {
        return;
    }
    int selection = trSelectionGetUnitID(0);
    selectSingle(unitId);
        if(trUnitVisibleToPlayer()){
            playSound(sound, soundType);
        }
    if (selection >= 0) {
        selectSingle(selection);
    }
}