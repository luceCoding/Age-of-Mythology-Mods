const int MAX_SKILL_TREE_NODES = 128;
const int MAX_COMMANDS_PER_LEVEL = 6;

class SkillTreeNode {
    string m_id = "";
    string m_name = "";
    string m_description = "";
    string m_icon = "";
    string m_resource = "";
    float m_cost = 0.0;
    int m_row = -1;
    int m_col = -1;
    void(int) m_lambda = [](int unitId = -1) -> void {};
    int m_parentNodeId = -1;
    int[] m_childNodeIds = default;
};

SkillTreeNode[] g_skillTreeNodes = default;
int g_skillTreeNodeCount = 0;
int[] g_playerCurrentSkillNode = default;
int[] g_playerVisibleCommands = default;
int[] g_playerSkillCommandPlants = default;
int[] g_playerVisibleSkillNodes = default;
int[] g_playerVisibleCommandCount = default;
int[] g_playerTargetType = default;

void initializeSkillTree() {
    g_skillTreeNodeCount = 0;
    g_skillTreeNodes = new SkillTreeNode(MAX_SKILL_TREE_NODES);
    g_playerCurrentSkillNode = new int(cNumberPlayers+1, -1);
    g_playerVisibleCommands = new int((cNumberPlayers+1) * MAX_COMMANDS_PER_LEVEL, -1);
    g_playerSkillCommandPlants = new int((cNumberPlayers+1) * MAX_COMMANDS_PER_LEVEL, -1);
    g_playerVisibleSkillNodes = new int((cNumberPlayers+1) * MAX_COMMANDS_PER_LEVEL, -1);
    g_playerVisibleCommandCount = new int(cNumberPlayers+1, 0);
    g_playerTargetType = new int(cNumberPlayers+1, -1);
}

int registerSkillTreeNode(string id = "", string name = "", string description = "", string icon = "",
                          string resource = "", float cost = 0.0, int row = -1, int col = -1,
                          void(int) lambda = [](int unitId = -1) -> void {}) {
    if (row < 0 || col < 0) {
        errorLog("Invalid command position for skill tree node " + id);
        return -1;
    }
    if (g_skillTreeNodeCount >= MAX_SKILL_TREE_NODES) {
        errorLog("No free skill tree nodes for " + id);
        return -1;
    }

    int nodeIndex = g_skillTreeNodeCount;
    g_skillTreeNodeCount++;

    SkillTreeNode node;
    node.m_id = id;
    node.m_name = name;
    node.m_description = description;
    node.m_icon = icon;
    node.m_resource = resource;
    node.m_cost = cost;
    node.m_row = row;
    node.m_col = col;
    node.m_lambda = lambda;
    node.m_parentNodeId = -1;
    node.m_childNodeIds = new int(MAX_COMMANDS_PER_LEVEL, -1);

    g_skillTreeNodes[nodeIndex] = node;
    return nodeIndex;
}

void addChildNode(int parentNodeId = -1, int childNodeId = -1) {
    if (parentNodeId < 0 || parentNodeId >= g_skillTreeNodeCount ||
        childNodeId < 0 || childNodeId >= g_skillTreeNodeCount) {
        return;
    }

    SkillTreeNode parent = g_skillTreeNodes[parentNodeId];
    SkillTreeNode child = g_skillTreeNodes[childNodeId];

    for (int i = 0; i < MAX_COMMANDS_PER_LEVEL; i++) {
        if (parent.m_childNodeIds[i] == -1) {
            parent.m_childNodeIds[i] = childNodeId;
            g_skillTreeNodes[parentNodeId] = parent;

            child.m_parentNodeId = parentNodeId;
            g_skillTreeNodes[childNodeId] = child;
            return;
        }
    }
}

int findSkillNodeByPlantType(int p = -1, int plantType = -1) {
    if (p < 1 || p > cNumberPlayers) {
        return -1;
    }
    int commandIndex = p * MAX_COMMANDS_PER_LEVEL;
    for (int i = 0; i < MAX_COMMANDS_PER_LEVEL; i++) {
        if (g_playerVisibleCommands[commandIndex + i] == plantType) {
            return g_playerVisibleSkillNodes[commandIndex + i];
        }
    }
    return -1;
}

void clearSkillCommands(int p = -1, int targetType = -1) {
    if (p < 1 || p > cNumberPlayers || targetType == -1) {
        return;
    }

    int commandIndex = p * MAX_COMMANDS_PER_LEVEL;
    string targetTypeName = kbProtoUnitGetName(targetType);

    for (int i = 0; i < MAX_COMMANDS_PER_LEVEL; i++) {
        int plantType = g_playerVisibleCommands[commandIndex + i];
        if (plantType != -1) {
            string plantName = kbProtoUnitGetName(plantType);
            trProtounitRemoveTrain(targetTypeName, p, plantName);
        }
        g_playerVisibleCommands[commandIndex + i] = -1;
        g_playerVisibleSkillNodes[commandIndex + i] = -1;
    }

    g_playerVisibleCommandCount[p] = 0;
}

void displaySkillCommands(int p = -1, int nodeId = -1, int targetType = -1) {
    if (nodeId < 0 || nodeId >= g_skillTreeNodeCount) {
        return;
    }

    SkillTreeNode node = g_skillTreeNodes[nodeId];

    int commandCount = 0;
    int commandIndex = p * MAX_COMMANDS_PER_LEVEL;

    for (int i = 0; i < MAX_COMMANDS_PER_LEVEL; i++) {
        int childNodeId = node.m_childNodeIds[i];
        if (childNodeId == -1) {
            break;
        }

        SkillTreeNode child = g_skillTreeNodes[childNodeId];
        int plantType = createSkillCommand(p, childNodeId, targetType, child.m_row, child.m_col, i);
        if (plantType != -1) {
            g_playerVisibleCommands[commandIndex + i] = plantType;
            g_playerVisibleSkillNodes[commandIndex + i] = childNodeId;
            commandCount++;
        }
    }

    g_playerVisibleCommandCount[p] = commandCount;
}

int createSkillCommand(int p = -1, int nodeId = -1, int targetType = -1,
                       int row = 0, int col = 0, int slot = 0) {
    if (nodeId < 0 || nodeId >= g_skillTreeNodeCount) {
        return -1;
    }

    SkillTreeNode node = g_skillTreeNodes[nodeId];
    int commandIndex = p * MAX_COMMANDS_PER_LEVEL + slot;
    int plantType = g_playerSkillCommandPlants[commandIndex];
    if (plantType != -1) {
        configureCommand(p, targetType, plantType, row, col, node.m_cost, node.m_resource,
                         node.m_name, node.m_description, node.m_icon);
        g_PlantAllocator.setTarget(p, plantType, targetType);
        return plantType;
    }

    plantType = addCommand(p, targetType, row, col, node.m_cost, 0.01, node.m_resource,
        node.m_name, node.m_description, node.m_icon,
        [](int unitId = -1) -> void {
            int p = kbUnitGetPlayerID(unitId);
            int plantProtoId = kbUnitGetProtoUnitID(unitId);
            int nodeId = findSkillNodeByPlantType(p, plantProtoId);

            if (nodeId == -1) {
                errorLog("No visible skill tree command for player " + p);
                return;
            }

            SkillTreeNode node = g_skillTreeNodes[nodeId];
            int targetType = g_playerTargetType[p];

            g_playerCurrentSkillNode[p] = nodeId;
            selectSingle(unitId);

            void(int) event = node.m_lambda;
            event(unitId);

            clearSkillCommands(p, targetType);
            displaySkillCommands(p, nodeId, g_playerTargetType[p]);
        }
    );

    if (plantType != -1) {
        g_playerSkillCommandPlants[commandIndex] = plantType;
    }

    return plantType;
}

void initializeSkillTreeForPlayer(int p = -1, int rootNodeId = -1, int targetType = -1) {
    if (p < 1 || p > cNumberPlayers) return;
    if (rootNodeId < 0 || rootNodeId >= g_skillTreeNodeCount) return;
    if (targetType == -1) return;

    g_playerCurrentSkillNode[p] = rootNodeId;
    g_playerTargetType[p] = targetType;

    displaySkillCommands(p, rootNodeId, targetType);
}

int getPlayerCurrentSkillNode(int p = -1) {
    if (p < 1 || p > cNumberPlayers) return -1;
    return g_playerCurrentSkillNode[p];
}

SkillTreeNode getSkillTreeNode(int nodeId = -1) {
    if (nodeId < 0 || nodeId >= g_skillTreeNodeCount) {
        SkillTreeNode empty;
        return empty;
    }
    return g_skillTreeNodes[nodeId];
}
