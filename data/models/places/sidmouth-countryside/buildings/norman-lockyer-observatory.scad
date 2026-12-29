use <openheritage-1.scad>

// Norman Lockyer Observatory, Salcombe Hill.
//
// Metres. x is east, y is north and z is up. Zero is the ground beside the main building.
// Every position, width and height is from the laser survey of 2019, on a grid of half a metre. The doors, the windows, the
// mast and the shutters of the domes are from photographs.

GROUND = 169.0;          // the height above the sea of z = 0

// Main building: a flat roof, with a higher part to the west and a wing to the south
MAIN = [[-10.5, -2.6], [14, 13.2], 3.2];         // [corner, corner, top of the roof]
HIGHER = [[-11.3, 2.5], [0, 13], 3.6];
WING = [[-11.7, -7], [-7.4, -2], 2.9];

// Domes: [x, y, radius, top of the wall, top of the dome, ground]
MOND = [12.2, 1.7, 3.8, 3.4, 6.65, 169.0];
SMALL = [-9.6, -8.5, 2.6, 2.85, 5.35, 168.9];
MCCLEAN = [-23.1, 45.6, 2.95, 3.2, 6.4, 168.1];
KENSINGTON = [-55.4, 3, 2.95, 3.0, 6.0, 167.2];
CONNAUGHT = [39.1, 44.6, 2.75, 3.4, 6.3, 170.0];
VICTORIA = [8.8, 50.6, 2.1, 1.3, 2.95, 169.7];

METAL = "lead";          // the domes are clad in sheets of grey metal
TRIM = "black-iron";    // edges and gear painted black

// A room with a flat roof, a black edge round it and a black foot
module flat(block, walls = "white-paint") {
  from = block[0]; to = block[1]; top = block[2];
  material(walls) box([from.x, from.y, -0.5], [to.x, to.y, top]);
  material(TRIM) difference() {
    box([from.x - 0.12, from.y - 0.12, top - 0.18], [to.x + 0.12, to.y + 0.12, top + 0.05]);
    box([from.x + 0.1, from.y + 0.1, top - 1], [to.x - 0.1, to.y - 0.1, top + 1]);
  }
  material(TRIM) box([from.x - 0.02, from.y - 0.02, -0.5], [to.x + 0.02, to.y + 0.02, 0.15]);
  material("lead") box([from.x + 0.1, from.y + 0.1, top - 0.1], [to.x - 0.1, to.y - 0.1, top + 0.02]);
}

// A small window or a door on a flat wall, in the middle of its place
module pane(width, height, sill, fill = "sash-window") translate([0, 0, sill]) {
  material("white-paint") box([-width / 2 - 0.08, -0.05, -0.08], [width / 2 + 0.08, 0.03, height + 0.08]);
  material(fill) box([-width / 2, -0.07, 0], [width / 2, 0.03, height]);
}

// A round room under a dome. `slot` is the compass bearing that the opening for the telescope faces, and `windows` are the
// bearings of small windows below the dome. A `smooth` dome has neither seams nor gear
module observatory(d, slot = 180, windows = [], wide = 1, smooth = false) translate([d[0], d[1], d[5] - GROUND]) {
  r = d[2]; wall = d[3]; high = d[4] - d[3];
  material("white-paint") translate([0, 0, -0.7]) cylinder(r = r, h = wall + 0.7, $fn = 32);
  material(TRIM) translate([0, 0, -0.7]) cylinder(r = r + 0.03, h = 0.85, $fn = 32);
  material(TRIM) translate([0, 0, wall - 0.14]) cylinder(r = r + 0.14, h = 0.2, $fn = 32);
  material(METAL) translate([0, 0, wall]) dome(r + 0.06, high, sides = 32, rings = 9);
  if (!smooth) material("slate") for (k = [0 : 22.5 : 179]) intersection() {   // the seams between the sheets
    translate([0, 0, wall]) dome(r + 0.1, high + 0.04, sides = 32, rings = 9);
    rotate([0, 0, k]) box([-0.035, -r - 1, wall], [0.035, r + 1, wall + high + 1]);
  }
  if (!smooth) rotate([0, 0, 180 - slot]) {
    material(METAL) intersection() {   // the shutter stands a little out from the dome
      translate([0, 0, wall]) dome(r + 0.34, high + 0.27, sides = 32, rings = 9);
      box([-wide / 2, -r - 1, wall], [wide / 2, 0.5, wall + high + 1]);
    }
    material(TRIM) for (side = [-1, 1]) intersection() {
      translate([0, 0, wall]) dome(r + 0.37, high + 0.3, sides = 32, rings = 9);
      box([side * wide / 2 - 0.05, -r - 1, wall], [side * wide / 2 + 0.05, 0.5, wall + high + 1]);
    }
    material(TRIM) for (end = [0.45, -0.5]) box([-wide, end - 0.05, wall + high + 0.24], [wide, end + 0.05, wall + high + 0.36]);
  }
  for (at = windows) rotate([0, 0, 180 - at]) for (side = [-0.3, 0.3]) translate([side, -r - 0.01, 0]) pane(0.5, 0.65, wall - 1);
}

// The low room beside a dome: [corner, corner, top], on the dome's own ground
module annex(d, from, to, top) translate([0, 0, d[5] - GROUND]) flat([from, to, top]);

// A square lattice mast
module mast(at, height, width = 0.32) translate(at) material("iron") {
  for (x = [-1, 1], y = [-1, 1]) box([x * width / 2 - 0.025, y * width / 2 - 0.025, 0], [x * width / 2 + 0.025, y * width / 2 + 0.025, height]);
  step = 0.5;
  for (z = [0 : step : height - step], side = [0 : 90 : 270]) rotate([0, 0, side]) translate([0, -width / 2, z]) {
    box([-width / 2, -0.015, 0], [width / 2, 0.015, 0.03]);
    multmatrix([[1, 0, width / step, -width / 2], [0, 1, 0, 0], [0, 0, 1, 0]]) box([-0.015, -0.015, 0], [0.015, 0.015, step]);
  }
}

part("main-building") {
  flat(MAIN); flat(HIGHER); flat(WING);
  stand([MAIN[0].x, MAIN[0].y], [MAIN[1].x, MAIN[0].y]) {   // the south wall, with x measured from its west end
    for (along = [6.1, 7.1, 9.6]) translate([along, 0, 0]) pane(0.5, 0.9, 1.3);
    translate([12.4, 0, 0]) {   // the way in, between two white panels, of which the left one has a window
      material("white-paint") box([-1.35, -0.06, 0.05], [1.35, 0.03, 2.2]);
      material("shadow") box([-0.4, -0.08, 0.1], [0.4, 0.03, 2.1]);
      translate([-0.85, -0.03, 0]) pane(0.5, 1.05, 0.95, "sash-window");
    }
    for (along = [10.9, 14.1]) translate([along, 0, 1.75]) rotate([90, 0, 0]) material("blue-paint") cylinder(r = 0.2, h = 0.05, $fn = 16);
    translate([21.3, 0, 0]) material("white-paint") box([-0.45, -0.05, 0.1], [0.45, 0.03, 2]);
    for (along = [16.2, 19.4]) translate([along, 0, 0]) pane(1.3, 1, 1.2, "shadow");
  }
  mast([-0.5, MAIN[0].y - 0.35, 0], 9.6);
}
// A black fence of posts and two rails beside the drive. Where it runs is from the survey and a photograph
FENCE = [[-62.8, -24.6, -1.84], [-64.5, -19.5, -1.96], [-66.4, -14.6, -2.17], [-70.4, -5, -2.41], [-74.6, 4.7, -2.3], [-76.6, 9, -2.86]];
part("fence") material(TRIM) for (i = [0 : len(FENCE) - 2]) {
  from = FENCE[i]; to = FENCE[i + 1]; posts = ceil(norm(to - from) / 2);
  for (k = [0 : posts]) translate(from + (to - from) * k / posts) box([-0.06, -0.06, -0.4], [0.06, 0.06, 1.1]);
  for (up = [0.5, 0.95]) hull() for (p = [from, to]) translate([p.x, p.y, p.z + up]) box([-0.03, -0.03, 0], [0.03, 0.03, 0.12]);
}
part("mond-dome") observatory(MOND, smooth = true);
part("small-dome") observatory(SMALL, 270, [150]);
part("mcclean-dome") {
  observatory(MCCLEAN, 230, [215, 290]);
  annex(MCCLEAN, [-24.8, 47.5], [-21.3, 52.6], 2.8);
  translate([0, 0, MCCLEAN[5] - GROUND]) stand([-24.8, 52.6], [-24.8, 47.5]) translate([2.4, 0, 0]) pane(1, 2.1, 0.1, "white-paint");
}
part("kensington-dome") {
  observatory(KENSINGTON, 180);
  annex(KENSINGTON, [-56.9, 5], [-53.4, 9.2], 2.5);
  translate([0, 0, KENSINGTON[5] - GROUND]) {
    stand([-53.4, 9.2], [-56.9, 9.2]) for (along = [0.9, 2.5]) translate([along, 0, 0]) pane(0.9, 0.7, 1.2);
    stand([-56.9, 9.2], [-56.9, 5]) translate([2.6, 0, 0]) pane(0.8, 2, 0.1, "shadow");
  }
  translate([-54.9, 9.75, KENSINGTON[5] - GROUND]) material(TRIM) {   // a hoist from an old telescope stands outside
    for (x = [-0.4, 0.4]) box([x - 0.06, -0.06, 0], [x + 0.06, 0.06, 3.3]);
    box([-0.46, -0.06, 3.2], [0.46, 0.06, 3.32]);
    box([-0.2, -0.12, 1.3], [0.2, 0.12, 1.7]);
  }
}
part("connaught-dome") {
  observatory(CONNAUGHT, 180, [215]);
  annex(CONNAUGHT, [35.6, 46.4], [42.5, 51.6], 2.9);
}
part("victoria-dome") observatory(VICTORIA, 180, wide = 0.7);
