# Maze Game

A memory maze for little children, made with Godot. They look at a maze from above and
remember the way to the star. Then the walls grow, the camera swoops down inside, and they
have to find the way out in 3D.

There is also an earlier browser version, which is a plain 2D maze without the memory part.

## The Godot game

**How to play**

1. Choose a character: a bear, a bunny, a cat or one of three children.
2. Look at the map. The red arrow shows which way the character is looking.
3. Press the green button to go inside.
4. Walk with the big arrow buttons or the arrow keys, through the rainbow to the star.

| Key | What it does |
| --- | --- |
| Up or W | Walk |
| Left, Right or A, D | Turn |
| Down or S | Turn around |
| M | Look at the map again |
| Space or Enter | Go, or next maze |

At the end the child always gets one to three stars. No wrong turns earns three stars and
fireworks, one or two wrong turns earn two stars. Bumping into a hedge or looking at the map
again never counts as a mistake. All stars are collected next to the level number.

The character is on the map and cheers at the castle. The orange button on the map screen goes
back to choose another one.

The game remembers the level, the stars and the character, on this device only. To start over at level 1 without stars, a grown-up can hold
the level number on the map screen for three seconds.

There is no timer and no way to lose. The mushroom, ball, snowman, flower and present are on
the map and in the maze, to help children remember. The first two levels show footprints.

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
| `godot/scripts/config.gd` | Maze sizes, speeds, hints and colors: start here to tweak the game |
| `godot/scripts/maze.gd` | Builds random mazes |
| `godot/scripts/game.gd` | Rules: levels, turning, walking, getting out |
| `godot/scripts/maze_world.gd` | Builds the 3D maze, which is also the map |
| `godot/scripts/shapes.gd` | Makes the star, rainbow and other objects |
| `godot/scripts/characters.gd` | The bear, bunny, cat and children |
| `godot/scripts/character_card.gd` | A card on the choosing screen |
| `godot/scripts/scenery.gd` | The world behind the exit: castle, hills, balloons, bunnies |
| `godot/scripts/star_icon.gd`, `fireworks.gd` | The reward at the end |
| `godot/scripts/icon_button.gd` | The big picture buttons |
| `godot/scripts/sounds.gd` | Makes the sounds |
| `godot/scripts/progress.gd` | Remembers the level, stars and character |
| `godot/icon/` | App icons |
| `godot/export_presets.cfg` | Android settings |
| `godot/scripts/main.gd` | Controls and camera, and connects everything |
| `godot/tests/` | Tests for the mazes and rules |

## Put the browser version online

On GitHub, open **Settings > Pages**, choose **Deploy from a branch**, then pick `main` and `/ (root)`.
