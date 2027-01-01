use <openheritage-1.scad>

// Zero is between the Gallery and the hall. x runs along the south front towards the river, y towards the road.
// "L" is from the laser points. "P" is worked out from photographs whose cameras were fitted to the laser points.

WALL = "white-render";


SOUTH = -5.9;       // L, the villa's south front
GALLERY = -5.55;    // P, the Gallery's wall behind its buttresses
WEST = 2.97;        // P, where the villa meets the Gallery
EAST = 18.63;       // P, the east front beside the south-east corner
GABLE = 18.25;      // P, the east front under the stepped gable
LIBRARY = 19.1;     // L, the east front of the library block
SOLE = 8.85;        // P, the foot of the gaps in the villa's battlements
CREST = 9.33;       // P, and their tops
STRING = 3.5;       // P, the band between the two lower floors
ROUND = [-20.5, -2.5];
ROUND_R = 4.15;     // L
STAIR = [-18, 1.95];
STAIR_R = 1.85;     // L

S = [[2.97, SOUTH], [19, SOUTH]];          // the south front, for stand()
E = [[EAST, SOUTH], [EAST, 12]];           // the east fronts
EG = [[GABLE, SOUTH], [GABLE, 12]];
EL = [[LIBRARY, SOUTH], [LIBRARY, 12]];
function s(x) = x - 2.97;
function e(y) = y - SOUTH;

// ---- Windows ----

// An arch that curves out and then in again to a point, w wide and h to its tip.
module ogee(w, h) {
  r = min(h * 0.45, w * 0.83);
  polygon(concat([[-w / 2, 0], [w / 2, 0]],
    [for (p = [[0.5, 0], [0.485, 0.2], [0.43, 0.4], [0.33, 0.56], [0.2, 0.69], [0.1, 0.79], [0.04, 0.89], [0, 1]]) [p[0] * w, h - r + p[1] * r]],
    [for (p = [[0.04, 0.89], [0.1, 0.79], [0.2, 0.69], [0.33, 0.56], [0.43, 0.4], [0.485, 0.2], [0.5, 0]]) [-p[0] * w, h - r + p[1] * r]]));
}

// A window under such an arch: two pointed lights with coloured glass over a pair of sashes. `door` is how high a panel fills its foot.
module ogee_window(w, h, lights = 2, door = 0, depth = 0.24) {
  r = min(h * 0.45, w * 0.83);
  if ($hole) material(WALL) slab(depth, 0.3) ogee(w, h);
  else {
    material("window-glass") translate([0, depth, 0]) slab(0.04, 0.02) offset(0.02) ogee(w, h);
    material("white-paint") translate([0, depth - 0.03, 0]) slab(0.03, 0.05) difference() {
      ogee(w, h);
      intersection() {
        offset(delta = -0.07) ogee(w, h);
        union() {
          for (i = [0 : lights - 1]) let (lw = w / lights, x = -w / 2 + lw * (i + 0.5)) {
            translate([x - lw / 2 + 0.035, door + 0.06]) square([lw - 0.07, h - r - door - 0.1]);
            translate([x, h - r + 0.02]) arch("pointed", lw - 0.07, lw * 0.86, lw * 0.75);
          }
          if (lights > 1) translate([0, h - r * 0.56]) circle(w * 0.15, $fn = 4);
        }
      }
    }
    // glazing bars of the sashes
    material("white-paint") for (i = [0 : lights - 1]) let (lw = w / lights, x = -w / 2 + lw * (i + 0.5)) {
      box([x - 0.012, depth - 0.05, door + 0.05], [x + 0.012, depth, h - r]);
      for (k = [1 : 2]) box([x - lw / 2 + 0.03, depth - 0.05, door + (h - r - door) * k / 3 - 0.012], [x + lw / 2 - 0.03, depth, door + (h - r - door) * k / 3 + 0.012]);
    }
    if (door > 0) material("white-paint") box([-w / 2, depth - 0.07, 0], [w / 2, depth, door]);
  }
}

// A four-leaved window, r to the end of each leaf.
module leaves(r) { circle(r * 0.62, $fn = 4); for (a = [0 : 90 : 270]) rotate(a) translate([r * 0.55, 0]) circle(r * 0.45, $fn = 12); }
module quatrefoil(r) {
  if ($hole) material(WALL) slab(0.25, 0.3) leaves(r);
  else {
    material("window-glass") translate([0, 0.25, 0]) slab(0.04, 0.02) offset(0.02) leaves(r);
    material("white-paint") translate([0, 0.19, 0]) {
      for (x = [-r * 0.33, 0, r * 0.33]) box([x - 0.018, 0, -r * 0.5], [x + 0.018, 0.04, r * 0.5]);
      for (z = [-r * 0.5, 0, r * 0.5]) box([-r * 0.35, 0, z - 0.018], [r * 0.35, 0.04, z + 0.018]);
    }
  }
}

// The thin stepped moulding over a window, w wide and about 0.4 high.
module label(w) material(WALL) {
  box([-w / 2, -0.05, 0], [-w * 0.34, 0.05, 0.07]);
  box([w * 0.34, -0.05, 0], [w / 2, 0.05, 0.07]);
  for (x = [-1, 1]) box([x * w * 0.36 - 0.035, -0.05, 0], [x * w * 0.36 + 0.035, 0.05, 0.36]);
  box([-w * 0.38, -0.05, 0.3], [w * 0.38, 0.05, 0.37]);
}

module band(x0, x1, z, out = 0.07, high = 0.12) material(WALL) box([x0, -out, z], [x1, 0.1, z + high]);

// A row of little hanging points under a parapet.
module drops(x0, x1, z, step = 0.31) material(WALL) {
  n = round((x1 - x0) / step);
  for (i = [0 : n - 1]) let (x = x0 + (i + 0.5) * (x1 - x0) / n) translate([x, 0, z]) slab(0.05, 0.05)
    polygon([[-0.155, 0], [0.155, 0], [0.04, -0.12], [0, -0.33], [-0.04, -0.12]]);
}

// The cresting of little arches along the top of an oriel.
module cresting(x0, x1, z, high = 0.45) material(WALL) {
  n = max(1, round((x1 - x0) / 0.5));
  box([x0, -0.03, z], [x1, 0.03, z + 0.07]);
  for (i = [0 : n - 1]) let (d = (x1 - x0) / n) translate([x0 + d * (i + 0.5), 0, z]) slab(0.03, 0.03) difference() {
    polygon([[-d / 2, 0], [d / 2, 0], [d / 2, high * 0.55], [d * 0.28, high * 0.55], [0, high], [-d * 0.28, high * 0.55], [-d / 2, high * 0.55]]);
    translate([0, 0.05]) arch("pointed", d * 0.4, high * 0.6, d * 0.35);
  }
}

// ---- Roofline ----

// A pinnacle on four legs with a tall crocketed spire.
module spire(high, w = 0.62) material(WALL) {
  leg = high * 0.24;
  for (x = [-1, 1], y = [-1, 1]) translate([x * w * 0.36, y * w * 0.36, 0]) box([-w * 0.11, -w * 0.11, 0], [w * 0.11, w * 0.11, leg]);
  for (a = [0, 90]) rotate(a) rotate([90, 0, 0]) linear_extrude(w * 0.94, center = true) difference() {
    polygon([[-w / 2, leg * 0.75], [w / 2, leg * 0.75], [w / 2, leg], [0, leg + w * 0.75], [-w / 2, leg]]);
    translate([0, leg * 0.3]) arch("pointed", w * 0.5, leg * 0.72, w * 0.4);
  }
  translate([0, 0, leg]) rotate(45) cylinder(d1 = w * 0.78, d2 = 0.05, h = high - leg, $fn = 4);
  for (k = [2 : 7], a = [45 : 90 : 315]) let (t = k / 8) rotate(a) translate([w * 0.39 * (1 - t) + 0.02, 0, leg + (high - leg) * t])
    box([-0.05, -0.025, -0.03], [0.045, 0.025, 0.045]);
  translate([0, 0, high - 0.4]) rotate(45) cylinder(d1 = 0.24, d2 = 0.03, h = 0.4, $fn = 4);
}

// A solid pier in the battlements, with a pinnacle on it.
module pier(x, y, tip, top = CREST, w = 0.78) {
  material(WALL) { box([x - w / 2, y - w / 2, top - 1.2], [x + w / 2, y + w / 2, top]); box([x - w / 2 - 0.06, y - w / 2 - 0.06, top - 0.1], [x + w / 2 + 0.06, y + w / 2 + 0.06, top]); }
  translate([x, y, top - 0.01]) spire(tip - top);
}

module parapet(path, sole, top, from, closed = false, merlon = 0.66, gap = 0.48, thick = 0.35) material(WALL) battlements(path, thick, from, sole, top, merlon, gap, closed = closed, cap = 0.07);

// Chimneys with patterned shafts, from a block at `foot` to `top`.
module stack(x, y, size, base, foot, top, rows, stone = WALL, radius = 0.17) {
  material(WALL) translate([x, y, 0]) {
    box([-size[0] / 2, -size[1] / 2, base], [size[0] / 2, size[1] / 2, foot]);
    box([-size[0] / 2 - 0.07, -size[1] / 2 - 0.07, foot - 0.45], [size[0] / 2 + 0.07, size[1] / 2 + 0.07, foot - 0.33]);
  }
  for (r = rows) translate([x + r[0], y + r[1], foot - 0.02]) shaft(top - foot, radius, r[2], stone);
}
module shaft(high, r, kind, stone) material(stone) {
  cylinder(r = r * 1.45, h = 0.16, $fn = 8);
  translate([0, 0, 0.15]) cylinder(r1 = r * 1.3, r2 = r, h = 0.12, $fn = 8);
  if (kind == "twist") translate([0, 0, 0.2]) linear_extrude(high - 0.55, twist = 270, slices = 6) circle(r * 1.05, $fn = 5);
  else if (kind == "studs") { translate([0, 0, 0.2]) cylinder(r = r * 0.92, h = high - 0.55, $fn = 8);
    for (k = [0 : 3], a = [0 : 120 : 240]) rotate(a + 60 * (k % 2)) translate([r * 0.92, 0, 0.42 + k * (high - 0.9) / 3.4]) rotate(45) cube(0.085, center = true); }
  else translate([0, 0, 0.2]) cylinder(r = r, h = high - 0.55, $fn = 8);
  translate([0, 0, high - 0.4]) cylinder(r1 = r, r2 = r * 1.4, h = 0.16, $fn = 8);
  translate([0, 0, high - 0.24]) cylinder(r = r * 1.4, h = 0.13, $fn = 8);
  for (a = [22.5 : 90 : 360]) rotate(a) translate([r * 1.08, 0, high - 0.06]) cube([0.11, 0.13, 0.13], center = true);
}

// ---- The villa ----

BAY = [[8.55, SOUTH], [9.87, -8.64], [12.23, -8.64], [13.95, SOUTH]];   // P, the south bay
EBAY = [[GABLE, -1.0], [19.9, 0], [19.9, 2.55], [GABLE, 3.4]];          // OSM and P, the east bay

module bay_walls(points, roof, sole, top, from) {
  material(WALL) { translate([0, 0, -0.5]) linear_extrude(roof + 0.5) polygon(points); translate([0, 0, -0.5]) linear_extrude(0.88) offset(delta = 0.06) polygon(points); }
  parapet(points, sole, top, roof - 0.05, merlon = 0.56, gap = 0.4, thick = 0.25);
}

part("villa") {
  openings() {
    material(WALL) union() {
      box([WEST, SOUTH, -0.5], [9.0, 4, 8.3]);
      box([13.2, SOUTH, -0.5], [EAST, -1.84, 8.3]);
      box([8.9, -5.05, -0.5], [13.3, 4, 8.2]);
      box([WEST + 3, -1.84, -0.5], [GABLE, 4.1, 8.8]);
      box([WEST - 0.03, SOUTH - 0.05, -0.5], [8.6, 0, 0.38]);
      box([13.9, SOUTH - 0.05, -0.5], [EAST + 0.05, -1.84, 0.38]);
    }
    for (x = [6.01, 15.97]) {
      stand(S[0], S[1]) translate([s(x), 0, 0.84]) ogee_window(1.3, 1.9);
      stand(S[0], S[1]) translate([s(x), 0, 3.66]) ogee_window(1.3, 1.96);
      stand(S[0], S[1]) translate([s(x), 0, 7.14]) quatrefoil(0.66);
    }
    stand(E[0], E[1]) translate([e(-4.0), 0, 0.88]) ogee_window(1.3, 1.82);
    stand(E[0], E[1]) translate([e(-4.0), 0, 3.68]) ogee_window(1.3, 1.93);
    stand(E[0], E[1]) translate([e(-3.97), 0, 7.2]) quatrefoil(0.66);
    translate([0, 0.85, 0]) stand(S[0], S[1]) for (w = [[9.57, 0.44, 0.85], [11.19, 0.94, 1.15], [12.73, 0.42, 0.8]]) translate([s(w[0]), 0, 6.87]) ogee_window(w[1], w[2], lights = w[1] > 0.6 ? 2 : 1, depth = 0.15);
  }
  // mouldings over the windows, and the bands
  stand(S[0], S[1]) {
    for (x = [6.0, 15.95], z = [2.78, 5.76]) translate([s(x), 0, z]) label(1.87);
    band(0, 6.03, STRING); band(10.23, EAST - WEST, STRING);
    band(0, 6.03, 8.22); band(10.23, EAST - WEST, 8.22);
  }
  translate([0, 0.85, 0]) stand(S[0], S[1]) band(6, 10.3, 8.08);
  stand(E[0], E[1]) { band(-0.05, 4.06, STRING); band(-0.05, 4.06, 8.22); for (z = [2.78, 5.76]) translate([1.9, 0, z]) label(1.87); }

  // battlements, in the three pieces of the south front
  parapet([[3.8, SOUTH], [8.27, SOUTH]], SOLE, CREST, 8.2);
  parapet([[8.95, -5.05], [13.25, -5.05]], SOLE, CREST, 8.1);
  parapet([[13.95, SOUTH], [17.9, SOUTH]], SOLE, CREST, 8.2);
  parapet([[EAST, -5.15], [EAST, -2.5]], SOLE, CREST, 8.2);
  material(WALL) { box([WEST, SOUTH, 8.2], [3.1, -2, SOLE]); box([8.65, SOUTH, 8.1], [9.0, -5, SOLE]); box([13.2, SOUTH, 8.1], [13.55, -5, SOLE]); }
  pier(3.4, SOUTH + 0.39, 12.45);
  pier(8.62, SOUTH + 0.39, 12.43);
  pier(13.6, SOUTH + 0.39, 12.43);
  pier(EAST - 0.39, SOUTH + 0.39, 12.5);
  pier(EAST - 0.39, -2.2, 12.45);

  // roofs behind them: L
  material("lead") { box([WEST + 0.2, -5.6, 8.25], [8.95, -1.9, 8.34]); box([8.8, -4.9, 8.18], [13.3, -1.9, 8.34]); box([13.25, -5.6, 8.25], [EAST - 0.3, -1.9, 8.34]); box([6.3, -1.9, 8.1], [GABLE - 0.2, 4.1, 8.85]); }
  translate([0, 0, 0.06]) house([9.2, -1.7], [13.4, 3.0], 8.8, 9.9, walls = "lead", roof = "slate", along = "y", hip = 2, base = 8.3, overhang = 0.1);

  // the south bay, with its door
  openings() {
    bay_walls(BAY, 5.95, 6.65, 7.05, 5.9);
    stand(BAY[1], BAY[2]) translate([1.2, 0, 0.04]) ogee_window(1.08, 2.7, door = 0.95);
    stand(BAY[1], BAY[2]) translate([1.2, 0, 3.66]) ogee_window(1.08, 1.92);
    for (z = [[0.9, 1.84], [3.66, 1.9]]) {
      stand(BAY[0], BAY[1]) translate([1.55, 0, z[0]]) ogee_window(1.06, z[1]);
      stand(BAY[2], BAY[3]) translate([1.6, 0, z[0]]) ogee_window(1.06, z[1]);
    }
  }
  for (i = [0 : 2]) let (long = norm(BAY[i + 1] - BAY[i])) stand(BAY[i], BAY[i + 1]) {
    band(0, long, STRING); band(0, long, 6.28); drops(0.05, long - 0.05, 6.28); translate([long / 2, 0, 2.79]) label(1.6);
  }
  material("lead") translate([0, 0, 5.93]) linear_extrude(0.06) offset(delta = -0.2) polygon(BAY);
  material("lead") box([8.4, SOUTH - 0.14, 0], [8.5, SOUTH - 0.04, 5.3]);
}

// ---- The east front, with its stepped gable ----

STEPS = [[-1.84, 9.72], [-0.9, 10.17], [-0.52, 10.56], [-0.15, 10.98], [0.25, 11.4], [0.69, 11.84], [1.68, 11.4], [2.1, 10.98], [2.5, 10.56], [2.86, 10.17], [3.22, 9.72], [4.1, 9.72]];  // P

part("east-front") {
  material(WALL) for (i = [0 : len(STEPS) - 2]) let (a = STEPS[i], b = STEPS[i + 1]) {
    box([GABLE - 0.4, a[0] - 0.01, 8], [GABLE, b[0] + 0.01, a[1]]);
    box([GABLE - 0.46, a[0] - 0.05, a[1] - 0.07], [GABLE + 0.07, b[0] + 0.05, a[1]]);
  }
  material(WALL) { translate([GABLE, 1.18, 11.1]) { box([-0.02, -0.03, -0.5], [0.05, 0.03, 0.4]); box([-0.02, -0.38, 0], [0.05, 0.38, 0.06]); } }
  // the cross on top
  material(WALL) translate([GABLE - 0.2, 1.18, 11.82]) { cylinder(d = 0.1, h = 0.4, $fn = 6);
    translate([0, 0, 0.47]) for (a = [0 : 90 : 270]) rotate([a, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.07, center = true) polygon([[0, 0.03], [0.24, 0.37], [-0.24, 0.37]]); }
  // the wide window on the second floor
  stand(EG[0], EG[1]) translate([e(1.45), -0.2, 6.9]) {
    material("window-glass") for (i = [0 : 4]) box([-1.28 + i * 0.52, 0.02, 0.08], [-0.8 + i * 0.52, 0.12, 1.75]);
    material("white-paint") { translate([0, 0.1, 0]) slab(0.1, 0.1) difference() {
        translate([-1.38, 0]) square([2.76, 2.0]);
        for (i = [0 : 4]) translate([-1.04 + i * 0.52, 0]) { translate([-0.2, 0.08]) square([0.4, 0.78]); translate([0, 0.94]) arch("pointed", 0.4, 0.86, 0.32); }
      }
      box([-1.38, 0, 0], [-1.3, 0.3, 2]); box([1.3, 0, 0], [1.38, 0.3, 2]);
      box([-1.46, -0.06, 1.95], [1.46, 0.25, 2.04]); box([-1.38, 0, 2.0], [1.38, 0.25, 2.36]); box([-1.46, -0.08, 2.34], [1.46, 0.25, 2.43]); box([-1.5, -0.08, -0.08], [1.5, 0.25, 0.02]);
      for (i = [0 : 6]) translate([-1.2 + i * 0.4, 0, 2.18]) slab(0.01, 0.03) difference() { circle(0.14, $fn = 8); circle(0.07, $fn = 4); } }
  }
  openings() {
    bay_walls(EBAY, 5.5, 6.1, 6.45, 5.4);
    stand(EBAY[1], EBAY[2]) translate([1.27, 0, 0.02]) opening("flat", 1.15, 2.08, depth = 0.14, fill = "white-paint", sides = WALL);
    stand(EBAY[1], EBAY[2]) translate([1.27, 0, 3.08]) ogee_window(1.08, 2.0, lights = 1);
    for (k = [0, 2]) { long = norm(EBAY[k + 1] - EBAY[k]);
      stand(EBAY[k], EBAY[k + 1]) translate([long / 2, 0, 0.62]) sash_window(0.86, 1.4, panes = [3, 2], sides = WALL, frame = "white-paint");
      stand(EBAY[k], EBAY[k + 1]) translate([long / 2, 0, 3.08]) ogee_window(0.9, 2.0, lights = 1); }
  }
  stand(EBAY[1], EBAY[2]) translate([1.27, 0, 0.95]) { material("window-glass") box([-0.42, 0.08, 0], [0.42, 0.1, 1.0]); material("white-paint") { for (i = [0 : 4]) box([-0.43 + i * 0.21, 0.06, 0], [-0.4 + i * 0.21, 0.1, 1.02]); for (k = [0 : 4]) box([-0.43, 0.06, k * 0.25], [0.44, 0.1, k * 0.25 + 0.025]); } }
  for (i = [0 : 2]) let (long = norm(EBAY[i + 1] - EBAY[i])) stand(EBAY[i], EBAY[i + 1]) { band(0, long, 2.3); band(0, long, 2.92); band(0, long, 5.68); drops(0.05, long - 0.05, 5.68, 0.28); }
  material("lead") translate([0, 0, 5.47]) linear_extrude(0.06) offset(delta = -0.2) polygon(EBAY);
}

// ---- The library block ----

part("library") {
  openings() {
    material(WALL) union() {
      box([9.05, 4.0, -0.5], [LIBRARY, 11.45, 9.1]);
      box([LIBRARY - 1, 4.0, -0.5], [LIBRARY + 0.06, 11.5, 0.36]);
    }
    stand(EL[0], EL[1]) translate([e(7.8), 0, 4.78]) ogee_window(2.05, 3.35, lights = 3, depth = 0.3);
    for (y = [5.98, 9.62]) stand(EL[0], EL[1]) translate([e(y), 0, 8.18]) quatrefoil(0.56);
  }
  stand(EL[0], EL[1]) { band(9.9, 17.4, 8.88); box_sill(e(7.8)); }
  // the big window of the Great Parlour, which stands out under its cresting
  stand(EL[0], EL[1]) translate([e(7.95), -0.35, 0.55]) {
    material("window-glass") box([-1.42, 0.06, 0.05], [1.42, 0.1, 3.0]);
    material("white-paint") { translate([0, 0.06, 0]) slab(0.02, 0.08) difference() {
        translate([-1.5, 0]) square([3, 3.05]);
        for (i = [0 : 4]) translate([-1.15 + i * 0.575, 0]) { translate([-0.23, 0.08]) square([0.46, 2.0]); translate([0, 2.15]) arch("pointed", 0.46, 0.78, 0.38); }
      }
      for (x = [-1.5, 1.42]) box([x, 0, 0], [x + 0.08, 0.5, 3.05]);
      for (k = [1 : 3]) box([-1.45, 0.02, 0.08 + k * 0.5], [1.45, 0.07, 0.105 + k * 0.5]);
      for (i = [0 : 4]) box([-1.162 + i * 0.575, 0.02, 0.05], [-1.138 + i * 0.575, 0.07, 2.1]);
      box([-1.68, -0.15, 3.05], [1.68, 0.5, 3.17]); box([-1.6, -0.08, -0.1], [1.6, 0.5, 0.02]); }
    translate([0, -0.05, 3.17]) cresting(-1.55, 1.55, 0, 0.62);
  }
  parapet([[LIBRARY, 4.85], [LIBRARY, 10.7]], 9.72, 10.25, 9.0, merlon = 0.68, gap = 0.52);
  pier(LIBRARY - 0.39, 4.45, 13.35, top = 10.32);
  pier(LIBRARY - 0.39, 11.08, 13.2, top = 10.25);
  pier(9.45, 11.06, 13.2, top = 10.1);
  material(WALL) {
    box([9.05, 11.1, 9], [LIBRARY - 0.7, 11.45, 9.5]); box([9.0, 11.05, 9.44], [LIBRARY - 0.7, 11.5, 9.52]);
    box([9.05, 4.1, 9], [9.4, 11.1, 9.5]); box([9.0, 4.1, 9.44], [9.45, 11.1, 9.52]);
    box([8.98, 9.9, -0.5], [9.5, 11.5, 9.0]);
  }
  house([9.5, 4.3], [18.7, 11.0], 9.15, 10.55, walls = WALL, roof = "slate", hip = 3.4, base = 8.9, overhang = 0.05);
  // the chimney on its north side
  stand([LIBRARY, 11.45], [9.05, 11.45]) translate([LIBRARY - 14.2, 0, 0]) material(WALL) chimney_breast(2.5, 0.75, [6.6, 8.3], [1.25, 0.75], stone = WALL);
  stand([LIBRARY, 11.45], [9.05, 11.45]) translate([LIBRARY - 14.2, 0, 7.1]) material(WALL) slab(0.1, 0.83) polygon([[-0.28, 0.1], [0, -0.25], [0.28, 0.1], [0.28, 0.5], [-0.28, 0.5]]);
  stack(14.2, 11.85, [1.25, 0.8], 8.2, 10.9, 12.9, [[-0.3, 0, "twist"], [0.3, 0, "studs"]]);
}
module box_sill(x) material("white-paint") box([x - 1.1, -0.08, 4.66], [x + 1.1, 0.1, 4.78]);

// ---- The hall, with its gable and bay to the north ----

NBAY = [[6.3, 8.2], [4.75, 9.85], [2.5, 9.85], [0.75, 8.2]];   // P and OSM

part("hall") {
  N = [[6.45, 8.25], [0.45, 8.25]];
  openings() {
    union() {
      house([0.45, -1.1], [6.45, 8.25], 9.05, 11.3, walls = WALL, roof = "slate", along = "y", overhang = 0.22);
      material(WALL) translate([0, 0, -0.5]) linear_extrude(7.4) polygon(NBAY);
    }
    stand(NBAY[1], NBAY[2]) translate([1.13, 0, 3.6]) lancet(0.74, 1.8);
    stand(NBAY[0], NBAY[1]) translate([1.13, 0, 3.6]) lancet(0.74, 1.8);
    stand(NBAY[2], NBAY[3]) translate([1.2, 0, 3.6]) lancet(0.74, 1.8);
    stand(N[0], N[1]) translate([2.95, 0, 8.05]) mullioned_window(1.1, 1.05, lights = 2, head = "pointed", stone = "white-paint", glass = "diamond-leads", depth = 0.14, bar = 0.07, sides = WALL);
  }
  for (i = [0 : 2]) let (long = norm(NBAY[i + 1] - NBAY[i])) stand(NBAY[i], NBAY[i + 1]) {
    band(-0.08, long + 0.08, 6.85, 0.16, 0.12); band(-0.1, long + 0.1, 6.96, 0.22, 0.1); band(0, long, 3.25); band(0, long, 2.55);
    translate([0, -0.05, 7.05]) cresting(0.05, long - 0.05, 0, 0.5); translate([long / 2, 0, 5.75]) label(1.35);
  }
  material("lead") translate([0, 0, 6.88]) linear_extrude(0.1) polygon(NBAY);
  stand(N[0], N[1]) translate([3, 0, 0]) bargeboards(6, 9.05, 11.3, out = 0.2, boards = WALL, kind = "scalloped", deep = 0.3);
  // the tall chimney between the hall and the next block
  material(WALL) box([-0.25, 4.9, -0.5], [0.85, 6.4, 9]);
  stack(0.35, 5.65, [1.0, 1.3], 8.5, 11.66, 13.85, [[-0.22, -0.3, "twist"], [0.22, -0.3, "studs"], [-0.22, 0.32, "studs"], [0.22, 0.32, "twist"]]);
  // the lower piece that joins them
  material(WALL) box([-1.0, 1.3, -0.5], [0.5, 6.6, 6.2]);
  material("lead") box([-1.0, 1.3, 6.18], [0.5, 6.6, 6.28]);
}
// A pointed sash window with curving bars in its head.
module lancet(w, h) {
  if ($hole) material(WALL) slab(0.16, 0.3) arch("pointed", w, h, w * 0.85);
  else {
    material("window-glass") translate([0, 0.16, 0]) slab(0.04, 0.02) offset(0.02) arch("pointed", w, h, w * 0.85);
    material("white-paint") translate([0, 0.13, 0]) slab(0.03, 0.04) difference() {
      arch("pointed", w, h, w * 0.85);
      intersection() {
        offset(delta = -0.05) arch("pointed", w, h, w * 0.85);
        union() { for (x = [-1, 1], k = [0 : 2]) translate([x * w * 0.25 - w * 0.25 + 0.015, 0.03 + k * (h - w * 0.85) / 3]) square([w * 0.5 - 0.03, (h - w * 0.85) / 3 - 0.03]);
          for (x = [-1, 1]) translate([x * w * 0.25, h - w * 0.85 + 0.02]) arch("pointed", w * 0.5 - 0.03, w * 0.48, w * 0.4);
          translate([0, h - w * 0.36]) circle(w * 0.14, $fn = 4); } }
    }
    material(WALL) slab(0.02, 0.05) difference() { offset(delta = 0.12) arch("pointed", w, h, w * 0.85); arch("pointed", w, h + 0.01, w * 0.85); translate([-w, -1]) square([2 * w, 1]); }
  }
}

// ---- The block with two oriels, north of the Gallery ----

function n(x) = -0.95 - x;
part("north-block") {
  N = [[-0.95, 7.1], [-9.05, 7.1]];
  openings() {
    material(WALL) box([-9.05, -0.6, -0.5], [-0.95, 7.1, 10.15]);
    for (x = [-3.12, -7.02]) stand(N[0], N[1]) translate([n(x), 0, 8.5]) mullioned_window(1.55, 1.12, lights = 3, head = "pointed", stone = "white-paint", glass = "diamond-leads", depth = 0.12, bar = 0.07, sides = WALL, sill = WALL);
  }
  for (x = [-3.15, -6.95]) stand(N[0], N[1]) translate([n(x), 0, 3.55]) oriel();
  parapet([[-0.95, -0.4], [-0.95, 7.1], [-9.05, 7.1], [-9.05, -0.4]], 10.62, 11.05, 10.1, merlon = 0.62, gap = 0.42);
  house([-8.7, -0.5], [-1.3, 6.75], 10.2, 11.65, walls = WALL, roof = "slate", hip = 2.6, base = 10, overhang = 0.05);
  stack(-5.1, 0.7, [1.5, 1.1], 9, 12.15, 14.35, [[-0.5, -0.25, "studs"], [0, -0.25, "twist"], [0.5, -0.25, "studs"], [-0.25, 0.25, "twist"], [0.25, 0.25, "studs"]], stone = "buff-sandstone");
  // the recess beside it, with its narrow window
  openings() {
    material(WALL) box([-10.4, 0, -0.5], [-9.0, 6.5, 7.6]);
    stand([-9.05, 6.5], [-10.4, 6.5]) translate([0.55, 0, 3.7]) lancet(0.36, 1.08);
  }
  stand([-9.05, 6.5], [-10.3, 6.5]) { band(0, 1.25, 7.6, 0.1, 0.12); translate([0, 0, 7.7]) cresting(0.02, 1.23, 0, 0.4); }
  material("lead") { box([-10.4, 0, 7.55], [-9.0, 6.4, 7.68]); box([-9.32, 6.36, 0], [-9.22, 6.46, 7.4]); }
}
// A shallow window that stands out from the wall, three lights and a narrow one at each side.
module oriel() {
  P = [[-1.02, 0.1], [-0.78, -0.42], [0.78, -0.42], [1.02, 0.1]];
  material("window-glass") translate([0, 0, 0.1]) linear_extrude(2.25) offset(delta = -0.06) polygon(P);
  material("white-paint") {
    for (x = [-0.78, -0.26, 0.26, 0.78]) box([x - 0.045, -0.44, 0], [x + 0.045, -0.34, 2.4]);
    for (x = [-1.0, 1.0]) box([x - 0.05, -0.05, 0], [x + 0.05, 0.1, 2.4]);
    for (z = [0.55, 1.05]) box([-0.78, -0.4, z], [0.78, -0.35, z + 0.03]);
    box([-0.8, -0.43, 1.56], [0.8, -0.34, 1.64]);
    for (i = [0 : 2]) translate([-0.52 + i * 0.52, -0.35, 1.6]) slab(0.01, 0.08) difference() { translate([-0.26, 0]) square([0.52, 0.8]); arch("round", 0.42, 0.72, 0.21); }
    translate([0, 0, 2.38]) linear_extrude(0.1) offset(delta = 0.06) polygon(P);
    translate([0, 0, 0]) linear_extrude(0.1) offset(delta = 0.08) polygon(P);
  }
  material(WALL) { translate([0, 0, 2.48]) linear_extrude(0.12) offset(delta = 0.16) polygon(P); translate([0, 0, 2.6]) linear_extrude(0.1) offset(delta = 0.27) polygon(P);
    hull() { translate([0, 0, -0.01]) linear_extrude(0.02) polygon(P); translate([0, 0, -0.25]) linear_extrude(0.01) polygon([[-0.8, 0.1], [0, 0], [0.8, 0.1]]); } }
  translate([0, -0.55, 2.7]) cresting(-0.95, 0.95, 0, 0.45);
}

// ---- The north-west block, with a bow ----

part("north-west-block") {
  N = [[-10.3, 7.0], [-15.1, 7.0]];
  BOW = [for (a = [0 : 12 : 180]) [-12.45 + 1.75 * cos(a), 6.95 + 0.95 * sin(a)]];
  openings() {
    union() {
      material(WALL) box([-15.1, -0.6, -0.5], [-10.3, 7.0, 8.65]);
      material(WALL) translate([0, 0, 2.9]) linear_extrude(4.6) polygon(BOW);
    }
    for (a = [60, 129]) translate([-12.45 + 1.75 * cos(a), 6.95 + 0.95 * sin(a), 3.65]) rotate(a + 90 + (a > 90 ? -15 : 12.6)) sash_window(0.78, 1.85, panes = [3, 2], sides = WALL, frame = "white-paint");
    stand(N[0], N[1]) translate([1.85, 0, 0.7]) sash_window(0.95, 1.4, panes = [3, 2], sides = WALL, frame = "white-paint");
  }
  material(WALL) { hull() { translate([0, 0, 2.89]) linear_extrude(0.02) polygon(BOW); translate([0, 0, 2.6]) linear_extrude(0.01) polygon([[-10.9, 6.95], [-12.45, 7.3], [-14.0, 6.95]]); }
    translate([0, 0, 2.86]) linear_extrude(0.1) offset(delta = 0.05) polygon(BOW); translate([0, 0, 3.45]) linear_extrude(0.09) offset(delta = 0.04) polygon(BOW);
    translate([0, 0, 7.35]) linear_extrude(0.13) offset(delta = 0.1) polygon(BOW); translate([0, 0, 7.47]) linear_extrude(0.1) offset(delta = 0.18) polygon(BOW); }
  for (i = [0 : 3]) let (a = 14 + i * 38, b = 14 + (i + 1) * 38) stand([-12.45 + 1.82 * cos(a), 6.95 + 1.02 * sin(a)], [-12.45 + 1.82 * cos(b), 6.95 + 1.02 * sin(b)]) translate([0, 0, 7.57]) cresting(0, 0.95, 0, 0.5);
  parapet([[-10.3, 2], [-10.3, 7.0], [-15.1, 7.0], [-15.1, 1.5]], 9.15, 9.55, 8.6, merlon = 0.62, gap = 0.42);
  material("lead") box([-15, -0.6, 8.62], [-10.4, 6.9, 8.72]);
  stack(-14.4, 2, [0.7, 0.9], 8.5, 10.4, 12.1, [[0, -0.2, "plain"], [0, 0.22, "plain"]]);
}

// ---- The Gallery over the Great Cloister ----

PITCH = 3.42;                                          // P, and Walpole's 56 feet for the room inside
BAYS = [for (i = [0 : 4]) -0.05 - i * PITCH];
G = [[-15.1, GALLERY], [WEST + 0.1, GALLERY]];
function g(x) = x + 15.1;
part("gallery") {
  openings() {
    difference() {
      material(WALL) union() { box([-15.1, GALLERY, -0.5], [WEST + 0.1, -0.5, 8.3]); }
      // the cloister behind the arches
      material(WALL) box([-14.6, GALLERY + 0.6, 0.02], [1.9, -2.6, 2.95]);
    }
    for (x = BAYS) {
      stand(G[0], G[1]) translate([g(x), 0, 0.02]) opening("pointed", 1.15, 2.5, depth = 0.7, sides = WALL, rise = 0.95);
      stand(G[0], G[1]) translate([g(x), 0, 4.12]) gallery_window();
    }
  }
  for (x = BAYS) stand(G[0], G[1]) translate([g(x), 0, 0]) {
    material(WALL) { translate([0, 0, 1.4]) slab(0.02, 0.09) difference() { arch("pointed", 1.75, 1.42, 1.2); translate([0, -0.01]) arch("pointed", 1.45, 1.24, 1.02); }
      for (x = [-0.83, 0.83]) box([x - 0.1, -0.13, 1.33], [x + 0.1, 0.02, 1.42]);
      translate([0, 0, 5.35]) slab(0.02, 0.09) difference() { arch("pointed", 1.5, 1.2, 0.95); translate([0, -0.01]) arch("pointed", 1.26, 1.05, 0.8); }
      for (x = [-0.7, 0.7]) box([x - 0.1, -0.12, 5.28], [x + 0.1, 0.02, 5.36]);
      box([-0.66, -0.1, 4.02], [0.66, 0.05, 4.12]); }
  }
  stand(G[0], G[1]) { band(0, 18.1, STRING, 0.1, 0.16); band(0, 18.1, 7.72, 0.16, 0.16); band(0, 18.1, 7.9, 0.1, 0.2); }
  for (x = concat([for (i = [0 : 3]) BAYS[i] - PITCH / 2], [-14.9])) stand(G[0], G[1]) translate([g(x), 0, 0]) material(WALL) buttress(0.62, [[0.52, 0.4], [0.42, 3.5], [0.3, 6.9]]);
  stand(G[0], G[1]) translate([g(2.15), 0, 0]) material(WALL) buttress(1.2, [[0.5, 0.4], [0.42, 3.5], [0.3, 7.0]]);
  parapet([[-15.1, GALLERY], [WEST, GALLERY]], 8.78, 9.22, 8.2, merlon = 0.72, gap = 0.5);
  material("lead") { box([-15, GALLERY + 0.3, 8.28], [WEST, -0.5, 8.4]); }
  house([-14.7, -5.05], [2.9, -0.5], 8.42, 9.8, walls = "lead", roof = "slate", hip = 1.5, base = 8.3, overhang = 0.02);
  stack(3.45, -2.6, [0.95, 1.9], 8, 10.9, 12.95, [[0, -0.6, "twist"], [0, 0, "studs"], [0, 0.6, "twist"]]);
  stack(13.5, -3.75, [1.3, 1.3], 8, 10.6, 12.6, [[-0.3, -0.3, "studs"], [0.3, -0.3, "twist"], [-0.3, 0.3, "twist"], [0.3, 0.3, "studs"]], radius = 0.2);
  stack(14, 0.95, [1.1, 1.3], 8, 11, 13.1, [[-0.25, -0.35, "studs"], [0.25, -0.3, "twist"], [0, 0.3, "studs"]], radius = 0.2);
  // at the back of the cloister
  material("shadow") box([-14.6, -2.62, 0.02], [1.9, -2.58, 2.95]);
}
module gallery_window() {
  w = 1.0; h = 2.25;
  if ($hole) material(WALL) slab(0.2, 0.3) arch("pointed", w, h, 0.68);
  else {
    material("window-glass") translate([0, 0.2, 0]) slab(0.04, 0.02) offset(0.02) arch("pointed", w, h, 0.68);
    material("white-paint") translate([0, 0.17, 0]) slab(0.03, 0.04) difference() {
      arch("pointed", w, h, 0.68);
      intersection() { offset(delta = -0.06) arch("pointed", w, h, 0.68);
        for (i = [0 : 1], k = [0 : 4]) translate([-0.46 + i * 0.47, 0.05 + k * 0.4]) square([0.45, k == 4 ? 0.7 : 0.37]); }
    }
  }
}

// ---- The Round Tower and the stair turret that Walpole named after Lady Diana Beauclerk ----

function ring(o, r, n = 40) = [for (i = [0 : n - 1]) [o[0] + r * cos(i * 360 / n), o[1] + r * sin(i * 360 / n)]];
module hoop(r, z, out, high) translate([0, 0, z]) cylinder(r = r + out, h = high, $fn = 40);
// A window in a round wall, facing the angle a, for openings().
module round_wall(o, r, a, z) translate([o[0] + r * cos(a), o[1] + r * sin(a), z]) rotate(a + 90) children();

part("round-tower") {
  openings() {
    material(WALL) translate([ROUND[0], ROUND[1], -0.5]) cylinder(r = ROUND_R, h = 14.7, $fn = 40);
    round_wall(ROUND, ROUND_R - 0.04, -58, 11.15) sash_window(0.95, 1.4, panes = [2, 2], kind = "segmental", rise = 0.16, depth = 0.2, sides = WALL, sill = WALL);
    round_wall(ROUND, ROUND_R - 0.04, 150, 11.15) sash_window(0.95, 1.4, panes = [2, 2], kind = "segmental", rise = 0.16, depth = 0.2, sides = WALL, sill = WALL);
  }
  translate([ROUND[0], ROUND[1], 0]) material(WALL) { hoop(ROUND_R, 10.6, 0.1, 0.16); hoop(ROUND_R, 13.95, 0.16, 0.16); hoop(ROUND_R, 14.1, 0.08, 0.2); }
  for (a = [-58, 150]) round_wall(ROUND, ROUND_R - 0.02, a, 12.7) material(WALL) { box([-0.75, -0.12, 0], [0.75, 0.1, 0.1]); for (x = [-0.75, 0.68]) box([x, -0.1, -0.35], [x + 0.07, 0.1, 0]); }
  for (i = [0 : 47]) let (a = i * 7.5) translate([ROUND[0] + ROUND_R * cos(a), ROUND[1] + ROUND_R * sin(a), 13.95]) rotate(a + 90) material(WALL) slab(0.03, 0.1) polygon([[-0.24, 0], [0.24, 0], [0, -0.32]]);
  parapet(ring(ROUND, ROUND_R), 15.05, 15.6, 14.1, closed = true, merlon = 0.78, gap = 0.5, thick = 0.4);
  material("lead") translate([ROUND[0], ROUND[1], 14.15]) cylinder(r = ROUND_R - 0.35, h = 0.16, $fn = 40);
  // the chimneys at the back: L for their place and height
  stack(-21.1, 1.35, [2.4, 0.8], 13.8, 16.1, 17.65, [for (i = [0 : 4]) [-0.9 + i * 0.45, 0, "plain"]], radius = 0.15);
  // the flagpole
  material("white-paint") translate([FLAG[0], FLAG[1], 14.2]) cylinder(r = 0.05, h = 7.2, $fn = 8);
  material("red-paint") translate([FLAG[0], FLAG[1], 20.1]) rotate(-35) box([0, -0.01, 0], [0.9, 0.01, 0.9]);
}
FLAG = [-23.0, -4.2];

part("beauclerk-tower") {
  openings() {
    material(WALL) translate([STAIR[0], STAIR[1], -0.5]) cylinder(r = STAIR_R, h = 17.0, $fn = 32);
    for (w = [[-73, 11.5, 0.42, 0.9], [100, 7.85, 0.5, 1.3]]) round_wall(STAIR, STAIR_R - 0.02, w[0], w[1]) mullioned_window(w[2], w[3], lights = 1, head = "pointed", stone = "white-paint", glass = "leaded-panes", depth = 0.15, bar = 0.06, hood = true, sides = WALL);
    round_wall(STAIR, STAIR_R - 0.03, 84, 3.8) sash_window(0.95, 1.75, panes = [4, 2], sides = WALL, frame = "white-paint");
  }
  translate([STAIR[0], STAIR[1], 0]) {
    material(WALL) { hoop(STAIR_R, 7.0, 0.07, 0.14); hoop(STAIR_R, 10.6, 0.07, 0.14); hoop(STAIR_R, 14.1, 0.08, 0.15); hoop(STAIR_R, 16.15, 0.08, 0.15); hoop(STAIR_R, 16.35, 0.18, 0.18); }
    material("dark-slate") turned([[0, 16.45], [2.08, 16.45], [1.88, 16.85], [1.52, 17.8], [1.05, 19.3], [0.55, 21], [0.1, 22.7], [0, 22.75]], sides = 32);
    material("gold-paint") { translate([0, 0, 22.6]) cylinder(r = 0.035, h = 2.5, $fn = 6); for (z = [23.5, 24.2]) { translate([0, 0, z]) rotate([90, 0, 30]) cylinder(r = 0.025, h = 0.8, center = true, $fn = 6); translate([0, 0, z]) rotate([90, 0, 120]) cylinder(r = 0.025, h = 0.8, center = true, $fn = 6); } translate([0, 0, 23.1]) sphere(0.1, $fn = 8); }
  }
}

// ---- The low range that joins the Round Tower to the Waldegrave wing ----

LINK = [[-29.3, -11.3], [-18.3, -11.95], [-18.25, -8.2], [-17.0, -7.75], [-15.85, -6.8], [-15.05, -5.5], [-15.05, -1], [-20, -1], [-23.2, -5.7], [-29.2, -5.3]];  // OSM

part("link") {
  openings() {
    material(WALL) translate([0, 0, -0.5]) linear_extrude(7.9) polygon(LINK);
    for (f = [[1, 2.35], [2, 0.66], [4, 0.76]], z = [[0.75, 1.6], [3.85, 2.15]])
      stand(LINK[f[0]], LINK[f[0] + 1]) translate([f[1], 0, z[0]]) sash_window(f[0] == 1 ? 0.95 : 0.85, z[1], panes = [3, 2], sides = WALL, frame = "white-paint");
  }
  for (i = [1 : 4]) let (long = norm(LINK[i + 1] - LINK[i])) stand(LINK[i], LINK[i + 1]) { band(0, long, STRING - 0.1); band(0, long, 7.5, 0.1, 0.14); translate([0, 0, 0]) band(0, long, 6.75, 0.05, 0.08); }
  parapet([for (i = [1 : 5]) LINK[i]], 8.35, 8.92, 7.3, merlon = 0.72, gap = 0.5);
  parapet([LINK[9], LINK[0]], 8.2, 8.6, 7.3);
  parapet([LINK[8], LINK[9]], 8.2, 8.6, 7.3);
  material("lead") translate([0, 0, 7.38]) linear_extrude(0.1) offset(delta = -0.1) polygon(LINK);
  house([-26.5, -11.5], [-19.7, -7.0], 8.1, 9.5, walls = WALL, roof = "slate", hip = 1.6, base = 7.2, overhang = 0.05);
  stack(-26.5, -9.3, [0.9, 1.5], 7.3, 11.5, 13.4, [[0, -0.45, "plain"], [0, 0, "plain"], [0, 0.45, "plain"]], stone = "buff-sandstone");
}

// The iron stair from the first floor to the garden: L for its slope, P for its pattern.
part("iron-stair") {
  TOP = 2.72; X0 = -18.3; X1 = -16.4; X2 = -11.9; Y0 = -11.15; Y1 = -9.55; N = 15;
  material("black-iron") {
    box([X0, Y0, TOP - 0.08], [X1, Y1, TOP]);
    for (i = [1 : N]) let (d = (X2 - X1) / N, x = X1 + (i - 1) * d, z = TOP - i * TOP / (N + 1)) box([x, Y0, z - 0.04], [x + d + 0.03, Y1, z]);
    for (y = [Y0, Y1]) { bar([X1, y, TOP - 0.1], [X2, y, 0.05], 0.1); for (x = [X0 + 0.9, X1, -14.6]) let (z = x <= X1 ? TOP : TOP * (X2 - x) / (X2 - X1)) box([x - 0.04, y - 0.04, -0.3], [x + 0.04, y + 0.04, z]);
      for (x = [X0 + 0.9, X1], k = [-1, 1]) bar([x, y, TOP - 0.75], [x + k * 0.5, y, TOP - 0.08], 0.05); }
  }
  for (y = [Y0, Y1]) railings([[X0, y, TOP], [X1, y, TOP], [X2, y, 0.1]], height = 1.0, gap = 0.5, heads = "none");
}
