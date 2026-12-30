use <openheritage-1.scad>

// The whole ironworks is measured in one frame: u runs north-east along the fronts of the cast houses, v runs north-west
// into the hill, and heights are above 350 m. Sizes are from the 2021 laser survey, details from photographs.
AT = [57.5, -17.6];       // where this file's zero is, in that frame
MID = -17.6;              // the middle of the front
FOOT = [54.9, 59.4, 9.3]; // the front slab at the ground: front, back and half its width
HEAD = [56, 59, 7.7];     // and at its top
TOP = 25.5;
DECK = 24.6;              // the walkway
STEM = [-21.4, -14];      // the two sides of the bridge
END = 76.5;               // where the bridge meets the hill
STONE = "sooty-stone";
RUBBLE = "brown-rubble";
SLOTS = [[0.4, 3.3, 3.2], [3.9, 6.6, 3.8], [8, 15.3, 3.8], [16.6, 24, 3.8]]; // the openings: bottom, top and width

function lean(z, i) = FOOT[i] + (HEAD[i] - FOOT[i]) * z / TOP;

module slice(z, front, back, half) translate([front, MID - half, z]) cube([back - front, half * 2, 0.02]);

module slab_between(a, b, grow = 0) hull() for (z = [a, b])
  slice(z, lean(z, 0) - grow, lean(z, 1), lean(z, 2) + grow);

// An opening that is curved at its top and at its foot
module slot(z0, z1, wide) {
  rise = 1.1;
  translate([50, MID, 0]) rotate([90, 0, 90]) linear_extrude(12.5) hull() for (z = [z0 + rise, z1 - rise])
    translate([0, z]) scale([wide / 2, rise]) circle(1, $fn = 20);
}

// A pilaster that leans back with the wall
module pilaster(y0, y1, z0, z1, out0, out1) material(STONE) hull() {
  translate([lean(z0, 0) - out0, MID + y0, z0]) cube([1.5, y1 - y0, 0.02]);
  translate([lean(z1, 0) - out1, MID + y0, z1]) cube([1.5, y1 - y0, 0.02]);
}

translate([-AT[0], -AT[1], 0]) {
  difference() {
    union() {
      material(STONE) slab_between(-1, TOP - 0.3);
      material(STONE) slab_between(TOP - 0.95, TOP - 0.7, 0.14);
      material("lichened-coping") slab_between(TOP - 0.3, TOP, 0.12);
      for (s = [-1, 1]) {
        pilaster(min(s * 2.9, s * 6.6), max(s * 2.9, s * 6.6), -1, 11.4, 1.1, 0.4);                  // the great lower ones
        material("sooty-stone") hull() for (z = [11.4, 11.9])
          translate([lean(z, 0) - 0.65, MID + min(s * 2.7, s * 6.8), z]) cube([1.5, 4.1, 0.02]);      // their caps
        pilaster(min(s * 2.5, s * 3.1), max(s * 2.5, s * 3.1), 11.9, TOP - 1, 0.3, 0.22);
        pilaster(min(s * 6.4, s * 7.2), max(s * 6.4, s * 7.2), 11.9, TOP - 1, 0.3, 0.22);
      }
      // The bridge that brought the trams to the hoist
      material(RUBBLE) box([58.5, STEM[0], 0], [END, STEM[1], DECK - 0.25]);
      material("darkened-stone") box([59, STEM[0] - 0.08, DECK - 0.25], [END, STEM[1] + 0.08, DECK]);
    }
    for (s = SLOTS) material("blackened-stone") slot(s[0], s[1], s[2]);
    material("shadow") box([58.4, -19.7, 1], [64.5, -15.5, 30]);                                     // the shaft of the lift
    // The arch over the track
    material(RUBBLE) translate([70.4, STEM[1] + 1, 9]) rotate([90, 0, 0]) linear_extrude(12) {
      translate([-3.8, 0]) square([7.6, 8.9]);
      translate([0, 8.9]) circle(3.8, $fn = 32);
    }
  }
  // The dark shaft behind the lower openings
  material("shadow") { box([58.6, -19.6, 0], [58.8, -15.6, 16]); box([55.9, -19.6, 0], [56, -15.6, 7]); };
  // Dressed stones round the arch
  for (y = [STEM[1] - 0.2, STEM[0] - 0.08]) material("weathered-stone") translate([70.4, y + 0.28, 17.9]) rotate([90, 0, 0])
    linear_extrude(0.28) difference() {
      circle(4.55, $fn = 32);
      circle(3.8, $fn = 32);
      translate([-6, -12]) square([12, 12]);
    }
  // The mesh floor and the cast iron frame of the hoist
  material("black-iron") {
    box([62, -19.7, DECK - 0.15], [64.5, -15.5, DECK]);
    for (u = [59.7, 63.9]) for (v = [-20.6, -14.8]) translate([u, v, DECK - 0.1]) {
      turned([[0.3, 0], [0.3, 0.15], [0.17, 0.3], [0.15, 2.3], [0.27, 2.45], [0.27, 2.6]], 12);
    }
    for (u = [61.8]) for (v = [-20.6, -14.8]) translate([u, v, DECK - 0.1]) cylinder(r = 0.16, h = 2.6, $fn = 10);
    for (v = [-20.6, -14.8]) box([59.2, v - 0.22, 27], [64.4, v + 0.22, 27.6]);
    for (u = [59.7, 63.9]) box([u - 0.22, -21, 27], [u + 0.22, -14.4, 27.6]);
  }
  // Steel rails along the walkway
  material("aluminium") for (v = [-20.9, -14.5]) {
    for (h = [0.35, 0.7, 1.1]) bar([59.5, v, DECK + h], [END + 2, v, DECK + h], h > 1 ? 0.07 : 0.025);
    for (u = [59.5 : 2.1 : END + 2]) bar([u, v, DECK - 0.3], [u, v, DECK + 1.1], 0.06);
  }
  // The ruined wing that slopes down from the bridge, and the broken building at the foot of the tower
  material(RUBBLE) hull() {
    box([73.2, STEM[1] - 0.2, 14], [75.5, STEM[1] + 0.6, 24]);
    box([73.2, STEM[1] + 6, 14], [75.5, STEM[1] + 6.6, 17]);
  }
  material(RUBBLE) difference() {
    hull() {
      box([54.4, -9.8, 0], [57, -5.6, 3.6]);
      box([55, -9.8, 3], [57, -7.6, 6.4]);
    }
    translate([53, -7.7, 1.6]) rotate([90, 0, 90]) linear_extrude(2.6) arch("round", 1.7, 2.3);
  }
}
