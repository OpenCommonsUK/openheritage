// Horsey Windpump. Lengths are in metres, x is east, y is north and zero is the middle of the tower at ele 0.82.

use <openheritage-1.scad>

// The cap turns with the wind. These two numbers turn it and the sails.
SAILS_AZ = 45;   // compass direction that the sails face
SAIL_TURN = 20;  // how far the X of the sails is from upright

BRICK = "old-brick";
GAP = 32;        // the gallery stops this far each side of the front (photograph commons-114516215)
R0 = 3.95;       // radius at the ground (laser survey)
BATTER = 0.105;  // how much the radius shrinks in each metre up (laser survey)
TOP = 11.5;      // top of the brickwork (laser survey)
GALLERY = 12.2;  // floor of the gallery (laser survey)
GALLERY_R = 4.0;
HUB = 13.9;      // middle of the sails (laser survey)
HUB_OUT = 4.1;   // from the middle of the tower (laser survey)
SAIL = 10.9;     // hub to tip (highest tip 24.8 in the laser survey)
FAN = [-5.0, 0, 16.7];  // middle of the fantail, behind the middle of the tower (laser survey and photographs)

function radius(z) = R0 - BATTER * z;

// compass direction, height of the sill, width, height (from photographs)
WINDOWS = [[100, 1.3, 1.1, 1.4], [195, 1.3, 1.1, 1.4], [255, 5.3, 1.0, 1.25],
           [345, 8.2, 1.0, 1.25], [90, 10.1, 0.7, 0.85]];
DOOR_AZ = 345;
TIES = [[25, 3.9], [305, 3.9], [130, 4.0], [215, 4.0], [20, 7.0], [200, 7.0], [290, 8.0]];

// stands what follows on the leaning wall, facing out towards a compass direction
module on_wall(az, z) rotate([0, 0, 180 - az]) translate([0, -radius(z) + 0.02, z])
  multmatrix([[1, 0, 0, 0], [0, 1, BATTER, 0], [0, 0, 1, 0]]) children();

module hole(w, h) translate([0, 0.24, 0]) rotate([90, 0, 0]) linear_extrude(0.7) arch("segmental", w, h, w * 0.14);

module brick_head(w, h) material("dark-red-brick") translate([0, 0.1, 0]) rotate([90, 0, 0]) linear_extrude(0.14)
  difference() {
    translate([0, h - 0.5]) arch("segmental", w + 0.36, 0.72, w * 0.16);
    arch("segmental", w, h, w * 0.14);
    translate([-w, 0]) square([2 * w, h - 0.3]);
  }

module tower() {
  material(BRICK) difference() {
    translate([0, 0, -0.6]) cylinder(h = TOP + 0.6, r1 = radius(-0.6), r2 = radius(TOP), $fn = 48);
    for (w = WINDOWS) on_wall(w[0], w[1]) hole(w[2], w[3]);
    on_wall(DOOR_AZ, 0) hole(1.45, 2.85);
  }
  for (w = WINDOWS) {
    on_wall(w[0], w[1]) {
      translate([0, 0.2, 0]) sash_window(w[2], w[3], panes = [4, 2], kind = "segmental", rise = w[2] * 0.14);
      material("white-paint") translate([-w[2] / 2 - 0.08, -0.08, -0.1]) cube([w[2] + 0.16, 0.34, 0.11]);
    }
    on_wall(w[0], w[1]) brick_head(w[2], w[3]);
  }
  on_wall(DOOR_AZ, 0) { door(); brick_head(1.45, 2.85); }
  material("concrete") on_wall(100, 5.0) translate([-0.3, -0.02, -0.35]) cube([0.6, 0.08, 0.7]);  // blank plaque
  // grey rendered plinth
  material("concrete") difference() {
    translate([0, 0, -0.6]) cylinder(h = 1.5, r1 = radius(-0.6) + 0.07, r2 = radius(0.9) + 0.07, $fn = 48);
    on_wall(DOOR_AZ, 0) translate([-0.73, -0.6, -0.1]) cube([1.46, 1.1, 1.5]);
  }
  material("black-iron") for (t = TIES) on_wall(t[0], t[1]) rotate([90, 0, 0]) translate([0, 0, -0.06])
    cylinder(r = 0.14, h = 0.12, $fn = 12);
}

module door() {
  material("fresh-white-paint") {
    for (s = [-1, 1]) translate([s * 0.355 - 0.345, 0.17, -0.05]) cube([0.69, 0.07, 2.2]);
    translate([-0.73, 0.14, 2.14]) cube([1.46, 0.1, 0.12]);
    for (x = [-0.72, -0.25, 0.21, 0.66]) translate([x, 0.16, 2.2]) cube([0.06, 0.08, 0.55]);
    translate([-0.7, 0.16, 2.52]) cube([1.4, 0.06, 0.04]);
  }
  material("window-glass") translate([-0.7, 0.2, 2.24]) cube([1.4, 0.04, 0.55]);
  material("black-iron") translate([0.08, 0.13, 1.05]) cube([0.07, 0.06, 0.16]);
}

// whether a direction, in degrees from the front, is clear of the gap in the gallery
function clear(a, gap) = min(a % 360, 360 - a % 360) >= gap;

// an open ring of bars, stopping `gap` degrees each side of +x
module ring(r, z, thick, gap = 0, n = 32) for (i = [0 : n - 1]) {
  a = gap + i * (360 - 2 * gap) / n;
  b = gap + (i + 1) * (360 - 2 * gap) / n;
  bar([r * cos(a), r * sin(a), z], [r * cos(b), r * sin(b), z], thick);
}

// The white skirt, the floor on its brackets and the railing. The floor and railing stop `gap` degrees each side of +x.
module gallery(r, floor_z, skirt_r, skirt_low, gap = 32, post_high = 1.0, n = 32) {
  material("fresh-white-paint") {
    difference() {
      translate([0, 0, skirt_low]) cylinder(r = skirt_r, h = floor_z - skirt_low, $fn = 48);
      translate([0, 0, skirt_low - 0.1]) cylinder(r = skirt_r - 0.14, h = floor_z - skirt_low + 0.2, $fn = 48);
    }
    for (i = [0 : 47]) rotate([0, 0, i * 7.5])  // upright joints of the boards
      translate([skirt_r - 0.03, -0.02, skirt_low]) cube([0.06, 0.04, floor_z - skirt_low]);
    translate([0, 0, floor_z - 0.08]) difference() {
      cylinder(r = r, h = 0.16, $fn = 48);
      translate([0, 0, -0.1]) cylinder(r = 2.4, h = 0.4, $fn = 48);
      translate([0, 0, -0.1]) linear_extrude(0.4)
        polygon([[0, 0], [2 * r * cos(gap), -2 * r * sin(gap)], [2 * r, 0], [2 * r * cos(gap), 2 * r * sin(gap)]]);
    }
    for (i = [0 : 15]) if (clear(i * 22.5 + 8, gap)) rotate([0, 0, i * 22.5 + 8]) {
      bar([skirt_r, 0, floor_z - 0.8], [r - 0.15, 0, floor_z - 0.1], 0.12);
      bar([skirt_r - 0.1, 0, floor_z - 0.15], [r, 0, floor_z - 0.15], 0.13);
    }
    for (i = [0 : n]) rotate([0, 0, gap + i * (360 - 2 * gap) / n])
      translate([r - 0.12, -0.04, floor_z]) cube([0.08, 0.08, post_high]);
    for (i = [0 : 2 * n - 1]) if (clear((i + 0.5) * 180 / n, gap + 1)) rotate([0, 0, (i + 0.5) * 180 / n])
      translate([r - 0.11, -0.02, floor_z]) cube([0.045, 0.045, post_high]);
    ring(r - 0.08, floor_z + post_high, 0.1, gap);
    ring(r - 0.08, floor_z + post_high * 0.5, 0.06, gap);
  }
}

// A point on the side of a cap's section, [x, half width, height], at height h. The profile has 12 straight sides.
function cap_point(s, k) = [s[1] * cos(k * 15), s[2] * pow(max(0, sin(k * 15)), 0.8)];
function cap_half(s, h, k = 0) = k >= 5 || cap_point(s, k + 1)[1] >= h
  ? cap_point(s, k)[0] + (cap_point(s, k + 1)[0] - cap_point(s, k)[0])
      * (h - cap_point(s, k)[1]) / (cap_point(s, k + 1)[1] - cap_point(s, k)[1])
  : cap_half(s, h, k + 1);
function cap_top(s, y, k = 6) = k <= 0 || cap_point(s, k - 1)[0] >= abs(y) ? cap_point(s, k)[1]
  + (cap_point(s, max(0, k - 1))[1] - cap_point(s, k)[1]) * (abs(y) - cap_point(s, k)[0])
      / max(0.01, cap_point(s, max(0, k - 1))[0] - cap_point(s, k)[0])
  : cap_top(s, y, k - 1);

// A cap like an upturned boat, its front towards +x. Each section is [x, half width, height], from back to front.
// Level board lines run along its sides, upright ones down its front, and there is a window in its back.
module boat_cap(base, sections, board = 0.18, window = 0.6, sill = 0.8) {
  module section(s) translate([s[0], 0, base]) rotate([90, 0, 90]) linear_extrude(0.02)
    polygon([for (k = [0 : 12]) cap_point(s, k)]);
  back = sections[0];
  front = sections[len(sections) - 1];
  material("fresh-white-paint") {
    for (i = [0 : len(sections) - 2]) hull() { section(sections[i]); section(sections[i + 1]); }
    for (i = [0 : len(sections) - 2])
      bar([sections[i][0], 0, base + sections[i][2]], [sections[i + 1][0], 0, base + sections[i + 1][2]], 0.14);
  }
  material("white-paint") {
    for (i = [0 : len(sections) - 2], h = [board : board : 2.95], side = [-1, 1]) {
      a = sections[i];
      b = sections[i + 1];
      if (h < a[2] - 0.05 && h < b[2] - 0.05)
        bar([a[0], side * cap_half(a, h), base + h], [b[0], side * cap_half(b, h), base + h], 0.035);
    }
    for (y = [-front[1] + 0.2 : board : front[1] - 0.2])
      translate([front[0] + 0.01, y - 0.012, base + 0.1]) cube([0.025, 0.025, cap_top(front, y) - 0.15]);
    translate([back[0] - 0.05, -window / 2 - 0.07, base + sill - 0.07]) cube([0.06, window + 0.14, window + 0.14]);
  }
  material("window-glass") translate([back[0] - 0.07, -window / 2, base + sill]) cube([0.03, window, window]);
  material("fresh-white-paint") {
    translate([back[0] - 0.09, -0.02, base + sill]) cube([0.03, 0.04, window]);
    translate([back[0] - 0.09, -window / 2, base + sill + window / 2 - 0.02]) cube([0.03, window, 0.04]);
  }
}

// One patent sail, pointing up from the hub at zero. It faces +x, and its wider, driving side is at +y.
// The shutters are open, so only thin slats show, edge on.
module patent_sail(length, inner = 2.0, narrow = 0.65, wide = 1.6, twist = [22, 6], gap = 0.55,
                   slat = 0.22, slant = 26) {
  n = floor((length - inner) / gap);
  step = (length - inner) / n;
  function z(i) = inner + i * step;
  function tw(i) = twist[0] + (twist[1] - twist[0]) * i / n;
  function at(i, y) = [-y * sin(tw(i)) + 0.08, y * cos(tw(i)), z(i)];
  material("fresh-white-paint") {
    hull() {
      translate([-0.18, -0.2, -0.2]) cube([0.36, 0.4, 0.1]);
      translate([-0.07, -0.08, length - 0.1]) cube([0.14, 0.16, 0.1]);
    }
    for (i = [0 : n]) {
      bar(at(i, -narrow), at(i, wide), 0.085);
      if (i < n) {
        bar(at(i, -narrow), at(i + 1, -narrow), 0.07);
        bar(at(i, wide), at(i + 1, wide), 0.07);
      }
    }
    // the shutters, open: a thin slat between each pair of bars, left out at the very tip
    for (i = [0 : n - 2], j = [1.5])
      translate([0.08, 0, z(i) + j * step / 3]) rotate([0, 0, tw(i + j / 3)]) {
        if (i < n - 3) translate([0, 0.1, 0]) rotate([0, slant, 0]) translate([-slat / 2, 0, -0.01])
          cube([slat, wide - 0.1, 0.02]);
        translate([0, -narrow, 0]) rotate([0, slant, 0]) translate([-slat / 2, 0, -0.01]) cube([slat, narrow - 0.1, 0.02]);
      }
  }
}

module sails(x, z, turn) translate([x, 0, z]) {
  for (i = [0 : 3]) rotate([turn + i * 90, 0, 0]) translate([i % 2 * 0.14, 0, 0]) patent_sail(SAIL);
  material("black-iron") translate([-1.2, 0, 0]) rotate([0, 90, 0]) cylinder(r = 0.3, h = 1.6, $fn = 16);
  material("black-iron") translate([-0.25, 0, 0]) rotate([0, 90, 0]) cylinder(r = 0.5, h = 0.55, $fn = 16);
  material("fresh-white-paint") for (i = [0 : 3]) rotate([turn + 45 + i * 90, 0, 0]) {  // the spider and its rods
    bar([0.6, 0, 0], [0.45, 0, 1.15], 0.11);
    bar([0.45, 0, 1.15], [0.2, -0.75, 1.95], 0.05);
  }
  material("black-iron") translate([0.3, 0, 0]) rotate([0, 90, 0]) cylinder(r = 0.14, h = 0.55, $fn = 10);
}

// The wheel of a fantail, in the x-z plane: broad blades from `hub` of the radius, with two dark red stripes near each tip.
module fantail(radius, blades = 8, hub = 0.42, inner = 0.35, outer = 1.15, pitch = 18) {
  r0 = hub * radius;
  for (i = [0 : blades - 1]) rotate([0, i * 360 / blades + 10, 0]) {
    rotate([0, 0, pitch]) {
      material("fresh-white-paint") translate([0, 0.025, 0]) rotate([90, 0, 0]) linear_extrude(0.05)
        polygon([[-inner / 2, r0], [inner / 2, r0], [outer / 2, radius * 0.97], [0, radius], [-outer / 2, radius * 0.97]]);
      material("dark-red-paint") for (s = [-1, 1]) translate([0, 0.035, 0]) rotate([90, 0, 0]) linear_extrude(0.07)
        polygon([[s * 0.15 - 0.045, radius * 0.64], [s * 0.15 + 0.045, radius * 0.64],
                 [s * 0.29 + 0.065, radius * 0.95], [s * 0.29 - 0.065, radius * 0.95]]);
    }
    material("fresh-white-paint") bar([0, 0, 0], [0, 0, r0 + 0.05], 0.09);
  }
  material("black-iron") rotate([90, 0, 0]) cylinder(r = 0.2, h = 0.7, center = true, $fn = 12);
  material("fresh-white-paint") for (i = [0 : 15])
    bar([r0 * cos(i * 22.5), 0, r0 * sin(i * 22.5)], [r0 * cos((i + 1) * 22.5), 0, r0 * sin((i + 1) * 22.5)], 0.07);
}

// the fantail's frame on the back of the gallery, and the tail pole down the back of the tower
module tail() {
  material("fresh-white-paint") for (s = [-1, 1]) {
    bar([-3.0, s * 1.2, GALLERY], [-5.9, s * 1.0, GALLERY], 0.18);
    bar([-3.6, s * 1.2, GALLERY], [FAN[0], s * 0.42, FAN[2]], 0.16);
    bar([-5.85, s * 1.0, GALLERY], [FAN[0], s * 0.42, FAN[2]], 0.16);
    bar([-4.15, s * 0.93, 14.1], [-5.5, s * 0.76, 14.1], 0.1);
    bar([-4.15, s * 0.93, 14.1], [-5.85, s * 1.0, GALLERY], 0.07);
    bar([-3.4, s * 1.7, TOP], [-4.85, 0, 6.6], 0.12);
    bar([-5.6, s * 1.0, GALLERY], [-4.95, 0, 9.0], 0.1);
  }
  material("fresh-white-paint") {
    bar([-4.15, -0.93, 14.1], [-4.15, 0.93, 14.1], 0.1);
    bar([-5.9, -1.05, GALLERY], [-5.9, 1.05, GALLERY], 0.14);
    bar([FAN[0], -0.45, FAN[2]], [FAN[0], 0.45, FAN[2]], 0.14);
    bar([-5.25, 0, GALLERY], [-4.7, 0, 3.4], 0.2);
  }
  material("black-iron") {  // the chain wheel and its chain
    for (i = [0 : 15])
      bar([-5.45, 0.35 + 0.55 * cos(i * 22.5), 11.3 + 0.55 * sin(i * 22.5)],
          [-5.45, 0.35 + 0.55 * cos((i + 1) * 22.5), 11.3 + 0.55 * sin((i + 1) * 22.5)], 0.07);
    for (i = [0 : 3]) bar([-5.45, 0.35, 11.3], [-5.45, 0.35 + 0.55 * cos(i * 90), 11.3 + 0.55 * sin(i * 90)], 0.05);
    bar([-5.45, -0.2, 11.3], [-5.0, -0.2, 3.4], 0.04);
    bar([-5.45, 0.9, 11.3], [-5.0, 0.3, 3.4], 0.04);
  }
}

part("mill") {
  tower();
  rotate([0, 0, 90 - SAILS_AZ]) {
    gallery(GALLERY_R, GALLERY, 3.12, 10.95, GAP);
    boat_cap(GALLERY, [[-3.1, 2.1, 2.0], [-2.2, 2.75, 2.4], [-0.8, 3.05, 2.75], [0.8, 3.0, 2.95],
                       [2.3, 2.65, 3.0], [3.15, 2.1, 2.8]]);
    sails(HUB_OUT, HUB, SAIL_TURN);
    translate(FAN) fantail(1.7);
    tail();
  }
}

// The small pale hut west of the mill. Its size is a guess from photographs.
HUT_WALL = 1.3;
HUT_RISE = 1.1;
module hut_roof(r, long) scale([1, 1, HUT_RISE / 2.4]) rotate([0, 90, 0])
  difference() {
    cylinder(r = r, h = long, $fn = 24);
    translate([0, -r - 0.1, -0.1]) cube([r + 0.1, 2 * r + 0.2, long + 0.2]);
  }
part("hut") {
  material("white-paint") translate([-7.5, -3, -0.5]) cube([3.3, 4.5, HUT_WALL + 0.5]);
  material("fresh-white-paint") for (z = [0.12 : 0.18 : HUT_WALL - 0.05])
    translate([-7.52, -3.02, z]) cube([3.34, 4.54, 0.04]);
  material("lead") translate([-7.65, -0.75, HUT_WALL]) {
    hut_roof(2.4, 3.6);
    for (x = [0 : 0.15 : 3.55]) translate([x, 0, 0]) hut_roof(2.425, 0.05);
  }
}
