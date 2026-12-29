// Starts the game and connects the rules, the drawing and the controls.
import { Game } from './game.js';
import { listenForMoves } from './input.js';
import { render } from './renderer.js';

const find = (id) => document.getElementById(id);
const canvas = find('maze');
const winDialog = find('win');
const game = new Game();

function update() {
  render(canvas, game);
  find('level').textContent = game.level;
  find('moves').textContent = game.moves;
}

listenForMoves(canvas, (direction) => {
  if (!game.move(direction)) return;
  update();
  if (game.won) {
    find('result').textContent =
      `You took ${game.moves} moves. The shortest route was ${game.shortestPath}.`;
    winDialog.showModal();
  }
});

find('restart').addEventListener('click', () => {
  game.restart();
  update();
});
find('new-maze').addEventListener('click', () => {
  game.startLevel(game.level);
  update();
});

// Runs for the button and for the Escape key.
winDialog.addEventListener('close', () => {
  game.nextLevel();
  update();
});

new ResizeObserver(update).observe(canvas);
update();
