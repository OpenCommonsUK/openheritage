use <openheritage-1.scad>

// The lodge at the north gate, and its gateway of two stone arches with the drive between them. The plan and the heights
// are from the laser survey, and the rest is from two photographs, which also show where the arches stand. The canted end
// faces the drive, on the minus x side.
MAIN = [[-3.6, -2.4], [0.6, 2.7]];
BAY = -6.1;                // the end of the canted front
EAVES = 5.4;
RIDGE = 6.6;
RANGE = [[0.5, -1.9], [5.2, 2.4]];
RANGE_EAVES = 4.1;
RANGE_RIDGE = 5.3;
GATES = [[-5.2, 12], [-11.5, 12]];
GATES_FOOT = -0.75;
GATE_STONE = "dark-stone";
WALLS = "white-paint";

// A footway arch of the gateway, with its iron gate. `foot` is the ground there.
module gate_arch(at, turn, foot) translate([at[0], at[1], foot]) rotate(turn) {
  difference() {
    material(GATE_STONE) box([-1.35, -0.42, -0.6], [1.35, 0.42, 2.95]);
    material(GATE_STONE) translate([0, -1, -1]) slab(2.4, 0) arch("round", 1.5, 3.45);
  }
  material(GATE_STONE) {
    for (side = [-1, 1]) box([side * 1.05 - 0.36, -0.48, -0.6], [side * 1.05 + 0.36, 0.48, 0.25]);
    box([-1.5, -0.57, 2.93], [1.5, 0.57, 3.05]);
  }
  material("blackened-stone") {
    box([-1.65, -0.72, 3.05], [1.65, 0.72, 3.2]);
    box([-0.85, -0.45, 3.19], [0.85, 0.45, 3.38]);
  }
  material("black-iron") {
    for (i = [-5 : 5]) box([i * 0.135 - 0.013, -0.013, 0.08], [i * 0.135 + 0.013, 0.013, 1.55]);
    for (z = [0.12, 0.75, 1.4]) box([-0.75, -0.02, z], [0.75, 0.02, z + 0.04]);
  }
}

module plan() polygon([[MAIN[1][0], MAIN[0][1]], [MAIN[1][0], MAIN[1][1]], [-4.3, MAIN[1][1]], [BAY, 1.2], [BAY, -0.9], [-4.3, MAIN[0][1]]]);
module window(wide, z, high) translate([0, 0, z]) opening("flat", wide, high, fill = "sash-window", sides = WALLS);
module sill(wide, z) material("black-iron") box([-wide / 2 - 0.1, -0.1, z - 0.1], [wide / 2 + 0.1, 0.05, z]);
module end_wall() stand([BAY, 1.2], [BAY, -0.9]) translate([1.05, 0, 0]) children();
module sloping_walls() {
  stand([-4.3, MAIN[1][1]], [BAY, 1.2]) translate([1.15, 0, 0]) children();
  stand([BAY, -0.9], [-4.3, MAIN[0][1]]) translate([1.15, 0, 0]) children();
}
openings() {
  material(WALLS) translate([0, 0, -0.6]) linear_extrude(EAVES + 0.6) plan();
  end_wall() { window(0.95, 0.75, 1.8); window(0.95, 3.7, 1.15); }
  sloping_walls() window(1.05, 0.75, 1.8);
}
end_wall() for (z = [0.75, 3.7]) sill(0.95, z);
sloping_walls() {
  sill(1.05, 0.75);
  // A blank panel in place of the upper window
  sill(1.1, 3.6);
  material(WALLS) slab(0.02, 0.1) difference() { translate([-0.66, 3.6]) square([1.32, 1.41]); translate([-0.55, 3.6]) square([1.1, 1.3]); }
}
material("black-iron") translate([0, 0, -0.6]) linear_extrude(0.75) offset(delta = 0.03) plan();
material("slate") hull() {
  translate([0, 0, EAVES]) linear_extrude(0.06) offset(delta = 0.4) plan();
  box([-3.6, 0.1, RIDGE - 0.02], [-1.6, 0.2, RIDGE]);
}
openings() {
  house(RANGE[0], RANGE[1], RANGE_EAVES, RANGE_RIDGE, walls = WALLS, roof = "slate");
  stand(RANGE[0], [RANGE[1][0], RANGE[0][1]]) for (x = [1.3, 3.4]) translate([x, 0, 0]) window(0.9, 1, 1.2);
}
translate([-0.3, 0.2, 5.9]) chimney([1.1, 0.7], 1.6, stone = WALLS);
// The iron gates of the drive, standing open beside the arches, and the board that says where visitors are
for (side = [-1, 1]) translate([-8.35 + side * 1.85, 12.6, GATES_FOOT]) material("black-iron") {
  for (i = [0 : 12]) box([-0.013, i * 0.14, 0.1], [0.013, i * 0.14 + 0.026, 1.75]);
  for (z = [0.15, 0.9, 1.55]) box([-0.02, 0, z], [0.02, 1.7, z + 0.05]);
}
translate([-9.4, 33.5, -2.2]) {
  material("timber") { for (x = [-0.65, 0.65]) box([x - 0.06, -0.06, -0.5], [x + 0.06, 0.06, 2]); box([-0.75, -0.08, 1.95], [0.75, 0.08, 2.05]); }
  material("weathered-stone") box([-0.6, -0.03, 0.75], [0.6, 0.03, 1.9]);
}
// Rough stone walls that curve away from the gates, half hidden by trees.
module low_wall(points) for (i = [0 : len(points) - 2]) material("pink-rubble") hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2] - 0.8]) cylinder(d = 0.4, h = 2, $fn = 6);
low_wall([[-3.8, 12, -0.7], [-2.7, 14.2, -0.8], [-1.6, 18, -1], [-0.3, 22.5, -1.1]]);
low_wall([[-12.9, 12, -0.8], [-14, 14.5, -1], [-17, 16.7, -1.2], [-22, 18, -1.4]]);
for (at = GATES) gate_arch(at, 0, GATES_FOOT);
// The drive where it passes between the arches, just under the ground, which keeps trees off it
material("paving") box([GATES[1][0] + 1.5, 9.5, GATES_FOOT - 0.5], [GATES[0][0] - 1.5, 15.5, GATES_FOOT - 0.12]);
// The same in front of the arches, deep down
material("paving") box([-14.5, 15.5, -3.4], [-1.5, 27, -3.2]);
