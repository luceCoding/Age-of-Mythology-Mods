# Age-of-Mythology-Mods
Mod for Age of Mythology

Example xs_tool.py commands:
```
python .\tools\xs_tool.py "C:\Users\joelu\Documents\github\Age-of-Mythology-Mods" --template "dota\template.xs" -o "C:\Users\joelu\games\age of mythology retold\76561198051702281\random_maps\output.xs"
```

Optional Requirements:
- Install the vscode extension vscodeextensionretail.7z from your AoM Steam folder.

XS quirks:
- Keep lines under roughly 200 characters when compiling the final .xs output. .xs does not like quotes spanning multiple lines.
- Not found errors are caused by variables and methods being initalized sequentially, from top to bottom.
- Seems that instantiating a class inside another class does not persist the same class. 
- If you want a float make sure all values when applying operations on it have a decimal in place. Having a (float / int) will result in a non-float value.
- Accessing an array via myArray[0].foo() will error out. You must make a variable first before you can call foo().
- Every time you make access a variable it will make a copy. Its actually a detriment to performance if your class is too big. It is better to keep classes small or use no classes access to avoid too many large copies.
- Use mutable methods as placeholders to deal with the lack of abstract classes.
- Can't use ref int as a parameter to access an array.
- Class instance bug, same object is created when used within an array. Workaround this by making a function that creates/returns a new instance of said class.
- When accessing an array and manipulating it. You must set the object back into the array else you will get out of sync errors.
- Avoid using strings at all costs. Low end PCs cannot handle too many strings, especially since XS copies everything. Instead use the cTypes from MythTRConstants.txt which is compiled at run-time when you first start AoM. This is located in your AoM games folder.
- Do as little polling as you can. If you want to know if a unit has died. The best technique is to set spawn replacement data for that unit to spawn another unit upon death. Then use the OnCreationListener to check if said unit has spawned to perform action. On top of that, query the kbStats of a player to check if the death count has increased since the last cache as another way to avoid unnecessary polling. Third option is to use the Hashed Timed Wheel scheduler and set the ms timer to something other than 1ms. This will avoid always polling every frame and instead poll every couple of frames if you must have that much fidelity.
- There seems to be max number of parameters a method/function can have.

### Dungeon room types

BSP rooms choose a room type independently. Each `RoomType` in
`zombies/mapGen/room.xs` stores the relative selection weight, minimum and
maximum number of rooms, and the set of `Tile` patterns used to generate that
room. The room types are initialized in `initializeDungeonRoomTypes` in
`zombies/mapGen/tileFactory.xs`; adding another type means adding its tile-file
include and registering it in that function. Tile weights still control the
frequency of individual tiles within a room. Each room type must start with a
fully passable tile at index 0, which is used for the room center and spawn
area.

Set a room type's `minimumTreeDepth` in its `createDungeonRoomType` entry to
make it eligible only at that depth or deeper in the tomb-rooted hallway tree.
The default is `0`. Guaranteed minimum room counts are assigned to eligible
rooms first; generation fails if those counts cannot be satisfied.

The runtime `DungeonRoom` graph records hallway connections by BSP room index.
The tomb room is the root: use `getDungeonRootRoomIndex` to find it,
`getDungeonRoomTypeIndex` to identify a room's type,
`getDungeonRoomConnectedRoomIndices` for direct neighbors, and
`getDungeonRoomParentIndex` / `getDungeonRoomTreeDepth` for the
rooted parent tree and room depth. After map placement,
`getDungeonRoomUnitIds` returns the created unit IDs associated with a room,
including its tiles and BSP walls.

After the BSP regions are partitioned, `highFreqScheduler` carves one room
every 500 ms. Once hallways are connected, it generates and places one room's
tile layout and walls per tick. Player initialization waits until all rooms
have been placed.

Room connections follow the BSP split tree: each internal partition connects
the closest eligible rooms in its two child subtrees, yielding one spanning
tree link per split. Candidate routes are checked at the maximum corridor
width; routes that cross a third room are rejected, and the alternate L-turn
is tried before selecting another pair. This avoids the extra global shortcut
hallways used by the previous connector.
`cBSPMaxHallwaysPerRoom` in `zombies/mapGen/bsp.xs` caps each room at four
hallway connections by default. The limit can also be passed as the third
argument to `beginBSPMapGeneration` or `generateBSPMap`; if the limit prevents
a required split connection, generation fails rather than leaving rooms
disconnected.

Hallway cells that cross into a BSP room are labeled as entrance sockets in
the shared map and reserved from tile placement. The WFC adapter forces the
fully passable open tile over any tile region containing an entrance socket,
so room tiles cannot close the hallway mouth.

Each BSP hallway receives one gate at a random traversable point along its
route. Corridors up to 3 cells wide use `cDefaultcUnitTypeGate`; wider
corridors use `cDefaultcUnitTypeGate2`. Gate rotation follows the corridor
segment so it spans the passage. Gate placement waits until all room walls
have been materialized, and only uses positions with an existing
`cDefaultcUnitTypeWall` at both ends of the gate. If no such position exists,
that hallway is left without a gate. Even-width gates are offset half a cell
to center them across the passage.

The BSP and WFC output is stored in the shared `Map` class in
`zombies/mapGen/map.xs`. Its cells hold unit types, heading rotations, owners,
passability, heights, reservation flags, integer metadata, and optional
per-unit position offsets; generation algorithms write to this representation
and `Map.placeRegion` / `Map.placeAll` materialize units. BSP and WFC use their
own internal representations while remaining independent of engine unit
creation.

Nottud's UI Notes:
- Need looping trigger calling system.process().
- initialiseUiSystem() as the very first trigger.
- Make sure to save the system back into the uiSystemArray.