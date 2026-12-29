// Holy Trinity, Little Bollington: a stone nave and chancel, with a bellcote on the west gable and a black-and-white porch.
// Lengths are in metres. x runs along the nave, and the chancel is at the plus end. Plan and heights are from the laser
// survey, and the rest is from photographs.

use <openheritage-1.scad>

WALLS = "buff-sandstone";
DRESSED = "grey-sandstone";
ROOF = "dark-clay-tile";
NAVE = [[-12.6, -3.7], [5.6, 4]];
CHANCEL = [[5.4, -3.5], [12.8, 2.7]];
ARCHES = [6.3, 10.3, 14.3]; // how far along the south wall
PORCH = [[-9.2, 3.8], [-6, 6.5]];

module coping(wide, eaves, ridge) material(DRESSED) slab(0.42, 0.12) polygon([
  [-0.25, eaves - 0.35], [0.12, eaves - 0.35], [wide / 2, ridge - 0.12], [wide - 0.12, eaves - 0.35], [wide + 0.25, eaves - 0.35],
  [wide + 0.25, eaves + 0.1], [wide / 2, ridge + 0.32], [-0.25, eaves + 0.1]]);
module lancet(w, h, z, deep = 0.22) translate([0, 0, z]) opening("pointed", w, h, depth = deep, fill = "leaded-window", ring = DRESSED, ring_width = 0.13, sill = DRESSED);

module south() stand(NAVE[0], [NAVE[1][0], NAVE[0][1]]) children();

// A wide pointed arch, too low for arch() to draw
module low_arch(half, foot, rise) polygon([for (p = [[-1, 0], [-0.86, 0.34], [-0.62, 0.65], [-0.32, 0.88], [0, 1], [0.32, 0.88], [0.62, 0.65], [0.86, 0.34], [1, 0]]) [p[0] * half, foot + p[1] * rise]]);

// Gravestones in the grass. Where each one stands is a guess.
part("gravestones") for (k = [0 : 25]) {
  row = floor(k / 9);
  x = k < 21 ? -5 + 2.5 * (k % 9) + 0.6 * sin(k * 131) : -21 + 1.9 * (k - 21);
  y = k < 21 ? -8 - 3.2 * row + 0.5 * sin(k * 77) : 8 + 1.6 * sin(k * 97);
  high = 0.85 + 0.35 * sin(k * 53) ^ 2;
  wide = 0.62 + 0.14 * sin(k * 29);
  stuff = ["darkened-stone", "granite", "weathered-stone", "darkened-stone", "basalt"][(k * 7) % 5];
  translate([x, y, 0]) rotate([0, 0, 90 + 4 * sin(k * 61)]) material(stuff) {
    slab(0.12) translate([0, -0.3]) arch(k % 3 == 0 ? "pointed" : "segmental", wide, high + 0.3, k % 3 == 0 ? wide * 0.6 : 0.12);
    box([-wide / 2 - 0.08, -0.08, -0.3], [wide / 2 + 0.08, 0.2, 0.1]);
  }
}
// Three crosses among them
part("gravestones") for (at = [[-15.5, 6.2, 1.7], [2, -14.6, 1.5], [13, -7.4, 1.6]]) translate([at[0], at[1], 0]) material("darkened-stone") {
  box([-0.35, -0.35, -0.3], [0.35, 0.35, 0.22]);
  box([-0.07, -0.08, 0.2], [0.07, 0.08, at[2]]);
  box([-0.07, -0.32, at[2] - 0.5], [0.07, 0.32, at[2] - 0.34]);
}

part("church") {
  openings() {
    union() {
      house(NAVE[0], NAVE[1], 4, 8, walls = WALLS, roof = ROOF, overhang = 0.15, base = -0.4);
      house(CHANCEL[0], CHANCEL[1], 3.9, 7, walls = WALLS, roof = ROOF, overhang = 0.15, base = -0.4);
      house([5.6, 2], [9.4, 6], 3.4, 5.6, walls = WALLS, roof = ROOF, along = "y", overhang = 0.1, base = -0.4);
    }
    stand([NAVE[0][0], NAVE[1][1]], NAVE[0]) translate([3.85, 0, 0]) for (x = [-0.8, 0.8]) translate([x, 0, 0]) lancet(0.62, 3.6, 1.7);
    stand([12.8, -3.5], [12.8, 2.7]) translate([3.1, 0, 0]) for (x = [-1, 0, 1]) translate([x, 0, 0]) lancet(0.6, x == 0 ? 2.8 : 2.2, 1.8);
    south() for (x = ARCHES) translate([x, 0, 0]) lancet(0.75, 1.65, 1.35);
    stand(CHANCEL[0], [12.8, -3.5]) for (x = [2.6, 5.2]) translate([x, 0, 0]) lancet(0.5, 1.6, 1.4);
    stand(NAVE[1], [NAVE[0][0], NAVE[1][1]]) for (x = [1.4, 4, 6.2, 8.4, 10.2, 16.8]) translate([x, 0, 0]) lancet(0.45, 1.6, 1.5);
  }
  stand([NAVE[0][0], NAVE[1][1]], NAVE[0]) coping(7.7, 4, 8);
  stand([5.6, NAVE[0][1]], NAVE[1]) coping(7.7, 4, 8);
  stand([12.8, -3.5], [12.8, 2.7]) coping(6.2, 3.9, 7);

  // Along the south wall, wide arches stand out on short piers
  south() {
    for (x = ARCHES) translate([x, 0, 0]) material(DRESSED) slab(0.1, 0.42) difference() {
      low_arch(1.95, 1.95, 1.6);
      translate([0, -0.05]) low_arch(1.68, 1.95, 1.36);
    }
    for (x = [ARCHES[0] - 2, ARCHES[0] + 2, ARCHES[1] + 2, ARCHES[2] + 2]) translate([x, 0, 0]) {
      material(DRESSED) { box([-0.3, -0.42, -0.4], [0.3, 0.1, 1.86]); box([-0.38, -0.5, 1.8], [0.38, 0.1, 2]); }
    }
    material(WALLS) box([0, -0.12, -0.4], [18.2, 0.1, 0.45]);
  }
  stand([5.6, -3.7], [5.6, -3.4]) translate([0, 0, 0]) material(WALLS) buttress(0.7, [[0.9, 1.6], [0.5, 2.8]], base = -0.4);

  // The porch, in black timber and white plaster
  translate([PORCH[0][0], PORCH[0][1], 0]) {
    w = PORCH[1][0] - PORCH[0][0];
    d = PORCH[1][1] - PORCH[0][1];
    material("white-paint") box([0.06, 0, 0.25], [w - 0.06, d - 0.06, 2.35]);
    material(WALLS) box([-0.04, 0, -0.4], [w + 0.04, d + 0.04, 0.28]);
    material("black-iron") {
      for (face = [[[w, d], [0, d], w], [[0, d], [0, 0], d], [[w, 0], [w, d], d]]) stand(face[0], face[1]) {
        long = face[2];
        for (z = [0.28, 2.2]) translate([0, z]) box([0, -0.03, z], [long, 0.06, z + 0.17]);
        for (x = [0, long / 2 - 0.62, long / 2 + 0.45, long - 0.17]) box([x, -0.03, 0.28], [x + 0.17, 0.06, 2.3]);
        box([0, -0.03, 1.2], [long / 2 - 0.5, 0.06, 1.34]);
        box([long / 2 + 0.5, -0.03, 1.2], [long, 0.06, 1.34]);
        // Slanting stripes in each panel
        for (side = [0, 1], z = [0.5 : 0.36 : 1.95]) if (abs(z - 1.25) > 0.12) {
          a = side == 0 ? 0.17 : long / 2 + 0.62;
          b = side == 0 ? long / 2 - 0.62 : long - 0.17;
          up = (z > 1.25 ? 1 : -1) * (side == 0 ? 1 : -1) * 0.28;
          slab(0.05, 0.02) polygon([[a, z - up / 2], [b, z + up / 2], [b, z + up / 2 + 0.16], [a, z - up / 2 + 0.16]]);
        }
      }
      // The door in the front
      stand([w, d], [0, d]) translate([w / 2, 0, 0]) for (x = [-0.4, 0, 0.32]) slab(0.05, 0.035) translate([x, 0.25]) square([0.08, 1.95]);
    }
    // Its roof runs down from the roof of the nave to a level edge, and slopes at both sides
    material(ROOF) hull() {
      box([-0.28, -0.3, 2.34], [w + 0.28, d + 0.28, 2.42]);
      box([0.75, -1.3, 4.95], [w - 0.75, -0.95, 5]);
    }
  }

  // The bellcote, with an opening for its two bells and a cock on top
  translate([-12.25, 0.15, 0]) {
    openings() {
      union() {
        material(DRESSED) rotate([90, 0, 90]) translate([0, 0, -0.42]) linear_extrude(0.84) polygon([[-1, 6.9], [1, 6.9], [1, 8.35], [0.78, 8.6], [0.78, 10], [0, 11], [-0.78, 10], [-0.78, 8.6], [-1, 8.35]]);
        material(DRESSED) for (side = [-1, 1]) rotate([90, 0, 90]) translate([0, 0, -0.55]) linear_extrude(1.1) polygon([[side * 0.95, 9.75], [side * 0.95, 9.95], [0, 11.15], [0, 10.9]]);
      }
      stand([-0.42, 0.78], [-0.42, -0.78]) translate([0.78, 0, 8.7]) opening("pointed", 0.8, 1.4, depth = 1, sides = DRESSED);
    }
    material("black-iron") { box([-0.02, -0.02, 11], [0.02, 0.02, 12.1]); box([-0.02, -0.3, 11.4], [0.02, 0.3, 11.43]); box([-0.3, -0.02, 11.4], [0.3, 0.02, 11.43]);
      rotate([90, 0, 90]) translate([0, 0, -0.02]) linear_extrude(0.04) polygon([[-0.3, 12.1], [-0.28, 12.45], [-0.05, 12.2], [0.12, 12.4], [0.25, 12.35], [0.12, 12.05], [-0.1, 12]]); }
    material("lead") translate([0, 0, 8.95]) turned([[0.3, 0], [0.26, 0.15], [0.17, 0.4], [0, 0.5]], 10);
  }
}
// Leaves: small flat tufts at each of these points, in three greens, turned every way
module leaves(points, size, seed) {
  r = rands(0, 1, len(points) * 4, seed);
  for (green = [["hedge", 0, 6], ["rough-turf", 6, 9], ["grass", 9, 10]]) material(green[0]) for (i = [0 : len(points) - 1]) if (i * 7 % 10 >= green[1] && i * 7 % 10 < green[2])
    translate(points[i]) rotate([360 * r[4 * i], 360 * r[4 * i + 1], 360 * r[4 * i + 2]]) scale(size * (0.7 + 0.6 * r[4 * i + 3]) * [1, 0.8, 0.35]) sphere(1, $fn = 5);
}
// The dark yew between the porch and the road, as the photograph has it
part("gravestones") translate([-2.2, 9.6, 0]) {
  material("dark-timber") cylinder(r1 = 0.4, r2 = 0.25, h = 4, $fn = 9);
  y = rands(0, 1, 1500, 77);
  leaves([for (i = [0 : 359]) let (h = y[i], a = 360 * y[i + 400], out = 2.9 * pow(1 - h, 0.6) * (0.5 + 0.5 * y[i + 800])) [out * cos(a), out * sin(a), 1.7 + 7.2 * h]], 0.62, 78);
}
