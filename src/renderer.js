// Draws the current state of the game on the canvas.
import { COLORS } from './config.js';

export function render(canvas, game) {
  const context = canvas.getContext('2d');
  const { maze, player, goal, trail } = game;

  // Match the canvas to its size on screen so lines stay sharp.
  const pixels = Math.round(canvas.clientWidth * (window.devicePixelRatio || 1));
  if (canvas.width !== pixels) {
    canvas.width = pixels;
    canvas.height = pixels;
  }

  const wall = Math.max(2, pixels / maze.width / 9);
  const cell = (pixels - wall) / maze.width;
  const center = (index) => wall / 2 + (index + 0.5) * cell;
  const edge = (index) => wall / 2 + index * cell;

  context.fillStyle = COLORS.floor;
  context.fillRect(0, 0, pixels, pixels);

  context.lineCap = 'round';
  context.lineJoin = 'round';

  context.strokeStyle = COLORS.trail;
  context.lineWidth = cell * 0.3;
  context.beginPath();
  trail.forEach(({ x, y }) => context.lineTo(center(x), center(y)));
  context.stroke();

  context.fillStyle = COLORS.goal;
  const goalSize = cell * 0.5;
  context.fillRect(center(goal.x) - goalSize / 2, center(goal.y) - goalSize / 2, goalSize, goalSize);

  context.fillStyle = COLORS.player;
  context.beginPath();
  context.arc(center(player.x), center(player.y), cell * 0.28, 0, Math.PI * 2);
  context.fill();

  context.strokeStyle = COLORS.wall;
  context.lineWidth = wall;
  context.lineCap = 'square';
  context.beginPath();
  maze.cells.forEach((row, y) =>
    row.forEach((walls, x) => {
      if (walls.up) line(context, edge(x), edge(y), edge(x + 1), edge(y));
      if (walls.left) line(context, edge(x), edge(y), edge(x), edge(y + 1));
      if (walls.right) line(context, edge(x + 1), edge(y), edge(x + 1), edge(y + 1));
      if (walls.down) line(context, edge(x), edge(y + 1), edge(x + 1), edge(y + 1));
    }),
  );
  context.stroke();
}

function line(context, x1, y1, x2, y2) {
  context.moveTo(x1, y1);
  context.lineTo(x2, y2);
}
