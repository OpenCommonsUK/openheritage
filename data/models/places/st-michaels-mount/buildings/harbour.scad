// The two granite piers of the harbour. Zero is grid 151490 30130 at sea level datum, so z is metres above the sea.
// Stations are read from the Environment Agency laser points across each pier. Those of the west pier are smoothed into one curve.
use <openheritage-1.scad>

// each station: [outer face, inner side of the high wall, inner side of the step, inner face, top of wall, walkway]
WEST = [
  [[-75.53,-56.0],[-73.01,-56.0],[-72.12,-56.0],[-67.88,-56.0],6.86,4.03],
  [[-72.63,-45.0],[-70.45,-45.0],[-69.09,-45.0],[-64.54,-45.0],6.78,4.0],
  [[-69.53,-35.0],[-67.53,-35.0],[-65.88,-35.0],[-61.15,-35.0],6.66,3.96],
  [[-66.43,-26.0],[-64.52,-26.0],[-62.72,-26.0],[-57.88,-26.0],6.54,3.93],
  [[-62.73,-16.0],[-60.85,-16.0],[-58.98,-16.0],[-54.04,-16.0],6.4,3.91],
  [[-59.23,-7.0],[-57.33,-7.0],[-55.48,-7.0],[-50.49,-7.0],6.29,3.9],
  [[-55.26,3.0],[-53.28,3.0],[-51.53,3.0],[-46.47,3.0],6.21,3.9],
  [[-51.66,12.0],[-49.59,12.0],[-48.0,12.0],[-42.87,12.0],6.17,3.93],
  [[-47.73,22.0],[-45.55,22.0],[-44.19,22.0],[-38.93,22.0],6.21,3.99],
  [[-44.7,30.0],[-42.43,30.0],[-41.28,30.0],[-35.88,30.0],6.31,4.07],
  [[-41.12,40.0],[-38.75,40.0],[-37.91,40.0],[-32.25,40.0],6.52,4.2],
  [[-38.17,49.0],[-35.73,49.0],[-35.19,49.0],[-29.21,49.0],6.83,4.37],
  [[-35.53,58.0],[-33.06,58.0],[-32.83,58.0],[-26.44,58.0],7.15,4.52],
  [[-33.28,66.0],[-30.8,66.0],[-30.84,66.0],[-24.06,66.0],7.15,4.52]];
EAST = [
  [[62.33,-44.35],[61.98,-44.31],[61.98,-44.31],[55.17,-43.6],0,3.2],
  [[64.33,-33.35],[63.98,-33.31],[63.98,-33.31],[56.97,-32.58],0,3.25],
  [[64.93,-28.35],[64.58,-28.31],[64.58,-28.31],[56.87,-27.51],0,3.4],
  [[65.33,-24.35],[63.39,-24.15],[63.39,-24.15],[56.68,-23.44],5.8,3.5],
  [[66.33,-15.35],[63.99,-15.1],[63.99,-15.1],[57.68,-14.44],5.7,3.6],
  [[66.84,-6.3],[64.9,-6.09],[64.9,-6.09],[58.18,-5.39],5.9,3.7],
  [[67.34,2.76],[65.0,3.0],[65.0,3.0],[59.18,3.61],6.0,3.8],
  [[68.34,11.76],[65.7,12.03],[65.7,12.03],[59.68,12.66],6.0,3.9],
  [[69.18,24.1],[67.27,23.13],[67.27,23.13],[60.99,19.96],5.9,3.9],
  [[63.02,30.99],[61.71,29.7],[61.71,29.7],[57.06,25.12],5.6,4.0],
  [[57.67,36.65],[56.28,35.28],[56.28,35.28],[52.06,31.12],5.7,4.0],
  [[52.67,41.65],[51.28,40.28],[51.28,40.28],[46.49,35.56],5.7,4.05],
  [[47.31,46.29],[46.0,45.0],[46.0,45.0],[41.49,40.56],5.7,4.2],
  [[41.48,50.83],[40.5,49.13],[40.5,49.13],[37.62,44.13],5.8,4.4],
  [[34.19,52.93],[33.96,51.8],[33.96,51.8],[32.73,45.78],5.4,4.55],
  [[26.19,55.43],[25.96,54.3],[25.96,54.3],[24.73,48.28],5.4,4.6]];

FOOT = -3.6;          // below the harbour floor; the sea at low tide is -1.5

// A solid between two lines of points, A on the left of the way along and B on the right.
module sweep(A, B, lo, hi) {
  n = len(A);
  pts = concat([for (i = [0:n-1]) [A[i][0], A[i][1], lo[i]]], [for (i = [0:n-1]) [B[i][0], B[i][1], lo[i]]],
               [for (i = [0:n-1]) [A[i][0], A[i][1], hi[i]]], [for (i = [0:n-1]) [B[i][0], B[i][1], hi[i]]]);
  al = 0; bl = n; at = 2 * n; bt = 3 * n;
  polyhedron(pts, concat(
    [for (i = [0:n-2]) [at+i, at+i+1, bt+i+1, bt+i]],
    [for (i = [0:n-2]) [al+i, bl+i, bl+i+1, al+i+1]],
    [for (i = [0:n-2]) [al+i, al+i+1, at+i+1, at+i]],
    [for (i = [0:n-2]) [bl+i+1, bl+i, bt+i, bt+i+1]],
    [[bl, al, at, bt], [al+n-1, bl+n-1, bt+n-1, at+n-1]]), convexity = 6);
}
function mix(a, b, t) = a + (b - a) * t;
// a point t metres from a towards b
function into(a, b, t) = a + (b - a) / max(norm(b - a), 0.01) * t;

// One pier, or the run of it between stations first and last.
module pier(S, left_outer, first, last, wall_first, wall_last) {
  r = [first:last];
  O_ = [for (i = r) S[i][0]]; I_ = [for (i = r) S[i][3]];
  zw = [for (i = r) S[i][5]];
  module side(a, b, lo, hi) { if (left_outer) sweep(a, b, lo, hi); else sweep(b, a, lo, hi); }
  // the body, faced with big squared blocks
  material("granite-courses") side(O_, I_, [for (z = zw) FOOT], zw);
  // the walkway of setts, inside a kerb of long stones
  material("setts") side([for (i = r) into(S[i][0], S[i][3], 0.2)], [for (i = r) into(S[i][3], S[i][0], 0.55)],
    [for (z = zw) z - 0.2], [for (z = zw) z + 0.07]);
  material("ashlar") side([for (i = r) into(S[i][3], S[i][0], 0.5)], [for (i = r) into(S[i][3], S[i][0], -0.08)],
    [for (z = zw) z - 0.3], [for (z = zw) z + 0.14]);
  // the high wall on the sea side, with its coping, and the step below it
  w = [wall_first:wall_last];
  material("granite-rubble") side([for (i = w) S[i][0]], [for (i = w) S[i][1]], [for (i = w) S[i][5] - 0.2], [for (i = w) S[i][4] - 0.16]);
  material("granite") side([for (i = w) into(S[i][0], S[i][3], -0.1)], [for (i = w) into(S[i][1], S[i][3], 0.1)],
    [for (i = w) S[i][4] - 0.22], [for (i = w) S[i][4]]);
}

module ledge(S, first, last) {
  w = [first:last];
  material("granite-courses") sweep([for (i = w) into(S[i][1], S[i][3], -0.05)], [for (i = w) S[i][2]],
    [for (i = w) S[i][5] - 0.1], [for (i = w) min(S[i][5] + 1.35, S[i][4] - 0.6)]);
}

// A flight of granite steps against a face, climbing from a to b.
module steps(a, b, low, high, wide = 1.5) {
  d = b - a; l = norm(d); n = round((high - low) / 0.24);
  material("granite") translate([a[0], a[1], 0]) rotate(atan2(d[1], d[0]))
    for (i = [0:n-1]) translate([i * l / n, -wide, FOOT]) cube([l / n + 0.05, wide + 0.3 + 0.001 * i, low - FOOT + (i + 1) * (high - low) / n]);
}

module bollard(p, z) {
  // an iron tube with a wide lip and a rough lump of granite in the top (commons-109344239)
  translate([p[0], p[1], z - 0.1]) {
    material("rail") turned([[0.21, 0], [0.19, 0.12], [0.18, 0.62], [0.29, 0.74], [0.29, 0.79], [0, 0.79]], sides = 12);
    material("pale-granite") translate([0, 0, 0.76]) scale([1, 0.92, 0.65]) sphere(r = 0.21, $fn = 8);
  }
}

module ladder(p, turnto, top) {
  material("black-iron") translate([p[0], p[1], 0]) rotate(turnto) {
    for (x = [-0.25, 0.25]) translate([x - 0.03, -0.14, -2]) cube([0.06, 0.06, top + 2.9]);
    for (z = [-1.8 : 0.3 : top]) translate([-0.25, -0.13, z]) cube([0.5, 0.04, 0.04]);
  }
}

function at(x, y) = [x - 151490, y - 30130];   // grid metres to the model

pier(WEST, true, 0, len(WEST) - 1, 0, len(WEST) - 1);
ledge(WEST, 0, len(WEST) - 1);
pier(EAST, false, 0, len(EAST) - 1, 3, len(EAST) - 1);

// the short arm east at the head of the west pier
material("granite-courses") translate([0, 0, FOOT]) linear_extrude(4.75 - FOOT)
  polygon([at(151456, 30196.6), at(151478.6, 30192.6), at(151478.2, 30185.8), at(151474, 30184.2), at(151467, 30185.6), at(151458, 30187), at(151455.5, 30190)]);
material("setts") translate([0, 0, 4.6]) linear_extrude(0.22)
  polygon([at(151456.5, 30195.9), at(151477.9, 30192.1), at(151477.6, 30186.4), at(151474, 30184.9), at(151467, 30186.3), at(151458, 30187.7), at(151456.2, 30190)]);

// steps down into the harbour by each pier head
steps(at(151458, 30187), at(151472, 30184.7), -1.6, 4.75);
steps(at(151532, 30170.6), at(151519, 30177.6), -1.6, 4.55, wide = -1.5);

// the slipway at the south end, beside the root of the east pier
material("setts") hull() {
  translate(concat(at(151542, 30083), [FOOT])) cube([7, 1, 3.2 - FOOT]);
  translate(concat(at(151540, 30104), [FOOT])) cube([7, 1, -1.6 - FOOT]);
}

// granite bollards along the inner edges, and two at each head
for (i = [1:len(WEST)-2]) bollard(into(WEST[i][3], WEST[i][0], 1.0), WEST[i][5] + 0.07);
for (i = [2:len(EAST)-2]) bollard(into(EAST[i][3], EAST[i][0], 1.0), EAST[i][5] + 0.07);
for (p = [at(151476.8, 30191), at(151476.6, 30187)]) bollard(p, 4.8);
for (p = [at(151517, 30183), at(151517.5, 30180)]) bollard(p, 4.65);

ladder(mix(WEST[8][3], WEST[9][3], 0.5), 71, 4.0);
ladder(mix(WEST[4][3], WEST[5][3], 0.5), 71, 3.9);
ladder(at(151551.1, 30124), -88, 3.6);

// the slender post at the head of the west pier
material("black-iron") translate(concat(at(151476, 30193), [4.6])) cylinder(r = 0.07, h = 4, $fn = 8);

// The quay in front of the houses. Its edge and its slope are read from the laser survey, and its setts and the long stones of
// its kerb follow the photographs. It stops just short of the houses.
QUAY = [at(151462.6, 30069.5), at(151464, 30076.8), at(151470, 30078.6), at(151484, 30080), at(151492, 30081), at(151503, 30083.6),
        at(151514.5, 30085.4), at(151518, 30078.5), at(151528, 30077.2)];
QBACK = [at(151463, 30066.6), at(151465, 30067), at(151471, 30068), at(151484, 30070.4), at(151492, 30071.2), at(151503, 30073.2),
        at(151511, 30074.8), at(151516, 30075.4), at(151527, 30075.2)];
QZ = [3.1, 3.15, 3.2, 3.2, 3.25, 3.35, 3.5, 3.55, 3.6];
module quay(from, to, lo, hi)
  sweep([for (i = [0:8]) into(QUAY[i], QBACK[i], from)], [for (i = [0:8]) into(QUAY[i], QBACK[i], to)], [for (z = QZ) lo == 0 ? FOOT : z + lo], [for (z = QZ) z + hi]);
module quay_back() sweep([for (i = [0:8]) into(QUAY[i], QBACK[i], 0.5)], QBACK, [for (z = QZ) z - 0.2], [for (z = QZ) z + 0.1]);
material("granite-courses") sweep(QUAY, QBACK, [for (z = QZ) FOOT], QZ);
material("setts") quay_back();
material("ashlar") quay(-0.06, 0.55, -0.3, 0.16);
