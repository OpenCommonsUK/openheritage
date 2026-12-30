use <openheritage-1.scad>

// The telephone box at Connaught Gardens, Sidmouth. Metres. Its door faces minus y. Drawn from a photograph.
S = 0.45;
material("black-iron") {
  for (x = [-1, 1], y = [-1, 1]) box([x * S - 0.04, y * S - 0.04, -0.2], [x * S + 0.04, y * S + 0.04, 2.1]);
  box([-S - 0.04, -S - 0.04, 1.95], [S + 0.04, S + 0.04, 2.2]);
  box([-S, -S, -0.2], [S, S, 0.06]);
}
material("red-paint") box([-S - 0.045, -S - 0.045, 0.98], [S + 0.045, S + 0.045, 1.08]);
material("glass") for (a = [0 : 90 : 270]) rotate(a) box([-S, -S - 0.01, 0.1], [S, -S + 0.01, 1.95]);
material("iron") box([-0.25, S - 0.2, 0.5], [0.25, S - 0.02, 1.8]);
