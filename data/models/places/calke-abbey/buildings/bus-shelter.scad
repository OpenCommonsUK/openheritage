use <openheritage-1.scad>

// The stone bus shelter beside the lock-up. Its size is from its outline on OpenStreetMap and its heights from a photograph,
// because a tree hides it from the laser survey. The open side faces minus y, to the road.
SIZE = [3.8, 2.5];
WALLS = 2.05;
RIDGE = 3;
OPEN = [0.55, 2.75];     // where the opening is, along the front

material("pink-rubble") difference() {
  box([-SIZE[0] / 2, -SIZE[1] / 2, -0.4], [SIZE[0] / 2, SIZE[1] / 2, WALLS]);
  box([-SIZE[0] / 2 + 0.35, -SIZE[1] / 2 + 0.35, 0.02], [SIZE[0] / 2 - 0.35, SIZE[1] / 2 - 0.35, WALLS + 1]);
  box([-SIZE[0] / 2 + OPEN[0], -SIZE[1] / 2 - 1, 0.02], [-SIZE[0] / 2 + OPEN[1], 0, WALLS + 1]);
}
material("dark-timber") {
  box([-SIZE[0] / 2, -SIZE[1] / 2 + 0.05, WALLS - 0.16], [SIZE[0] / 2, -SIZE[1] / 2 + 0.25, WALLS + 0.02]);
  box([-1.3, 0.45, 0.4], [1.3, 0.85, 0.47]);  // the seat
  for (x = [-1.1, 1]) box([x, 0.5, 0], [x + 0.08, 0.8, 0.41]);
}
material("slate") hull() {
  box([-SIZE[0] / 2 - 0.2, -SIZE[1] / 2 - 0.25, WALLS], [SIZE[0] / 2 + 0.2, SIZE[1] / 2 + 0.15, WALLS + 0.06]);
  box([-SIZE[0] / 2 - 0.2, -0.05, RIDGE - 0.02], [SIZE[0] / 2 + 0.2, 0.05, RIDGE]);
}
