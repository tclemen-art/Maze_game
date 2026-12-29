import assert from 'node:assert/strict';
import { test } from 'node:test';
import { canMove, createMaze, DIRECTIONS, findFarthest } from '../src/maze.js';

test('every cell can be reached', () => {
  for (const [width, height] of [[1, 1], [2, 2], [8, 8], [12, 5], [30, 30]]) {
    const maze = createMaze(width, height);
    assert.equal(findFarthest(maze, { x: 0, y: 0 }).reached, width * height);
  }
});

test('walls match on both sides and the outer edge is closed', () => {
  const maze = createMaze(10, 10);
  let openings = 0;
  for (let y = 0; y < 10; y++) {
    for (let x = 0; x < 10; x++) {
      for (const [name, { dx, dy, opposite }] of Object.entries(DIRECTIONS)) {
        if (!canMove(maze, { x, y }, name)) continue;
        openings += 1;
        assert.ok(maze.cells[y + dy]?.[x + dx], 'opening leads outside the maze');
        assert.ok(canMove(maze, { x: x + dx, y: y + dy }, opposite));
      }
    }
  }
  // A maze without loops has one opening fewer than it has cells.
  assert.equal(openings / 2, 99);
});
