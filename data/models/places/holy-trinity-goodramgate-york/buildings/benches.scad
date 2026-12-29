use <openheritage-1.scad>

// Benches against the south wall of the church, in the church's own x and y. The front of each faces -y. They are of warm
// orange-brown wood in photographs of the last few years, so they are drawn in a plain colour close to that.
WOOD = "clay-pot";

module bench(long = 1.65) material(WOOD) {
  for (y = [-0.27 : 0.11 : 0.18]) box([-long / 2, y, 0.41], [long / 2, y + 0.085, 0.45]);
  box([-long / 2, 0.24, 0.87], [long / 2, 0.29, 0.97]);
  box([-long / 2, 0.24, 0.5], [long / 2, 0.29, 0.56]);
  for (i = [1 : 17]) translate([-long / 2 + i * long / 18, 0.265, 0.7]) cube([0.04, 0.02, 0.36], center = true);
  for (x = [-long / 2, long / 2 - 0.07]) {
    box([x, -0.28, -0.1], [x + 0.07, -0.21, 0.63]);
    box([x, 0.23, -0.1], [x + 0.07, 0.3, 0.97]);
    box([x - 0.01, -0.32, 0.62], [x + 0.08, 0.26, 0.66]);
    box([x, -0.25, 0.33], [x + 0.07, 0.25, 0.41]);
  }
}
for (x = [-2.5, 1.9]) translate([x, -10.95, 0]) bench();
