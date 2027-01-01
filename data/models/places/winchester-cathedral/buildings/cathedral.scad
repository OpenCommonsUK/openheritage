// Winchester Cathedral. x runs east along the nave, y north, and zero is the middle of the crossing, 36.0 m above sea level.
// Every height and plan size marked L is fitted to the laser points of 2021. Openings are scaled from photographs.
use <openheritage-1.scad>

STONE = "stone";                // Beer and Quarr stone of the later medieval nave
OLD = "limestone-rubble";      // the older Norman walls of the transepts
EAST = "ashlar";                 // the paler, warmer walls of the choir and everything east of it
DARK = "ragstone";            // the tower, which the weather has darkened
TRIM = "ashlar";              // mouldings, tracery and the west front
ROOF = "lead";
FRAME = "caen-stone";        // the pale stone round the windows
GLASS = "leaded-panes";

// Nave (L)
WEST = -90.3;         // face of the west wall
NAVE = 7.9;           // half the width of the high walls
AISLE = 15.0;         // outer face of the aisle walls
RIDGE = 33.1;
GUTTER = 24.2;        // the foot of the high roof
PARAPET = 25.4;
AISLE_TOP = 16.0;     // the aisle parapet
BAY = 6.83;
BUTTS = [for (i = [0 : 10]) -88.6 + BAY * i];

// Transepts (L)
TW = -15.2;           // west face of the west aisles
TE = 13.9;            // east face of the east aisles
TC = 8.0;             // half the width of the high part
TN = 34.2;            // north front
TS = -34.5;           // south front
SLYPE = -40.3;        // south face of the low building against the south front
TEAVES = 24.3;
TRIDGE = 31.7;

// Tower (L)
TOWER = [7.35, 7.6];  // half its width, east-west and north-south
TOWER_TOP = 42.7;

// Choir, retrochoir and Lady Chapel (L)
CHOIR_E = 34.2;       // the gable above the high altar
CHOIR_RIDGE = 33.0;
CBUTTS = [21.0, 27.7, 34.1];
CAISLE = 15.3;
RETRO_E = 62.5;       // end of the main roof of the retrochoir
RETRO_TOP = 14.9;
RETRO_RIDGE = 19.2;
CHAPEL_E = 63.7;      // east face of the side chapels
LADY_E = 72.6;
LADY = 6.1;           // half the width of the Lady Chapel

// Puts what follows on a wall: 0 faces south, 90 east, 180 north and -90 west.
module at(x, y, turn, z = 0) translate([x, y, z]) rotate(turn) children();

// A block whose section, [across, height], runs along x.
module along(x0, x1, section) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) polygon(section);
// The same along y. `across` is then x.
module along_y(y0, y1, section) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) polygon(section);

// A sheet of lead over a pitched roof, with the rolls that run down it.
module roof(x0, x1, half, foot, ridge, low = undef) {
  along(x0, x1, [[-half, foot - 0.3], [half, foot - 0.3], [half, foot], [0, ridge], [-half, foot]]);
}

// Tracery of upright panels, as most windows here have it: a row of pointed lights with narrower ones over them.
// It has a third of the triangles of tracery_window(), because there are about seventy.
module panels(w, h, lights, rise, depth, stone) {
  spring = h - rise * 0.9;
  one = w / lights;
  if ($hole) material(stone) slab(depth, 0.3) arch("pointed", w, h, rise, $fn = 8);
  else {
    material(GLASS) slab(depth + 0.05, 0.01 - depth) offset(delta = 0.02) arch("pointed", w, h, rise, $fn = 8);
    material(stone) translate([0, depth - 0.02, 0]) slab(0.03, 0.14) difference() {
      arch("pointed", w, h, rise, $fn = 8);
      intersection() {
        offset(delta = -0.08) arch("pointed", w, h, rise, $fn = 8);
        union() {
          for (i = [0 : lights - 1]) translate([(i + 0.5) * one - w / 2, 0]) arch("pointed", one - 0.11, spring + 0.1, one * 0.6, $fn = 4);
          for (i = [0 : lights * 2 - 1]) translate([(i + 0.5) * one / 2 - w / 2 - one / 4 + 0.05, spring + (i % 2 == 0 ? -0.05 : 0.18)]) square([one / 2 - 0.1, rise]);
        }
      }
    }
    if (h > 5.5) material(stone) translate([0, depth - 0.02, 0]) box([-w / 2, -0.12, h * 0.42], [w / 2, 0.03, h * 0.42 + 0.12]);
  }
}

// A window set back behind a splay, with a moulding over it. Used in openings().
module splayed(w, h, lights, low, out = 0.55, deep = 0.55, stone = FRAME) {
  rise = low < w * 0.45 ? low : w * 0.68;    // a head has to rise more than half its width to come to a point
  high = low < w * 0.45 ? low + out * 0.6 : (w + 2 * out) * 0.66;
  if ($hole) material(stone) hull() {
    translate([0, -0.05, -0.15]) slab(0.01) arch("pointed", w + 2 * out, h + out + 0.15, high, $fn = 8);
    translate([0, deep, 0]) slab(0.01) arch("pointed", w + 0.05, h + 0.02, rise, $fn = 8);
  }
  panels(w, h, lights, rise, deep + 0.3, stone);
  if (!$hole) material(stone) slab(0.02, 0.12) difference() {
    intersection() {
      offset(delta = 0.2) arch("pointed", w + 2 * out, h + out, high, $fn = 8);
      translate([-w * 2, h - rise]) square([w * 4, h]);
    }
    arch("pointed", w + 2 * out, h + out, high, $fn = 8);
  }
}

// A round-headed Norman window with an outer arch. `lights` above 1 is later tracery put inside it.
module norman(w, h, lights = 1, out = 0.5) let ($fn = 8) {
  if ($hole) material(OLD) slab(0.3, 0.1) translate([0, -0.1]) arch("round", w + 2 * out, h + out + 0.1);
  if (lights > 1) let ($fn = 8) tracery_window(w, h, lights, style = "Y", kind = "round", depth = 0.6, stone = TRIM, glass = GLASS);
  else opening("round", w, h, depth = 0.65, fill = GLASS, sides = OLD);
  if (!$hole) material(TRIM) slab(0.02, 0.1) difference() {
    intersection() {
      offset(delta = 0.18) arch("round", w + 2 * out, h + out);
      translate([-w * 2, h - w / 2 - 0.3]) square([w * 4, h]);
    }
    arch("round", w + 2 * out, h + out);
  }
}

// A pinnacle with leaves up its edges and a finial, standing on 0.
module crocketed(width, height, stone = TRIM, leaves = true) material(stone) {
  shaft = height * 0.42;
  box([-width / 2, -width / 2, -0.2], [width / 2, width / 2, shaft]);
  for (a = [0 : 90 : 270]) rotate(a) translate([0, -width / 2 - 0.04, shaft - 0.1]) rotate([90, 0, 0])
    linear_extrude(0.1, center = true) polygon([[-width * 0.55, 0], [width * 0.55, 0], [0, width * 1.1]]);
  spire = height - shaft;
  translate([0, 0, shaft]) rotate(45) cylinder(d1 = width * 1.25, d2 = 0.08, h = spire, $fn = 4);
  if (leaves && width > 0.7) for (a = [45 : 90 : 315], i = [1 : 2]) rotate(a) translate([width * 0.62 * (1 - i / 3.2) + 0.04, 0, shaft + spire * i / 3.4])
    rotate([0, 40, 0]) cube([0.16, 0.12, 0.16] * (width / 0.8), center = true);
  translate([0, 0, height - 0.1]) { cube([width * 0.4, 0.12, 0.14], center = true); cube([0.12, width * 0.4, 0.14], center = true);
    cylinder(d1 = 0.16, d2 = 0.06, h = 0.3, $fn = 6); }
}

// A solid with a slope and a level coping.
module coping(x0, y0, x1, y1, z, high = 0.25, out = 0.12) material(TRIM) box([x0 - out, y0 - out, z - high], [x1 + out, y1 + out, z]);

// ---------------------------------------------------------------- nave
module nave_body() {
  material(STONE) {
    along(WEST + 1.2, TW + 1, [[-AISLE, -1.5], [AISLE, -1.5], [AISLE, AISLE_TOP], [AISLE - 0.7, AISLE_TOP], [AISLE - 0.7, 14.8],
      [-AISLE + 0.7, 14.8], [-AISLE + 0.7, AISLE_TOP], [-AISLE, AISLE_TOP]]);
    along(WEST + 1.2, -TOWER[0], [[-NAVE, 14], [NAVE, 14], [NAVE, PARAPET], [NAVE - 0.6, PARAPET], [NAVE - 0.6, GUTTER - 0.4],
      [-NAVE + 0.6, GUTTER - 0.4], [-NAVE + 0.6, PARAPET], [-NAVE, PARAPET]]);
    // plinth
    along(WEST + 1.2, TW, [[-AISLE - 0.25, -1.5], [AISLE + 0.25, -1.5], [AISLE + 0.25, 2.1], [AISLE, 2.5], [-AISLE, 2.5], [-AISLE - 0.25, 2.1]]);
  }
}

part("nave") {
  openings() {
    nave_body();
    for (side = [0, 180]) for (i = [0 : 10]) {
      mid = i < 10 ? BUTTS[i] + BAY / 2 : (BUTTS[10] + TW) / 2 + 0.2;
      s = side == 0 ? -1 : 1;
      // the two west bays were begun by Bishop Edington, and have wider windows
      at(mid, s * AISLE, side, 4.9) splayed(i < 2 ? 3.6 : i < 10 ? 2.7 : 2.0, i < 2 ? 5.7 : 6.3, i < 2 ? 4 : 3, i < 2 ? 1.9 : 1.7);
      if (i < 10 || s < 0) at(mid, s * NAVE, side, 17.7) splayed(2.5, 4.7, 3, 1.4, out = 0.7, deep = 0.45);
    }
    at(BUTTS[0] + BAY / 2, AISLE, 180, 0.6) opening("pointed", 1.5, 2.9, depth = 0.5, fill = "pale-sage-paint", sides = TRIM, ring = TRIM);
    at(BUTTS[0] + BAY / 2, -AISLE, 0, 0.3) opening("pointed", 2.2, 3.4, depth = 0.6, fill = "dark-timber", sides = TRIM, ring = TRIM, rise = 1.4);
  }
  material(ROOF) {
    roof(WEST + 0.9, -TOWER[0] + 0.1, NAVE - 0.5, GUTTER, RIDGE);
    for (s = [-1, 1]) along(WEST + 0.7, TW + 1, [[s * (AISLE - 0.6), 14.5], [s * (NAVE - 0.1), 14.5], [s * (NAVE - 0.1), 15.85], [s * (AISLE - 0.6), 15.0]]);
  }
  for (s = [-1, 1]) {
    coping(WEST, s > 0 ? AISLE - 0.7 : -AISLE, TW, s > 0 ? AISLE : -AISLE + 0.7, AISLE_TOP + 0.1);
    coping(WEST, s > 0 ? NAVE - 0.6 : -NAVE, -TOWER[0], s > 0 ? NAVE : -NAVE + 0.6, PARAPET + 0.1);
    material(TRIM) {
      box([WEST, s > 0 ? AISLE - 0.1 : -AISLE - 0.18, 13.5], [TW, s > 0 ? AISLE + 0.18 : -AISLE + 0.1, 13.8]);
      box([WEST, s > 0 ? NAVE - 0.1 : -NAVE - 0.15, 23.7], [-TOWER[0], s > 0 ? NAVE + 0.15 : -NAVE + 0.1, 24.0]);
      box([WEST, s > 0 ? AISLE - 0.1 : -AISLE - 0.15, 4.3], [TW, s > 0 ? AISLE + 0.15 : -AISLE + 0.1, 4.55]);
    }
    // flat buttresses between the high windows
    for (x = BUTTS) material(STONE) box([x - 0.4, s > 0 ? NAVE - 0.1 : -NAVE - 0.35, 15], [x + 0.4, s > 0 ? NAVE + 0.35 : -NAVE + 0.1, 23.8]);
  }
  // north side: buttresses against the wall, with pinnacles above the parapet
  for (i = [1 : 10]) at(BUTTS[i], AISLE - 0.05, 180) {
    material("stained-grey-stone") buttress(1.25, [[1.75, 2.2], [1.45, 6.6], [1.05, 10.8], [0.7, 15.8]], slope = 1.3, base = -1.5);
    translate([0, -0.25, 15.9]) crocketed(1.0, 4.7);
  }
  // south side: piers that stand free, with a passage between them and the wall, and a strut up to it
  for (i = [1 : 10]) at(BUTTS[i], -AISLE, 0) {
    difference() {
      material(STONE) {
        translate([-0.75, 0, 0]) rotate([90, 0, 90]) linear_extrude(1.5)
          polygon([[0.1, -1.5], [-5.2, -1.5], [-5.2, 1.0], [-4.9, 1.4], [-4.9, 4.2], [-4.3, 5.1], [-4.3, 7.9], [-2.9, 7.9], [-2.4, 7.6], [0.1, 10.5]]);
      }
      material(STONE) translate([-2, 0, 0]) rotate([90, 0, 90]) linear_extrude(4) {
        translate([-1.35, -0.6]) arch("pointed", 1.9, 4.2);                                                       // the passage
        polygon([[-0.05, 9.3], [-0.05, 4.7], [-2.5, 4.7], [-2.5, 6.6]]);                  // under the strut
      }
    }
    translate([0, -3.6, 7.8]) crocketed(0.75, 3.0, leaves = false);
  }
}

// ---------------------------------------------------------------- west front
SCREEN = -94.2;      // front of the porches (L)
TURRET = 7.2;        // the two stair turrets, each side of the middle (L)

module west_turret() {
  material(TRIM) {
    translate([0, 0, -1]) rotate(22.5) cylinder(r = 1.75, h = 26.3, $fn = 8);
    translate([0, 0, 25.2]) rotate(22.5) cylinder(r1 = 1.95, r2 = 1.7, h = 0.5, $fn = 8);
    translate([0, 0, 25.5]) rotate(22.5) cylinder(r = 1.6, h = 6.0, $fn = 8);
    translate([0, 0, 31.3]) rotate(22.5) cylinder(r1 = 1.65, r2 = 1.95, h = 0.5, $fn = 8);
    translate([0, 0, 31.7]) rotate(22.5) cylinder(r1 = 1.45, r2 = 0.14, h = 6.0, $fn = 8);
    translate([0, 0, 37.5]) sphere(r = 0.24, $fn = 8);
    for (a = [0 : 45 : 315]) rotate(a) translate([1.55, 0, 31.6]) { cylinder(r = 0.14, h = 1.5, $fn = 4); translate([0, 0, 1.5]) cylinder(r1 = 0.2, r2 = 0.02, h = 0.8, $fn = 4); }
    // the ribs of its panels
    for (a = [22.5 : 45 : 337.5]) rotate(a) translate([1.58, 0, 0]) box([-0.1, -0.13, 7], [0.24, 0.13, 31.4]);
    for (z = [12.3, 18.4, 21.8, 28.5]) translate([0, 0, z]) rotate(22.5) cylinder(r = z > 25 ? 1.68 : 1.84, h = 0.22, $fn = 8);
  }
}

part("west-front") {
  openings() {
    material(TRIM) {
      box([WEST - 0.3, -TURRET, -1.5], [WEST + 1, TURRET, 26.5]);
      along(WEST - 0.3, WEST + 1, [[-6.4, 25], [6.4, 25], [6.4, 26.4], [0, 34.0], [-6.4, 26.4]]);
      for (s = [-1, 1]) along(WEST - 0.3, WEST + 0.8, s > 0 ? [[6, -1.5], [AISLE, -1.5], [AISLE, 16.2], [6, 17.3]] : [[-AISLE, -1.5], [-6, -1.5], [-6, 17.3], [-AISLE, 16.2]]);
    }
    at(WEST - 0.3, 0, -90, 7.0) {
      if ($hole) material(TRIM) hull() {
        translate([0, -0.05, 0]) slab(0.01) arch("pointed", 11.2, 17.2, 7.0);
        translate([0, 0.6, 0]) slab(0.01) arch("pointed", 9.9, 16.2, 6.4);
      }
      opening("pointed", 9.8, 16.2, depth = 1.0, rise = 6.4, fill = GLASS, sides = TRIM);
    }
    for (s = [-1, 1]) at(WEST - 0.3, s * 11.1, -90, 6.6) splayed(3.2, 4.8, 4, 1.8, out = 0.6);
    at(WEST - 0.3, 0, -90, 27.0) opening("flat", 3.4, 1.5, depth = 0.25, fill = GLASS, sides = TRIM);
  }
  // the great window: nine lights in three groups, with three transoms
  at(WEST + 0.55, 0, -90, 7.0) material(TRIM) {
    slab(0.05, 0.2) difference() {
      intersection() {
        arch("pointed", 9.9, 16.2, 6.4);
        union() {
          difference() { arch("pointed", 9.9, 16.2, 6.4); offset(delta = -0.16) arch("pointed", 9.8, 16.1, 6.4); }
          for (i = [-4 : 4]) if (abs(i) != 1.5) translate([i * 1.09 + 0.545 * sign(i == 0 ? 1 : i) - 0.07, 0]) square([0.14, 17]);
          translate([-0.545 - 0.07, 0]) square([0.14, 17]);
          for (z = [3.0, 6.1, 9.2]) translate([-5, z - 0.08]) square([10, 0.16]);
          for (z = [11.3, 13.3]) translate([-1.7, z - 0.07]) square([3.4, 0.14]);
          // heads of the lights under each transom
          for (z = [3.0, 6.1, 9.2], i = [-4 : 4]) translate([i * 1.09, z - 0.5]) difference() { translate([-0.55, 0]) square([1.1, 0.5]); arch("round", 0.94, 0.46, 0.42, $fn = 6); }
          for (s = [-1, 1]) {
            difference() { translate([s * 3.27, 0]) offset(delta = 0.1) arch("pointed", 3.3, 13.4, 4.2); translate([s * 3.27, -1]) arch("pointed", 3.2, 14.25, 4.2); }
            for (i = [-1, 1]) translate([s * 3.27 + i * 0.545 - 0.06, 9]) square([0.12, 5]);
          }
        }
      }
    }
    for (s = [-1, 1]) slab(0.05, 0.42) intersection() { arch("pointed", 9.9, 16.2, 6.4); translate([s * 1.64 - 0.13, 0]) square([0.26, 17]); }
  }
  // mullions of the small window in the gable, and the ribs of its panels
  at(WEST - 0.3, 0, -90, 0) material(TRIM) {
    for (i = [-3 : 3]) box([i * 0.57 - 0.05, -0.02, 27.0], [i * 0.57 + 0.05, 0.2, 28.5]);
    slab(0.05, 0.1) for (i = [-8 : 8]) let (x = i * 0.66) polygon([[x - 0.06, abs(x) < 1.8 ? 28.7 : 26.6], [x + 0.06, abs(x) < 1.8 ? 28.7 : 26.6], [x + 0.06, 33.4 - abs(x) * 1.19], [x - 0.06, 33.4 - abs(x) * 1.19]]);
    slab(0.05, 0.1) for (i = [-9 : 9]) let (x = i * 0.6) if (abs(x) > 2.5) translate([x - 0.05, 25.0 - (5.6 - abs(x)) * 0.95]) square([0.1, (5.6 - abs(x)) * 0.95]);
    slab(0.05, 0.14) translate([-5.6, 24.75]) square([11.2, 0.22]);
    // copings of the gable
    slab(0.9, 0.2) for (s = [-1, 1]) polygon([[s * 5.9, 26.9], [s * 5.9, 27.4], [0, 34.4], [0, 33.9]]);
    balustrade([[-5.5, -0.55, 25.2], [5.5, -0.55, 25.2]], height = 1.4, stone = TRIM, gap = 0.34, pier = 11, kind = "square");
    box([-5.6, -0.75, 24.95], [5.6, 0.1, 25.25]);
  }
  // St Swithun in his niche on the point of the gable
  translate([WEST + 0.2, 0, 33.6]) {
    crocketed(1.15, 7.3);
    material("carved-dark-stone") translate([-0.62, 0, 1.1]) { cylinder(r1 = 0.24, r2 = 0.18, h = 1.2, $fn = 8); translate([0, 0, 1.4]) sphere(r = 0.15, $fn = 8); }
  }
  for (s = [-1, 1]) {
    translate([WEST + 0.35, s * TURRET, 0]) west_turret();
    // the plain stepped buttress on the face of each turret
    at(WEST - 1.0, s * TURRET, -90) material("stained-grey-stone") buttress(1.1, [[1.5, 9.3], [1.1, 15.6], [0.75, 23.0]], slope = 1.6, base = -1.5);
    // aisle fronts: ribs, string and raking coping
    at(WEST - 0.3, s * 11.1, -90) material(TRIM) {
      for (z = [12.9, 14.6]) box([-3.4, -0.18, z], [3.4, 0.1, z + 0.2]);
      for (i = [-9 : 9]) box([i * 0.36 - 0.06, -0.12, 13.0], [i * 0.36 + 0.06, 0.1, 14.7]);
      slab(1.0, 0.2) polygon(s > 0 ? [[-3.9, 16.2], [-3.9, 16.5], [2.6, 17.45], [2.6, 17.1]] : [[3.9, 16.2], [3.9, 16.5], [-2.6, 17.45], [-2.6, 17.1]]);
    }
    // outer buttresses, to the west and to the side, with a pinnacle
    at(WEST - 0.2, s * 14.9, -90) material("stained-grey-stone") buttress(1.5, [[3.2, 6.4], [2.4, 10.6], [1.2, 14.6]], slope = 1.5, base = -1.5);
    at(-88.7, s * (AISLE - 0.1), s > 0 ? 180 : 0) material("stained-grey-stone") buttress(2.6, [[s > 0 ? 4.0 : 4.9, 5.0], [3.1, 9.0], [1.9, 12.4], [1.0, 15.4]], slope = 1.5, base = -1.5);
    translate([WEST + 0.3, s * 14.5, 16.0]) crocketed(1.2, 6.2);
    translate([-88.0, s * 16.3, 14.9]) crocketed(0.45, 1.5);
    translate([WEST - 0.9, s * 15.3, 15.2]) crocketed(0.4, 1.4);
  }
  // the screen of porches
  difference() {
    material(TRIM) {
      box([SCREEN, -8.7, -1], [WEST, 8.7, 6.6]);
      for (s = [-1, 1]) box([SCREEN + 0.25, s > 0 ? 8.6 : -14.2, -1], [WEST, s > 0 ? 14.2 : -8.6, 5.3]);
    }
    material(DARK) {
      hull() { at(SCREEN, 0, -90, 0.2) translate([0, -0.05, 0]) slab(0.01) arch("four-centred", 7.8, 6.1, 3.7); at(SCREEN, 0, -90, 0.2) translate([0, 0.9, 0]) slab(0.01) arch("four-centred", 6.2, 5.3, 3.1); }
      at(SCREEN, 0, -90, 0.2) translate([0, 0.8, 0]) slab(2.4) arch("four-centred", 6.2, 5.3, 3.1);
      for (s = [-1, 1]) {
        hull() { at(SCREEN + 0.25, s * 11.3, -90, 0.2) translate([0, -0.05, 0]) slab(0.01) arch("pointed", 4.3, 4.75, 3.0); at(SCREEN + 0.25, s * 11.3, -90, 0.2) translate([0, 0.7, 0]) slab(0.01) arch("pointed", 3.2, 4.1, 2.3); }
        at(SCREEN + 0.25, s * 11.3, -90, 0.2) translate([0, 0.6, 0]) slab(2.2) arch("pointed", 3.2, 4.1, 2.3);
      }
    }
  }
  at(SCREEN + 3.2, 0, -90, 0.2) {
    for (s = [-1, 1]) {
      material("dark-red-paint") translate([s * 0.98, -0.08, 0]) slab(0.1) arch("pointed", 1.5, 3.8, 1.1);
      material(TRIM) translate([s * 0.98, -0.1, 0]) slab(0.1, 0.1) difference() { offset(delta = 0.16) arch("pointed", 1.5, 3.8, 1.1); translate([0, -0.3]) arch("pointed", 1.5, 4.1, 1.1); }
    }
    // ribs of the vault, seen from in front
    material(TRIM) for (i = [-5 : 5]) if (abs(i) > 2) box([i * 0.55 - 0.06, -0.25, 0], [i * 0.55 + 0.06, 0.1, 2.7]);
    material(TRIM) slab(0.1, 0.18) for (a = [-66 : 22 : 66]) translate([0, 2.2]) rotate(a) translate([-0.05, 1.7]) square([0.1, 1.3]);
  }
  // mouldings that step back into each porch, and the ribs of its vault
  material(TRIM) for (i = [0 : 2]) at(SCREEN + 0.25 + i * 0.3, 0, -90, 0.2) slab(0.1) difference() {
    arch("four-centred", 7.55 - i * 0.5, 5.98 - i * 0.25, 3.6 - i * 0.2); translate([0, -0.1]) arch("four-centred", 7.25 - i * 0.5, 5.9 - i * 0.25, 3.45 - i * 0.2); }
  material(TRIM) for (x = [1.3, 2.3]) at(SCREEN + x, 0, -90, 0.2) slab(0.14) difference() { arch("four-centred", 6.25, 5.33, 3.1); translate([0, -0.1]) arch("four-centred", 5.9, 5.2, 2.95); }
  for (s = [-1, 1]) at(SCREEN + 3.0, s * 11.3, -90, 0.2) {
    material("shadow") translate([0, -0.04, 0]) slab(0.1) arch("pointed", 1.3, 2.7);
    material(TRIM) for (i = [-3 : 3]) if (abs(i) > 1) box([i * 0.45 - 0.05, -0.2, 0], [i * 0.45 + 0.05, 0.1, 2.3]);
  }
  at(SCREEN, 0, -90) material(TRIM) {
    for (x = [-8.55, -7.7, -6.0, -5.2, -4.4, 4.4, 5.2, 6.0, 7.7, 8.55]) box([x - 0.11, -0.3, -1], [x + 0.11, 0.1, 6.4]);
    for (s = [-1, 1]) for (z = [2.2, 4.3]) box([s * 6.5 - 2.1, -0.18, z], [s * 6.5 + 2.1, 0.1, z + 0.16]);
    box([-8.8, -0.25, 6.3], [8.8, 0.1, 6.6]);
    slab(0.05, 0.14) difference() { arch("four-centred", 8.5, 6.5, 3.95); translate([0, -0.3]) arch("four-centred", 7.8, 6.4, 3.7); }
    for (s = [-1, 1]) {
      translate([s * 6.85, -0.3, 2.9]) { translate([0, 0, 1.3]) crocketed(0.5, 2.3); cylinder(r1 = 0.1, r2 = 0.32, h = 0.5, $fn = 6); }
      for (x = [8.9, 13.9]) box([s * x - 0.1, 0.1, -1], [s * x + 0.1, 0.35, 5.2]);
      slab(-0.2, 0.05) translate([s * 11.3, 0]) difference() { arch("pointed", 4.75, 5.15, 3.25); translate([0, -0.3]) arch("pointed", 4.3, 5.05, 3.0); }
    }
  }
  balustrade([[SCREEN + 0.2, 8.6, 6.6], [SCREEN + 0.2, -8.6, 6.6]], height = 1.1, stone = TRIM, gap = 0.36, pier = 4.3, kind = "square");
  for (s = [-1, 1]) balustrade([[SCREEN + 0.45, s * 14.1, 5.3], [SCREEN + 0.45, s * 8.7, 5.3]], height = 1.05, stone = TRIM, gap = 0.34, pier = 5.4, kind = "square");
  // the iron railings in front
  railings([[-96.3, -17.5, 0.3], [-96.3, 17.5, 0.3]], height = 1.25, gap = 0.33, post = 2.4, heads = "none");
}

// ---------------------------------------------------------------- transepts
NBAYS = [30.2, 25.6, 21.0, 16.8];
SBAYS = [-30.2, -25.6, -21.0, -16.8];

module transept(s) {
  a = s > 0 ? AISLE - 0.5 : TS;
  b = s > 0 ? TN : -AISLE + 0.5;
  material(OLD) {
    // west aisle and east aisle
    box([TW, a, -1.5], [-TC + 0.1, b, s > 0 ? 13.6 : 14.7]);
    box([TC - 0.1, a, -1.5], [TE, b, 12.9]);
    along_y(a, b, s > 0 ? [[TW, 13], [-TC + 0.1, 13], [-TC + 0.1, 15.7], [TW, 13.6]] : [[TW, 14], [-TC + 0.1, 14], [-TC + 0.1, 15.3], [TW, 14.5]]);
    // the high walls
    box([-TC, s > 0 ? TOWER[1] - 1 : TS, 12], [TC, s > 0 ? TN : -TOWER[1] + 1, TEAVES]);
    box([TW - 0.2, a, -1.5], [TE + 0.2, b + (s > 0 ? 0.2 : 0), 1.4]);
  }
}

module transept_windows(s) {
  end = s > 0 ? TN : TS;
  for (y = s > 0 ? NBAYS : SBAYS) {
    for (side = [-1, 1]) at(side * TC, y, side * 90, 17.9) norman(1.25, 3.4, lights = abs(y) > 24 ? 2 : 1, out = 0.45);
    if (abs(y) > 18) {
      at(TW, y, -90, 3.4) norman(1.5, 3.3, out = 0.55);
      at(TW, y, -90, 9.8) opening("round", 0.55, 1.3, depth = 0.4, fill = GLASS, sides = OLD);
      at(TE, y, 90, 3.1) splayed(2.1, 4.6, 3, 1.5, out = 0.35, deep = 0.4);
      at(TE, y, 90, 10.2) opening("round", 0.6, 1.3, depth = 0.4, fill = GLASS, sides = OLD);
    }
  }
}

part("transepts") {
  openings() {
    union() {
      transept(1); transept(-1);
      // north gable, which stands a little behind the front
      material(OLD) along_y(TN - 1.6, TN - 0.8, [[-TC, 24], [TC, 24], [TC, 24.9], [0, 32.4], [-TC, 24.9]]);
      material(OLD) along_y(TS, TS + 0.9, [[-TC, 24], [TC, 24], [TC, 24.9], [0, 32.5], [-TC, 24.9]]);
    }
    transept_windows(1); transept_windows(-1);
    // north front: three rows of round-headed windows under a wheel window
    for (x = [-2.7, 2.7]) {
      at(x, TN, 180, 17.6) norman(1.5, 4.0, lights = 2, out = 0.4);
      at(x, TN, 180, 10.2) norman(1.4, 3.6, lights = 2, out = 0.4);
      at(x, TN, 180, 3.2) norman(1.4, 3.2, out = 0.45);
      at(x, TS, 0, 17.4) norman(1.5, 4.2, lights = 2, out = 0.4);
    }
    at(-11.3, TN, 180, 3.2) norman(1.3, 3.1, out = 0.4);
    at(10.9, TN, 180, 3.2) norman(1.3, 3.1, out = 0.4);
    for (x = [-2.4, 2.4]) at(x, TS, 0, 12.0) opening("round", 1.2, 2.6, depth = 0.5, fill = GLASS, sides = OLD, ring = OLD);
    for (x = [-1.4, 0, 1.4]) at(x, TS, 0, 25.5) opening("round", 0.8, x == 0 ? 2.6 : 1.9, depth = 0.5, fill = x == 0 ? GLASS : OLD, sides = OLD);
    at(0, TN - 0.8, 180, 25.6) round_window(3.5, bars = "petals", count = 12, depth = 0.35, frame = TRIM, glass = GLASS, sides = TRIM, ring = TRIM, ring_width = 0.3);
  }
  material(TRIM) for (e = [[TN - 1.7, TN - 0.7], [TS - 0.1, TS + 1.0]]) for (x = [-1, 1])
    along_y(e[0], e[1], [[x * (TC + 0.1), 24.7], [x * (TC + 0.1), 25.1], [0, 32.8], [0, 32.4]]);
  translate([0, TS + 0.5, 32.6]) material(TRIM) { cylinder(r1 = 0.16, r2 = 0.1, h = 1.2, $fn = 6); translate([0, 0, 0.8]) cube([0.6, 0.12, 0.12], center = true); }
  // roofs
  material(ROOF) {
    along_y(TOWER[1] - 0.2, TN - 1.2, [[-TC + 0.1, TEAVES - 0.1], [TC - 0.1, TEAVES - 0.1], [0, TRIDGE]]);
    along_y(TS + 0.6, -TOWER[1] + 0.2, [[-TC + 0.1, TEAVES - 0.1], [TC - 0.1, TEAVES - 0.1], [0, TRIDGE + 0.2]]);
    along_y(AISLE - 0.5, TN - 1.6, [[TW + 0.1, 13.5], [-TC, 13.5], [-TC, 15.95], [TW + 0.1, 13.85]]);
    along_y(AISLE - 0.5, TN - 1.6, [[TC, 12.5], [TE - 0.1, 12.5], [TE - 0.1, 12.95], [TC, 15.55]]);
    along_y(TS + 1.6, -AISLE + 0.5, [[TW + 0.5, 14], [-TC, 14], [-TC, 15.5], [TW + 0.5, 14.8]]);
    along_y(TS + 1.6, -AISLE + 0.5, [[TC, 12.5], [TE - 0.1, 12.5], [TE - 0.1, 12.95], [TC, 14.25]]);
  }
  material(OLD) {
    // parapets and the ends of the aisles, which rake down from the high walls
    box([TW - 0.1, -33, 14.2], [TW + 0.5, -AISLE, 15.4]);
    box([TE - 0.5, -33, 12.7], [TE + 0.12, -CAISLE, 13.4]);
    box([TE - 0.5, CAISLE, 12.7], [TE + 0.12, TN, 13.5]);
    for (e = [[TN - 2.6, TN], [TS, TS + 2.2]]) {
      along_y(e[0], e[1], [[TW, 13], [-TC, 13], [-TC, 17.0], [TW, e[0] > 0 ? 15.2 : 16.6]]);
      along_y(e[0], e[1], [[TC, 12], [TE, 12], [TE, 14.3], [TC, 16.6]]);
    }
    // square turrets at the corners of the fronts
    for (p = [[TC - 1.0, TN - 1.3, 26.5], [-TC + 0.9, TS + 1.2, 27.0], [TC - 1.0, TS + 1.2, 27.0]])
      box([p[0] - 1.35, p[1] - 1.5, 12], [p[0] + 1.35, p[1] + 1.4, p[2]]);
    // strip buttresses
    for (s = [-1, 1], y = [32.7, 27.9, 23.3, 18.7]) {
      if (s > 0) at(TW, s * y, -90) buttress(1.0, [[0.55, 12.9]], slope = 1);
      else at(TW, s * y, -90) buttress(1.3, [[0.9, y > 30 ? 15.8 : 9.8]], slope = 1);
      at(TE, s * y, 90) buttress(1.0, [[0.9, 5.5], [0.5, 12.2]], slope = 1);
      for (side = [-1, 1]) at(side * TC, s * (y > 30 ? 28.0 : y - 0.1), side * 90) buttress(0.9, [[0.3, 23.4]], slope = 0.6, base = 15);
    }
    for (x = [-14.4, -7.2, 0, 7.2, 13.1]) at(x, TN, 180) buttress(1.3, [[0.55, abs(x) > 10 ? 12 : 23.5]], slope = 0.6);
    for (x = [-7.3, 0, 7.2]) at(x, TS, 0) buttress(1.1, [[0.4, 23.5]], slope = 0.6, base = 11);
  }
  material(TRIM) {
    for (z = [9.1, 16.2, 23.9]) box([z > 20 ? -TC : z > 10 ? -TC : TW, TN - 0.1, z], [z > 10 ? TC : TE, TN + 0.15, z + 0.25]);
    // string courses, and the small heads under the eaves
    for (s = [-1, 1], side = [-1, 1]) {
      y0 = s > 0 ? NAVE : TS + 2.2; y1 = s > 0 ? TN : -NAVE;
      for (z = [17.4, 24.0]) box([side * TC + (side > 0 ? -0.1 : -0.22), y0, z], [side * TC + (side > 0 ? 0.22 : 0.1), y1, z + 0.25]);
      for (i = [0 : 26]) box([side * TC + (side > 0 ? -0.05 : -0.2), y0 + 0.5 + i * 0.93, 23.65], [side * TC + (side > 0 ? 0.2 : 0.05), y0 + 0.8 + i * 0.93, 24.05]);
    }
    for (s = [-1, 1]) {
      box([TW - 0.14, s > 0 ? AISLE : TS, 8.6], [TW + 0.1, s > 0 ? TN : -AISLE, 8.85]);
      box([TE - 0.1, s > 0 ? AISLE : TS, 8.9], [TE + 0.14, s > 0 ? TN : -AISLE, 9.15]);
    }
  }
}

// The low range against the south front: a passage below and the library stair above
part("slype") {
  difference() {
    openings() {
      material(OLD) {
        translate([TW, 0, 0]) rotate([90, 0, 90]) linear_extrude(TE - TW) polygon([[TS + 0.1, -1.5], [SLYPE, -1.5], [SLYPE, 8.4], [TS + 0.1, 11.1]]);
        translate([TW, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.7) polygon([[TS + 0.1, 5], [SLYPE, 5], [SLYPE, 8.9], [TS + 0.1, 15.6]]);   // the raking wall to the west
        translate([TE - 0.7, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.7) polygon([[TS + 0.1, 5], [SLYPE, 5], [SLYPE, 8.8], [TS + 0.1, 12.6]]);
      }
      at(TW, -37.2, -90, 9.1) mullioned_window(1.5, 1.2, 3, head = "round", stone = TRIM, glass = GLASS);
      at(TW, -37.0, -90, 6.1) mullioned_window(1.5, 1.2, 3, head = "round", stone = TRIM, glass = GLASS);
      for (x = [-11, -6.5, -2, 2.5, 7, 11]) at(x, SLYPE, 0, 5.4) opening("flat", 0.9, 1.0, depth = 0.3, fill = GLASS, sides = OLD);
      for (x = [-9, -4, 1, 6, 10]) at(x, SLYPE, 0, 1.2) opening("round", 0.7, 1.4, depth = 0.3, fill = GLASS, sides = OLD);
    }
    material(OLD) at(TW, -37.3, -90, -0.55) slab(9, 0.5) arch("segmental", 3.0, 4.3, 1.1);
  }
  material("shadow") at(TW, -37.3, -90, -0.55) translate([0, 8.6, 0]) slab(0.2) arch("segmental", 2.9, 4.2, 1.1);
  material("slate") translate([TW + 0.7, 0, 0]) rotate([90, 0, 90]) linear_extrude(TE - TW - 1.4) polygon([[TS, 10.8], [SLYPE - 0.2, 8.3], [SLYPE - 0.2, 8.65], [TS, 11.45]]);
}

// ---------------------------------------------------------------- tower
part("tower") {
  openings() {
    material(DARK) difference() {
      box([-TOWER[0], -TOWER[1], 14], [TOWER[0], TOWER[1], TOWER_TOP]);
      box([-TOWER[0] + 0.8, -TOWER[1] + 0.8, 41.4], [TOWER[0] - 0.8, TOWER[1] - 0.8, 50]);
    }
    for (a = [0 : 90 : 270]) let (d = a % 180 == 0 ? TOWER[1] : TOWER[0]) for (x = [-3.6, 0, 3.6]) let ($fn = 8) rotate(a) translate([x, -d, 33.9]) {
      if ($hole) material(DARK) { slab(0.3, 0.1) arch("round", 3.0, 7.0); translate([0, 0.25, 0]) slab(0.25, 0) arch("round", 2.35, 6.6); }
      opening("round", 1.6, 6.2, depth = 0.9, fill = "dark-slate", sides = DARK);
      if (!$hole) material(DARK) {
        for (c = [-1, 1]) { translate([c * 1.35, 0.12, 0]) cylinder(r = 0.13, h = 5.6, $fn = 6); translate([c * 1.0, 0.38, 0]) cylinder(r = 0.12, h = 5.4, $fn = 6); }
        slab(0.02, 0.1) difference() { translate([0, 0]) intersection() { offset(delta = 0.2) arch("round", 3.0, 7.0); translate([-2, 5.3]) square([4, 4]); } arch("round", 3.0, 7.0); }
      }
    }
    for (x = [-2.4, 2.4]) translate([x, -TOWER[1], 30.6]) opening("round", 0.5, 1.2, depth = 0.4, fill = "shadow", sides = DARK);
  }
  material(TRIM) for (z = [[33.3, 0.14], [41.1, 0.14], [42.55, 0.1]])
    difference() { box([-TOWER[0] - z[1], -TOWER[1] - z[1], z[0]], [TOWER[0] + z[1], TOWER[1] + z[1], z[0] + 0.25]); box([-6.4, -6.6, z[0] - 1], [6.4, 6.6, z[0] + 1]); }
  // corner shafts, and the stair at the south-west corner that stands a little higher
  material(DARK) {
    for (x = [-1, 1], y = [-1, 1]) translate([x * TOWER[0], y * TOWER[1], 24]) cylinder(r = 0.35, h = 18.5, $fn = 10);
    translate([TOWER[0] - 1.2, TOWER[1] - 1.2, 41]) rotate(22.5) cylinder(r = 1.4, h = 2.4, $fn = 8);
  }
  material(ROOF) translate([0, 0, 41.3]) rotate(45) cylinder(r1 = 9.4, r2 = 0.1, h = 2.4, $fn = 4);
  // the clock hangs in the middle opening to the south
  translate([0, -TOWER[1] - 0.16, 38.3]) rotate([90, 0, 0]) { material("gold-paint") cylinder(r = 1.0, h = 0.1, $fn = 24); material("blue-paint") translate([0, 0, 0.05]) cylinder(r = 0.9, h = 0.1, $fn = 24);
    material("gold-paint") { for (a = [0 : 30 : 330]) rotate(a) translate([0.72, 0, 0.14]) cube([0.2, 0.06, 0.05], center = true); rotate(40) translate([-0.04, -0.1, 0.14]) cube([0.08, 0.75, 0.05]); rotate(-80) translate([-0.04, -0.1, 0.14]) cube([0.08, 0.55, 0.05]); } }
  material("white-paint") translate([0, 0, 43]) cylinder(r1 = 0.11, r2 = 0.05, h = 11, $fn = 6);
}

// ---------------------------------------------------------------- choir
CHOIR = [[7, -7.9], [29.5, -7.9], [CHOIR_E, -5.2], [CHOIR_E, 5.2], [29.5, 7.9], [7, 7.9]];

part("choir") {
  openings() {
    material(EAST) {
      difference() {
        translate([0, 0, 10]) linear_extrude(PARAPET - 10) polygon(CHOIR);
        translate([0, 0, GUTTER - 0.3]) linear_extrude(5) offset(delta = -0.6) polygon(CHOIR);
      }
      // aisles
      along(TE - 1, CHOIR_E + 0.5, [[-CAISLE, -1.5], [CAISLE, -1.5], [CAISLE, 14.6], [CAISLE - 0.6, 14.6], [CAISLE - 0.6, 13.4], [-CAISLE + 0.6, 13.4], [-CAISLE + 0.6, 14.6], [-CAISLE, 14.6]]);
      box([TE - 1, -CAISLE - 0.25, -1.5], [CHOIR_E + 0.5, CAISLE + 0.25, 1.8]);
      // the gable over the retrochoir
      along(CHOIR_E - 0.9, CHOIR_E, [[-5.2, 20], [5.2, 20], [5.2, 26.9], [0, 33.8], [-5.2, 26.9]]);
    }
    for (side = [0, 180]) {
      s = side == 0 ? -1 : 1;
      for (x = [11.0, 17.6, 24.3]) at(x, s * 7.9, side, 16.3) splayed(3.3, 6.9, 4, 2.1, out = 0.5, deep = 0.45);
      at((29.5 + CHOIR_E) / 2, s * 6.55, s < 0 ? 29.9 : 150.1, 16.3) splayed(2.9, 6.9, 4, 1.9, out = 0.4, deep = 0.45);
      for (x = [17.6, 24.35, 30.9]) at(x, s * CAISLE, side, 4.9) splayed(3.0, 6.3, 3, 2.0, out = 0.5, deep = 0.5);
    }
    at(CHOIR_E, 0, 90, 19.5) splayed(6.0, 4.8, 7, 2.3, out = 0.4, deep = 0.4);
  }
  material(ROOF) {
    hull() {
      along(6.8, 29.3, [[-7.3, GUTTER - 0.2], [7.3, GUTTER - 0.2], [0, CHOIR_RIDGE]]);
      along(CHOIR_E - 0.8, CHOIR_E - 0.7, [[-4.8, GUTTER - 0.2], [4.8, GUTTER - 0.2], [4.8, 27.2], [0, CHOIR_RIDGE], [-4.8, 27.2]]);
    }
    for (s = [-1, 1]) along(TE - 0.5, CHOIR_E, [[s * (CAISLE - 0.5), 13], [s * 7.5, 13], [s * 7.5, 14.6], [s * (CAISLE - 0.5), 13.9]]);
  }
  for (s = [-1, 1]) {
    coping(TE, s > 0 ? CAISLE - 0.6 : -CAISLE, CHOIR_E, s > 0 ? CAISLE : -CAISLE + 0.6, 14.75);
    coping(7, s > 0 ? 7.3 : -7.9, 29.5, s > 0 ? 7.9 : -7.3, PARAPET + 0.1);
    material(TRIM) box([TE, s > 0 ? CAISLE - 0.1 : -CAISLE - 0.15, 12.6], [CHOIR_E, s > 0 ? CAISLE + 0.15 : -CAISLE + 0.1, 12.85]);
    material(TRIM) box([7, s > 0 ? 7.8 : -8.05, 24.0], [29.5, s > 0 ? 8.05 : -7.8, 24.25]);
    for (x = CBUTTS) at(x, s * CAISLE, s > 0 ? 180 : 0) {
      material(EAST) {
        buttress(1.4, [[2.2, 3.0], [1.8, 8.0], [1.3, 12.0], [0.9, 15.6]], slope = 1.3);
        box([-0.6, -0.9, 13], [0.6, 0.7, 17.2]);
        // the flying buttress: a straight strut (L)
        translate([-0.3, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.6)
          polygon([[0.5, 15.0], [0.5, 16.4], [1.2, 16.6], [CAISLE - (x > 30 ? 5.2 : 7.9) + 0.1, x > 30 ? 21.9 : 21.9], [CAISLE - (x > 30 ? 5.2 : 7.9) + 0.1, 20.6]]);
      }
      translate([0, -0.1, 17.0]) crocketed(1.05, 4.9);
    }
  }
  // turrets each side of the gable, and the figure on its point
  for (s = [-1, 1]) translate([CHOIR_E - 0.4, s * 5.1, 0]) {
    material(TRIM) { translate([0, 0, 15]) rotate(22.5) cylinder(r = 1.0, h = 14.8, $fn = 8);
      for (z = [20, 24.5, 29.5]) translate([0, 0, z]) rotate(22.5) cylinder(r = 1.15, h = 0.3, $fn = 8);
      translate([0, 0, 29.8]) rotate(22.5) cylinder(r1 = 0.95, r2 = 0.12, h = 3.0, $fn = 8);
      for (a = [22.5 : 45 : 337.5], i = [0 : 2]) rotate(a) translate([0.85 - i * 0.26, 0, 30.3 + i * 0.85]) cube(0.2, center = true);
      translate([0, 0, 33.1]) { cube([0.55, 0.16, 0.16], center = true); cube([0.16, 0.55, 0.16], center = true); cylinder(r1 = 0.12, r2 = 0.05, h = 0.5, $fn = 6); } }
  }
  at(CHOIR_E, 0, 90) material(TRIM) {
    slab(0.95, 0.15) for (s = [-1, 1]) polygon([[s * 4.9, 26.9], [s * 4.9, 27.5], [0, 34.2], [0, 33.6]]);
    slab(0.05, 0.1) for (i = [-7 : 7]) translate([i * 0.62 - 0.06, 25.3]) square([0.12, 7.9 - abs(i) * 0.62 * 1.3]);
    for (z = [25.2, 28.3]) box([-4.4 + (z > 27 ? 2 : 0), -0.14, z], [4.4 - (z > 27 ? 2 : 0), 0.1, z + 0.2]);
  }
  translate([CHOIR_E - 0.4, 0, 33.6]) crocketed(0.6, 3.3);
  // the flat roof over the crypt's entrance on the north side (L)
  material(EAST) { box([TE - 0.5, CAISLE - 0.5, -1.5], [CHOIR_E, 21.0, 2.8]); box([TE - 0.5, 20.5, -1.5], [18.5, 27.5, 2.8]); }
  material("weathered-lead") { box([TE, CAISLE, 2.75], [CHOIR_E - 0.4, 20.6, 2.86]); box([TE, 20.5, 2.75], [18.1, 27.1, 2.86]); }
  material(TRIM) { box([18.4, 20.7, 2.8], [CHOIR_E + 0.05, 21.05, 3.3]); box([18.2, 21, 2.8], [18.55, 27.5, 3.3]); box([TE, 27.2, 2.8], [18.55, 27.55, 3.3]); }
}

// ---------------------------------------------------------------- retrochoir and its chapels
RBAYS = [37.8, 44.1, 50.3];

part("retrochoir") {
  openings() {
    material(EAST) {
      along(CHOIR_E, 59, [[-15.6, -1.5], [15.6, -1.5], [15.6, RETRO_TOP], [15.0, RETRO_TOP], [15.0, 13.8], [-15.0, 13.8], [-15.0, RETRO_TOP], [-15.6, RETRO_TOP]]);
      box([53, -12.5, -1.5], [CHAPEL_E, 12.5, 14.0]);
      along(CHOIR_E, 59, [[-15.85, -1.5], [15.85, -1.5], [15.85, 1.2], [15.6, 1.6], [-15.6, 1.6], [-15.85, 1.2]]);
      box([58, -12.75, -1.5], [CHAPEL_E + 0.25, 12.75, 5.0]);
    }
    for (side = [0, 180]) {
      s = side == 0 ? -1 : 1;
      for (x = RBAYS, d = [-0.85, 0.85]) at(x + d, s * 15.6, side, 5.3) opening("pointed", 1.0, 5.6, depth = 0.5, rise = 1.0, fill = GLASS, sides = TRIM, ring = TRIM, ring_width = 0.16);
      at(61.2, s * 12.5, side, 5.6) tracery_window(1.9, 5.0, 2, style = "geometric", stone = TRIM, glass = GLASS, depth = 0.5, ring = TRIM);
      at(CHAPEL_E, s * 9.2, 90, 5.5) splayed(2.6, 5.0, 3, 2.1, out = 0.5, deep = 0.5);
      at(CHAPEL_E, s * 9.6, 90, 12.9) opening("round", 0.5, 1.5, depth = 0.3, fill = GLASS, sides = EAST);
    }
    // the door up a flight of steps on the south side
    at(36.0, -15.6, 0, 2.6) opening("segmental", 1.3, 2.4, depth = 0.4, fill = "dark-timber", sides = TRIM, ring = TRIM);
    at(38.2, -15.6, 0, -0.1) opening("segmental", 1.2, 1.9, depth = 0.4, fill = "dark-red-paint", sides = TRIM);
  }
  material(ROOF) {
    difference() {
      along(CHOIR_E, 58.5, [[-15.1, 13.6], [15.1, 13.6], [15.1, 14.15], [0, RETRO_RIDGE], [-15.1, 14.15]]);
      box([CHOIR_E - 1, -5.4, 17.3], [37.7, 5.4, 22]);  // a flat gutter at the foot of the choir's gable (L)
    }
    along(58, CHAPEL_E - 0.6, [[-12.1, 13.6], [12.1, 13.6], [12.1, 15.15], [0, RETRO_RIDGE], [-12.1, 15.15]]);
  }
  for (s = [-1, 1]) material(EAST) box([58.6, s > 0 ? 11.9 : -12.5, 13.5], [CHAPEL_E, s > 0 ? 12.5 : -11.9, 16.1]);
  // the gable end of that roof above the Lady Chapel
  material(EAST) along(CHAPEL_E - 0.7, CHAPEL_E, [[-12.5, 13.5], [12.5, 13.5], [12.5, 16.1], [0, 19.5], [-12.5, 16.1]]);
  for (s = [-1, 1]) {
    coping(CHOIR_E, s > 0 ? 15.0 : -15.6, 55, s > 0 ? 15.6 : -15.0, RETRO_TOP + 0.1);
    material(TRIM) box([CHOIR_E, s > 0 ? 15.5 : -15.75, 12.3], [56, s > 0 ? 15.75 : -15.5, 12.55]);
    material(TRIM) box([CHOIR_E, s > 0 ? 15.5 : -15.75, 4.9], [56, s > 0 ? 15.75 : -15.5, 5.1]);
    // blind arcade under the parapet
    for (x = RBAYS, i = [-2 : 2]) at(x + i * 1.05, s * 15.6, s > 0 ? 180 : 0, 12.6) material(TRIM) slab(0.02, 0.1) difference() { translate([-0.55, 0]) square([1.1, 1.6]); translate([0, -0.05]) arch("pointed", 0.85, 1.4); }
    for (x = [41.0, 47.2, 53.4]) at(x, s * 15.6, s > 0 ? 180 : 0) material(EAST) buttress(1.2, [[1.9, 2.0], [1.5, 7.5], [1.1, 11.6], [0.5, 14.2]], slope = 1.4);
    // stair turrets
    translate([57.0, s * 13.9, -1.5]) { material(EAST) rotate(22.5) { cylinder(r = 2.05, h = 18, $fn = 8); cylinder(r = 2.3, h = 3.1, $fn = 8); }
      material(TRIM) { for (z = [6.6, 16.0]) translate([0, 0, z]) rotate(22.5) cylinder(r = 2.17, h = 0.25, $fn = 8); }
      material(EAST) translate([0, 0, 18]) rotate(22.5) cylinder(r = 2.0, h = 2.2, $fn = 8);
      material(TRIM) translate([0, 0, 19.9]) rotate(22.5) cylinder(r = 2.2, h = 0.3, $fn = 8); }
    // arcades of the chapel's east and side walls
    at(CHAPEL_E, s * 9.2, 90) material(TRIM) {
      for (z = [4.95, 11.9, 14.6]) box([-3.3, -0.3, z], [3.3, 0.1, z + 0.25]);
      slab(0.02, 0.26) for (i = [-3 : 3]) translate([i * 0.95, 12.1]) difference() { translate([-0.5, 0]) square([1, 1.9]); translate([0, -0.05]) arch("pointed", 0.72, 1.7); }
      for (x = [-2.9, -2.0, 2.0, 2.9]) translate([x, -0.12, 5.2]) cylinder(r = 0.13, h = 4.2, $fn = 6);
      for (x = [-2.45, 2.45]) slab(0.02, 0.28) translate([x, 7.4]) difference() { translate([-0.5, 0]) square([1, 3.4]); translate([0, -0.1]) arch("pointed", 0.8, 3.1); }
    }
    at(61.3, s * 12.5, s > 0 ? 180 : 0) material(TRIM) for (z = [4.95, 11.9, 14.6]) box([-2.3, -0.14, z], [2.3, 0.1, z + 0.22]);
  }
  // steps up to the south door
  material(EAST) difference() {
    union() {
      for (i = [0 : 12]) box([35.3, -20.3 + i * 0.36, -1], [36.7, -15.5, -0.1 + i * 0.208]);
      for (x = [35.0, 36.7]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.3) polygon([[-20.4, -1], [-15.5, -1], [-15.5, 3.7], [-16.3, 3.7], [-20.4, 1.0]]);
    }
  }
}

// ---------------------------------------------------------------- Lady Chapel
part("lady-chapel") {
  openings() {
    material(EAST) {
      difference() {
        box([CHAPEL_E - 1, -LADY, -1.5], [LADY_E, LADY, 17.5]);
        box([CHAPEL_E, -LADY + 0.5, 15.5], [LADY_E - 0.5, LADY - 0.5, 20]);
      }
      box([CHAPEL_E - 1, -LADY - 0.3, -1.5], [LADY_E + 0.3, LADY + 0.3, 0.9]);
    }
    at(LADY_E, 0, 90, 7.2) splayed(5.6, 8.2, 7, 2.9, out = 0.55, deep = 0.55);
    for (s = [-1, 1]) at(68.0, s * LADY, s > 0 ? 180 : 0, 7.2) splayed(5.0, 7.9, 7, 2.5, out = 0.45, deep = 0.5);
    for (y = [-3.5, -1.2, 1.2, 3.5]) at(LADY_E, y, 90, 1.6) opening("pointed", 1.3, 4.2, depth = 0.2, fill = EAST, sides = TRIM, ring = TRIM, ring_width = 0.12);
    for (s = [-1, 1], x = [65.9, 67.3, 68.7, 70.1]) at(x, s * LADY, s > 0 ? 180 : 0, 1.6) opening("pointed", 1.1, 4.2, depth = 0.2, fill = EAST, sides = TRIM, ring = TRIM, ring_width = 0.1);
  }
  material(ROOF) along(CHAPEL_E - 0.5, LADY_E - 0.5, [[-LADY + 0.4, 15.4], [LADY - 0.4, 15.4], [LADY - 0.4, 15.9], [0, 17.9], [-LADY + 0.4, 15.9]]);
  material(TRIM) {
    // sloping sills of the large windows
    at(LADY_E, 0, 90) slab(0.05, 0.35) translate([-3.6, 6.4]) square([7.2, 0.3]);
    for (s = [-1, 1]) at(67.9, s * LADY, s > 0 ? 180 : 0) slab(0.05, 0.35) translate([-3.0, 6.4]) square([6.0, 0.3]);
    for (s = [-1, 1]) at(67.9, s * LADY, s > 0 ? 180 : 0) { box([-4, -0.2, 16.6], [4, 0.1, 16.85]); for (i = [-9 : 9]) box([i * 0.42 - 0.1, -0.16, 16.25], [i * 0.42 + 0.1, 0.1, 16.62]); }
    at(LADY_E, 0, 90) { box([-6, -0.2, 16.6], [6, 0.1, 16.85]); for (i = [-12 : 12]) box([i * 0.42 - 0.1, -0.16, 16.25], [i * 0.42 + 0.1, 0.1, 16.62]); }
  }
  material(EAST) {
    battlements([[CHAPEL_E, -LADY], [LADY_E, -LADY], [LADY_E, LADY], [CHAPEL_E, LADY]], 0.4, 17.4, 17.9, 18.4, merlon = 0.55, gap = 0.3, cap = 0.1);
    // eight-sided buttresses at the two corners
    for (s = [-1, 1]) translate([LADY_E - 0.2, s * (LADY - 0.2), 0]) {
      rotate(22.5) translate([0, 0, -1.5]) cylinder(r = 0.95, h = 20.3, $fn = 8);
      rotate(s * 45) translate([0, 0, 0]) at(0.6, 0, 90) buttress(0.8, [[1.9, 1.2], [1.5, 6.2], [1.15, 11.8], [0.8, 16.0]], slope = 1.5);
      at(0, s * 0.6, s > 0 ? 180 : 0) buttress(0.8, [[1.4, 6.2], [1.0, 11.8], [0.6, 16.0]], slope = 1.5);
      at(0.6, 0, 90) buttress(0.8, [[1.4, 6.2], [1.0, 11.8], [0.6, 16.0]], slope = 1.5);
    }
  }
}
