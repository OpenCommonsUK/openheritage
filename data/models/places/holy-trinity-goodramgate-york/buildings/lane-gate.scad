use <openheritage-1.scad>

// The wall and gate across the end of the lane west of the tower. x and y are those of the church. Read from one photograph
// taken in the lane, and right to about 0.2 m.
X = -18.3;
THICK = 0.35;

openings() {
  material("old-red-brick") {
    box([X, -2.9, -0.6], [X + THICK, 1.1, 2.55]);
    box([X - 0.03, -2.95, 2.5], [X + THICK + 0.03, 1.12, 2.62]);
  }
  stand([X, 1], [X, -3]) translate([2.5, 0, -0.6]) opening("segmental", 1.35, 2.75, depth = 2, sides = "old-red-brick", ring = "brick-lintel", ring_width = 0.2, proud = 0.02, rise = 0.15);
}
material("black-iron") stand([X, 1], [X, -3]) translate([2.5, 0.18, 0]) {
  for (i = [-6 : 6]) translate([i * 0.105, 0, 0.05]) cylinder(d = 0.022, h = 1.95, $fn = 5);
  for (z = [0.15, 1.05, 1.9]) box([-0.67, -0.02, z], [0.67, 0.02, z + 0.05]);
}
