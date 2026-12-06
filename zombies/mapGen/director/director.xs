class Director {
    // --- Configurable Tuning Parameters ---
    float m_alphaSensitivity    = 0.4;
    float m_exponentK           = 0.70;
    float m_targetDestruction   = 0.2;
    
    // Configurable Daily Multiplier Clamps
    float m_minDailyFactor      = 1.0;  // Max daily nerf
    float m_maxDailyFactor      = 1.5;  // Max daily buff

    float m_lastDailyFactor     = 1.00;  // Calculated relative factor for the upcoming night

    void initialize(float alphaSensitivity = 0.4, float exponentK = 0.70, float targetDestruction = 0.2, float minDailyFactor = 1.0, float maxDailyFactor = 1.5) {
        m_alphaSensitivity = alphaSensitivity;
        m_exponentK = exponentK;
        m_targetDestruction = targetDestruction;
        m_minDailyFactor = minDailyFactor;
        m_maxDailyFactor = maxDailyFactor;
    }

    int getTotalHumanBuildingsCreatedThisRotation() {
        int total = 0;
        for (int p = 1; p < cNumberPlayers; p++) {
            if (g_finalTeams[p] == 2) continue;
            total = total + g_towerTracker.getRotationCreatedPlayerBuildingCount(p);
        }
        return total;
    }

    int getTotalHumanBuildingsAliveThisRotation() {
        int total = 0;
        for (int p = 1; p < cNumberPlayers; p++) {
            if (g_finalTeams[p] == 2) continue;
            total = total + g_towerTracker.getRotationAlivePlayerBuildingCount(p);
        }
        return total;
    }

    void startBuildingRotation() {
        g_towerTracker.startNewRotation();
    }

    int getHumanPlayerCount() {
        int count = 0;
        for (int p = 1; p < cNumberPlayers; p++) {
            if (g_finalTeams[p] == 1 && kbPlayerIsHuman(p) && trPlayerIsDefeatedOrResigned(p) == false) {
                count = count + 1;
            }
        }
        if (count <= 0) return 1;
        return count;
    }

    int getZombiePlayerCount() {
        int count = 0;
        for (int p = 1; p < cNumberPlayers; p++) {
            if (g_finalTeams[p] == 2 && kbPlayerIsHuman(p) && trPlayerIsDefeatedOrResigned(p) == false) {
                count = count + 1;
            }
        }
        if (count <= 0) return 1;
        return count;
    }

    float getTeamSizeScale(int myTeamSize = 1, int opposingTeamSize = 1) {
        return getGenericTeamScale(myTeamSize, opposingTeamSize, m_exponentK, 1.0, cNumberPlayers);
    }

    // Evaluated at nightfall using buildings created during the preceding night and day.
    float processEndOfDay() {
        int createdCount = getTotalHumanBuildingsCreatedThisRotation();
        int aliveCount = getTotalHumanBuildingsAliveThisRotation();

        if (createdCount <= 0) {
            m_lastDailyFactor = 1.0;
            g_towerTracker.startNewRotation();
            return m_lastDailyFactor;
        }

        int destroyedCount = createdCount - aliveCount;
        float actualDestruction = (1.0 * destroyedCount) / (1.0 * createdCount);
        float delta = m_targetDestruction - actualDestruction;

        // Raw factor calculation
        float rawFactor = 1.0 + (m_alphaSensitivity * delta);

        // Clamp daily factor
        if (rawFactor < m_minDailyFactor) rawFactor = m_minDailyFactor;
        if (rawFactor > m_maxDailyFactor) rawFactor = m_maxDailyFactor;

        m_lastDailyFactor = rawFactor;

        g_towerTracker.startNewRotation();

        return m_lastDailyFactor;
    }

    // Returns the relative float multiplier (e.g., 1.10 for +10% HP)
    float getDailyHealthFactor() {
        return m_lastDailyFactor;
    }

    // Baseline Asymmetry Scale for new spawns or income
    float getZombieAsymmetryScale() {
        int zombies = getZombiePlayerCount();
        int humans = getHumanPlayerCount();
        return getTeamSizeScale(zombies, humans);
    }
};

Director g_director;