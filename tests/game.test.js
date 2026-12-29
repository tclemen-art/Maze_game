import assert from 'node:assert/strict';
import { test } from 'node:test';
import { MAX_SIZE } from '../src/config.js';
import { Game, sizeForLevel } from '../src/game.js';

/** A game on a three-cell corridor: start, middle, goal. */
function corridor() {
  const game = new Game();
  const closed = { up: true, right: true, down: true, left: true };
  game.maze = {
    width: 3,
    height: 1,
    cells: [[{ ...closed, right: false }, { ...closed, left: false, right: false }, { ...closed, left: false }]],
  };
  game.goal = { x: 2, y: 0 };
  game.restart();
  return game;
}

test('walls block the player and do not count as moves', () => {
  const game = corridor();
  assert.equal(game.move('up'), false);
  assert.deepEqual(game.player, { x: 0, y: 0 });
  assert.equal(game.moves, 0);
});

test('reaching the goal wins and stops movement', () => {
  const game = corridor();
  game.move('right');
  assert.equal(game.won, false);
  game.move('right');
  assert.equal(game.won, true);
  assert.equal(game.moves, 2);
  assert.equal(game.move('left'), false);
});

test('restart keeps the maze and resets progress', () => {
  const game = corridor();
  const { maze } = game;
  game.move('right');
  game.restart();
  assert.equal(game.maze, maze);
  assert.deepEqual(game.player, { x: 0, y: 0 });
  assert.equal(game.moves, 0);
});

test('levels grow up to the maximum size', () => {
  const game = new Game();
  const firstSize = game.maze.width;
  game.nextLevel();
  assert.equal(game.level, 2);
  assert.ok(game.maze.width > firstSize);
  assert.equal(sizeForLevel(1000), MAX_SIZE);
});
