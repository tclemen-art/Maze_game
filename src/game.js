// The rules: levels, movement and winning. Nothing here touches the screen.
import { FIRST_LEVEL_SIZE, MAX_SIZE, SIZE_GROWTH } from './config.js';
import { canMove, createMaze, DIRECTIONS, findFarthest } from './maze.js';

export function sizeForLevel(level) {
  return Math.min(FIRST_LEVEL_SIZE + (level - 1) * SIZE_GROWTH, MAX_SIZE);
}

export class Game {
  constructor({ random = Math.random } = {}) {
    this.random = random;
    this.startLevel(1);
  }

  startLevel(level) {
    const size = sizeForLevel(level);
    this.level = level;
    this.maze = createMaze(size, size, this.random);
    const { x, y, distance } = findFarthest(this.maze, { x: 0, y: 0 });
    this.goal = { x, y };
    this.shortestPath = distance;
    this.restart();
  }

  /** Same maze, back to the start. */
  restart() {
    this.player = { x: 0, y: 0 };
    this.trail = [{ x: 0, y: 0 }];
    this.moves = 0;
    this.won = false;
  }

  nextLevel() {
    this.startLevel(this.level + 1);
  }

  /** Returns true if the player moved. */
  move(direction) {
    if (this.won || !canMove(this.maze, this.player, direction)) return false;
    const { dx, dy } = DIRECTIONS[direction];
    this.player = { x: this.player.x + dx, y: this.player.y + dy };
    this.trail.push(this.player);
    this.moves += 1;
    this.won = this.player.x === this.goal.x && this.player.y === this.goal.y;
    return true;
  }
}
