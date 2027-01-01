use <openheritage-1.scad>

// The clock tower, with an open stair bowing out of its north side and a covered walk of arches either side. North is plus y.
// Widths and heights are from the laser survey. The clocks, openings, balconies and bell stage are from photographs, measured against those heights.
WALL = "stone";
STONE = "weathered-stone";
FINE = "ashlar";
HALF = 2.75;             // of the shaft
BALCONY = 17.4;
SHAFT = 24.4;            // the cornice over the clocks
TOP_HALF = 1.9;         // of the bell stage above
TOP = 31;
CLOCK = 20.95;           // the middle of the dials
FIGURE = 2.5;
// The stair is half a drum that stands out from the north wall, wider and solid in its lowest part.
STAIR = 2.65;            // how far north its middle is
STAIR_RADIUS = 1.3;
FOOT = 5.7;              // the top of the tower's wider foot
STAIR_TOP = 14.1;        // the balcony where it ends
CLIMB = 3.05;            // from one turn to the next

module around() for (a = [0 : 90 : 270]) rotate(a) children();
module cornice(half, top, out = 0.45, high = 0.5) material(STONE) for (i = [0 : 2]) let (o = half + out * (3 - i) / 3, z = top - high * (i + 1) / 3)
  box([-o, -o, z - 0.01], [o, o, z + high / 3]);
module rail(from, to, low, high = 0.95) translate([from[0], from[1], low]) rotate(atan2(to[1] - from[1], to[0] - from[0])) let (long = norm(to - from), count = max(1, round(long / 0.8))) {
  material(STONE) box([0, -0.14, 0], [long, 0.14, 0.14]);
  material(STONE) box([0, -0.16, high - 0.15], [long, 0.16, high]);
  material("balustrade") for (i = [0 : count - 1]) box([i * long / count + 0.01, -0.07, 0.145], [(i + 1) * long / count - 0.01, 0.07, high - 0.155]);
}
module urn(stuff = STONE) material(stuff) turned([[0.2, 0], [0.1, 0.12], [0.1, 0.2], [0.27, 0.42], [0.29, 0.6], [0.12, 0.76], [0.06, 0.95], [0, 1]], sides = 10);

module stair_round(radius, low, high) translate([0, STAIR, low]) cylinder(r = radius, h = high - low, $fn = 36);
module shaft() {
  openings() {
    union() {
      material(WALL) box([-HALF + 0.1, -HALF + 0.1, -0.6], [HALF - 0.1, HALF - 0.1, SHAFT - 0.4]);
      material(WALL) stair_round(STAIR_RADIUS, -0.6, STAIR_TOP);
      material(WALL) { stair_round(STAIR_RADIUS + 0.35, -0.6, FOOT); box([-HALF - 0.3, -HALF - 0.3, -0.6], [HALF + 0.3, HALF + 0.3, FOOT]); }
    }
    // Slots between small pillars, just below the balcony on every side.
    around() for (i = [-1.5 : 1.5]) translate([i * 0.95, -HALF + 0.1, 14.6]) opening("round", 0.55, 2.2, depth = 0.35, fill = "darkened-stone", sides = STONE);
    // The doorway onto the stair's balcony.
    translate([0, HALF - 0.1, STAIR_TOP]) rotate(180) opening("round", 0.95, 2.2, depth = 0.5, fill = "shadow", ring = FINE, ring_width = 0.12);
    translate([-0.9, -HALF + 0.1, 8]) opening("flat", 0.2, 1, depth = 0.4, fill = "shadow", sides = FINE);
  }
  // Big blocks up the corners, long and short by turns.
  material(FINE) around() for (i = [0 : 37]) let (z = 0.02 + i * 0.62, w = i % 2 == 0 ? 1 : 0.78) if (z > FOOT && z < 16.1 || z > 17.3 && z < SHAFT - 1.4)
    box([-HALF - 0.02, -HALF - 0.02, z], [-HALF + w, -HALF + w, z + 0.56]);
  material(STONE) box([-HALF - 0.42, -HALF - 0.42, -0.6], [HALF + 0.42, HALF + 0.42, 0.9]);
  cornice(HALF + 0.25, FOOT + 0.15, 0.15, 0.25);
  cornice(HALF, BALCONY - 0.2, 0.55, 0.5);
  material(FINE) box([-HALF - 0.02, -HALF - 0.02, SHAFT - 1.4], [HALF + 0.02, HALF + 0.02, SHAFT - 0.4]);
  cornice(HALF, SHAFT, 0.55, 0.45);
}
// Openings climb round the stair from east to west, between slanting bands of wall.
module stair_openings() for (turn = [0, 1], i = [0 : 3]) let (a = 4 + i * 44, z = 7.6 + turn * CLIMB + i * 0.36)
  material(i == 1 || i == 2 ? "blackened-stone" : "darkened-stone") hull() for (end = [0 : 3]) translate([0, STAIR, z + end * 0.1]) rotate(a + end * 12) box([STAIR_RADIUS - 0.3, -0.01, 0], [STAIR_RADIUS + 0.03, 0.01, 1.7]);
module stair() {
  stair_openings();
  material(STONE) stair_round(STAIR_RADIUS + 0.18, STAIR_TOP - 0.25, STAIR_TOP);
  // Small round pillars between the openings, and two slits below.
  material(FINE) for (turn = [0, 1], i = [0 : 0.5 : 4]) let (a = -2 + i * 44) translate([0, STAIR, 7.55 + turn * CLIMB + i * 0.36]) rotate(a) translate([STAIR_RADIUS, 0, 0]) cylinder(r = 0.12, h = 1.85, $fn = 10);
  for (z = [2, 4.2]) material("shadow") translate([0.1, STAIR + STAIR_RADIUS + 0.35, z]) box([-0.12, -0.1, 0], [0.12, 0.015, 0.85]);
  material(STONE) stair_round(STAIR_RADIUS + 0.45, FOOT - 0.05, FOOT + 0.12);
  // The curved balcony on top.
  steps = 10;
  for (i = [0 : steps - 1]) let (a = 4 + i * 172 / steps, b = 4 + (i + 1) * 172 / steps, r = STAIR_RADIUS + 0.02) rail([r * cos(a), STAIR + r * sin(a)], [r * cos(b), STAIR + r * sin(b)], STAIR_TOP);
}
module balconies() around() {
  material(STONE) {
    box([-1.75, -HALF - 1.2, BALCONY - 0.35], [1.75, -HALF + 0.1, BALCONY - 0.1]);
    for (x = [-1.5, -0.5, 0.5, 1.5]) hull() { box([x - 0.14, -HALF - 1.05, BALCONY - 0.55], [x + 0.14, -HALF, BALCONY - 0.34]); box([x - 0.14, -HALF - 0.3, BALCONY - 1.05], [x + 0.14, -HALF, BALCONY - 1]); }
  }
  rail([-1.6, -HALF - 1.05], [1.6, -HALF - 1.05], BALCONY - 0.11);
  for (x = [-1.6, 1.6]) { rail([x, -HALF - 1.05], [x, -HALF], BALCONY - 0.11); translate([x, -HALF - 1.05, BALCONY - 0.1]) material(STONE) box([-0.2, -0.2, 0], [0.2, 0.2, 1]); }
  for (x = [-1.6, 1.6]) translate([x, -HALF - 1.05, BALCONY + 0.9]) scale(0.8) urn("gold-leaf");
}
// Each dial sits in a gilded surround, thick with scrolls, garlands and figures, whose outline is all curls.
module clocks() around() translate([0, -HALF, CLOCK]) scale([1.18, 1, 1.12]) {
  material("clock-dial") translate([0, -0.2, 0]) box([-0.95, 0, -0.95], [0.95, 0.2, 0.95]);
  clock_hands() { material("gold-leaf") clock_hand(0.38, 0.09, 0.1, out = 0.21); material("gold-leaf") clock_hand(0.58, 0.06, 0.14, out = 0.235); }
  material("gold-leaf") {
    difference() {
      slab(0.05, 0.16) hull() { translate([-1.25, -1.4]) square([2.5, 2.8]); translate([-1.45, -1]) square([2.9, 2]); }
      material("gold-leaf") slab(0.3, 0.6) circle(r = 1, $fn = 32);
    }
    slab(0.05, 0.34) difference() { circle(r = 1.18, $fn = 32); circle(r = 0.9, $fn = 32); }
    // A figure stands at each side.
    for (s = [-1, 1]) translate([s * 1.45, -0.2, 0]) {
      hull() { translate([0, 0, -0.75]) sphere(r = 0.1, $fn = 8); translate([0, 0, 0.3]) sphere(r = 0.17, $fn = 8); }
      translate([0, -0.05, 0.62]) sphere(r = 0.13, $fn = 8);
      hull() { translate([0, -0.1, 0.3]) sphere(r = 0.07, $fn = 6); translate([-s * 0.32, -0.12, 0.7]) sphere(r = 0.05, $fn = 6); }
      hull() { translate([0, -0.1, 0.3]) sphere(r = 0.07, $fn = 6); translate([s * 0.2, -0.1, -0.1]) sphere(r = 0.05, $fn = 6); }
    }
    // Scrolls all round the edge, large at the corners, with leaves between them.
    for (sx = [-1, 1], sz = [-1, 1]) translate([sx * 1.3, -0.2, sz * 1.42]) rotate([90, 0, 0]) { difference() { cylinder(r = 0.32, h = 0.14, center = true, $fn = 14); material("gold-leaf") cylinder(r = 0.19, h = 1, center = true, $fn = 12); } sphere(r = 0.1, $fn = 6); }
    for (sz = [-1, 1], x = [-0.8, -0.42, 0.42, 0.8]) translate([x, -0.18, sz * (1.62 - 0.12 * abs(x))]) rotate([90, 0, 0]) difference() { cylinder(r = 0.2, h = 0.12, center = true, $fn = 12); material("gold-leaf") cylinder(r = 0.1, h = 1, center = true, $fn = 8); }
    for (sx = [-1, 1], z = [-1.05, 1.02]) translate([sx * 1.6, -0.16, z]) scale([1, 0.5, 1.5]) sphere(r = 0.14, $fn = 7);
    for (k = [0 : 47]) let (r = rands(0, 1, 3, k + 5), a = k * 7.5) translate([sin(a) * (1.24 + 0.2 * r[0]), -0.16, cos(a) * (1.24 + 0.2 * r[1])]) scale([1, 0.7, 1]) sphere(r = 0.07 + 0.06 * r[2], $fn = 6);
    // A mask over the dial and a swag under it.
    translate([0, -0.24, 1.78]) scale([1.1, 0.8, 1.1]) sphere(r = 0.25, $fn = 10);
    for (s = [-1, 1]) hull() { translate([s * 0.12, -0.2, 1.95]) sphere(r = 0.07, $fn = 6); translate([s * 0.42, -0.2, 2.02]) sphere(r = 0.04, $fn = 6); }
    for (a = [148 : 16 : 212]) rotate([0, a, 0]) translate([0, -0.24, 1.6]) sphere(r = 0.14, $fn = 7);
  }
}
module top_stage() {
  // A pediment on each side, below the platform.
  around() material(FINE) {
    translate([0, -HALF - 0.1, SHAFT - 0.02]) slab(0.6, 0.1) polygon([[-2.6, 0], [2.6, 0], [0, 1.25]]);
    for (s = [-1, 1]) hull() { translate([s * 2.95, -HALF - 0.4, SHAFT - 0.05]) box([-0.06, 0, 0], [0.06, 0.8, 0.16]); translate([0, -HALF - 0.4, SHAFT + 1.25]) box([-0.06, 0, 0], [0.06, 0.8, 0.16]); }
  }
  material(WALL) box([-2.45, -2.45, SHAFT - 0.1], [2.45, 2.45, 25.7]);
  material(STONE) box([-2.6, -2.6, 25.69], [2.6, 2.6, 25.9]);
  around() translate([-2.35, -2.35, 25.89]) { material(STONE) box([-0.28, -0.28, 0], [0.28, 0.28, 0.55]); translate([0, 0, 0.54]) scale(1.05) urn(); }
  // Black iron scrolls between the urns.
  around() material("black-iron") {
    for (z = [25.98, 26.88]) box([-2.1, -2.38, z], [2.1, -2.33, z + 0.05]);
    for (i = [0 : 7]) translate([-1.84 + i * 0.525, -2.355, 26.45]) rotate([90, 0, 0]) difference() { cylinder(r = 0.25, h = 0.04, center = true, $fn = 10); material("black-iron") cylinder(r = 0.2, h = 1, center = true, $fn = 10); }
    for (i = [0 : 8]) translate([-2.1 + i * 0.525, 0, 0]) box([-0.02, -2.38, 25.9], [0.02, -2.33, 26.9]);
  }
  // The bell hangs behind four open arches.
  difference() {
    material(WALL) box([-TOP_HALF, -TOP_HALF, 25.8], [TOP_HALF, TOP_HALF, TOP - 0.5]);
    for (a = [0, 90]) rotate(a) material(FINE) translate([0, -5, 25.95]) slab(10) arch("round", 1.7, 3.5);
  }
  around() material(FINE) {
    translate([0, -TOP_HALF, 25.95]) slab(0.05, 0.08) difference() { arch("round", 2.2, 3.78); arch("round", 1.7, 3.5); }
    for (i = [0 : 6]) box([-TOP_HALF - 0.05, -TOP_HALF - 0.05, 25.9 + i * 0.62], [-TOP_HALF + 0.55, -TOP_HALF + 0.55, 26.44 + i * 0.62]);
    for (i = [0 : 6]) translate([-1.75 + i * 0.583, 0, 0]) box([-0.09, -TOP_HALF - 0.32, TOP - 0.62], [0.09, -TOP_HALF, TOP - 0.42]);
  }
  material("bronze") translate([0, 0, 26.75]) turned([[0, 0.12], [0.55, 0], [0.5, 0.2], [0.33, 0.7], [0.24, 0.9], [0, 1]], sides = 14);
  material("dark-timber") box([-1.85, -0.1, 27.7], [1.85, 0.1, 27.95]);
  material(STONE) box([-TOP_HALF - 0.45, -TOP_HALF - 0.45, TOP - 0.42], [TOP_HALF + 0.45, TOP_HALF + 0.45, TOP - 0.2]);
  material("lead") hull() { box([-TOP_HALF - 0.4, -TOP_HALF - 0.4, TOP - 0.21], [TOP_HALF + 0.4, TOP_HALF + 0.4, TOP - 0.1]); box([-0.4, -0.4, TOP + 0.2], [0.4, 0.4, TOP + 0.25]); }
}
// The gilded Spirit of Liberty, naked and winged, runs on one foot with a torch held up in front and a broken chain in the other hand.
module limb(a, b, ra, rb) hull() { translate(a) sphere(r = ra, $fn = 8); translate(b) sphere(r = rb, $fn = 8); }
module spirit() translate([0, 0, TOP + 0.2]) material("gold-leaf") {
  translate([0, 0, 0.12]) sphere(r = 0.17, $fn = 10);
  scale(FIGURE / 2.2) translate([0, 0, 0.25]) {
    limb([0, 0, 0], [0.02, 0.03, 0.45], 0.05, 0.075); limb([0.02, 0.03, 0.45], [0.05, 0, 0.88], 0.08, 0.12);
    limb([-0.05, 0, 0.88], [-0.1, 0.22, 0.55], 0.12, 0.08); limb([-0.1, 0.22, 0.55], [-0.1, 0.72, 0.62], 0.075, 0.04);
    limb([0, 0, 0.92], [0, -0.08, 1.3], 0.14, 0.16);
    translate([0, -0.14, 1.58]) sphere(r = 0.11, $fn = 10);
    limb([0.17, -0.08, 1.38], [0.3, -0.3, 1.68], 0.06, 0.045); limb([0.3, -0.3, 1.68], [0.26, -0.42, 1.98], 0.045, 0.05);
    limb([-0.17, -0.06, 1.36], [-0.42, 0.1, 1.2], 0.06, 0.045); limb([-0.42, 0.1, 1.2], [-0.62, -0.05, 1.32], 0.045, 0.03);
    // Wings lifted behind.
    for (s = [-1, 1]) { hull() { translate([s * 0.06, 0.08, 1.38]) sphere(r = 0.05, $fn = 6); translate([s * 0.28, 0.42, 1.98]) sphere(r = 0.03, $fn = 6); translate([s * 0.3, 0.62, 1.55]) sphere(r = 0.03, $fn = 6); }
      hull() { translate([s * 0.06, 0.08, 1.3]) sphere(r = 0.05, $fn = 6); translate([s * 0.3, 0.62, 1.55]) sphere(r = 0.03, $fn = 6); translate([s * 0.2, 0.5, 1.2]) sphere(r = 0.03, $fn = 6); } }
  }
}
// The covered walks, with a balustrade and vases on top.
module arcade(from, to) {
  count = round((to - from) / 3.6);
  pitch = (to - from) / count;
  openings() {
    material(WALL) box([from, -2.1, -0.6], [to, 2.1, 5.4]);
    for (side = [0, 1], i = [0 : count - 1]) stand(side == 0 ? [from, -2.1] : [to, 2.1], side == 0 ? [to, -2.1] : [from, 2.1])
      translate([(i + 0.5) * pitch, 0, 0.35]) opening("round", 2.75, 4.45, depth = 1.95, fill = "dark-stone", sides = STONE, ring = FINE, ring_width = 0.35);
  }
  // The piers between the arches are built in courses, with a band where the arches spring.
  for (y = [-1, 1], i = [0 : count]) let (x = from + i * pitch, a = max(from, x - (pitch - 2.75) / 2 + 0.38), b = min(to, x + (pitch - 2.75) / 2 - 0.38)) if (b - a > 0.05) material(FINE)
    for (k = [0 : 8]) box([a, y > 0 ? 2 : -2.14, 0.05 + k * 0.58], [b, y > 0 ? 2.14 : -2, 0.57 + k * 0.58]);
  material(STONE) box([from, -2.3, 5.3], [to, 2.3, 5.75]);
  for (y = [-2.05, 2.05], i = [0 : count - 1]) rail([from + i * pitch, y], [from + (i + 1) * pitch, y], 5.74, 1.05);
  for (y = [-2.05, 2.05], i = [0 : count]) translate([from + i * pitch, y, 5.74]) { material(STONE) box([-0.25, -0.25, 0], [0.25, 0.25, 1.1]); translate([0, 0, 1.1]) scale(0.85) urn(); }
}

shaft();
stair();
balconies();
clocks();
top_stage();
spirit();
arcade(-10.9, -HALF);
arcade(HALF, 11.5);
