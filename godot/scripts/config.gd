extends RefCounted
## Every setting you are likely to tweak lives here.

# Mazes start at 3 x 3 squares and grow by one square every few levels.
const FIRST_LEVEL_SIZE := 3
const LEVELS_PER_SIZE := 2
const MAX_SIZE := 7

# Up to this level, footprints on the map show the way to the star.
const LAST_LEVEL_WITH_FOOTPRINTS := 2

# A mistake is a wrong turn. No mistakes earns 3 stars, up to this many earns 2, more earns 1.
# Bumping into a hedge or looking at the map again is never a mistake.
const MISTAKES_FOR_TWO_STARS := 2

# Set to false to stop children from looking at the map again.
const CAN_LOOK_AGAIN := true

# Seconds. Bigger numbers are slower and calmer.
const STEP_TIME := 0.45
const TURN_TIME := 0.4
const SWOOP_TIME := 2.6

const GRASS_COLOR := Color("a9d977")
const HEDGE_COLOR := Color("2f8f4e")
const FLOOR_COLORS: Array[Color] = [Color("fbe8bd"), Color("f3d79c")]
const FOOTPRINT_COLOR := Color("ee4f2c")
const STAR_COLOR := Color("ffc21a")
const RAINBOW: Array[Color] = [
	Color("e8433f"), Color("ff9633"), Color("ffd93b"), Color("4fbf5b"), Color("3f8fe0"), Color("8f5bd0"),
]
