use <openheritage-1.scad>

// The lodge at the south gate, a twin of the one at Ticknall, and its gateway of two stone arches with the drive between
// them. The plan and the heights are from the laser survey, and the rest is from two photographs, which also show where
// the arches stand. The canted end faces plus x.
FRONT = [4.6, 0.3, 2.4];       // the end wall: where it is, and its two corners
SOUTH = [1.7, -2.3];
NORTH = [2.9, 4];
BACK = -1;
EAVES = 5;
RIDGE = 6.1;
RANGE = [[-5.3, -3.3], [-0.5, 1.2]];
RANGE_EAVES = 4.3;
RANGE_RIDGE = 5.3;
GATES = [[7.3, -4], [13.1, -0.8]];
GATES_TURN = 30;
GATES_FOOT = [-0.7, -0.95];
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
    box([-1.65, -0.72, 3.05], [1.65, 0.72, 3.2]);
    box([-0.85, -0.45, 3.19], [0.85, 0.45, 3.38]);
  }
  material("black-iron") {
    for (i = [-5 : 5]) box([i * 0.135 - 0.013, -0.013, 0.08], [i * 0.135 + 0.013, 0.013, 1.55]);
    for (z = [0.12, 0.75, 1.4]) box([-0.75, -0.02, z], [0.75, 0.02, z + 0.04]);
  }
}

module plan() polygon([SOUTH, [FRONT[0], FRONT[1]], [FRONT[0], FRONT[2]], NORTH, [BACK, NORTH[1]], [BACK, SOUTH[1]]]);
module window(wide, z, high) translate([0, 0, z]) opening("flat", wide, high, fill = "sash-window", sides = WALLS);
module sill(wide, z) material("black-iron") box([-wide / 2 - 0.1, -0.1, z - 0.1], [wide / 2 + 0.1, 0.05, z]);
module end_wall() stand([FRONT[0], FRONT[1]], [FRONT[0], FRONT[2]]) translate([1.05, 0, 0]) children();
module north_wall() stand([FRONT[0], FRONT[2]], NORTH) translate([1.1, 0, 0]) children();
module porch_wall() stand(SOUTH, [FRONT[0], FRONT[1]]) children();

openings() {
  material(WALLS) translate([0, 0, -1]) linear_extrude(EAVES + 1) plan();
  end_wall() window(1.15, 0.5, 2.05);
  north_wall() { window(1.05, 0.5, 2.05); window(0.95, 3.35, 1.1); }
}
end_wall() {
  sill(1.15, 0.5);
  // A blank panel in place of the upper window
  sill(1.1, 3.35);
  material(WALLS) slab(0.02, 0.1) difference() { translate([-0.66, 3.35]) square([1.32, 1.36]); translate([-0.55, 3.35]) square([1.1, 1.25]); }
}
north_wall() for (z = [0.5, 3.35]) sill(0.95, z);
material("black-iron") translate([0, 0, -1]) linear_extrude(1.05) offset(delta = 0.03) plan();
material("slate") hull() {
  translate([0, 0, EAVES]) linear_extrude(0.06) offset(delta = 0.4) plan();
  box([0.8, 1, RIDGE - 0.02], [1.9, 1.1, RIDGE]);
}
// The porch, with a round arch on each side and a low roof.
porch_wall() translate([1.7, 0, 0]) {
  openings() {
    material(WALLS) box([-1.1, -1.6, -1], [1.1, 0.1, 2.2]);
    translate([0, -1.6, -0.35]) opening("round", 1.05, 2.3, depth = 1.3, fill = "door", sides = WALLS);
    translate([1.1, -0.8, 0]) rotate(90) translate([0, 0, -0.35]) opening("round", 0.95, 2.25, depth = 0.4, fill = "shadow", sides = WALLS);
  }
  material("slate") hull() {
    box([-1.3, -1.8, 2.2], [1.3, 0.1, 2.25]);
    box([-0.4, -0.7, 2.6], [0.4, 0.1, 2.62]);
  }
}
openings() {
  house(RANGE[0], RANGE[1], RANGE_EAVES, RANGE_RIDGE, walls = WALLS, roof = "slate", base = -1);
  stand(RANGE[0], [RANGE[1][0], RANGE[0][1]]) for (x = [1.3, 3.4]) translate([x, 0, 0]) { window(0.9, 0.7, 1.25); window(1.1, 3, 0.95); }
}
translate([-0.3, 0, 5.2]) chimney([0.9, 1.3], 1.4, stone = WALLS, pots = 4);
for (i = [0, 1]) gate_arch(GATES[i], GATES_TURN, GATES_FOOT[i]);
