// The statues, fountain and well head of the Queen's Garden. Lengths are in metres, and zero is the Venetian well head, on
// ground 5.0 m above sea level. y runs away from the palace. OpenStreetMap gives the positions. Shapes and sizes are from
// photographs, and much simpler than the carving.

use <openheritage-1.scad>

STONE = "render";  // the nearest to pale marble without joints
TERMS = [[-0.1, 25.85], [-10.6, 16.05], [-7, 23.25], [7.6, 22.85], [10.8, 15.35]];
FOUNTAIN = [-0.15, 11.5];
POOL = [[-3.7, 10.05], [3.4, 12.95]];
SATYR = [18.9, 11.85];

module ball(at, r, up = 1) translate(at) scale([1, 1, up]) sphere(r, $fn = 8);
module limb(points, r) for (i = [0 : len(points) - 2]) hull() { ball(points[i], r[i]); ball(points[i + 1], r[i + 1]); }

// ---- The Venetian well head: an eight-sided drum on two steps, under a wrought iron frame
part("well-head") {
  material("weathered-stone") rotate(22.5) { translate([0, 0, -0.4]) cylinder(r = 2, h = 0.58, $fn = 8); cylinder(r = 1.7, h = 0.35, $fn = 8); }
  translate([0, 0, 0.35]) rotate(22.5) {
    material(STONE) turned([[0.56, 0], [0.62, 0.8], [0.7, 0.84], [0.7, 0.98]], 8);
    material("shadow") translate([0, 0, 0.981]) cylinder(r = 0.5, h = 0.005, $fn = 8);
    material(STONE) for (i = [0 : 7]) rotate(i * 45 + 22.5) { ball([0.57, 0, 0.62], 0.13); ball([0.55, 0, 0.42], 0.08); }
  }
  material("blue-grey-paint") translate([0, 0, 1.33]) {
    for (s = [-1, 1]) {
      for (x = [0.35, 0.58]) bar([s * x, 0, 0], [s * x, 0, 1.05], 0.05);
      for (z = [0.1 : 0.2 : 0.9]) bar([s * 0.35, 0, z], [s * 0.58, 0, z + 0.18], 0.03);
      bar([s * 0.2, 0, 0.05], [s * 0.35, 0, 0.3], 0.04);
      bar([s * 0.58, 0, 1.05], [s * 0.58, 0, 1.3], 0.03);
    }
    for (r = [0.35, 0.55], i = [0 : 7]) bar([r * cos(i * 22.5), 0, 1.05 + r * 1.05 * sin(i * 22.5)], [r * cos(i * 22.5 + 22.5), 0, 1.05 + r * 1.05 * sin(i * 22.5 + 22.5)], 0.04);
    bar([0, 0, 1.6], [0, 0, 1.95], 0.03);
  }
}

// ---- The pool, its stone kerb and the boy with a dolphin
part("fountain") {
  difference() {
    material("weathered-stone") box([POOL[0][0] - 0.38, POOL[0][1] - 0.38, -0.4], [POOL[1][0] + 0.38, POOL[1][1] + 0.38, 0.34]);
    material("weathered-stone") box([POOL[0][0], POOL[0][1], -1], [POOL[1][0], POOL[1][1], 1]);
  }
  translate([FOUNTAIN[0], FOUNTAIN[1], 0]) {
    material("weathered-stone") { box([-0.27, -0.27, -0.6], [0.27, 0.27, 0.6]); box([-0.33, -0.33, 0.52], [0.33, 0.33, 0.62]); }
    material(STONE) translate([0, 0, 0.6]) turned([[0.2, 0], [0.08, 0.08], [0.2, 0.2], [0.2, 0.26], [0.09, 0.36], [0.12, 0.4]], 14);
    material("iron") translate([0, 0, 1]) {
      limb([[0, 0, 0], [0.02, 0, 0.18], [0, 0, 0.33]], [0.035, 0.045, 0.06]);
      limb([[0, 0, 0.33], [0, 0, 0.55]], [0.08, 0.09]);
      ball([0, 0, 0.7], 0.075);
      limb([[0.02, 0, 0.32], [0.18, -0.02, 0.24]], [0.05, 0.03]);
      limb([[-0.07, 0, 0.55], [-0.14, 0.02, 0.42], [-0.05, 0, 0.42]], [0.03, 0.03, 0.03]);
      limb([[-0.2, 0, 0.62], [-0.1, 0.02, 0.45], [0.05, 0.05, 0.5]], [0.03, 0.06, 0.03]);
    }
  }
}

// ---- The curved stone bench behind the fountain
part("bench") material("weathered-stone") translate([0, 15, 0]) {
  translate([0, 0, 0.36]) linear_extrude(0.12) difference() { circle(1.7, $fn = 32); circle(1.2, $fn = 32); translate([-3, -3]) square([6, 3.15]); }
  for (a = [15, 65, 115, 165]) rotate(a) box([1.27, -0.1, -0.3], [1.63, 0.1, 0.4]);
}

// ---- Five terms: a head and shoulders on a post that narrows downwards. Each looks at the fountain.
part("terms") for (t = TERMS) translate([t[0], t[1], 0]) rotate(atan2(FOUNTAIN[1] - t[1], FOUNTAIN[0] - t[0]) + 90) material(STONE) {
  box([-0.24, -0.24, -0.3], [0.24, 0.24, 0.12]);
  hull() { box([-0.14, -0.12, 0.1], [0.14, 0.12, 0.14]); box([-0.23, -0.16, 1.3], [0.23, 0.16, 1.4]); }
  limb([[-0.17, 0, 1.45], [0.17, 0, 1.45]], [0.15, 0.15]);
  limb([[0, 0, 1.55], [0, -0.01, 1.72]], [0.08, 0.07]);
  ball([0, -0.02, 1.86], 0.12, 1.25);
}

// ---- The satyr playing a pipe, at the end of the hornbeam walk, looking back along it
part("satyr") translate([SATYR[0], SATYR[1], 0]) material(STONE) {
  box([-0.42, -0.42, -0.3], [0.42, 0.42, 0.15]);
  box([-0.33, -0.33, 0.1], [0.33, 0.33, 0.86]);
  box([-0.4, -0.4, 0.84], [0.4, 0.4, 0.95]);
  translate([0, 0, 0.95]) {
    limb([[-0.02, 0, 0.05], [0, 0, 0.42], [0.06, 0, 0.8]], [0.06, 0.075, 0.12]);        // the leg that he stands on
    limb([[-0.17, -0.12, 0.04], [-0.06, -0.12, 0.42], [-0.06, 0, 0.8]], [0.05, 0.07, 0.11]); // the leg in front
    limb([[0, 0, 0.82], [0.02, 0, 1.05], [0, 0, 1.3]], [0.16, 0.14, 0.18]);
    limb([[-0.17, 0, 1.34], [0.17, 0, 1.34]], [0.09, 0.09]);
    limb([[0.2, 0, 1.33], [0.3, -0.12, 1.12], [0.02, -0.24, 1.32]], [0.07, 0.055, 0.045]);
    limb([[-0.2, 0, 1.33], [-0.28, -0.14, 1.14], [-0.1, -0.24, 1.36]], [0.07, 0.055, 0.045]);
    bar([0, -0.14, 1.52], [-0.22, -0.3, 1.3], 0.035);                                    // the pipe
    ball([0, -0.03, 1.57], 0.115, 1.2);
    limb([[0.28, 0.05, 1.25], [0.3, 0.05, 0.6], [0.24, 0.06, 0.05]], [0.09, 0.1, 0.16]);   // the skin over his arm, and the stump
  }
}

// ---- A copy of the Medici vase on a pedestal, beside the palace
part("vase") translate([14.4, -20.15, 0]) material(STONE) {
  box([-0.48, -0.48, -0.4], [0.48, 0.48, 0.3]);
  box([-0.33, -0.33, 0.25], [0.33, 0.33, 1.2]);
  box([-0.45, -0.45, 1.16], [0.45, 0.45, 1.28]);
  translate([0, 0, 1.28]) {
    box([-0.2, -0.2, 0], [0.2, 0.2, 0.08]);
    turned([[0.19, 0.07], [0.08, 0.22], [0.12, 0.3], [0.24, 0.36], [0.31, 0.48], [0.27, 0.58], [0.27, 0.86], [0.36, 0.95], [0.39, 1], [0.34, 1.02]], 24);
    for (s = [-1, 1]) limb([[s * 0.29, 0, 0.4], [s * 0.37, 0, 0.52], [s * 0.27, 0, 0.58]], [0.035, 0.035, 0.03]);
  }
}

// ---- The iron pillar from Hampton Court in the sunken garden: openwork on a stone block, with a curved top
part("pillar") translate([-22.2, -3.85, -0.35]) {
  material("weathered-stone") { box([-0.42, -0.42, -0.2], [0.42, 0.42, 0.14]); box([-0.3, -0.3, 0.1], [0.3, 0.3, 0.45]); }
  material("blue-grey-paint") {
    for (x = [-0.18, 0.18], y = [-0.18, 0.18]) bar([x, y, 0.4], [x, y, 2.4], 0.045);
    for (z = [0.45, 0.95, 1.65, 2.35]) box([-0.22, -0.22, z], [0.22, 0.22, z + 0.05]);
    for (a = [0 : 90 : 270]) rotate(a) translate([0, -0.18, 0]) {
      for (z = [0.5, 1, 1.35, 1.7, 2.02]) { bar([-0.16, 0, z], [0.16, 0, z + 0.3], 0.02); bar([0.16, 0, z], [-0.16, 0, z + 0.3], 0.02); }
      for (s = [-1, 1]) { bar([s * 0.18, 0, 2.4], [s * 0.13, 0.05, 2.62], 0.035); bar([s * 0.13, 0.05, 2.62], [0, 0.18, 2.82], 0.035); }
    }
  }
  material("gold-paint") { ball([0, 0, 2.88], 0.08); for (a = [0 : 90 : 270]) rotate(a) translate([0, -0.2, 0]) for (z = [1.3, 1.98]) scale([1, 0.3, 1]) sphere(0.07, $fn = 8); }
}

// ---- The armillary sphere: iron rings on a stone block, with a curved bench behind it
part("armillary-sphere") translate([29.1, -21.85, 0.1]) {
  material("weathered-stone") { box([-0.42, -0.42, -0.4], [0.42, 0.42, 0.08]); box([-0.34, -0.34, 0], [0.34, 0.34, 0.75]); box([-0.4, -0.4, 0.72], [0.4, 0.4, 0.84]); }
  material("black-iron") {
    bar([0, 0, 0.8], [0, 0, 1.0], 0.06);
    translate([0, 0, 1.32]) {
      for (t = [[90, 0, 0], [90, 0, 90], [38, 0, 20], [14, 0, 70], [62, 0, 130]]) rotate([t[0], 0, t[2]]) for (i = [0 : 15])
        bar([0.36 * cos(i * 22.5), 0.36 * sin(i * 22.5), 0], [0.36 * cos(i * 22.5 + 22.5), 0.36 * sin(i * 22.5 + 22.5), 0], 0.03);
      bar([-0.26, 0, -0.32], [0.26, 0, 0.32], 0.02);
    }
  }
  material("weathered-stone") {
    translate([0, 0, 0.36]) linear_extrude(0.12) difference() { circle(4.1, $fn = 48); circle(3.65, $fn = 48); translate([-10, -5]) square([10.2, 10]); }
    for (a = [-80 : 32 : 80]) rotate(a) box([3.7, -0.13, -0.4], [4.05, 0.13, 0.4]);
  }
}
