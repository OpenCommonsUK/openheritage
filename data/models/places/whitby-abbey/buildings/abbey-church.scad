use <openheritage-1.scad>

// The ruins of Whitby Abbey's church. x is east and y is north, from E 490300, N 511220 on the national grid, and z is
// from 56 m above the sea. Plans and tops of walls are from the laser surveys of 2016 and 2020, and the aerial photograph of
// 2012. Heights of the openings are read from photographs, between the ground and a top that was measured.

STONE = "stained-rubble";
DARK = "brown-sandstone";  // the redder blocks in the arches and piers
PALE = "weathered-stone";
FOOT = -1.6;        // below the lowest ground, which is about -0.3 at the west end
CAPITAL = 5.0;      // where the arches of the arcades begin
STRING_1 = 9.3;     // the moulding under the triforium
STRING_2 = 13.7;    // the moulding under the clerestory
TOP = 18.4;         // top of the choir's walls: 74.4 m above the sea
THICK = 1.6;        // of the choir's walls
AISLE = 10;         // top of the choir's north aisle: 66 m above the sea

// The bays of the choir, by the middle of each pier along x
PIERS = [12.9, 17.4, 22.4, 27.3, 32.3, 37.2, 42.2, 47.6];

$fn = 6;             // steps in the curve of an arch

function lerp(a, b, t) = a + (b - a) * t;

// A wall in three layers, so that openings can be stepped: `front` on the right as you walk from p to q, then the middle,
// then `back`. Children cut the middle, the front and the back, each as [distance along, height].
// The survey gives the height of a top at a few places. Between them it is broken by up to `rough` metres, which is made up.
function broken(tops, rough) = [for (i = [0 : len(tops) - 1]) each i == len(tops) - 1 ? [tops[i]] : let (
  a = tops[i], b = tops[i + 1], n = max(1, round((b[0] - a[0]) / 1.5)), r = rands(-rough, rough, n * 2, round(a[0] * 7 + a[1] * 13)))
  [for (k = [0 : n - 1]) each k == 0 ? [a] : [[lerp(a[0], b[0], (k - 0.04) / n), lerp(a[1], b[1], k / n) + r[k * 2 - 2]], [lerp(a[0], b[0], k / n), lerp(a[1], b[1], k / n) + r[k * 2]]]]];

module layered(p, q, thick, rough_tops, step = 0.4, base = FOOT, rough = 0.24) {
  long = norm(q - p);
  tops = broken(rough_tops, rough);
  module piece(a, b) translate([0, b, 0]) rotate([90, 0, 0]) linear_extrude(b - a) difference() {
    polygon(concat([[0, base], [long, base]], [for (i = [len(tops) - 1 : -1 : 0]) tops[i]]));
    children();
  }
  material(STONE) stand(p, q) {
    piece(step - 0.01, thick - step + 0.01) children(0);
    piece(0, step) children(1);
    piece(thick - step, thick) children(2);
  }
}

module at(x, z = 0) translate([x, z]) children();

// Clustered shafts: a core with eight round shafts, a base and a capital
module cluster(at, from, to, r = 0.72, capital = true, base = true) {
  // the courses differ in colour, as photographs show. Which one is where is made up
  high = 0.95; count = max(1, round((to - from - 1.1) / high)); pick = rands(0, 3, count + 1, round(abs(at[0] * 11 + at[1] * 5)));
  for (i = [0 : count - 1]) if (to - from > 2.5 && pick[i] > (r > 0.9 ? 2.2 : 1.3)) material(pick[i] > 2.2 ? DARK : PALE) translate([at[0], at[1], from + 0.65 + i * (to - from - 1.05) / count]) {
    cylinder(r = r * 0.88, h = high * 0.95, $fn = 8);
    for (a = [0 : 45 : 315]) rotate(a) translate([r * 0.8, 0, 0]) cylinder(r = r * 0.29, h = high * 0.95, $fn = 6);
  }
  material(STONE) translate([at[0], at[1], 0]) {
  translate([0, 0, from]) cylinder(r = r * 0.86, h = to - from, $fn = 8);
  for (a = [0 : 45 : 315]) rotate(a) translate([r * 0.8, 0, from]) cylinder(r = r * 0.27, h = to - from, $fn = 6);
  if (base) {
    translate([0, 0, from]) cylinder(r = r * 1.4, h = FOOT < from ? 0.35 : 2.2, $fn = 8);
    translate([0, 0, FOOT]) cylinder(r = r * 1.4, h = from - FOOT + 0.35, $fn = 8);
    translate([0, 0, from + 0.35]) cylinder(r1 = r * 1.3, r2 = r * 1.02, h = 0.25, $fn = 10);
  }
  if (capital) translate([0, 0, to - 0.35]) cylinder(r1 = r * 1.0, r2 = r * 1.35, h = 0.35, $fn = 10);
  }
}

// The moulded edge of an arch on the front of a wall: rolls round the head, and a shaft on each side with a capital
module moulding(p, q, x, z, kind, wide, high, rise, shafts = true, back = 0) stand(p, q) translate([x, back, z]) let ($fn = 6) {
  spring = high - rise;
  for (o = shafts || kind == "pointed" && wide > 4 ? [[0.02, 0.16, 0.13, STONE], [-0.17, 0.02, -0.12, DARK]] : [[0.02, 0.16, 0.13, STONE]]) material(o[3]) rotate([90, 0, 0]) translate([0, 0, min(o[2], 0) - 0.12]) linear_extrude(abs(o[2]) + 0.12)
    difference() {
      translate([0, spring]) intersection() { translate([0, -spring]) arch(kind, wide + 2 * o[1], high + o[1] * 1.3, rise + o[1] * 1.3); translate([-wide, 0]) square([2 * wide, high]); }
      arch(kind, wide + 2 * o[0], high + o[0] * 1.3, rise + o[0] * 1.3);
    }
  if (shafts) for (s = [-1, 1]) translate([s * (wide / 2 - 0.12), 0.12, 0]) {
    material(DARK) cylinder(r = 0.085, h = spring, $fn = 6);
    material(STONE) { translate([0, 0, spring - 0.14]) cylinder(r1 = 0.09, r2 = 0.17, h = 0.18, $fn = 6); cylinder(r1 = 0.16, r2 = 0.1, h = 0.15, $fn = 6); }
  }
}

// A moulding along a wall, on its front
module string(p, q, z, from, to, out = 0.14, high = 0.22) material(STONE) stand(p, q)
  translate([from, -out, z - high / 2]) cube([to - from, out + 0.1, high]);

// A flat buttress with a little gable, on the front
module strip(p, q, x, from, to, wide = 0.95, out = 0.4, gable = 0.9) material(STONE) stand(p, q) translate([x, 0.05, 0]) {
  translate([-wide / 2, -out, from]) cube([wide, out, to - from]);
  if (gable > 0) translate([0, 0, to]) rotate([90, 0, 0]) linear_extrude(out)
    polygon([[-wide / 2, -0.01], [wide / 2, -0.01], [0, gable]]);
}

// The openings of one bay, in the middle, the front and the back of the wall
module arcade_hole(w = 3.5) let ($fn = 6) { at(0, FOOT - 1) square([w, 2 * (CAPITAL - FOOT + 1)], center = true); translate([-w / 2, FOOT - 1]) square([w, CAPITAL - FOOT + 1]); at(0, CAPITAL - 0.1) arch("pointed", w, w * 0.94 + 0.1, w * 0.94); }
module gallery_hole(whole = true) {
  if (whole) for (s = [-1, 1]) at(s * 0.86, STRING_1 + 0.35) arch("pointed", 1.3, 2.75, 1.05);
  else at(0, STRING_1 + 0.35) arch("round", 3.1, 3.5);
}
module gallery_frame() at(0, STRING_1 + 0.3) arch("round", 3.5, 3.85);
module clere_hole() at(0, STRING_2 + 0.9) arch("pointed", 0.85, 2.6, 0.75);
module clere_frame() at(0, STRING_2 + 0.55) arch("pointed", 1.7, 3.5, 1.35);
module blind_row() for (x = [-1.75, 1.75]) at(x, STRING_2 + 0.9) arch("pointed", 1.05, 2.7, 0.9);

// ---- The choir, north side: seven bays, still with its clerestory ----
N0 = [13.1, 3.4];
N1 = [49.0, 0.3];
function along(p, q, x) = (x - p[0]) * norm(q - p) / (q[0] - p[0]);
function point(p, q, x) = [x, p[1] + (x - p[0]) * (q[1] - p[1]) / (q[0] - p[0])];
part("choir") {
  layered(N0, N1, THICK, [[0, 15], [3.0, 15.2], [3.3, 18.2], [20, 18.1], [35.98, 18.4]], base = CAPITAL - 0.02) {
    for (i = [0 : 6]) at(along(N0, N1, (PIERS[i] + PIERS[i + 1]) / 2)) {
      arcade_hole(i == 0 ? 2.7 : 3.5); gallery_hole(i > 2 || i == 0); if (i > 0) clere_hole();
    }
    for (i = [0 : 6]) at(along(N0, N1, (PIERS[i] + PIERS[i + 1]) / 2)) {
      arcade_hole(i == 0 ? 3.5 : 4.25); gallery_frame(); if (i > 0) { clere_frame(); blind_row(); }
    }
    for (i = [0 : 6]) at(along(N0, N1, (PIERS[i] + PIERS[i + 1]) / 2)) {
      arcade_hole(i == 0 ? 3.5 : 4.25); gallery_frame(); if (i > 0) clere_frame();
    }
  }
  for (i = [1 : 6]) { x = along(N0, N1, (PIERS[i] + PIERS[i + 1]) / 2);
    moulding(N0, N1, x, CAPITAL, "pointed", 4.25, 4.0, 3.98, false); moulding(N0, N1, x, STRING_1 + 0.3, "round", 3.5, 3.85, 1.75, false); moulding(N0, N1, x, STRING_2 + 0.55, "pointed", 1.7, 3.5, 1.35, false); }
  string(N0, N1, STRING_1, 0, 34);
  string(N0, N1, STRING_2, 0, 34);
  string(N0, N1, TOP - 0.35, 3.4, 34, 0.2, 0.3);
  for (i = [1 : 6]) {
    c = point(N0, N1, PIERS[i]);
    cluster([c[0], c[1] + THICK / 2], 1.2, CAPITAL + 0.05);
    // thin shafts that climb the inner face
    material(STONE) for (d = [-0.17, 0, 0.17]) translate([c[0] + d, c[1] - 0.05, CAPITAL + 1]) cylinder(r = 0.12, h = TOP - CAPITAL - 1.3, $fn = 4);
    // buttresses on the outer face, above the aisle
    translate([0, THICK, 0]) strip(N1 , N0, norm(N1 - N0) - along(N0, N1, PIERS[i]), AISLE - 1, TOP - 0.4);
  }

  // ---- The choir, south side: the four bays at the east end, and two piers alone ----
  S0 = [26.0, -7.85];
  S1 = [48.5, -9.95];
  SOUTH = [27.0, 32.1, 37.2, 42.2, 47.4];
  layered(S0, S1, THICK, [[0, 7.6], [0.2, 13.2], [1.6, 13.6], [2.4, 14.3], [3.5, 14.1], [3.9, 15.8], [4.0, 16.9], [4.3, 18.2], [22.6, 18.4]], base = CAPITAL - 0.02) {
    for (i = [0 : 3]) at(along(S0, S1, (SOUTH[i] + SOUTH[i + 1]) / 2)) { arcade_hole(); gallery_hole(i > 0); if (i > 0) clere_hole(); }
    for (i = [0 : 3]) at(along(S0, S1, (SOUTH[i] + SOUTH[i + 1]) / 2)) { arcade_hole(4.25); gallery_frame(); if (i > 0) clere_frame(); }
    for (i = [0 : 3]) at(along(S0, S1, (SOUTH[i] + SOUTH[i + 1]) / 2)) { arcade_hole(4.25); gallery_frame(); if (i > 0) { clere_frame(); blind_row(); } }
  }
  for (i = [0 : 3]) { x = along(S0, S1, (SOUTH[i] + SOUTH[i + 1]) / 2);
    moulding(S0, S1, x, CAPITAL, "pointed", 4.25, 4.0, 3.98, false); moulding(S0, S1, x, STRING_1 + 0.3, "round", 3.5, 3.85, 1.75, false); if (i > 0) moulding(S0, S1, x, STRING_2 + 0.55, "pointed", 1.7, 3.5, 1.35, false); }
  string(S0, S1, STRING_1, 0.2, 21);
  string(S0, S1, STRING_2, 0.4, 21);
  string(S0, S1, TOP - 0.35, 4.4, 21, 0.2, 0.3);
  for (i = [0 : 3]) {
    c = point(S0, S1, SOUTH[i]);
    cluster([c[0], c[1] + THICK / 2], 1.2, CAPITAL + 0.05);
    strip(S0, S1, along(S0, S1, SOUTH[i]), CAPITAL + 2, i == 0 ? 13.4 : TOP - 0.4, gable = i == 0 ? 0 : 0.7);
  }
  // the outer face of the south wall once had an aisle against it: a stump of its vault is left at the east end
  cluster([17.3, -6.4], 1.2, 6.1, 0.8);
  cluster([22.0, -6.9], 1.2, 6.5, 0.8);

  // ---- The north aisle, which still has most of its vault ----
  A0 = [17.7, 7.9];
  A1 = [50.4, 5.0];
  layered(A0, A1, 1.5, [[0, 9.7], [7.5, 10], [8.6, 9.2], [16.5, 9.3], [17.5, 10.1], [32.83, 10.2]]) {
    for (i = [1 : 6]) at(along(A0, A1, (PIERS[i] + PIERS[i + 1]) / 2), 3.7) arch("pointed", i == 1 ? 1.5 : 1.05, 4.6, 1.2);
    for (i = [1 : 6]) at(along(A0, A1, (PIERS[i] + PIERS[i + 1]) / 2), 3.3) arch("pointed", 2.1, 5.4, 1.75);
    for (i = [1 : 6]) at(along(A0, A1, (PIERS[i] + PIERS[i + 1]) / 2), 3.4) arch("pointed", 2.0, 5.3, 1.7);
  }
  for (i = [1 : 6]) {
    c = point(A0, A1, PIERS[i] + 0.3);
    material(STONE) stand([c[0] + 1, c[1] + 1.45], [c[0] - 1, c[1] + 1.45]) translate([1, 0, 0]) buttress(1.45, [[1.3, 3.0], [1.05, 8.9]], base = FOOT);
    // the arch across the aisle
    if (i > 1) material(STONE) stand([c[0] - 0.3, point(N0, N1, PIERS[i])[1] + THICK - 0.2], [c[0] - 0.3, c[1] + 0.2])
      translate([0, 0.35, 0]) rotate([90, 0, 0]) linear_extrude(0.7) difference() {
        long = c[1] - point(N0, N1, PIERS[i])[1] - THICK + 0.4;
        translate([0, CAPITAL - 0.4]) square([long, 9.6 - CAPITAL + 0.4]);
        at(long / 2, CAPITAL - 0.6) arch("pointed", long - 0.5, 4.2, 3.2);
      }
  }
  for (i = [1 : 6]) moulding(A1, A0, norm(A1 - A0) - along(A0, A1, (PIERS[i] + PIERS[i + 1]) / 2), 3.4, "pointed", 2.0, 5.3, 1.7);
  material("rubble") for (x = [[17.9, 26.6], [34.6, 49.5]]) translate([0, 0, 9.35]) linear_extrude(0.5)
    polygon([[x[0], point(N0, N1, x[0])[1] + THICK - 0.1], [x[1], point(N0, N1, x[1])[1] + THICK - 0.1],
      [x[1], point(A0, A1, x[1])[1] + 0.2], [x[0], point(A0, A1, x[0])[1] + 0.2]]);
}

// A square buttress turret that turns into an octagon with a stone spire
module turret(at, foot, shoulder, eaves, tip, wide = 2.15, r = 1.05) material(STONE) translate([at[0], at[1], 0]) rotate(-4.9) {
  translate([-wide / 2, -wide / 2, FOOT]) cube([wide, wide, shoulder - FOOT]);
  translate([0, 0, FOOT]) linear_extrude(foot + 0.5 - FOOT, scale = wide / (wide + 0.7)) square(wide + 0.7, center = true);
  for (a = [0 : 90 : 270]) rotate(a) translate([0, -wide / 2 + 0.3, shoulder - 0.05]) rotate([90, 0, 0]) linear_extrude(0.32) polygon([[-wide / 2, 0], [wide / 2, 0], [0, 1.5]]);
  rotate(22.5) translate([0, 0, shoulder - 0.1]) cylinder(r = r, h = eaves - shoulder + 0.1, $fn = 8);
  for (a = [0 : 45 : 315]) rotate(a + 22.5) translate([r, 0, shoulder + 0.5]) cylinder(r = 0.1, h = eaves - shoulder - 0.5, $fn = 6);
  rotate(22.5) translate([0, 0, eaves - 0.2]) cylinder(r = r * 1.2, h = 0.3, $fn = 8);
  rotate(22.5) translate([0, 0, eaves + 0.09]) cylinder(r1 = r * 1.12, r2 = 0.16, h = tip - eaves - 0.09, $fn = 8);
}

// ---- The east front ----
module corner(y) material(STONE) translate([0, y, 0]) {
  for (b = [[1.75, 2.9, 2.6], [1.3, 2.45, 10.6], [1.0, 2.2, 19.3]]) translate([48.4, -b[1] / 2, FOOT]) cube([1.0 + b[0], b[1], b[2] - FOOT]);
  for (k = [-1, 1]) translate([50.4, k * 1.1, 2.6]) cylinder(r = 0.16, h = 16.6, $fn = 6);
}
part("east-front") {
  E0 = [49.2, -9.6];   // outside is east, so it is walked from south to north
  E1 = [49.95, 2.0];
  E2 = [50.6, 7.1];
  MID = 5.85;           // between the turrets
  layered(E0, E1, 1.7, [[0, 20.8], [1.4, 20.8], [MID, 26.3], [MID + 4.4, 20.8], [11.63, 20.8]], 0.7) {
    at(MID) {
      for (k = [-1, 1]) { at(k * 3.1, 4.0) arch("pointed", 0.85, 4.8, 0.8); at(k * 3.1, 11.3) arch("pointed", 0.9, 6.7, 0.85); at(k * 1.8, 20.35) arch("pointed", 1.0, 2.2, 0.85); }
      at(0, 4.0) arch("pointed", 1.3, 5.2, 1.1); at(0, 11.3) arch("pointed", 1.35, 7.1, 1.15); at(0, 20.35) arch("pointed", 0.9, 3.3, 0.8);
    }
    at(MID) {
      for (k = [-1, 1]) { at(k * 3.1, 3.8) arch("pointed", 1.9, 5.6, 1.6); at(k * 3.1, 11.1) arch("pointed", 1.9, 7.5, 1.6); at(k * 1.8, 20.3) arch("pointed", 1.45, 2.55, 1.15); }
      at(0, 3.8) arch("pointed", 2.3, 6.1, 1.9); at(0, 11.1) arch("pointed", 2.3, 8.1, 1.9); at(0, 20.3) arch("pointed", 1.5, 3.7, 1.2);
    }
    at(MID) {
      for (k = [-1, 1]) { at(k * 3.1, 3.8) arch("pointed", 1.9, 5.6, 1.6); at(k * 3.1, 11.1) arch("pointed", 1.9, 7.5, 1.6); at(k * 1.8, 20.3) arch("pointed", 1.45, 2.5, 1.15); }
      at(0, 3.8) arch("pointed", 2.3, 6.1, 1.9); at(0, 11.1) arch("pointed", 2.3, 8.1, 1.9); at(0, 20.3) arch("pointed", 1.4, 3.6, 1.1);
    }
  }
  for (k = [-1, 1]) { moulding(E0, E1, MID + k * 3.1, 3.8, "pointed", 1.9, 5.6, 1.6); moulding(E0, E1, MID + k * 3.1, 11.1, "pointed", 1.9, 7.5, 1.6); moulding(E0, E1, MID + k * 1.8, 20.3, "pointed", 1.45, 2.55, 1.15, false); }
  moulding(E0, E1, MID, 3.8, "pointed", 2.3, 6.1, 1.9); moulding(E0, E1, MID, 11.1, "pointed", 2.3, 8.1, 1.9); moulding(E0, E1, MID, 20.3, "pointed", 1.5, 3.7, 1.2, false);
  moulding([50.1, 2.0], E2, 2.7, 3.6, "pointed", 1.7, 5.2, 1.5);
  string(E0, E1, 3.5, 0.5, 11.2);
  string(E0, E1, 10.6, 0.5, 11.2);
  string(E0, E1, 20.05, 0.5, 11.2);
  material("black-iron") stand(E0, E1) translate([MID - 0.75, 0.8, 14.9]) cube([1.5, 0.12, 0.12]);
  corner(-9.1); corner(1.35);
  turret([48.35, -9.1], 1.5, 19.4, 22.6, 24.4);
  turret([49.2, 1.35], 1.5, 19.4, 23.0, 25.3);
  // the end of the north aisle
  layered([50.1, 2.0], E2, 1.5, [[0, 14.6], [0.8, 13.7], [1.6, 11.6], [2.5, 11.9], [3.6, 10.6], [5.11, 10.4]]) {
    union() { at(2.7, 3.9) arch("pointed", 0.95, 4.5, 1); at(2.3, 9.5) arch("pointed", 0.6, 1.4, 0.5); }
    at(2.7, 3.6) arch("pointed", 1.7, 5.2, 1.5);
    at(2.7, 3.6) arch("pointed", 1.7, 5.2, 1.5);
  }
  material(STONE) {
    stand([50.5, 5.2], [50.6, 6.8]) translate([0.9, 0, 0]) buttress(1.5, [[1.0, 3.2], [0.7, 9.4]], base = FOOT);
    stand([50.5, 6.9], [48.5, 7.0]) translate([1, 0, 0]) buttress(1.5, [[1.0, 3.2], [0.7, 9.4]], base = FOOT);
    // the stump of the south aisle's end wall
    ruined_wall([49.2, -11.4], [49.3, -9.6], 1.5, [[0, 2], [0.2, 8.6], [0.9, 9.4], [1.1, 13.2], [2, 15.2]], base = FOOT);
  }
}

// ---- The north transept ----
part("north-transept") {
  T0 = [15.3, 21.45];   // outside is north, so it is walked from east to west
  T1 = [3.4, 22.45];
  MID = 5.9;
  layered(T0, T1, 1.7, [[0, 20.9], [1.6, 20.9], [MID, 26.1], [MID + 4.3, 20.9], [11.94, 20.9]], 0.5) {
    at(MID) {
      for (k = [-1, 1]) { at(k * 2.9, 3.6) arch("pointed", 0.95, 4.5, 0.9); at(k * 2.9, 10.4) arch("pointed", 0.95, 5.8, 0.9); at(k * 1.75, 17.9) arch("pointed", 1.0, 2.6, 0.8); }
      at(0, 3.6) arch("pointed", 1.25, 4.7, 1.1); at(0, 10.4) arch("pointed", 1.25, 6.0, 1.1); at(0, 17.9) arch("pointed", 1.2, 3.0, 1.0);
      at(0, 22.35) arch("circle", 2.3, 2.3);
    }
    at(MID) {
      for (k = [-1, 1]) { at(k * 2.9, 3.3) arch("pointed", 1.85, 5.3, 1.6); at(k * 2.9, 10.1) arch("pointed", 1.85, 6.6, 1.6); at(k * 1.75, 17.8) arch("pointed", 1.4, 2.95, 1.1); }
      at(0, 3.3) arch("pointed", 2.2, 5.6, 1.8); at(0, 10.1) arch("pointed", 2.2, 6.8, 1.8); at(0, 17.8) arch("pointed", 1.6, 3.4, 1.3);
      at(0, 22.15) arch("circle", 2.7, 2.7);
    }
    at(MID) {
      for (k = [-1, 1]) { at(k * 2.9, 3.3) arch("pointed", 1.85, 5.3, 1.6); at(k * 2.9, 10.1) arch("pointed", 1.85, 6.6, 1.6); at(k * 1.75, 17.8) arch("pointed", 1.4, 2.95, 1.1); }
      at(0, 3.3) arch("pointed", 2.2, 5.6, 1.8); at(0, 10.1) arch("pointed", 2.2, 6.8, 1.8); at(0, 17.8) arch("pointed", 1.6, 3.4, 1.3);
      at(0, 22.15) arch("circle", 2.7, 2.7);
    }
  }
  // the spokes of the round window
  material(STONE) stand(T0, T1) translate([MID, 1.0, 23.5]) rotate([90, 0, 0]) {
    linear_extrude(0.22) { for (a = [0 : 45 : 135]) rotate(a) square([2.4, 0.12], center = true); difference() { circle(r = 0.32, $fn = 16); circle(r = 0.18, $fn = 16); } 
      for (a = [22.5 : 45 : 360]) rotate(a) translate([0.95, 0]) difference() { circle(r = 0.36, $fn = 12); circle(r = 0.26, $fn = 12); } }
  }
  for (k = [-1, 1]) { moulding(T0, T1, MID + k * 2.9, 3.3, "pointed", 1.85, 5.3, 1.6); moulding(T0, T1, MID + k * 2.9, 10.1, "pointed", 1.85, 6.6, 1.6); }
  moulding(T0, T1, MID, 3.3, "pointed", 2.2, 5.6, 1.8); moulding(T0, T1, MID, 10.1, "pointed", 2.2, 6.8, 1.8);
  string(T0, T1, 3.1, 0.5, 11.4);
  string(T0, T1, 9.6, 0.5, 11.4);
  string(T0, T1, 17.4, 0.5, 11.4);
  turret([14.3, 20.75], 0.6, 19.6, 21.6, 25.8, 2.1, 0.95);
  turret([4.4, 21.55], 0.5, 19.6, 21.6, 26.6, 2.1, 0.95);
  // the end of its east aisle, stepping down
  layered([20.6, 21.0], [15.4, 21.45], 1.5, [[0, 8.6], [0.9, 8.8], [1.1, 10.9], [2.4, 11.3], [3.6, 11.7], [4.4, 13.4], [5.2, 14.6]]) {
    union() { at(3.1, 3.5) arch("pointed", 0.95, 4.6, 0.9); at(3.5, 9.3) arch("pointed", 0.6, 1.7, 0.5); }
    at(3.1, 3.2) arch("pointed", 1.8, 5.3, 1.6);
    at(3.1, 3.2) arch("pointed", 1.8, 5.3, 1.6);
  }

  // the west wall, with two broken shafts of the clerestory standing up from it
  V0 = [3.3, 21.2];     // outside is west
  V1 = [2.5, 8.6];
  layered(V0, V1, 1.6, [[0, 17.6], [1.4, 17.4], [1.8, 13.8], [2.5, 10.6], [5.2, 10.4], [5.4, 17.8], [6.9, 17.7], [7.1, 10.3], [9.9, 10.3], [10.2, 15.6], [11.4, 16.4], [12.82, 15.8]]) {
    for (x = [3.6, 8.5]) at(x, 3.7) arch("pointed", 1.0, 4.4, 0.9);
    for (x = [3.6, 8.5]) at(x, 3.4) arch("pointed", 1.8, 5.1, 1.5);
    for (x = [3.6, 8.5]) at(x, 3.4) arch("pointed", 1.8, 5.1, 1.5);
  }
  strip(V0, V1, 6.1, FOOT, 14.5, 1.3, 1.0, 0.8);

  // the east side: three open arches with the gallery above, and broken shafts of the clerestory
  D0 = [14.3, 5.3];     // the front is east, towards the aisle
  D1 = [14.95, 20.2];
  Y = [2.35, 7.35, 12.5];
  layered(D0, D1, 1.6, [[0, 14.9], [2.2, 14.8], [3.4, 14.8], [3.6, 18.2], [6.0, 18.3], [6.2, 14.8], [8.9, 14.8], [9.1, 18.2], [10.7, 18.0], [11.0, 14.8], [14.2, 14.7], [15.1, 17]], base = CAPITAL - 0.02) {
    for (y = Y) at(y) { arcade_hole(y == Y[0] ? 2.9 : 3.3); gallery_hole(false); }
    for (y = Y) at(y) { arcade_hole(3.9); gallery_frame(); }
    for (y = Y) at(y) { arcade_hole(3.9); gallery_frame(); }
  }
  for (y = [10.15, 15.2]) cluster([13.9, y], 0.6, CAPITAL + 0.05);
  string(D1, D0, 9.3, 0, 0.1);
  // the outer wall of that aisle
  layered([18.9, 9.0], [19.75, 20.4], 1.4, [[0, 9.8], [5, 9.3], [7.0, 9.1], [7.4, 5.4], [8.8, 4.9], [9.3, 8.7], [10.5, 9.2], [11.64, 11.2]]) {
    at(2.6, 3.5) arch("pointed", 1.9, 4.9, 1.6);
    at(2.6, 3.2) arch("pointed", 2.6, 5.6, 2.1);
    at(2.6, 3.2) arch("pointed", 2.6, 5.6, 2.1);
  }
  strip([18.9, 9.0], [19.75, 20.4], 5.6, FOOT, 8.0, 1.3, 1.1, 0.5);
}

// ---- The crossing: one great pier still tall, the others stumps ----
module stump(at, high, r = 1.55) material(STONE) translate([at[0], at[1], 0]) {
  translate([0, 0, FOOT]) rotate(40) cube([r * 2, r * 2, 2 * (1.3 - FOOT)], center = true);
  for (a = [0 : 45 : 315]) rotate(a) translate([r * 0.74, 0, 0]) cylinder(r = r * 0.27, h = high - (a % 90) / 120, $fn = 6);
  cylinder(r = r * 0.8, h = high - 0.2, $fn = 8);
}
part("crossing") {
  cluster([13.2, 5.0], 0.5, 15, 1.35, capital = false);
  material(STONE) translate([12.2, 3.4, 8]) cube([2.4, 3.0, 6.7]);
  cluster([3.1, 9.2], 0.4, 14.5, 1.0, capital = false);
  stump([3.0, 5.4], 3.0);
  stump([2.2, -4.5], 2.8);
  stump([12.1, -5.4], 2.9);
  cluster([11.4, -15.6], -0.2, 5.8, 0.75);   // a pier of the south transept that stands alone
}

// ---- The nave ----
L = 40.75;                       // length of its north wall
function d(west) = L - west;     // from the west end, as the survey was read
module window(w, x, z, h) at(d(x), z) arch("pointed", w, h, w * 0.75);
part("nave") {
  // the north aisle's wall: a doorway, two windows with tracery, and three lancets
  B0 = [2.6, 10.75];     // outside is north, so it is walked from east to west
  B1 = [-37.6, 17.45];
  layered(B0, B1, 1.35, [[0, 9.6], [d(24), 9.85], [d(17.2), 9.6], [d(15.6), 8.6], [d(14.9), 6.8], [d(14.2), 4.9], [d(13.2), 4.2], [d(12.0), 3.4], [d(11.3), 2.6], [d(11.1), 0.8], [d(7), 0.8], [d(6.6), 3.0], [d(5.6), 4.2], [d(4.2), 4.1], [d(3.6), 2.2], [L, 2.2]]) {
    union() { for (x = [19.4, 24.5]) window(3.7, x, 3.1, 5.9); for (x = [29.6, 34.3, 38.6]) window(1.1, x, 4.4, 4.4); at(d(12.9), FOOT) arch("round", 1.9, 2.9 - FOOT); }
    union() { for (x = [19.4, 24.5]) window(4.1, x, 2.9, 6.35); for (x = [29.6, 34.3, 38.6]) window(1.7, x, 4.1, 5.1); at(d(12.9), FOOT) arch("round", 2.2, 3.1 - FOOT); }
    union() { for (x = [19.4, 24.5]) window(4.1, x, 2.9, 6.35); for (x = [29.6, 34.3, 38.6]) window(1.7, x, 4.1, 5.1); at(d(12.9), FOOT) arch("round", 2.2, 3.1 - FOOT); }
  }
  // tracery: three lights, with curves that part and cross above them
  for (x = [19.4, 24.5]) material(STONE) stand(B0, B1) translate([d(x), 0.8, 3.1]) rotate([90, 0, 0]) linear_extrude(0.22) intersection() {
    scale([1.2, 1.09]) arch("pointed", 3.1, 5.5, 2.3);
    scale([1.2, 1.09]) union() {
      for (m = [-0.52, 0.52]) translate([m - 0.07, 0]) square([0.14, 3.5]);
      for (m = [-1.02, 0, 1.02]) translate([m, 2.5]) difference() { arch("pointed", 1.12, 1.15, 0.75); translate([0, -0.1]) arch("pointed", 0.86, 1.05, 0.65); }
      for (m = [-0.52, 0.52]) translate([m, 3.85]) difference() { circle(r = 0.55, $fn = 12); circle(r = 0.42, $fn = 12); }
      translate([0, 4.75]) difference() { circle(r = 0.5, $fn = 12); circle(r = 0.37, $fn = 12); }
    }
  }
  for (x = [16.6, 22.0, 27.1, 32.0, 36.5]) strip(B0, B1, d(x), FOOT, x < 28 ? 6.2 : 7.4, 1.1, 0.9, 0.7);
  // the stumps of the piers between nave and aisles
  NORTH = [[-32.6, 11.1, 0.9], [-27.4, 10.3, 0.8], [-22.3, 9.5, 0.7], [-17.2, 9.2, 5.2], [-12, 8.1, 1.0], [-6.9, 7.4, 1.0], [-1.8, 6.6, 1.1]];
  SOUTH_ROW = [[-33.8, 1.5, 1.3], [-28.6, 0.7, 1.0], [-23.5, -0.1, 1.9], [-18.3, -1.0, 1.4], [-13, -1.8, 1.3], [-7.9, -2.7, 1.8], [-2.9, -3.3, 1.2]];
  for (p = concat(NORTH, SOUTH_ROW)) if (p[2] > 4) cluster([p[0], p[1]], -0.3, p[2], 0.68); else material(STONE) translate([p[0], p[1], 0]) {
    translate([0, 0, FOOT]) cylinder(r = 0.95, h = 0.1 - FOOT, $fn = 8);
    for (a = [0 : 60 : 300]) rotate(a) translate([0.36, 0, 0]) cylinder(r = 0.33, h = p[2] - (a % 120) / 700, $fn = 6);
  }
}

// ---- The west front ----
part("west-front") {
  G0 = [-39.2, 19.7];   // outside is west, so it is walked from north to south
  G1 = [-41.4, -4.5];
  layered(G0, G1, 2.0, [[0, 9.6], [0.6, 10.7], [2.0, 12.1], [3.2, 13.0], [4.4, 13.3], [6.4, 14.3], [8.6, 14.1], [9.8, 13.4], [10.1, 5.6], [15.5, 5.5], [18.2, 5.5], [19.4, 4.6], [20.4, 2.7], [22.0, 2.0], [23.4, 0.5], [24.31, 0.1]], 0.45) {
    union() {
      at(5.5, 3.4) arch("pointed", 2.3, 5.0, 2.0);
      at(5.5, 11.2) for (a = [0 : 90 : 270]) rotate(a) translate([0.42, 0]) circle(r = 0.27, $fn = 12);
      at(12.9, FOOT) arch("pointed", 2.6, 4.6 - FOOT, 2.0);
    }
    union() {
      at(5.5, 3.2) arch("pointed", 2.8, 5.7, 2.4);
      at(5.5, 11.2) circle(r = 0.8, $fn = 16);
      at(12.9, FOOT) arch("pointed", 3.2, 5.0 - FOOT, 2.5);
    }
    union() {
      at(5.5, 3.2) arch("pointed", 2.8, 5.7, 2.4);
      at(5.5, 11.2) circle(r = 0.8, $fn = 16);
      at(12.9, FOOT) arch("pointed", 3.2, 5.0 - FOOT, 2.5);
    }
  }
  // its buttresses. Two are hollow, for stairs, and are broken off
  material(STONE) {
    stand(G0, G1) translate([1.2, 0, 0]) buttress(2.2, [[1.6, 7.5], [0.9, 9.8]], base = FOOT);
    stand(G0, G1) translate([8.7, 0, 0]) buttress(2.3, [[2.4, 4.6], [0.5, 12.6]], base = FOOT);
    stand(G0, G1) translate([17.6, 0, 0]) buttress(2.2, [[2.4, 2.4]], base = FOOT);
    stand([-37.0, 19.2], [-39.2, 19.4]) translate([1, 0, 0]) buttress(1.8, [[1.6, 6.8]], base = FOOT);
  }
}


// ---- Low walls south of the church: the south transept, and the monks' buildings ----
// Where each runs is from OpenStreetMap, and the ground under it, as [x, y, height], is from the laser survey. The first
// number is how high it stands. 0.45 is a guess, for those that the survey can't tell from the grass.
LOW_WALLS = [
  [0.45, [[-26.1, -5.6, -1.5], [-27.0, -21.8, -1.5]]],
  [0.45, [[-29.1, -19.5, -1.7], [-29.0, -16.9, -1.7]]],
  [0.45, [[-36.3, -21.9, -2.2], [-36.0, -18.8, -2.0], [-35.9, -16.0, -1.8], [-35.5, -11.0, -1.8], [-35.5, -9.8, -1.8]]],
  [0.45, [[-36.0, -18.8, -2.6], [-39.7, -18.7, -2.8], [-39.7, -20.1, -2.8], [-40.8, -20.0, -2.8], [-40.8, -18.5, -2.8], [-41.7, -17.6, -2.8], [-42.7, -18.3, -2.8], [-43.5, -15.7, -2.6], [-39.7, -15.8, -2.6], [-35.9, -16.0, -2.0], [-36.0, -18.8, -2.0]]],
  [0.45, [[-35.5, -11.0, -2.4], [-39.6, -10.9, -2.6], [-43.6, -10.9, -2.6], [-43.6, -9.3, -2.5], [-41.5, -9.3, -2.2], [-38.2, -8.6, -1.8], [-36.7, -7.9, -1.8], [-36.7, -9.8, -1.8], [-35.5, -9.8, -1.8], [-35.5, -11.0, -1.8]]],
  [0.45, [[-35.5, -9.8, -1.7], [-33.7, -9.9, -1.7]]],
  [0.45, [[-26.1, -5.6, -1.2], [-31.1, -5.0, -1.1], [-36.0, -4.4, -1.1]]],
  [0.45, [[15.5, -17.3, 1.1], [15.9, -10.0, 1.3], [23.0, -10.6, 1.3], [30.2, -11.3, 1.3]]],
  [0.45, [[29.0, -16.7, 1.7], [29.1, -14.7, 1.7], [28.3, -12.4, 1.6], [30.1, -12.5, 1.4], [30.2, -11.3, 1.4], [46.2, -12.6, 1.7], [46.1, -13.8, 1.9], [42.6, -13.6, 1.9], [42.6, -15.3, 1.8], [41.0, -15.2, 1.8], [41.1, -13.5, 1.8], [39.9, -13.4, 1.9], [40.7, -14.9, 1.8], [39.3, -14.4, 1.8], [38.6, -15.9, 1.8], [37.3, -15.9, 1.8], [37.3, -14.6, 1.8], [37.9, -13.5, 1.8], [36.0, -12.7, 1.7], [31.5, -12.5, 1.6], [31.5, -13.8, 1.7], [30.2, -13.7, 1.7], [30.0, -16.7, 1.8], [29.0, -16.7, 1.8]]],
  [1, [[2.6, -10.6, -0.6], [0.5, -10.5, -0.8], [-0.3, -9.2, -0.5], [2.0, -9.0, 0.5], [2.6, -10.6, 0.5]]],
  [1, [[2.6, -10.6, -0.3], [2.3, -14.2, -0.8], [2.1, -15.8, -0.8], [10.1, -16.5, -0.7], [12.8, -17.1, -0.4], [15.5, -17.3, -0.4]]],
  [0.45, [[0.5, -10.5, -1.0], [0.2, -12.9, -1.0], [0.2, -13.9, -1.0]]],
  [0.71, [[2.1, -15.8, -1.0], [0.0, -15.6, -1.1], [0.2, -13.9, -0.9], [2.3, -14.2, -0.8], [2.1, -15.8, -0.8]]],
  [0.45, [[12.0, -15.0, 0.7], [13.2, -13.9, 0.7], [12.8, -12.2, 0.7], [10.9, -11.7, 0.7], [11.2, -10.6, 0.7], [12.9, -11.0, 0.7], [13.9, -11.9, 0.7], [14.7, -12.8, 0.7], [14.4, -14.0, 0.7], [13.8, -15.2, 0.7], [12.5, -16.1, 0.6], [11.3, -16.4, -0.2], [12.1, -15.5, 0.7], [12.0, -15.0, 0.7]]],
  [0.45, [[10.2, -12.9, 0.7], [10.2, -11.8, 0.7]]],
  [0.45, [[10.0, -19.2, -0.9], [12.3, -19.4, -0.9], [14.7, -19.6, -0.5], [17.1, -19.8, 0.5], [19.5, -20.0, 0.5]]],
  [0.45, [[15.5, -17.3, 0.9], [18.4, -17.5, 1.3], [21.2, -17.7, 1.3]]],
  [0.45, [[10.0, -19.2, -0.9], [2.0, -19.0, -1.0], [1.5, -20.6, -0.8], [1.8, -21.9, -0.7], [9.1, -23.0, -0.7], [9.9, -19.9, -0.6]]],
  [0.45, [[9.7, -22.2, -0.6], [11.3, -22.5, -0.7], [12.6, -21.9, -0.6]]]
];
part("low-walls") material(STONE) for (wall = LOW_WALLS, i = [0 : len(wall[1]) - 2]) {
  a = wall[1][i]; b = wall[1][i + 1];
  p = [a[0], a[1]]; q = [b[0], b[1]]; u = (q - p) / norm(q - p) * 0.2; n = [u[1], -u[0]];
  ruined_wall(p - u + n, q + u + n, 0.42, [[0, a[2] + wall[0]], [norm(q - p) + 0.4, b[2] + wall[0]]], base = min(a[2], b[2]) - 0.6);
}
