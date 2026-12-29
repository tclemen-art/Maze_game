# Maze Game

A maze game that runs in a browser or in Godot. Each level is a new random maze, a little bigger than the last.
Move the red dot to the gold square with the arrow keys, WASD, or by swiping.

## Run it in a browser

You need [Node.js](https://nodejs.org) 20 or newer. There is nothing else to install.

```
npm start
```

Then open http://localhost:3000. Opening `index.html` by double-clicking won't work,
because browsers block JavaScript modules in pages opened that way.

Run the tests with `npm test`. GitHub also runs them on every push to `main` and every pull request.

## Run it in Godot

You need [Godot](https://godotengine.org/download) 4.8 or newer (the standard version, not .NET).

1. Open Godot and click **Import**.
2. Choose `project.godot` inside this repo's `godot` folder.
3. Press **F5** to play.

To run the Godot tests:

```
godot --headless --path godot --script res://tests/run_tests.gd
```

The two versions share the same rules but not the same code, so a change to one
has to be made in the other too.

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
| `godot/theme.tres` | Button, text and panel styles |
| `godot/scripts/config.gd` | Maze sizes and colors: start here to tweak the game |
| `godot/scripts/maze.gd` | Builds random mazes |
| `godot/scripts/game.gd` | Rules: levels, movement, winning |
| `godot/scripts/maze_view.gd` | Draws the maze |
| `godot/scripts/main.gd` | Controls, and connects everything |
| `godot/tests/` | Tests for the mazes and rules |

## Put the browser version online

On GitHub, open **Settings > Pages**, choose **Deploy from a branch**, then pick `main` and `/ (root)`.
