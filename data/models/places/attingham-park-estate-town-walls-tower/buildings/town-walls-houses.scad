// 27 to 31 Town Walls. Zero is (-1, 3) in the tower's axes; +x faces the street, +y runs up it.
// Positions and heights along the fronts were worked out from the two square-on photographs
// (commons-157842205 and commons-170378711); depths and roofs from the laser survey.
use <openheritage-1.scad>

SIDES = "white-paint";
BASE = -3.6;          // the ground behind is up to 3.4 m below the street
F27 = 0.3;            // front of 27 and 28
FH = 1.0;             // front of the hall
F31 = 1.8;            // front of 31
RAIL = 1.7;           // railings stand this far in front of 27 and 28
function pz(y) = 0.1 + max(0, y) * 0.009;   // the pavement, which rises up the street

BRICK = "old-brick";

module block(m, from, to) material(m) box(from, to);

// a sash window with a flat brick arch over it, standing on a front that faces +x
module sash(x, y0, y, z0, w, h, lintel = true) {
  opening_at(x, y0, y, z0) opening("flat", w, h, sides = SIDES, depth = 0.16, fill = "sash-window", sill = "white-paint");
}
module opening_at(x, y0, y, z0) stand([x, y0], [x, y0 + 60]) translate([y - y0, 0, z0]) children();
module lintel(x, y, z, w) block("dark-red-brick", [x - 0.05, y - w / 2 - 0.12, z], [x + 0.02, y + w / 2 + 0.12, z + 0.28]);
// a bricked-up window keeps its sill and arch
module blind(x, y, z0, w) { block("white-paint", [x - 0.05, y - w / 2 - 0.05, z0 - 0.12], [x + 0.09, y + w / 2 + 0.05, z0]); }

// white doorcase with pilasters and a flat hood
module doorcase(x, y, z0, top, w) {
  for (s = [-1, 1]) block("white-paint", [x - 0.05, y + s * (w / 2 - 0.14) - 0.14, z0], [x + 0.12, y + s * (w / 2 - 0.14) + 0.14, top - 0.2]);
  block("white-paint", [x - 0.05, y - w / 2 - 0.05, top - 0.3], [x + 0.16, y + w / 2 + 0.05, top - 0.04]);
  block("lead", [x - 0.05, y - w / 2 - 0.12, top - 0.06], [x + 0.3, y + w / 2 + 0.12, top + 0.04]);
}

// iron railings on a low stone kerb
module railings(x, y0, y1) {
  steps = ceil((y1 - y0) / 1.5);
  for (i = [0 : steps - 1]) {
    a = y0 + i * (y1 - y0) / steps; b = y0 + (i + 1) * (y1 - y0) / steps; z = pz(a);
    block("dark-sandstone", [x - 0.13, a, BASE], [x + 0.13, b + 0.01, z + 0.25]);
    for (h = [0.3, 1.12]) block("black-iron", [x - 0.025, a, z + h], [x + 0.025, b + 0.01, z + h + 0.05]);
    block("black-iron", [x - 0.035, a, z + 0.1], [x + 0.035, a + 0.07, z + 1.35]);
  }
  for (y = [y0 + 0.15 : 0.15 : y1 - 0.05]) block("black-iron", [x - 0.02, y, pz(y) + 0.12], [x + 0.02, y + 0.04, pz(y) + 1.3]);
}

module pipe(x, y, z0, z1) block("black-iron", [x - 0.02, y - 0.055, z0], [x + 0.11, y + 0.055, z1]);

// ---- 27 and 28 ----
UP = [0.77, 2.65, 5.25, 9.4, 14.2];   // upper windows, along y
LOW = [2.8, 5.35, 9.55, 11.75];       // lower windows
module front27() {
  difference() {
    union() {
      openings() {
        house([-11, -0.5], [F27, 16.05], 6, 9, walls = BRICK, roof = "slate", along = "y", overhang = 0.05, base = BASE);
        for (y = UP) sash(F27, -0.5, y, 3.3, y == 0.77 ? 1.1 : 1.0, 1.8);
        for (y = LOW) sash(F27, -0.5, y, y < 3 ? 0.45 : 0.15, 1.0, y < 3 ? 1.7 : 1.95);
        for (y = [0.97, 14.7]) opening_at(F27, -0.5, y, 0.15)
          opening("flat", 1.2, 2.65, sides = SIDES, depth = 0.2, fill = "grey-paint");
        // bricked-up windows, sunk a little
        for (b = [[7.4, 3.3, 1.8], [12.1, 3.3, 1.8], [7.5, 0.15, 1.95]]) opening_at(F27, -0.5, b[0], b[1])
          opening("flat", 1.0, b[2], depth = 0.08, fill = BRICK, sides = "dark-red-brick");
      }
    }
  }
  for (y = UP) lintel(F27, y, 5.1, 1.0);
  for (y = LOW) lintel(F27, y, 2.1, 1.0);
  for (y = [7.4, 12.1]) { blind(F27, y, 3.3, 1.0); lintel(F27, y, 5.1, 1.0); }
  blind(F27, 7.5, 0.15, 1.0); lintel(F27, 7.5, 2.1, 1.0);
  for (y = [0.97, 14.7]) {
    doorcase(F27, y, 0.15, 3.1, 1.78);
    // a bar over the door, and four small panes over that
    block("shadow", [F27 - 0.19, y - 0.6, 2.3], [F27 - 0.15, y + 0.6, 2.8]);
    block("white-paint", [F27 - 0.19, y - 0.6, 2.2], [F27 - 0.12, y + 0.6, 2.3]);
    for (d = [-0.3, 0, 0.3]) block("white-paint", [F27 - 0.18, y + d - 0.025, 2.3], [F27 - 0.13, y + d + 0.025, 2.8]);
  }
  block("black-iron", [F27 - 0.05, -0.45, 5.88], [F27 + 0.18, 16, 6.04]);            // gutter
  for (y = [4.0, 6.4, 8.6, 10.7, 13.0]) pipe(F27, y, BASE, y > 8 && y < 9 ? 5.2 : 5.9);

  // the dormer
  difference() {
    block("dark-slate", [-3.2, 8.5, 6.2], [-0.5, 11.9, 7.75]);
    block("dark-slate", [-0.66, 9.3, 6.55], [-0.4, 11.1, 7.55]);
  }
  block("sash-window", [-0.75, 9.3, 6.55], [-0.62, 11.1, 7.55]);
  block("lead", [-3.4, 8.35, 7.73], [-0.35, 12.05, 7.87]);

  translate([-9, 0.5, 6.4]) chimney([0.7, 1.0], 3.4);
  translate([-2.1, 0.2, 6.8]) chimney([0.7, 1.0], 3.6, pots = 0);  // the big stack at the front, from the survey
  translate([-2.6, 7.9, 6.8]) chimney([0.8, 1.1], 3.6, pots = 3);
  translate([-5.3, 4.2, 8.5]) chimney([0.5, 0.8], 0.9);
  translate([-4, 15.7, 6.6]) chimney([1.4, 0.55], 3.1);
  railings(F27 + RAIL, -0.35, 16);
}

// ---- the stucco hall (its middle is a guess) ----
TALL = [17.7, 25, 32.3];      // tall round-headed windows
PORCH = [20.9, 29.1];         // the two porches
module hall() {
  house([-11, 16], [FH - 0.4, 34], 7, 9.3, walls = BRICK, roof = "slate", along = "y", overhang = 0.05, base = BASE);
  openings() {
    block("cream-render", [FH - 0.55, 16, BASE], [FH, 34, 7.5]);
    for (y = TALL) opening_at(FH, 16, y, 1.3) opening("round", 1.5, 5.3, sides = SIDES, depth = 0.2, fill = "sash-window", ring = "cream-paint", ring_width = 0.18);
    for (y = PORCH) opening_at(FH, 16, y, 4.7) opening("round", 1.3, 1.9, sides = SIDES, depth = 0.2, fill = "sash-window", ring = "cream-paint", ring_width = 0.18);
    for (y = PORCH) opening_at(FH, 16, y, 0.4) opening("flat", 1.8, 2.7, sides = SIDES, depth = 0.3, fill = "door");
  }
  // pilasters with capitals
  for (y = [16.3, 19.15, 22.65, 27.35, 30.85, 33.7]) {
    block("cream-paint", [FH - 0.05, y - 0.22, BASE], [FH + 0.14, y + 0.22, 6.9]);
    block("cream-paint", [FH - 0.05, y - 0.3, 6.45], [FH + 0.2, y + 0.3, 6.75]);
  }
  block("cream-paint", [FH - 0.05, 16, 6.85], [FH + 0.22, 34, 7.15]);
  block("cream-paint", [FH - 0.6, 15.95, 7.3], [FH + 0.4, 34.05, 7.52]);
  block("cream-render", [FH - 0.5, 16.1, 7.48], [FH, 33.9, 7.95]);
  // pediment over the middle
  translate([FH - 0.52, 0, 0]) rotate([0, 0, 90]) rotate([90, 0, 0]) {
    material("cream-render") translate([0, 0, 0.02]) linear_extrude(0.65) polygon([[20.4, 7.5], [29.6, 7.5], [25, 9.3]]);
    material("cream-paint") linear_extrude(0.85) polygon([[20.3, 7.55], [25, 9.2], [29.7, 7.55], [29.7, 7.8], [25, 9.45], [20.3, 7.8]]);
  }
  for (y = [16.4, 33.6]) block("cream-render", [FH - 0.45, y - 0.35, 7.9], [FH - 0.05, y + 0.35, 8.45]);

  for (y = PORCH) {
    block("cream-paint", [FH - 0.05, y - 1.65, 3.55], [FH + 1.85, y + 1.65, 4.15]);
    block("cream-render", [FH - 0.05, y - 1.5, 4.13], [FH + 1.7, y + 1.5, 4.55]);
    block("stone", [FH - 0.05, y - 1.6, BASE], [FH + 1.8, y + 1.6, 0.4]);
    for (s = [-1.25, 1.25]) translate([FH + 1.45, y + s, 0.38]) material("cream-paint")
      turned([[0.27, 0], [0.27, 0.15], [0.2, 0.22], [0.17, 3.0], [0.25, 3.08], [0.25, 3.2]], 14);
  }
  railings(FH + 1.7, 16.05, PORCH[0] - 1.65);
  railings(FH + 1.7, PORCH[0] + 1.65, PORCH[1] - 1.65);
  railings(FH + 1.7, PORCH[1] + 1.65, 33.95);
}

// ---- 31 ----
BAY = [36.1, 39.4, 42.6];
module house31() {
  openings() {
    union() {
      house([-5.5, 34], [F31, 45], 8.2, 9.7, walls = BRICK, roof = "slate", along = "y", overhang = 0.05, base = BASE);
      block(BRICK, [F31 - 0.3, 38.0, BASE], [F31 + 0.12, 40.9, 8.18]);   // the middle stands forward a little
    }
    sash(F31, 34, BAY[0], 6.6, 1.1, 1.05);
    for (y = [BAY[0], BAY[2]]) { sash(F31, 34, y, 3.7, 1.1, 1.95); sash(F31, 34, y, 0.1, 1.15, 2.2); }
    sash(F31 + 0.12, 34, BAY[1], 3.7, 1.1, 1.95);
    sash(F31 + 0.12, 34, BAY[1], 6.65, 1.05, 1.5);
    sash(F31, 34, BAY[2], 6.6, 0.95, 1.5);
    opening_at(F31 + 0.12, 34, BAY[1] + 0.15, 0.15) opening("round", 1.55, 2.9, sides = SIDES, depth = 0.22, fill = "fresh-white-paint");
  }
  for (z = [2.3, 5.65]) { lintel(F31, BAY[0], z, 1.1); lintel(F31, BAY[2], z, 1.1); }
  lintel(F31 + 0.12, BAY[1], 5.65, 1.1);
  lintel(F31, BAY[0], 7.65, 1.1);
  // door and fanlight
  block("grey-paint", [F31 - 0.14, BAY[1] - 0.35, 0.15], [F31 - 0.06, BAY[1] + 0.65, 2.25]);
  block("fresh-white-paint", [F31 - 0.14, BAY[1] - 0.6, 2.25], [F31 + 0.16, BAY[1] + 0.9, 2.4]);
  translate([F31 - 0.08, BAY[1] + 0.15, 2.4]) rotate([0, 90, 0]) material("shadow") linear_extrude(0.03)
    difference() { circle(0.6, $fn = 24); translate([0, -1]) square([2, 2]); }
  for (a = [-60, -30, 0, 30, 60]) material("fresh-white-paint")
    bar([F31 - 0.03, BAY[1] + 0.15, 2.4], [F31 - 0.03, BAY[1] + 0.15 + 0.62 * sin(a), 2.4 + 0.62 * cos(a)], 0.04);
  // slate gablets over the two upper windows that break the eaves
  for (g = [[BAY[1], F31 + 0.12], [BAY[2], F31]]) translate([0, g[0], 8.15]) {
    translate([g[1] + 0.14, 0, 0]) rotate([0, -90, 0]) material("dark-slate") linear_extrude(2.2)
      polygon([[0, -0.9], [1.0, 0], [0, 0.9]]);
    block("black-iron", [g[1] - 0.05, -0.95, -0.05], [g[1] + 0.2, 0.95, 0.05]);
  }
  for (s = [[34, 38.45], [40.35, 41.65], [43.55, 45]]) block("black-iron", [F31 - 0.05, s[0], 8.08], [F31 + 0.2, s[1], 8.24]);
  pipe(F31, 34.65, BASE, 8.1);
  translate([-2.4, 34.45, 8.2]) chimney([1.2, 0.6], 2.2, pots = 3);
  translate([-2.4, 44.6, 8.2]) chimney([1.2, 0.6], 2.0, pots = 3);
  railings(F31 + 1.6, 34.05, 45);
}

// ---- the plain block beyond, from the survey ----
module beyond() {
  openings() {
    block(BRICK, [-3.5, 44.95, BASE], [1.5, 53, 6.4]);
    sash(1.5, 45, 46.3, 3.5, 1.1, 1.6);
  }
  lintel(1.5, 46.3, 5.1, 1.1);
  block("lead", [-3.45, 45.05, 6.38], [1.45, 52.95, 6.44]);
  block("ashlar", [1.25, 45.05, 6.39], [1.58, 53.05, 6.55]);
  block(BRICK, [2.5, 45.02, BASE], [2.85, 49, 2.6]);
  block("ashlar", [2.45, 45.02, 2.58], [2.9, 49.05, 2.72]);
}

// Stone paving from the houses, past their railings, to the edge of the pavement. Its top follows the
// street, and its edges go down far enough to hide where the ground dips.
PAVE = [[-17, -0.6], [-8, -0.25], [-3, 0], [2, 0.1], [16, 0.25], [22, 0.3]];  // [y, height], from the laser survey
module paving() for (p = [[2.3, -17, -8], [2.3, -8, -5.45], [4.4, -5.45, -3], [4.4, -3, -0.55], [0.3, -0.55, 2], [0.3, 2, 16]]) {
  za = lookup(p[1], PAVE) + 0.02; zb = lookup(p[2], PAVE) + 0.02;
  material("paving") hull() {
    box([p[0], p[1], -1.2], [6, p[1] + 0.01, za]);
    box([p[0], p[2] - 0.01, -1.2], [6, p[2], zb]);
  }
}

paving();
front27();
hall();
house31();
beyond();
