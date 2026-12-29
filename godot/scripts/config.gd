extends RefCounted
## Every setting you are likely to tweak lives here.

# One entry for each age card on the first screen.
#   first_size:        the first maze is this many squares wide and high
#   levels_per_size:   the maze grows by one square after this many levels
#   max_size:          the maze stops growing here
#   footprint_levels:  up to this level, footprints on the map show the way
const AGE_GROUPS: Array[Dictionary] = [
	{"name": "3–4", "first_size": 3, "levels_per_size": 4, "max_size": 5, "footprint_levels": 6},
	{"name": "5–6", "first_size": 4, "levels_per_size": 3, "max_size": 6, "footprint_levels": 2},
	{"name": "7+", "first_size": 5, "levels_per_size": 2, "max_size": 8, "footprint_levels": 0},
]

# A mistake is a wrong turn. No mistakes earns 3 stars, up to this many earns 2, more earns 1.
# Walking against a hedge or looking at the map again is never a mistake.
const MISTAKES_FOR_TWO_STARS := 2

# Set to false to stop children from looking at the map again.
const CAN_LOOK_AGAIN := true

# Seconds. Bigger numbers are slower and calmer.
const SWOOP_TIME := 2.8

# How many squares the animal walks in a second.
const WALK_SPEED := 1.25

# Soft colors on purpose, so that young children are not overstimulated.
const GRASS_COLOR := Color("aebf92")
const HEDGE_COLOR := Color("5d8a66")
const FLOOR_COLORS: Array[Color] = [Color("e4dac3"), Color("d6c9ab")]
const FOOTPRINT_COLOR := Color("bd6f52")
const STAR_COLOR := Color("e3b34a")
const RAINBOW: Array[Color] = [Color("cf8f88"), Color("d9b088"), Color("dccb95"), Color("9dbb9f"), Color("8fabc2")]
