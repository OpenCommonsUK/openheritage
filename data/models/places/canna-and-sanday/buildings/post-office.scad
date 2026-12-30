use <openheritage-1.scad>

// Canna's post office: a small hut of green boards beside the road, with a telephone box and a letter box. x runs along the
// hut to the south-west, and its door faces -x, to the north-east.

GREEN = "dark-green-paint";
openings() {
  house([-2.1, -1.35], [2.1, 1.35], 1.95, 2.7, GREEN, "weathered-lead", overhang = 0.12, base = -0.2);
  stand([-2.1, 1.35], [-2.1, -1.35]) translate([1.45, 0, 0.12]) opening("flat", 0.85, 1.85, depth = 0.05, fill = GREEN, sides = GREEN);
  for (x = [0.6, 1.45]) stand([2.1, 1.35], [-2.1, 1.35]) translate([x + 0.8, 0, 1.0]) opening("flat", 0.7, 0.75, depth = 0.05, fill = "window-glass", sides = "white-paint", ring = "white-paint", ring_width = 0.05, proud = 0.02);
}
material(GREEN) for (z = [0.1 : 0.17 : 1.85]) {
  for (y = [-1.375, 1.36]) if (y < 0 || z < 0.95) box([-2.1, y, z], [2.1, y + 0.015, z + 0.03]);
  for (y = [[-1.35, -0.55], [0.38, 1.35]]) box([-2.12, y[0], z], [-2.1, y[1], z + 0.03]);
}
material("black-boards") box([-2.2, -0.42, 2.02], [-2.1, 0.42, 2.27]);
material("fresh-white-paint") for (z = [2.09, 2.18]) box([-2.21, -0.34, z], [-2.19, 0.34, z + 0.04]);

module phone_box() {
  material("red-paint") {
    box([-0.46, -0.46, -0.2], [0.46, 0.46, 0.16]);
    for (x = [-0.45, 0.36], y = [-0.45, 0.36]) box([x, y, 0.1], [x + 0.09, y + 0.09, 2.1]);
    box([-0.46, -0.46, 2.0], [0.46, 0.46, 2.3]);
    intersection() { translate([0, 0, 2.28]) scale([1, 1, 0.42]) sphere(0.6, $fn = 24); box([-0.44, -0.44, 2.2], [0.44, 0.44, 2.6]); }
    for (turn = [0 : 90 : 270]) rotate(turn) {
      for (z = [0.32 : 0.22 : 1.9]) box([-0.38, -0.44, z], [0.38, -0.41, z + 0.025]);
      for (x = [-0.24, 0.215]) box([x, -0.44, 0.15], [x + 0.025, -0.41, 2.0]);
    }
  }
  material("window-glass") for (turn = [0 : 90 : 270]) rotate(turn) box([-0.37, -0.415, 0.16], [0.37, -0.40, 2.0]);
  material("fresh-white-paint") for (turn = [0 : 90 : 270]) rotate(turn) box([-0.32, -0.475, 2.08], [0.32, -0.455, 2.2]);
}
translate([-5.87, 3.6, -0.35]) rotate(-10) phone_box();

// The letter box on its post
translate([-2.45, -1.55, 0]) rotate(-90) {
  material("black-iron") box([-0.04, -0.04, -0.2], [0.04, 0.04, 0.85]);
  material("red-paint") { box([-0.18, -0.15, 0.8], [0.18, 0.15, 1.35]); translate([0, 0.15, 1.35]) rotate([90, 0, 0]) scale([1, 0.45, 1]) cylinder(r = 0.18, h = 0.3, $fn = 16); }
}
