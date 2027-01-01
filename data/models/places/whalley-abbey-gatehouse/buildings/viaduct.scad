use <openheritage-1.scad>
// The part of Whalley Viaduct that stands behind the gatehouse: 31 of its 48 arches. x runs along the railway to the north,
// and y to the west. Zero is the middle of the arch over the lane, The Sands, at 43.5 m above sea level.
// "Laser" is the survey of 2018, and "photograph" commons-185813899 and commons-122563482.

BRICK = "worn-brick";
DARK = "blackened-stone";

// The laser shows where one can see in under the arches. 14.2 m fits that, both lanes, and 48 arches along the whole bridge
PITCH = 14.2;
SOUTH = -16.5;  // the first and the last pier, counted from the lane. The bridge goes on beyond both
NORTH = 14.5;
RAIL = 15.43;   // the track bed above the lane, from the laser
FALL = 0.0130;  // how much it goes down for each metre north, from the laser
HALF = 4.45;    // half its width, from the laser

SPAN = 12.1;    // from the photograph, as are the next three
CROWN = -1.8;   // the top of the arches, from the track bed
PARAPET = [-0.5, 0.75];  // the dark band at the top, which is a ledge and a narrower parapet. Its height is from the laser
BATTER = 0.35;  // how much wider each side of a pier is at its foot

from = SOUTH * PITCH - 1.4;
to = NORTH * PITCH + 1.4;

// Everything up here goes down a little towards the north
module along_rail() multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [-FALL, 0, 1, RAIL], [0, 0, 0, 1]]) children();

// A drawing of the side, [along, height], from one face of the bridge to the other
module through(half = HALF) translate([0, half, 0]) rotate([90, 0, 0]) linear_extrude(2 * half) children();

along_rail() {
  material(BRICK) through() difference() {
    translate([from, CROWN - SPAN / 2]) square([to - from, PARAPET[0] - CROWN + SPAN / 2]);
    for (i = [SOUTH + 0.5 : NORTH - 0.5]) translate([i * PITCH, CROWN - SPAN / 2 - 1]) arch("round", SPAN, SPAN / 2 + 1, $fn = 20);
  }
  for (side = [-1, 1]) {
    material(DARK) {
      translate([0, side * (HALF - 0.2), 0]) box([from, -0.28, PARAPET[0]], [to, 0.28, 0.06]);
      translate([0, side * (HALF - 0.35), 0]) box([from, -0.2, PARAPET[0]], [to, 0.2, PARAPET[1]]);
    }
    // the drainpipe down each pier
    for (i = [SOUTH : NORTH]) material("black-iron") translate([i * PITCH, side * (HALF + 0.1), -14]) cylinder(r = 0.13, h = 13.3, $fn = 8);
  }
  material("ballast") box([from, -HALF + 0.3, -0.6], [to, HALF - 0.3, 0]);
  for (track = [-1.7, 1.7], rail = [-0.72, 0.72]) material("iron") box([from, track + rail - 0.04, 0], [to, track + rail + 0.04, 0.12]);
}

// The piers, which lean in as they go up
for (i = [SOUTH : NORTH]) let (x = i * PITCH, top = RAIL - FALL * x + CROWN - SPAN / 2 + 0.1, w = PITCH - SPAN)
  material(BRICK) translate([x, 0, -6]) linear_extrude(top + 6, scale = [w / (w + 2 * BATTER), HALF / (HALF + BATTER)])
    square([w + 2 * BATTER, 2 * (HALF + BATTER)], center = true);

// The list entry: rings of brick and stone imposts at the arch over the lane, and the arches beside it filled with brick
// that has a tall pointed recess in it
along_rail() for (side = [0, 180]) rotate(side) {
  for (ring = [0, 1]) material(ring == 0 ? "brick" : BRICK) translate([0, -HALF, 0]) slab(0.05, 0.16 - 0.07 * ring)
    translate([0, CROWN - SPAN / 2]) difference() {
      arch("round", SPAN + 0.7 * (ring + 1), SPAN / 2 + 0.35 * (ring + 1), $fn = 24);
      translate([0, -0.01]) arch("round", SPAN + 0.7 * ring, SPAN / 2 + 0.35 * ring + 0.01, $fn = 24);
    }
  material("ashlar") for (x = [-1, 1]) translate([x * PITCH / 2, 0, CROWN - SPAN / 2]) box([-PITCH / 2 + SPAN / 2 - 0.15, -HALF - 0.2, -0.45], [PITCH / 2 - SPAN / 2 + 0.15, HALF + 0.2, 0]);
  for (x = [-1, 1]) translate([x * PITCH, -HALF + 0.5, -18]) difference() {
    material(BRICK) slab(HALF - 0.5) translate([0, 0]) arch("round", SPAN + 0.3, 18 + CROWN + 0.1, $fn = 20);
    material(BRICK) slab(0.5, 0.1) translate([0, 4]) arch("pointed", 2, 9.5, 1.9);
  }
}
