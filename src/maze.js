// Builds mazes. Nothing here touches the screen, so it is easy to test.

export const DIRECTIONS = {
  up: { dx: 0, dy: -1, opposite: 'down' },
  right: { dx: 1, dy: 0, opposite: 'left' },
  down: { dx: 0, dy: 1, opposite: 'up' },
  left: { dx: -1, dy: 0, opposite: 'right' },
};

/**
 * Creates a maze in which every cell can be reached by exactly one route.
 * `random` returns a number from 0 up to 1; pass your own for repeatable mazes.
 */
export function createMaze(width, height, random = Math.random) {
  const cells = Array.from({ length: height }, () =>
    Array.from({ length: width }, () => ({ up: true, right: true, down: true, left: true })),
  );
  const visited = new Set([0]);
  const path = [{ x: 0, y: 0 }];

  // Carve into a random unvisited neighbor; at a dead end, step back.
  while (path.length > 0) {
    const { x, y } = path[path.length - 1];
    const options = Object.entries(DIRECTIONS).filter(([, { dx, dy }]) => {
      const nx = x + dx;
      const ny = y + dy;
      return nx >= 0 && ny >= 0 && nx < width && ny < height && !visited.has(ny * width + nx);
    });

    if (options.length === 0) {
      path.pop();
      continue;
    }

    const [name, { dx, dy, opposite }] = options[Math.floor(random() * options.length)];
    const next = { x: x + dx, y: y + dy };
    cells[y][x][name] = false;
    cells[next.y][next.x][opposite] = false;
    visited.add(next.y * width + next.x);
    path.push(next);
  }

  return { width, height, cells };
}

export function canMove(maze, { x, y }, direction) {
  return maze.cells[y][x][direction] === false;
}

/** Walks the whole maze and returns the farthest cell, its distance and the cells reached. */
export function findFarthest(maze, start) {
  const queue = [{ ...start, distance: 0 }];
  const seen = new Set([start.y * maze.width + start.x]);

  for (let i = 0; i < queue.length; i++) {
    const cell = queue[i];
    for (const [name, { dx, dy }] of Object.entries(DIRECTIONS)) {
      if (!canMove(maze, cell, name)) continue;
      const next = { x: cell.x + dx, y: cell.y + dy, distance: cell.distance + 1 };
      const key = next.y * maze.width + next.x;
      if (seen.has(key)) continue;
      seen.add(key);
      queue.push(next);
    }
  }

  const { x, y, distance } = queue[queue.length - 1];
  return { x, y, distance, reached: seen.size };
}
