use <openheritage-1.scad>

// A pair of lodges with a gate pier beside each, facing minus y. The drive runs between them.
// Plan and heights are from the laser survey, and the fronts are drawn from photographs.
DRIVE = 1;                // the middle of the drive
INNER = 4.2;              // from there to the lodge on each side
WIDE = 5.2;
FRONT = -3.7;
BACK = 1.5;
EAVES = 3.8;
RIDGE = 5.3;
SIDE_ROOM = [3.2, 2.1, 3.4];  // width, and the heights of its sloping roof
PIER = 1.6;
PIER_AT = [-1.6, -1.1];   // from the near corner of the lodge

// A lodge with its near corner at 0, and everything else of it towards x.
module lodge() {
  middle = WIDE / 2;
  openings() {
    material("stone") translate([middle, FRONT, 0]) slab(BACK - FRONT)
      polygon([[-WIDE / 2, -1], [WIDE / 2, -1], [WIDE / 2, EAVES], [0, RIDGE], [-WIDE / 2, EAVES]]);
    // A shallow blind arch, with the window inside it.
    translate([middle, FRONT, 0.35]) opening("round", 3.2, 2.97, depth = 0.16, sides = "stone", ring = "ashlar", ring_width = 0.3, proud = 0.035, $fn = 24);
    translate([middle, FRONT + 0.15, 1.35])
      opening("flat", 1.1, 1.45, depth = 0.13, fill = "sash-window", ring = "ashlar", ring_width = 0.12, proud = 0.03, sill = "ashlar");
  }
  roof_edge = (RIDGE - EAVES) / (WIDE / 2) * 0.3;
  module slopes(low, high) translate([middle, 0, 0]) for (side = [-1, 1])
    polygon([[0, RIDGE + low], [0, RIDGE + high], [side * (WIDE / 2 + 0.3), EAVES - roof_edge + high], [side * (WIDE / 2 + 0.3), EAVES - roof_edge + low]]);
  material("ashlar") {
    translate([0, FRONT - 0.24, 0]) slab(0.3) slopes(-0.02, 0.14);
    box([-0.05, FRONT - 0.06, -1], [WIDE + 0.05, FRONT + 0.05, 0.3]);
  }
  material("slate") translate([0, FRONT - 0.26, 0]) slab(BACK - FRONT + 0.46) slopes(0.02, 0.16);
  lean_to([WIDE - 0.05, FRONT + 0.9], [WIDE + SIDE_ROOM[0], BACK - 0.2], SIDE_ROOM[1], SIDE_ROOM[2], "stone", "slate", up = "-x", base = -1);
  translate([WIDE - 0.15, -1, 2.8]) chimney([0.96, 0.84], 2.7);
}

module pier() {
  module across(size, low, high) box([-size / 2, -size / 2, low], [size / 2, size / 2, high]);
  openings() {
    material("ashlar") across(PIER, 0.4, 3.36);
    translate([0, -PIER / 2, 0.95]) opening("round", 0.72, 1.66, depth = 0.22, fill = "weathered-stone", sill = "ashlar");
  }
  material("ashlar") {
    across(PIER + 0.2, -1, 0.45);
    across(PIER + 0.36, 3.35, 3.55);
    across(0.92, 3.54, 4.26);
    across(1.12, 4.25, 4.38);
    turned([[0.2, 4.37], [0.14, 4.5], [0.16, 4.54], [0.27, 4.65], [0.31, 4.78], [0.27, 4.92], [0.16, 5.02], [0, 5.06]], sides = 16);  // the ball
  }
}

module side() translate([INNER, 0, 0]) {
  lodge();
  translate(PIER_AT) pier();
  material("stone") box([PIER_AT[0], PIER_AT[1] - 0.2, -1], [0.05, PIER_AT[1] + 0.2, 3.2]);  // joins the pier to the lodge
  material("ashlar") box([PIER_AT[0], PIER_AT[1] - 0.25, 3.19], [0.02, PIER_AT[1] + 0.25, 3.32]);
}

translate([DRIVE, 0, 0]) {
  side();
  mirror([1, 0, 0]) side();
}
