// Boswell’s Court. Lengths are in metres, and zero is 98 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "mixed-stone";
// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 3) {
  material(WALL) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(WALL) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots)
    translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.6, $fn = 8);
}

// Steps up both sides of each gable, for a roof whose ridge runs along x or y.
module crow_steps(from, to, eaves, ridge, along = "x", thick = 0.55, ends = [1, 1], count = 7) {
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1) translate([end == 0 ? -long / 2 - 0.05 : long / 2 + 0.05 - thick, 0, 0])
    material(WALL) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6))) box([0, -y - 0.1, eaves - 0.3], [thick, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// Drawn from commons-130356979: seven windows wide, with ledges between the floors and five stone dormers.
BASE = -4;
TRIM = "fine-ashlar";
// The black bars of a sash window.
module dark_sash(x, z, wide, high) translate([x, -0.02, z]) {
  material("black-iron") { for (k = [-1.5, -0.5, 0.5, 1.5]) box([k * wide / 3 - 0.018, 0, 0], [k * wide / 3 + 0.018, 0.1, high]); for (k = [0 : 4]) box([-wide / 2, 0, k * high / 4 - 0.02], [wide / 2, 0.1, k * high / 4 + (k == 2 ? 0.05 : 0.02)]); }
}
NORTH = 7;
FROM = [-6.7, -0.6];
TO = [7.4, NORTH];
BAYS = [1.3, 3.2, 5.1, 7, 8.9, 10.8, 12.7];

part("house") {
  openings() {
    union() {
      gabled(FROM, TO, 14.4, 18.4, "x", proud = 0.3);
      gabled([-6.5, -6.4], [-1.3, 0.5], 13.4, 16.6, "y", ends = [1, 0]);
      gabled([-0.2, -6.4], [5.3, 0.5], 13.4, 16.6, "y", ends = [1, 0]);
      material(WALL) box([-1.5, -5, BASE], [0, 0, 13.2]);
    }
    windows([TO[0], NORTH], [FROM[0], NORTH], BAYS, [5.1, 8.3], 0.95, 2, "window-glass", ring = TRIM, ring_width = 0.2);
    windows([TO[0], NORTH], [FROM[0], NORTH], [for (i = [0, 1, 3, 4, 5]) BAYS[i]], [11.4], 0.95, 2, "window-glass", ring = TRIM, ring_width = 0.2);
    for (x = [-3.9, 2.5]) windows([x - 2.5, -6.4], [x + 2.5, -6.4], [1.4, 3.6], [2.4, 5.6, 8.6, 11.4], 0.85, 1.5, ring = TRIM);
    windows([TO[0], FROM[1]], TO, [2.4, 5.2], [5.1, 8.3, 11.4], 0.7, 1.2, ring = TRIM);
  }
  material("black-iron") stand([TO[0], NORTH], [FROM[0], NORTH]) translate([13.1, -0.1, 4]) box([-0.7, -0.03, -0.14], [0.7, 0.05, 0.16]);
  material("white-paint") stand([TO[0], NORTH], [FROM[0], NORTH]) translate([13.1, -0.14, 3.92]) {// ROYAL MILE
for (s = [[-0.6, 0, -0.6, 0.16], [-0.6, 0.16, -0.524, 0.16], [-0.524, 0.16, -0.505, 0.125], [-0.505, 0.125, -0.524, 0.08], [-0.524, 0.08, -0.6, 0.08], [-0.552, 0.08, -0.505, 0], [-0.409, 0.16, -0.453, 0.131], [-0.453, 0.131, -0.467, 0.08], [-0.467, 0.08, -0.453, 0.029], [-0.453, 0.029, -0.409, 0], [-0.409, 0, -0.365, 0.029], [-0.365, 0.029, -0.351, 0.08], [-0.351, 0.08, -0.365, 0.131], [-0.365, 0.131, -0.409, 0.16], [-0.313, 0.16, -0.264, 0.08], [-0.215, 0.16, -0.264, 0.08], [-0.264, 0.08, -0.264, 0], [-0.176, 0, -0.122, 0.16], [-0.122, 0.16, -0.067, 0], [-0.155, 0.061, -0.089, 0.061], [-0.029, 0, -0.029, 0.16], [-0.029, 0, 0.046, 0], [0.183, 0, 0.196, 0.16], [0.196, 0.16, 0.248, 0.032], [0.248, 0.032, 0.3, 0.16], [0.3, 0.16, 0.313, 0], [0.359, 0, 0.359, 0.16], [0.405, 0, 0.405, 0.16], [0.405, 0, 0.48, 0], [0.518, 0, 0.518, 0.16], [0.518, 0.16, 0.6, 0.16], [0.518, 0.083, 0.584, 0.083], [0.518, 0, 0.6, 0]]) translate([0, 0, 0]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.02, p[1]]) cube([0.018, 0.04, 0.018], center = true);
}
  stand([TO[0], NORTH], [FROM[0], NORTH]) {
    translate([0, 0.1, 0]) for (i = [0 : 6], z = [5.1, 8.3, 11.4]) if (z < 11 || i < 2 || i == 3 || i == 4 || i == 5) dark_sash(BAYS[i], z, 0.95, 2);
    translate([0, -0.05, 0]) for (x = [4.1, 7.2, 10.3, 13.2]) dark_sash(x, 0.6, 1.4, 2);
    // Bars in the door, its name, and the sign of the Witchery beside it, a gilded lantern on a bracket.
    material("black-iron") for (k = [-2 : 2]) box([0.9 + k * 0.24 - 0.02, -0.12, 0.5], [0.9 + k * 0.24 + 0.02, -0.05, 3.9]);
    material("black-iron") box([-0.1, -0.12, 4.05], [2, 0, 4.4]);
    material("gold-paint") translate([0.95, -0.14, 4.13]) {// BOSWELLS COURT
for (s = [[-0.9, 0, -0.9, 0.16], [-0.9, 0.16, -0.834, 0.16], [-0.834, 0.16, -0.834, 0.083], [-0.9, 0.083, -0.812, 0.083], [-0.812, 0.083, -0.812, 0], [-0.812, 0, -0.9, 0], [-0.717, 0.16, -0.761, 0.131], [-0.761, 0.131, -0.775, 0.08], [-0.775, 0.08, -0.761, 0.029], [-0.761, 0.029, -0.717, 0], [-0.717, 0, -0.674, 0.029], [-0.674, 0.029, -0.66, 0.08], [-0.66, 0.08, -0.674, 0.131], [-0.674, 0.131, -0.717, 0.16], [-0.541, 0.136, -0.573, 0.16], [-0.573, 0.16, -0.614, 0.136], [-0.614, 0.136, -0.614, 0.099], [-0.614, 0.099, -0.545, 0.061], [-0.545, 0.061, -0.545, 0.024], [-0.545, 0.024, -0.582, 0], [-0.582, 0, -0.622, 0.022], [-0.503, 0.16, -0.466, 0], [-0.466, 0, -0.429, 0.128], [-0.429, 0.128, -0.392, 0], [-0.392, 0, -0.355, 0.16], [-0.317, 0, -0.317, 0.16], [-0.317, 0.16, -0.236, 0.16], [-0.317, 0.083, -0.252, 0.083], [-0.317, 0, -0.236, 0], [-0.198, 0, -0.198, 0.16], [-0.198, 0, -0.124, 0], [-0.086, 0, -0.086, 0.16], [-0.086, 0, -0.012, 0], [0.107, 0.136, 0.074, 0.16], [0.074, 0.16, 0.034, 0.136], [0.034, 0.136, 0.034, 0.099], [0.034, 0.099, 0.103, 0.061], [0.103, 0.061, 0.103, 0.024], [0.103, 0.024, 0.066, 0], [0.066, 0, 0.026, 0.022], [0.344, 0.136, 0.304, 0.16], [0.304, 0.16, 0.258, 0.136], [0.258, 0.136, 0.243, 0.08], [0.243, 0.08, 0.258, 0.024], [0.258, 0.024, 0.304, 0], [0.304, 0, 0.344, 0.024], [0.439, 0.16, 0.396, 0.131], [0.396, 0.131, 0.382, 0.08], [0.382, 0.08, 0.396, 0.029], [0.396, 0.029, 0.439, 0], [0.439, 0, 0.483, 0.029], [0.483, 0.029, 0.497, 0.08], [0.497, 0.08, 0.483, 0.131], [0.483, 0.131, 0.439, 0.16], [0.534, 0.16, 0.534, 0.04], [0.534, 0.04, 0.565, 0], [0.565, 0, 0.605, 0], [0.605, 0, 0.636, 0.04], [0.636, 0.04, 0.636, 0.16], [0.673, 0, 0.673, 0.16], [0.673, 0.16, 0.749, 0.16], [0.749, 0.16, 0.768, 0.125], [0.768, 0.125, 0.749, 0.08], [0.749, 0.08, 0.673, 0.08], [0.721, 0.08, 0.768, 0], [0.806, 0.16, 0.9, 0.16], [0.853, 0, 0.853, 0.16]]) translate([0, 0, 0]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.02, p[1]]) cube([0.018, 0.04, 0.018], center = true);
}
    translate([-0.35, -0.9, 4.9]) { material("black-iron") bar([0, 0, 2.7], [0, 1, 2.7], 0.06); material("maroon-paint") box([-0.1, -0.35, 0.3], [0.1, 0.35, 2.2]); material("gold-paint") { for (z = [0.2, 1.2, 2.2]) box([-0.13, -0.4, z], [0.13, 0.4, z + 0.09]); translate([0, 0, 2.3]) cylinder(r1 = 0.32, r2 = 0.03, h = 0.6, $fn = 6); translate([0, 0, -0.1]) sphere(r = 0.16, $fn = 8); } material("deep-blue-paint") box([-0.12, -0.25, 1.4], [0.12, 0.25, 2.05]); material("green-paint") box([-0.12, -0.25, 0.4], [0.12, 0.25, 1.05]); }
    // Lamps on the ledge.
    material("black-iron") for (x = [2.2, 4.2, 6, 7.9, 9.8, 11.7]) box([x - 0.14, -0.42, 4.72], [x + 0.14, -0.1, 4.86]);
  }
  // The ground floor is smooth plaster lined out as stone, with windows between boards in the shape of an arch.
  stand([TO[0], NORTH], [FROM[0], NORTH]) {
    openings() {
      material("grey-sandstone") box([-0.03, -0.06, BASE], [14.13, 0.1, 4.5]);
      translate([0.9, -0.06, 0.4]) opening("flat", 1.2, 3.6, 0.05, fill = "dark-timber", sides = "weathered-stone");
      for (x = [4.1, 7.2, 10.3, 13.2]) translate([x, -0.06, 0.6]) opening("flat", 1.4, 2, 0.05, fill = "shadow", sides = "weathered-stone");
    }
    for (x = [2.6, 5.6, 8.9, 11.8]) {
      material("dark-timber") translate([x, -0.06, 2]) scale([0.75, 1, 0.75]) rotate([90, 0, 0]) linear_extrude(0.08) polygon([[-0.5, 0], [0.5, 0], [0.5, 1.4], [0, 2.2], [-0.5, 1.4]]);
      material("maroon-paint") translate([x, -0.1, 1.92]) scale([0.85, 1, 0.85]) rotate([90, 0, 0]) linear_extrude(0.03) polygon([[-0.5, 0], [0.5, 0], [0.5, 1.4], [0, 2.2], [-0.5, 1.4]]);
      material("gold-paint") translate([x, -0.14, 2]) scale([0.75, 1, 0.75]) rotate([90, 0, 0]) linear_extrude(0.02) { for (z = [0.25 : 0.24 : 1.3]) translate([-0.33, z]) square([0.66, 0.08]); }
    }
    material(TRIM) { box([-0.1, -0.22, 4.4], [14.2, 0.1, 4.65]); for (z = [7.7, 10.8, 14.1]) box([-0.06, -0.14, z], [14.16, 0.1, z + 0.2]); }
    // Dormers with stone gables, each with a finial.
    for (i = [0, 1, 3, 4, 5]) translate([BAYS[i] + 0.25, 0, 0]) {
      openings() {
        material(WALL) rotate([90, 0, 0]) translate([0, 0, -2.4]) linear_extrude(2.4) polygon([[-0.95, 14.2], [0.95, 14.2], [0.95, 16.3], [0, 17.9], [-0.95, 16.3]]);
        translate([0, 0, 14.6]) opening("flat", 1, 1.6, 0.15, fill = "sash-window", sides = TRIM, ring = TRIM, ring_width = 0.15);
      }
      material(TRIM) translate([0, 0.1, 17.8]) { cylinder(r = 0.1, h = 0.4, $fn = 6); translate([0, 0, 0.45]) sphere(r = 0.17, $fn = 8); }
    }
    // Red sandstone at the corner nearest the castle.
    material("red-sandstone") for (i = [0 : 16]) let (w = i % 2 == 0 ? 0.95 : 0.6) box([14.13 - w, -0.035, 4.65 + i * 0.56], [14.13, 0.05, 5.21 + i * 0.56]);
  }
  stack([TO[0] - BAYS[2] - 0.2, NORTH - 1.2], [1.4, 1.8], 14, 20.6, 4);
  stack([-6.2, 3], [0.9, 2.8], 14, 20.2, 5);
  stack([6.9, 3.4], [0.9, 2.8], 14, 19.4, 5);
}
