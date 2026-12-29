extends RefCounted
## Every setting you are likely to tweak lives here.

# The maze starts small and grows each level until it reaches the maximum.
const FIRST_LEVEL_SIZE := 8
const SIZE_GROWTH := 2
const MAX_SIZE := 30

const FLOOR_COLOR := Color("f4efe2")
const WALL_COLOR := Color("1f3d36")
const TRAIL_COLOR := Color("cfdcc4")
const PLAYER_COLOR := Color("d9482b")
const GOAL_COLOR := Color("e2a21b")
