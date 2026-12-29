# Maze Game

A memory maze for little children, made with Godot. They look at a maze from above and
remember the way to the star. Then the walls grow, the camera swoops down inside, and they
have to find the way out in 3D.

There is also an earlier browser version, which is a plain 2D maze without the memory part.

## The Godot game

**How to play**

1. Choose an age: 3–4, 5–6 or 7+. This sets how big the mazes are.
2. Choose an animal: bear, bunny, cat, dog, panda or penguin.
3. Look at the map and remember the way to the star.
4. Press the green button to go inside. The camera follows the animal.
5. Hold an arrow on the round pad, or an arrow key, to walk. Let go to stop. Walk through the
   rainbow to the star.

| Key | What it does |
| --- | --- |
| Arrow keys or W, A, S, D | Hold to walk that way |
| M | Look at the map again |
| Space or Enter | Go, or next maze |

| Age | First maze | Biggest maze | Footprints on the map |
| --- | --- | --- | --- |
| 3–4 | 3 x 3 | 5 x 5 | Levels 1 to 6 |
| 5–6 | 4 x 4 | 6 x 6 | Levels 1 and 2 |
| 7+ | 5 x 5 | 8 x 8 | None |

The camera stays close behind the animal and turns with it. Left on the pad always means left
on the screen. The animal finds its way around corners by itself, so children don't have to aim.

There is no timer and no way to lose. A mushroom, a ball, a snowman, a flower and a present are
on the map and in the maze, to help children remember. Hedges that would hide the animal sink
down. Colors, sounds and movement are soft on purpose, so children are not overstimulated.

At the end the child always gets one to three stars. No wrong turns earns three stars, one or
two wrong turns earn two. Walking against a hedge or looking at the map again never counts as a
mistake. All stars are collected next to the level number.

The round button at the top left goes back to choose another animal, and from there another age.
The game remembers the age, the animal, the stars and one level for each age, on this device only.

The gear at the top right opens a menu for grown-ups, and so does the back button on Android or
the Escape key. It can close the game, or erase everything and start over. Starting over has to
be held for two seconds, so a child doesn't do it by accident.

**How to run it**

You need [Godot](https://godotengine.org/download) 4.8 or newer (the standard version, not .NET).

1. Open Godot and click **Import**.
2. Choose `project.godot` inside this repo's `godot` folder.
3. Press **F5** to play.

To run the Godot tests:

```
godot --headless --path godot --script res://tests/run_tests.gd
```

## Android

The project has two export presets, under **Project > Export** in Godot:

- **Android test** makes an APK to install on your own phone or tablet.
- **Google Play** makes the AAB file the store asks for. It needs **Project > Install Android
  Build Template** first, and your own release signing key.

Godot offers to download the Android tools it needs the first time. Keep a safe backup of your
release signing key and never commit it: this repository is public.

## Run it in a browser

You need [Node.js](https://nodejs.org) 20 or newer. There is nothing else to install.

```
npm start
```

Then open http://localhost:3000. Opening `index.html` by double-clicking won't work,
because browsers block JavaScript modules in pages opened that way.

Run the tests with `npm test`. GitHub also runs them on every push to `main` and every pull request.

## Where things are

### Browser version

| File | What it does |
| --- | --- |
| `index.html` | The page |
| `styles/main.css` | How the page looks |
| `src/config.js` | Maze sizes and colors: start here to tweak the game |
| `src/maze.js` | Builds random mazes |
| `src/game.js` | Rules: levels, movement, winning |
| `src/renderer.js` | Draws the maze |
| `src/input.js` | Keyboard and swipe controls |
| `src/main.js` | Connects everything |
| `tests/` | Tests for the mazes and rules |
| `scripts/serve.js` | Local web server |

### Godot version

| File | What it does |
| --- | --- |
| `godot/main.tscn` | The screen layout: open this in the Godot editor |
| `godot/theme.tres` | Text and panel styles |
| `godot/scripts/config.gd` | Ages, maze sizes, speeds and colors: start here to tweak the game |
| `godot/scripts/maze.gd` | Builds random mazes |
| `godot/scripts/game.gd` | Rules: levels, walking, stars, getting out |
| `godot/scripts/maze_world.gd` | Builds the 3D maze, which is also the map |
| `godot/scripts/shapes.gd` | Makes the star, rainbow and other objects |
| `godot/scripts/animal.gd` | The animals and how they walk |
| `godot/scripts/animal_card.gd` | A card on the choosing screens |
| `godot/scripts/scenery.gd` | The world behind the exit: castle, hills, trees |
| `godot/scripts/star_icon.gd` | The stars at the end |
| `godot/scripts/direction_pad.gd` | The round pad for walking |
| `godot/scripts/menu.gd`, `hold_button.gd` | The menu for grown-ups |
| `godot/scripts/icon_button.gd` | The big picture buttons |
| `godot/scripts/sounds.gd` | Makes the sounds |
| `godot/scripts/progress.gd` | Remembers the age, animal, levels and stars |
| `godot/icon/` | App icons |
| `godot/export_presets.cfg` | Android settings |
| `godot/scripts/main.gd` | Controls and camera, and connects everything |
| `godot/tests/` | Tests for the mazes and rules |

## Put the browser version online

On GitHub, open **Settings > Pages**, choose **Deploy from a branch**, then pick `main` and `/ (root)`.
