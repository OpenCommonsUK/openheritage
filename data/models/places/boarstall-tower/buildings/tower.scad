// Boarstall Tower. Metres; zero is the middle of the tower at the ground (ele 95.99).
// x runs along the long sides, +y is the garden side, -y the moat and bridge side.
// Plan and heights are from the laser survey; windows are placed by eye from photographs.

use <openheritage-1.scad>

STONE = "limestone-rubble";
FOOT = -1.5;      // below the water in the moat
ROOF = 11.9;      // survey
PARAPET = 12.9;   // survey

// walls of the middle block, anticlockwise
BODY = [[-6, -3.6], [6.2, -3.45], [6.35, -0.8], [7.15, -0.3], [7.1, 1.3], [6, 1.8], [6, 3.6],
        [4.57, 4.19], [-4.7, 3.83], [-5.98, 2.8], [-5.98, -1]];
// the four turrets, anticlockwise, from the survey outline
T_PM = [[6.35, -1.75], [4.9, -2.2], [4.45, -3.53], [5.05, -5.22], [7.11, -5.78], [8.6, -4.3], [7.95, -2.13]];
T_MM = [[-5.99, -1.9], [-7.69, -2.59], [-8.17, -4.33], [-6.61, -5.94], [-4.54, -5.22], [-4.13, -3.57], [-4.6, -2.4]];
T_MP = [[-4.7, 3.83], [-5.09, 5.36], [-6.57, 5.94], [-8.07, 4.63], [-7.51, 2.88], [-5.98, 2.53], [-4.8, 2.8]];
T_PP = [[6, 2.66], [7.44, 3.05], [8.03, 4.78], [6.85, 6.07], [4.99, 5.54], [4.57, 4.19], [4.9, 3]];
ORIEL = [[-5.8, -1.3], [-6.75, -0.65], [-6.75, 0.93], [-5.8, 1.6]];  // bay on the -x end
PORCH = [[-1.18, -4.89], [1.81, -4.93], [1.83, -3.3], [-1.17, -3.3]];

module prism(path, z0, z1) translate([0, 0, z0]) linear_extrude(z1 - z0) polygon(path);
module face(a, b, u, z) stand(a, b) translate([u, 0, z]) children();

// Every window: [wall from, wall to, distance along, sill, width, height, lights, transom]
G_A = [4.57, 4.19]; G_B = [-4.7, 3.83];     // garden wall
S_A = [1.83, -3.5]; S_B = [4.45, -3.52];    // moat wall beside the porch
P_A = PORCH[0]; P_B = PORCH[1];
WINDOWS = [
  [G_A, G_B, 2.17, 8.2, 1.25, 2.3, 2, true], [G_A, G_B, 7.37, 8.2, 1.25, 2.3, 2, true],
  [G_A, G_B, 1.37, 4.55, 1.15, 1.4, 2, false], [G_A, G_B, 4.77, 5.45, 1.05, 1.0, 2, false],
  [G_A, G_B, 7.97, 4.55, 1.15, 1.4, 2, false],
  [G_A, G_B, 0.87, 2.0, 0.35, 0.85, 1, false], [G_A, G_B, 8.27, 2.0, 0.35, 0.85, 1, false],
  [S_A, S_B, 1.3, 8.4, 1.15, 1.2, 2, false], [S_A, S_B, 1.3, 5.0, 1.15, 1.15, 2, false],
  [S_A, S_B, 1.3, 2.9, 0.9, 0.65, 1, false],
  [P_A, P_B, 1.5, 8.4, 2.1, 2.7, 3, true],
  // the bay on the -x end: two storeys
  [ORIEL[2], ORIEL[1], 0.79, 5.4, 1.35, 1.4, 2, false], [ORIEL[2], ORIEL[1], 0.79, 8.6, 1.35, 2.5, 2, true],
  [ORIEL[1], ORIEL[0], 0.57, 5.4, 0.6, 1.4, 1, false], [ORIEL[1], ORIEL[0], 0.57, 8.6, 0.6, 2.5, 1, true],
  [ORIEL[3], ORIEL[2], 0.57, 5.4, 0.6, 1.4, 1, false], [ORIEL[3], ORIEL[2], 0.57, 8.6, 0.6, 2.5, 1, true],
  // the turret at the -x, -y corner
  [[-8.17, -4.33], [-6.61, -5.94], 1.12, 8.3, 1.15, 1.65, 2, true],
  [[-8.17, -4.33], [-6.61, -5.94], 1.12, 2.4, 0.65, 0.9, 1, false],
  // slits
  [[6.85, 6.07], [4.99, 5.54], 0.97, 7.9, 0.25, 0.9, 1, false],
  [[-5.09, 5.36], [-6.57, 5.94], 0.8, 6.9, 0.25, 0.9, 1, false],
  [[-5.09, 5.36], [-6.57, 5.94], 0.8, 11.8, 0.2, 0.55, 1, false]];

module holes() {
  for (w = WINDOWS) face(w[0], w[1], w[2], w[3])
    opening("flat", w[4], w[5], depth = 0.25, fill = "leaded-panes", sides = "ashlar",
            ring = "ashlar", ring_width = 0.14, proud = 0.06, sill = "ashlar");
  // garden doorway and the two turret doors
  face(G_A, G_B, 4.57, 1.3) opening("segmental", 1.4, 2.4, depth = 0.4, fill = "lattice-window",
    sides = "ashlar", ring = "ashlar", ring_width = 0.3, proud = 0.1);
  face([6.85, 6.07], [4.99, 5.54], 0.97, 1.3) opening("round", 0.9, 2.0, depth = 0.3, fill = "dark-timber", ring = "ashlar");
  face([-5.09, 5.36], [-6.57, 5.94], 0.8, 1.3) opening("round", 0.9, 2.0, depth = 0.3, fill = "dark-timber", ring = "ashlar");
  // the arch from the bridge
  face(P_A, P_B, 1.75, 1.8) opening("pointed", 1.9, 4.7, depth = 1.6, fill = "ashlar",
    sides = "ashlar", ring = "ashlar", ring_width = 0.25, rise = 1.0);
}

module glazing_bars() for (w = WINDOWS) face(w[0], w[1], w[2], w[3]) material("ashlar") {
  if (w[6] > 1) for (i = [1 : w[6] - 1]) translate([-w[4] / 2 + i * w[4] / w[6] - 0.05, 0.04, -0.02]) cube([0.1, 0.24, w[5] + 0.04]);
  if (w[7]) translate([-w[4] / 2 - 0.02, 0.05, w[5] * 0.58]) cube([w[4] + 0.04, 0.22, 0.1]);
  // hood mould over the window
  if (w[4] > 0.5) translate([-w[4] / 2 - 0.22, -0.14, w[5] + 0.16]) cube([w[4] + 0.44, 0.2, 0.1]);
}

module turret(path, top) tower(path, FOOT, top - 1.2, top - 0.9, top, walls = STONE, thick = 0.4, merlon = 1.15, gap = 0.35);

function corbel(f) = [for (p = ORIEL) [-5.85 + (p[0] + 5.85) * f, p[1]]];

module wall_run(a, b, z0, z1, t = 0.35) stand(a, b) {
  L = norm(b - a);
  material(STONE) translate([0, 0.02, z0]) cube([L, t, z1 - z0]);
  material("ashlar") translate([-0.03, -0.09, z1 - 0.02]) cube([L + 0.06, t + 0.14, 0.17]);
  material("ashlar") translate([-0.02, -0.08, z0 - 0.1]) cube([L + 0.04, 0.12, 0.16]);   // string
}
module balustrade(a, b) stand(a, b) {
  L = norm(b - a); n = max(1, floor(L / 0.32));
  material("ashlar") {
    translate([-0.03, -0.08, 11.5]) cube([L + 0.06, 0.36, 0.45]);
    for (i = [0 : n - 1]) translate([(i + 0.5) * L / n, 0.1, 11.9]) cylinder(r = 0.085, h = 0.72, $fn = 8);
    translate([-0.04, -0.06, 12.58]) cube([L + 0.08, 0.3, 0.18]);
  }
}
module band(path, z) material("ashlar") for (i = [0 : len(path) - 3]) stand(path[i + 1], path[i + 2])
  translate([-0.03, -0.09, z]) cube([norm(path[i + 2] - path[i + 1]) + 0.06, 0.15, 0.16]);

// The survey's points fit the tower best this far from the mapped point.
translate([1.75, 0.7, 0]) {
openings() {
  union() {
    material(STONE) prism(BODY, FOOT, ROOF);
    material("lead") prism(BODY, ROOF - 0.05, ROOF + 0.05);
    turret(T_PM, 13.4);
    turret(T_MM, 13.4);
    turret(T_MP, 14.8);
    turret(T_PP, 14.75);
    material(STONE) prism(PORCH, FOOT, 12.55);
    material(STONE) prism(ORIEL, 4.6, 11.55);
    // the smooth stone front of the porch
    material("ashlar") prism([[-1.18, -4.92], [1.81, -4.96], [1.81, -4.7], [-1.18, -4.7]], 1.8, 11.9);
    // corbel under the bay, in three rounded steps
    material("ashlar") for (k = [0 : 2]) hull() {
      prism(corbel((k + 0.4) / 3), 3.9 + k * 0.235, 3.91 + k * 0.235);
      prism(corbel((k + 1) / 3), 4.02 + k * 0.235, 4.14 + k * 0.235);
    }
  }
  holes();
}
glazing_bars();

// the door in the back of the porch; its size is a guess
face(P_A, P_B, 1.75, 1.8) material("dark-timber") translate([-0.65, 1.54, 0]) cube([1.3, 0.06, 2.4]);

// the shallow arch over the garden doorway
face(G_A, G_B, 4.57, 1.3) material("ashlar") slab(0.02, 0.12) difference() {
  arch("segmental", 2.8, 3.2, 0.7);
  offset(delta = -0.15) arch("segmental", 2.8, 3.2, 0.7);
  translate([-2, -1]) square([4, 3.4]);
}

// stone spouts
face([-8.07, 4.63], [-7.51, 2.88], 0.92, 12.6) material("ashlar") translate([-0.1, -0.5, 0]) cube([0.2, 0.55, 0.2]);
face([5.05, -5.22], [7.11, -5.78], 1.07, 10.4) material("ashlar") translate([-0.1, -0.5, 0]) cube([0.2, 0.55, 0.2]);

// parapets and copings
wall_run([4.57, 4.19], [-4.7, 3.83], ROOF, 12.75);
wall_run([-4.13, -3.57], [-1.1, -3.59], ROOF, PARAPET);
wall_run([1.75, -3.5], [4.45, -3.53], ROOF, PARAPET);
wall_run([6.35, -0.8], [7.15, -0.3], ROOF, 12.7);
wall_run([7.15, -0.3], [7.1, 1.3], ROOF, 12.7);
wall_run([7.1, 1.3], [6, 1.8], ROOF, 12.7);
wall_run([6, 1.8], [6, 2.66], ROOF, 12.7);
wall_run([6.3, -1.8], [6.35, -0.8], ROOF, 12.7);
wall_run(PORCH[0], PORCH[1], 11.9, 12.75);
wall_run([-1.17, -3.5], PORCH[0], 11.9, 12.75, 0.3);
wall_run(PORCH[1], [1.83, -3.5], 11.9, 12.75, 0.3);

// pierced balustrade above the bay
balustrade([-5.98, 2.53], ORIEL[2]);
balustrade(ORIEL[2], ORIEL[1]);
balustrade(ORIEL[1], [-5.99, -1.9]);
material("lead") prism(ORIEL, 11.5, 11.62);

// bands round the turrets and the bay
for (p = [T_PM, T_MM, T_MP, T_PP]) band(p, 10.65);
for (z = [4.6, 7.4]) for (i = [0 : 2]) stand(ORIEL[i + 1], ORIEL[i]) material("ashlar")
  translate([-0.03, -0.08, z]) cube([norm(ORIEL[i + 1] - ORIEL[i]) + 0.06, 0.15, 0.15]);

// louvred slits high in the clock turret, and the clock
face([6.85, 6.07], [4.99, 5.54], 0.97, 12.55) material("louvres") translate([-0.2, -0.05, 0]) cube([0.4, 0.15, 1.0]);
face([8.03, 4.78], [6.85, 6.07], 0.875, 12.55) material("louvres") translate([-0.125, -0.05, 0]) cube([0.25, 0.15, 1.0]);
face([4.99, 5.54], [4.57, 4.19], 0.71, 12.55) material("louvres") translate([-0.125, -0.05, 0]) cube([0.25, 0.15, 1.0]);
face([6.85, 6.07], [4.99, 5.54], 0.97, 11.4) {
  material("lead") translate([0, -0.04, 0]) rotate([0, 45, 0]) cube([1.24, 0.14, 1.24], center = true);
  material("verdigris") translate([0, -0.09, 0]) rotate([0, 45, 0]) cube([1.14, 0.1, 1.14], center = true);
  material("ashlar") translate([0, -0.14, 0]) rotate([90, 0, 0]) difference() { cylinder(r = 0.46, h = 0.04, $fn = 24); translate([0, 0, -0.1]) cylinder(r = 0.37, h = 0.3, $fn = 24); }
  material("ashlar") { translate([-0.03, -0.17, -0.03]) cube([0.06, 0.04, 0.38]); translate([-0.03, -0.165, -0.03]) cube([0.28, 0.04, 0.06]); }
}

// rainwater pipe on the garden front
face(G_A, G_B, 2.95, 1.3) material("lead") translate([-0.06, -0.16, 0]) cube([0.12, 0.14, 10.2]);

// round stone chimneys: [x, y, top]
for (c = [[1.4, 3.7, 15.0], [-1.7, 3.6, 15.0], [3.5, -2.3, 14.9], [0.5, -2.2, 14.9]])
  translate([c[0], c[1], ROOF - 0.1]) material("ashlar") {
    translate([-0.4, -0.4, 0]) cube([0.8, 0.8, 13.2 - ROOF + 0.1]);
    cylinder(r = 0.3, h = c[2] - ROOF, $fn = 12);
    translate([0, 0, c[2] - ROOF - 0.12]) cylinder(r = 0.43, h = 0.22, $fn = 12);
  }
}

// The low stone range at the clock end, from the survey. Only its garden side is in a photograph.
RANGE = [[12.5, -0.7], [21.8, -0.7], [21.8, 7.3], [13.7, 7.3], [13.7, 3.9], [12.5, 3.9]];
LINK = [[8.8, 0], [12.6, 0], [12.6, 3.8], [8.8, 3.8]];
module flat_top(path, top) {
  material(STONE) prism(path, 0.5, top - 0.1);
  material("ashlar") difference() { prism(path, top - 0.1, top); translate([0, 0, top - 0.2]) linear_extrude(0.4) offset(delta = -0.25) polygon(path); }
  material("lead") translate([0, 0, top - 0.1]) linear_extrude(0.06) offset(delta = -0.25) polygon(path);
}
openings() {
  union() { flat_top(RANGE, 4.85); flat_top(LINK, 4.3); }
  face([21.8, 7.3], [13.7, 7.3], 4.8, 2.5) opening("flat", 1.8, 1.1, depth = 0.2, fill = "leaded-panes", sides = "white-paint", ring = "white-paint", ring_width = 0.1);
  face([21.8, 7.3], [13.7, 7.3], 7.0, 1.9) opening("round", 1.0, 1.7, depth = 0.2, fill = "leaded-panes", sides = "white-paint", ring = "white-paint", ring_width = 0.1);
}
