use <openheritage-1.scad>

// The orangery: three glasshouse roofs behind a tall brick front, two of them hipped slate and the middle one a glass dome.
// Plan and heights are from the laser survey, and the front is drawn from photographs. The front faces minus y. The peach
// house leans on the garden wall beside it.
WALLS = [[-7.3, -5.1], [8.4, 5.4]];
EAVES = 6;
TOP = 7.9;
RIDGES = [-4.8, 6];       // of the two slate roofs
MIDDLE = 0.7;
DOME_AT = [0.8, -1.6];
DOME = 1.75;              // radius
DOME_FOOT = 7;
DOME_TOP = 9;
BAYS = 5;
WINDOW = [2.3, 0.6, 4.75];  // width, sill and height
PEACH_HOUSE = [8.4, 20];   // from end to end, against the garden wall
PEACH_DEPTH = [-5.7, -2.3];
PEACH_FRONT = 2;
PEACH_TOP = 4.1;
BACK = [[-10, -3.4], [-7.2, 4]];

openings() {
  material("brick") box([WALLS[0][0], WALLS[0][1], -0.6], [WALLS[1][0], WALLS[1][1], EAVES]);
  stand(WALLS[0], [WALLS[1][0], WALLS[0][1]]) for (i = [0 : BAYS - 1]) translate([(WALLS[1][0] - WALLS[0][0]) * (i + 0.5) / BAYS, 0, WINDOW[1]])
    opening("round", WINDOW[0], WINDOW[2], depth = 0.25, fill = "shadow", sides = "white-paint", sill = "weathered-stone");
}
SPRING = WINDOW[1] + WINDOW[2] - WINDOW[0] / 2;  // where the arches begin
stand(WALLS[0], [WALLS[1][0], WALLS[0][1]]) for (i = [0 : BAYS - 1]) translate([(WALLS[1][0] - WALLS[0][0]) * (i + 0.5) / BAYS, 0, 0]) {
  // Broad arches of orange sandstone, on a band that runs from window to window
  material("golden-stone") {
    translate([0, 0, SPRING]) slab(0.02, 0.04) difference() {
      circle(r = WINDOW[0] / 2 + 0.42, $fn = 40);
      circle(r = WINDOW[0] / 2, $fn = 40);
      translate([-5, -10]) square([10, 10]);
    }
    translate([0, 0, SPRING + WINDOW[0] / 2 - 0.02]) box([-0.16, -0.1, 0], [0.16, 0.02, 0.5]);
  }
  material("weathered-stone") for (side = [0, 1]) mirror([side, 0, 0]) box([WINDOW[0] / 2, -0.1, SPRING - 0.24], [1.57, 0.02, SPRING]);
  // The white bars of the window
  material("white-paint") translate([0, 0.2, 0]) {
    for (n = [-2 : 2]) box([n * WINDOW[0] / 6 - 0.014, -0.03, WINDOW[1]], [n * WINDOW[0] / 6 + 0.014, 0.02, SPRING]);
    for (n = [0 : 6]) translate([0, 0, WINDOW[1] + n * (SPRING - WINDOW[1]) / 6]) box([-WINDOW[0] / 2, -0.03, n == 3 ? -0.045 : -0.014], [WINDOW[0] / 2, 0.02, n == 3 ? 0.045 : 0.014]);
    translate([0, 0, SPRING]) slab(0.02, 0.03) {
      for (r = [0.42, 1]) difference() {
        circle(r = r * WINDOW[0] / 2, $fn = 40);
        circle(r = r * WINDOW[0] / 2 - (r == 1 ? 0.09 : 0.03), $fn = 40);
        translate([-5, -10]) square([10, 10]);
      }
      for (a = [30 : 30 : 150]) rotate(a) translate([0.42 * WINDOW[0] / 2 - 0.03, -0.014]) square([0.58 * WINDOW[0] / 2, 0.028]);
    }
    for (side = [0, 1]) mirror([side, 0, 0]) box([WINDOW[0] / 2 - 0.09, -0.05, WINDOW[1]], [WINDOW[0] / 2, 0.02, SPRING]);
    box([-WINDOW[0] / 2, -0.05, WINDOW[1]], [WINDOW[0] / 2, 0.02, WINDOW[1] + 0.14]);
  }
}
material("dark-stone") {
  box([WALLS[0][0] - 0.25, WALLS[0][1] - 0.25, EAVES - 0.07], [WALLS[1][0] + 0.25, WALLS[1][1] + 0.1, EAVES]);
  box([WALLS[0][0] - 0.08, WALLS[0][1] - 0.08, -0.6], [WALLS[1][0] + 0.08, WALLS[1][1], 0.12]);
}
material("slate") difference() {
  union() for (x = RIDGES) hull() {
    box([x - 3.3, WALLS[0][1] - 0.3, EAVES - 0.02], [x + 3.3, WALLS[1][1] + 0.15, EAVES + 0.05]);
    box([x - 0.05, -1.8, TOP - 0.01], [x + 0.05, 2.6, TOP]);
  }
  translate([DOME_AT[0], DOME_AT[1], 0]) cylinder(r = 1.2, h = 12, $fn = 24);
}
material("slate") hull() {
  box([-4.8, 0.4, EAVES], [6, 5.4, EAVES + 0.05]);
  box([-4.8, 2.5, TOP - 0.05], [6, 2.6, TOP - 0.04]);
}
material("lead") translate([DOME_AT[0], DOME_AT[1], EAVES - 0.1]) cylinder(r = DOME + 0.15, h = DOME_FOOT - EAVES + 0.2, $fn = 24);
material("glass") translate([DOME_AT[0], DOME_AT[1], DOME_FOOT]) dome(DOME, DOME_TOP - DOME_FOOT, sides = 24, rings = 6);
material("white-paint") translate([DOME_AT[0], DOME_AT[1], 0]) {
  for (turn = [0 : 22.5 : 337.5]) rotate(turn) for (i = [0 : 5]) let (a = 90 * i / 6, b = 90 * (i + 1) / 6) bar([DOME * cos(a) * 1.01, 0, DOME_FOOT + 2 * sin(a) * 1.01], [DOME * cos(b) * 1.01, 0, DOME_FOOT + 2 * sin(b) * 1.01], 0.05);
  translate([0, 0, DOME_TOP - 0.05]) turned([[0.34, 0], [0.34, 0.12], [0, 0.16]], sides = 16);
}
// The middle window comes down to a stone step
translate([(WALLS[0][0] + WALLS[1][0]) / 2, WALLS[0][1], 0]) {
  material("white-paint") {
    box([-WINDOW[0] / 2, -0.06, 0.16], [WINDOW[0] / 2, 0.02, 0.3]);
    for (n = [-3 : 3]) box([n * WINDOW[0] / 6 - 0.03, -0.06, 0.16], [n * WINDOW[0] / 6 + 0.03, 0.02, WINDOW[1] + 0.05]);
  }
  material("shadow") box([-WINDOW[0] / 2, -0.03, 0.16], [WINDOW[0] / 2, 0.01, WINDOW[1]]);
  material("weathered-stone") { box([-1.6, -1.1, -0.6], [1.6, 0, 0.02]); box([-1.4, -0.6, -0.6], [1.4, 0, 0.16]); }
}
// Lead along the ridges and the corners of the roofs
material("lead") for (x = RIDGES, end = [-1, 1]) bar([x + end * 3.3, WALLS[0][1] - 0.3, EAVES + 0.07], [x + end * 0.05, -1.8, TOP + 0.02], 0.16);
lean_to(BACK[0], BACK[1], 4.2, 6, walls = "brick", roof = "slate", up = "x");
// The peach house: white timber and glass on a low brick wall.
module peach_side() rotate([90, 0, 90]) children();
translate([PEACH_HOUSE[0], 0, 0]) let (length = PEACH_HOUSE[1] - PEACH_HOUSE[0], deep = PEACH_DEPTH[1] - PEACH_DEPTH[0], bays = 9) {
  material("brick") box([0, PEACH_DEPTH[0], -0.6], [length, PEACH_DEPTH[1], 0.55]);
  material("weathered-stone") box([0, PEACH_DEPTH[0] - 0.12, 0.5], [length + 0.1, PEACH_DEPTH[0] + 0.3, 0.6]);
  // A low stone-topped bench on brick feet along the front
  material("weathered-stone") box([0, PEACH_DEPTH[0] - 0.75, 0.22], [length + 0.1, PEACH_DEPTH[0], 0.36]);
  material("brick") for (i = [0 : 9]) translate([(length - 0.75) * i / 9, 0, 0]) box([0, PEACH_DEPTH[0] - 0.7, -0.6], [0.75, PEACH_DEPTH[0], 0.24]);
  material("glass") peach_side() linear_extrude(length) polygon([[PEACH_DEPTH[0], 0.55], [PEACH_DEPTH[1], 0.55], [PEACH_DEPTH[1], PEACH_TOP], [PEACH_DEPTH[0], PEACH_FRONT]]);
  material("white-paint") {
    for (i = [0 : bays]) translate([(length - 0.12) * i / bays, 0, 0]) {
      box([0, PEACH_DEPTH[0] - 0.04, 0.55], [0.12, PEACH_DEPTH[0] + 0.05, PEACH_FRONT]);
      bar([0.06, PEACH_DEPTH[0], PEACH_FRONT + 0.02], [0.06, PEACH_DEPTH[1], PEACH_TOP + 0.02], 0.12);
    }
    for (i = [0 : bays * 3]) translate([(length - 0.06) * i / bays / 3, 0, 0]) bar([0.03, PEACH_DEPTH[0], PEACH_FRONT + 0.01], [0.03, PEACH_DEPTH[1], PEACH_TOP + 0.01], 0.06);
    for (k = [0, 0.5, 1]) let (y = PEACH_DEPTH[0] + deep * k, z = PEACH_FRONT + (PEACH_TOP - PEACH_FRONT) * k) box([-0.02, y - 0.06, z - 0.08], [length + 0.05, y + 0.06, z + 0.07]);
    // The end, with upright boards of glass
    for (i = [0 : 6]) let (y = PEACH_DEPTH[0] + deep * i / 6, z = PEACH_FRONT + (PEACH_TOP - PEACH_FRONT) * i / 6) box([length - 0.03, y - 0.04, 0.55], [length + 0.05, y + 0.04, z]);
  }
}
// A lean-to on the other side of the garden wall
lean_to([8.4, -1.9], [17, 1], 2, 3.6, walls = "brick", roof = "slate", up = "-y");
