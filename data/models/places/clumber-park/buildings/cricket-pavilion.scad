use <openheritage-1.scad>

// Plan and roof heights are from the laser survey. Thatch, chequered ends, dark front and porch are drawn from photographs.
// The long roof runs along y, and the porch looks towards the pitch, minus x.
FROM = [-0.9, -7.4];
TO = [5, 3.9];
PORCH = [-3.6, -4, 0.3];   // its front, and its two sides
FLOOR = 0.3;               // the brick base
EAVES = 2.9;
RIDGE = 6.2;
PORCH_RIDGE = 5.75;     // and of the gable at the back
THATCH = 0.38;             // thickness

module sash() opening("flat", 0.95, 1.2, depth = 0.1, fill = "sash-window", ring = "cream-paint", ring_width = 0.1, proud = 0.03, sill = "cream-paint");

// A thick thatched roof over a building `wide` across. Its ridge runs along x, from 0, and has a raised strip along the top.
module thatch(long, wide, ridge, overhang = 0.45) {
  half = wide / 2;
  slope = (ridge - EAVES) / half;
  edge = half + overhang;
  drop = EAVES - overhang * slope * 0.9;
  rotate(90) translate([0, -long, 0]) {
    material("thatch") {
      slab(long) for (side = [-1, 1]) polygon([for (p = [[0, ridge], [0, ridge + THATCH], [half * 0.4, ridge - slope * half * 0.4 + THATCH * 1.7],
        [half, EAVES + THATCH * 1.6], [half + overhang * 0.8, EAVES - overhang * slope * 0.72 + THATCH * 1.1], [edge, drop]]) [side * p[0], p[1]]]);
      // The strip along the ridge has a scalloped edge.
      for (side = [-1, 1], i = [0 : floor(long / 0.6) - 1]) translate([0, (i + 0.5) * long / floor(long / 0.6), ridge + THATCH + 0.02])
        rotate([0, side * atan(slope), 0]) translate([side * 0.22, 0, 0]) {
          cube([0.5, long / floor(long / 0.6), 0.14], center = true);
          translate([side * 0.25, 0, -0.07]) cylinder(r = long / floor(long / 0.6) / 2, h = 0.14, $fn = 12);
        }
    }
    material("dark-timber") translate([0, 0.05, 0]) slab(long - 0.1) for (side = [-1, 1])
      polygon([[0, ridge - 0.1], [0, ridge + 0.01], [side * edge * 0.98, drop + 0.03], [side * edge * 0.98, drop - 0.07]]);
  }
}

module main_building() {
  size = TO - FROM;
  material("brick") box([FROM[0], FROM[1], -0.8], [TO[0], TO[1], FLOOR]);
  openings() {
    union() {
      material("split-branches") translate([(FROM[0] + TO[0]) / 2, FROM[1], 0]) slab(size[1])
        polygon([[-size[0] / 2, FLOOR - 0.01], [size[0] / 2, FLOOR - 0.01], [size[0] / 2, EAVES], [0, RIDGE], [-size[0] / 2, EAVES]]);
      material("dark-timber") {  // the front is dark all over, with posts and rails
        box([FROM[0] - 0.03, FROM[1], FLOOR - 0.01], [FROM[0] + 0.05, TO[1], EAVES]);
        for (y = [FROM[1] : size[1] / 8 : TO[1] + 0.01]) box([FROM[0] - 0.09, max(FROM[1], y - 0.07), FLOOR - 0.01], [FROM[0], min(TO[1], y + 0.07), EAVES]);
        for (z = [FLOOR, 1.55]) box([FROM[0] - 0.08, FROM[1], z - 0.01], [FROM[0], TO[1], z + 0.13]);
      }
    }
    stand(FROM, [TO[0], FROM[1]]) translate([size[0] / 2, 0, 1.15]) sash();
    stand(TO, [FROM[0], TO[1]]) translate([size[0] / 2, 0, 1.15]) sash();
    for (along = [2, 5.6, 9.2]) stand([TO[0], FROM[1]], TO) translate([along, 0, 1.15]) sash();
    for (along = [1.6, 9.8]) stand([FROM[0], TO[1]], FROM) translate([along, 0, 0.75]) opening("flat", 0.85, 0.75, depth = 0.06, fill = "louvres", sides = "dark-timber");
    stand([FROM[0], TO[1]], FROM) translate([5.7, 0, FLOOR]) opening("flat", 1.1, 1.95, depth = 0.1, fill = "door", sides = "dark-timber");
  }
  translate([(FROM[0] + TO[0]) / 2, TO[1] + 0.45, 0]) rotate(-90) thatch(size[1] + 0.9, size[0], RIDGE);
}

module porch() {
  wide = PORCH[2] - PORCH[1];
  material("brick") box([PORCH[0], PORCH[1], -0.8], [FROM[0] + 0.05, PORCH[2], FLOOR - 0.04]);
  material("timber") box([PORCH[0], PORCH[1], FLOOR - 0.05], [FROM[0] + 0.05, PORCH[2], FLOOR]);
  material("dark-timber") {
    stand([PORCH[0], PORCH[2]], [PORCH[0], PORCH[1]]) slab(0.1) polygon([[0, 2.4], [wide, 2.4], [wide / 2, PORCH_RIDGE]]);
    for (y = [PORCH[1], PORCH[2] - 0.1]) box([PORCH[0] + 0.1, y, FLOOR - 0.01], [FROM[0] + 0.05, y + 0.1, EAVES]);
  }
  material("dark-timber") {
    for (y = [-3.9, -2.7, -1, 0.2]) box([PORCH[0] - 0.02, y - 0.09, FLOOR - 0.01], [PORCH[0] + 0.18, y + 0.09, EAVES]);
    box([PORCH[0] - 0.03, PORCH[1], EAVES - 0.25], [PORCH[0] + 0.16, PORCH[2], EAVES]);
    // Crossed rails either side of the way in.
    for (y = [-3.9, -1]) translate([PORCH[0] + 0.07, y, 0]) {
      bar([0, 0, 1.16], [0, 1.2, 1.16], 0.08);
      bar([0, 0, 0.4], [0, 1.2, 1.1], 0.07);
      bar([0, 0, 1.1], [0, 1.2, 0.4], 0.07);
    }
    // The round badge in the gable.
    translate([PORCH[0] - 0.04, (PORCH[1] + PORCH[2]) / 2, 3.7]) rotate([0, 90, 0]) difference() {
      cylinder(r = 0.36, h = 0.1, $fn = 20);
      translate([0, 0, -0.1]) cylinder(r = 0.26, h = 0.3, $fn = 20);
    }
  }
  translate([PORCH[0] - 0.4, (PORCH[1] + PORCH[2]) / 2, 0]) thatch(5.4, wide, PORCH_RIDGE, overhang = 0.4);
}

// The gable at the back, opposite the porch. The laser survey shows its roof, and its wall is a guess.
module back_gable() {
  middle = (PORCH[1] + PORCH[2]) / 2;
  wide = PORCH[2] - PORCH[1];
  material("split-branches") stand([TO[0], PORCH[1]], [TO[0], PORCH[2]]) slab(0.1)
    polygon([[0, EAVES - 0.1], [wide, EAVES - 0.1], [wide, EAVES], [wide / 2, PORCH_RIDGE], [0, EAVES]]);
  translate([2.1, middle, 0]) thatch(TO[0] + 0.4 - 2.1, wide, PORCH_RIDGE, overhang = 0.4);
}

main_building();
porch();
back_gable();
