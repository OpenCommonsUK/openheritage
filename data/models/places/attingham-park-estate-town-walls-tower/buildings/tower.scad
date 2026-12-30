// Town Walls Tower, Shrewsbury. Axes: +x faces the street, -x the river, +y up
// the row of houses. z 0 is the pavement at the door. Plan and heights from the
// 2020 laser survey (to about 0.2 m); openings and stones from photographs.
use <openheritage-1.scad>

X0 = -2.5;  X1 = 3.05;            // shaft, river side to street side (survey)
Y0 = -2.45; Y1 = 2.4;             // shaft, -y side to +y side (survey)
XL = 3.45;                        // lower storey stands forward to here (survey)
LEDGE = 2.45;  LEDGE_TOP = 2.78;  // sloping top of the lower storey (survey)
STRING = 7.95;                    // string course under the parapet (survey)
ROOF = 8.55; SILL = 8.75; TOP = 9.35;  // lead roof and battlements (survey)
FOOT = -3.6;                      // ground falls away behind

// ---------- worn blocks ----------
function r1(a, b, s) = rands(a, b, 1, s)[0];
// cut a length into pieces of a to b
function cuts(u0, u1, a, b, s, i = 0) = u1 - u0 <= b ? [[u0, u1]] :
  let(w = min(r1(a, b, s + i), u1 - u0 - a * 0.7))
  concat([[u0, u0 + w]], cuts(u0 + w, u1, a, b, s, i + 1));

// one stone on a face: u along it, z up, standing p out, with rounded corners
// plain ones, with fewer triangles, are used high up and at the back
module block(u0, u1, z0, z1, p, s, plain = false) {
  g = 0.005;                            // half a mortar joint
  c = min(0.032, (z1 - z0) / 5);        // how far the corners are worn
  b = r1(0.016, 0.028, s + 1);           // how far the edges are rounded
  tx = r1(-0.05, 0.05, s + 2); tz = r1(-0.08, 0.06, s + 3);
  uc = (u0 + u1) / 2; zc = (z0 + z1) / 2;
  function ring(i, k) = [[u0+g+i+k, z0+g+i], [u1-g-i-k, z0+g+i], [u1-g-i, z0+g+i+k], [u1-g-i, z1-g-i-k],
                         [u1-g-i-k, z1-g-i], [u0+g+i+k, z1-g-i], [u0+g+i, z1-g-i-k], [u0+g+i, z0+g+i+k]];
  if (plain) translate([u0 + g, -p, z0 + g]) cube([u1 - u0 - 2 * g, p + 0.06, z1 - z0 - 2 * g]);
  back = [for (q = ring(0, c * 0.5)) [q[0], 0.06, q[1]]];
  front = [for (q = ring(b, c)) [q[0], -(p + tx * (q[0] - uc) + tz * (q[1] - zc)), q[1]]];
  if (!plain) polyhedron(concat(back, front), concat([[0,1,2,3,4,5,6,7], [15,14,13,12,11,10,9,8]],
    [for (i = [0:7]) let(j = (i + 1) % 8) [j, i, i + 8, j + 8]]));
}

// colours, by how often each turns up: [share so far, material]
SHAFT = [[0.40, "carved-grey-stone"], [0.68, "pink-stone"], [0.92, "weathered-sandstone"], [1, "patched-sandstone"]];
STAINED = [[0.8, "weathered-sandstone"], [0.92, "carved-stone"], [1, "carved-grey-stone"]];
LOW = [[0.45, "carved-grey-stone"], [0.65, "pink-stone"], [0.80, "weathered-sandstone"], [1, "carved-dark-stone"]];
DARK = [[0.55, "sooty-stone"], [0.90, "blackened-stone"], [1, "carved-dark-stone"]];
PARAPET = [[0.55, "sooty-stone"], [0.85, "carved-dark-stone"], [1, "blackened-stone"]];
function pick(pal, r, i = 0) = r <= pal[i][0] ? pal[i][1] : pick(pal, r, i + 1);

// the courses of the whole tower, so that the faces and the corner stones meet
ROWS = concat(cuts(FOOT, -0.9, 0.4, 0.52, 900), cuts(-0.9, LEDGE, 0.28, 0.35, 910), cuts(LEDGE, STRING, 0.28, 0.35, 920));
// how far the corner stone of course j reaches along a face that runs along x or y
function reach(axis, j) = (j % 2 == 0) == (axis == "x") ? 0.55 : 0.4;

// courses of stones over a face L long, z0 to z1. q0 and q1 say which way the face
// runs ("x" or "y") if a corner stone is at that end. from and to are used otherwise.
// alt = [u0, u1, palette, lowest z] colours part of a face differently
module courses(L, z0, z1, pal, s, q0 = "", q1 = "", from = 0, to = 0, red = [], w = [0.32, 0.58], alt = [], p = [0.018, 0.045], plain = false) {
  for (j = [0:len(ROWS) - 1]) {
    z = [max(ROWS[j][0], z0), min(ROWS[j][1], z1)];
    if (z[1] - z[0] > 0.1) {
      cs = cuts(q0 == "" ? from : reach(q0, j), q1 == "" ? (to == 0 ? L : to) : L - reach(q1, j), w[0], w[1], s + 37 * j + 5);
      for (k = [0:len(cs) - 1]) {
        u = cs[k]; n = s * 3 + j * 101 + k * 7; uc = (u[0] + u[1]) / 2;
        isred = len([for (q = red) if (q[0] >= u[0] && q[0] < u[1] && q[1] >= z[0] && q[1] < z[1]) 1]) > 0;
        isalt = len(alt) > 0 && uc >= alt[0] && uc < alt[1] && z[0] >= alt[3];
        if (u[1] - u[0] > 0.1)
          material(isred ? "dark-red-sandstone" : pick(isalt ? alt[2] : pal, r1(0, 1, n)))
            block(u[0], u[1], z[0], z[1], r1(p[0], p[1], n + 9), n, plain);
      }
    }
  }
}

// a worn corner stone, the end of a course, at [x, y] facing [sx, sy]
module quoin(x, y, sx, sy, a, b, z0, z1, p = 0.025, g = 0.005) {
  r = min(0.07, (z1 - z0 - 2 * g) / 2.5);
  translate([x, y, 0]) scale([sx, sy, 1]) hull() {
    translate([-a + g, -b + g, z0 + g + r]) cube([a + p - g, b + p - r - g, z1 - z0 - 2 * g - 2 * r]);
    translate([-a + g, -b + g, z0 + g + r]) cube([a + p - r - g, b + p - g, z1 - z0 - 2 * g - 2 * r]);
    translate([-a + g, -b + g, z0 + g]) cube([a + p - r - g, b + p - r - g, z1 - z0 - 2 * g]);
  }
}
module corner(x, y, sx, sy, z0, z1, pal, s, red = []) {
  for (j = [0:len(ROWS) - 1]) {
    z = [max(ROWS[j][0], z0), min(ROWS[j][1], z1)];
    isred = len([for (q = red) if (q >= z[0] && q < z[1]) 1]) > 0;
    if (z[1] - z[0] > 0.1)
      material(isred ? "dark-red-sandstone" : pick(pal, r1(0, 1, s + j * 13)))
        quoin(x, y, sx, sy, reach("x", j), reach("y", j), z[0], z[1]);
  }
}
W = Y1 - Y0; D = X1 - X0; DL = XL - X0;

module masonry() {
  // corners: the street corners have a lower and an upper run
  corner(XL, Y1, 1, 1, -0.6, LEDGE, LOW, 11, red = [0.5, 1.1, 1.9]);
  corner(XL, Y0, 1, -1, -0.9, LEDGE, DARK, 23);
  corner(X1, Y1, 1, 1, LEDGE, STRING, SHAFT, 31, red = [5.7]);
  corner(X1, Y0, 1, -1, LEDGE, STRING, SHAFT, 47);
  corner(X0, Y0, -1, -1, FOOT, STRING, SHAFT, 53);
  corner(X0, Y1, -1, 1, 5.4, STRING, SHAFT, 61);

  // street face, above the ledge. u runs from -y to +y
  stand([X1, Y0], [X1, Y1]) courses(W, LEDGE, STRING, SHAFT, 101, "y", "y",
    red = [[4.3, 5.6], [2.75, 5.45], [4.1, 3.6], [3.9, 4.0], [0.8, 3.2]]);
  // street face, lower storey: blackened left of the door
  stand([XL, Y0], [XL, Y1]) courses(W, -0.75, LEDGE, LOW, 211, "y", "y", alt = [0, 2.65, DARK, -1],
    red = [[0.8, 0.8], [0.9, 0.55], [4.25, 1.9], [4.4, 1.5], [3.95, 0.3], [4.3, 0.6]]);
  // +y side: the red patching climbs the street corner. u runs from street to river
  stand([XL, Y1], [X0, Y1]) courses(DL, -0.6, LEDGE, LOW, 307, "x", to = XL + 0.95,
    red = [[0.6, 0.2], [0.9, 0.5], [0.55, 0.8], [1.2, 0.8], [0.8, 1.15], [1.1, 1.4], [0.6, 1.7], [0.9, 2.0], [1.3, 0.2], [0.7, 2.3], [1.75, 0.45], [2.1, 0.7]]);
  stand([X1, Y1], [X0, Y1]) courses(D, LEDGE, 5.4, SHAFT, 353, "x", to = X1 + 0.95, alt = [1.05, 3.05, STAINED, 4], red = [[0.7, 3.9], [1.05, 3.9]]);
  stand([X1, Y1], [X0, Y1]) courses(D, 5.4, STRING, SHAFT, 401, "x", "x", alt = [1.05, 3.05, STAINED, 4], red = [[0.75, 5.7]]);
  // -y side. u runs from river to street
  stand([X0, Y0], [X1, Y0]) courses(D, LEDGE, STRING, SHAFT, 503, "x", "x",
    red = [[0.7, 4.9], [3.9, 3.6], [4.3, 3.6], [2.0, 5.1]]);
  stand([X0, Y0], [XL, Y0]) courses(DL, -0.9, LEDGE, LOW, 557, "x", "x");
  stand([X0, Y0], [XL, Y0]) courses(DL, FOOT, -0.9, LOW, 571, "x", to = 1.8, w = [0.6, 0.95], plain = true);
  // river side: no photograph shows it, so plain walling
  stand([X0, Y1], [X0, Y0]) courses(W, FOOT, STRING, SHAFT, 601, "y", "y", w = [0.6, 0.95], plain = true);
}

// ---------- arches built of separate stones, level with the wall ----------
// the flat shape of the ring round a pointed opening w wide and h high
module surround(w, h, rise, t) difference() {
  offset(delta = t) arch("pointed", w, h, rise);
  translate([-w, -t - 0.1]) square([2 * w, t + 0.1]);
}
module ring_hole(w, h, rise, t = 0.22) slab(0.08, 0.2) surround(w, h, rise, t);
module ring_stones(w, h, rise, t = 0.22) slab(0.1, 0.03) difference() {
  surround(w, h, rise, t);
  arch("pointed", w, h, rise);
  for (k = [1:4]) translate([-w, k * (h - rise) / 4 - 0.006]) square([2 * w, 0.012]);
  translate([0, h - rise]) for (a = [-52, -24, 0, 24, 52]) rotate(a) translate([-0.006, 0]) square([0.012, 2]);
}
DOOR = [0.95, 1.95, 0.65];  WIN = [0.72, 2.1, 0.55];  // width, height, rise

// ---------- openings ----------
module street(y, z) stand([X1, Y0], [X1, Y1]) translate([y - Y0, 0, z]) children();
module front(y, z) stand([XL, Y0], [XL, Y1]) translate([y - Y0, 0, z]) children();
module south(x, z) stand([X0, Y0], [X1, Y0]) translate([x - X0, 0, z]) children();
module north(x, z) stand([X1, Y1], [X0, Y1]) translate([X1 - x, 0, z]) children();

openings() {
  union() {
    material("darkened-stone") {
      translate([X0, Y0, FOOT]) cube([X1 - X0, Y1 - Y0, ROOF - 0.3 - FOOT]);
      translate([X1 - 0.1, Y0, -1]) cube([XL - X1 + 0.1, Y1 - Y0, LEDGE + 1]);
    }
    difference() {
      masonry();
      material("darkened-stone") {
        front(0.85, -0.1) ring_hole(DOOR[0], DOOR[1], DOOR[2]);
        street(-1.1, 2.86) ring_hole(WIN[0], WIN[1], WIN[2]);
      }
    }
  }
  // pointed door of the lower storey, near its right end
  front(0.85, -0.1) opening("pointed", DOOR[0], DOOR[1], depth = 0.5, fill = "shadow", sides = "carved-dark-stone", rise = DOOR[2]);
  // tall pointed window above the ledge
  street(-1.1, 2.86) opening("pointed", WIN[0], WIN[1], depth = 0.45, fill = "shadow", sides = "carved-dark-stone", rise = WIN[2]);
  // small round hole
  street(1.5, 5.5) opening("round", 0.2, 0.22, depth = 0.25, fill = "shadow", sides = "carved-dark-stone");
  // +y side: slit high up, and a narrow opening beside the house
  north(-0.34, 6.5) opening("flat", 0.2, 0.72, depth = 0.35, fill = "shadow", sides = "carved-grey-stone");
  north(-0.42, 4.15) opening("flat", 0.24, 0.8, depth = 0.25, fill = "shadow", sides = "pink-sandstone");
  // -y side: one slit high, two lower
  for (s = [[-0.3, 6.65], [-1.15, 4.0], [0.05, 4.05]]) south(s[0], s[1])
    opening("flat", 0.17, 0.75, depth = 0.35, fill = "shadow", sides = "carved-dark-stone");
}
material("carved-grey-stone") front(0.85, -0.1) ring_stones(DOOR[0], DOOR[1], DOOR[2]);
material("weathered-sandstone") street(-1.1, 2.86) ring_stones(WIN[0], WIN[1], WIN[2]);

// old plank door
material("dark-timber") for (i = [0:5]) front(0.85 + (i - 2.5) * 0.158, -0.1) translate([-0.072, 0.38, 0]) cube([0.144, 0.06, 1.9]);
material("black-iron") for (z = [0.3, 1.15]) front(0.45, z) translate([0, 0.36, 0]) cube([0.8, 0.03, 0.05]);
// one bar across the window
material("black-iron") street(-1.46, 4.2) translate([0, 0.2, 0]) cube([0.72, 0.05, 0.06]);
// plaque over the door
material("carved-dark-stone") front(0.42, 2.0) translate([0, -0.09, 0]) cube([0.68, 0.1, 0.4]);
material("dark-sandstone") front(0.48, 2.06) translate([0, -0.105, 0]) cube([0.56, 0.03, 0.28]);
// plinth left of the door
material("sooty-stone") for (p = [[-2.5, -1.45], [-1.43, -0.6], [-0.58, 0.05]])
  front(p[0], -0.8) rotate([90, 0, 90]) linear_extrude(p[1] - p[0]) polygon([[0.02, 0], [-0.17, 0], [-0.17, 0.98], [0.02, 1.14]]);

// sloping top of the lower storey: thin, rough layers of stone
ledge = cuts(Y0 - 0.04, Y1 + 0.04, 0.3, 0.6, 650);
for (i = [0:len(ledge) - 1]) let(o = r1(0.06, 0.09, 660 + i), t = r1(-0.015, 0.015, 680 + i))
  material(i % 3 == 0 ? "sooty-stone" : "carved-dark-stone")
    translate([0, ledge[i][1] - 0.006, 0]) rotate([90, 0, 0]) linear_extrude(ledge[i][1] - ledge[i][0] - 0.012)
      polygon([[X1 - 0.05, LEDGE - 0.04], [XL + o, LEDGE - 0.01 + t], [XL + o, LEDGE + 0.05 + t], [X1 - 0.05, LEDGE_TOP + t]]);

// ---------- string course, parapet and roof ----------
module ringbox(o, z, h, t) translate([0, 0, z]) difference() {
  translate([X0 - o, Y0 - o, 0]) cube([X1 - X0 + 2 * o, Y1 - Y0 + 2 * o, h]);
  translate([X0 - o + t, Y0 - o + t, -0.1]) cube([X1 - X0 + 2 * o - 2 * t, Y1 - Y0 + 2 * o - 2 * t, h + 0.2]);
}
material("blackened-stone") ringbox(0.11, STRING, 0.1, 0.4);
material("sooty-stone") ringbox(0.19, STRING + 0.07, 0.13, 0.5);
material("blackened-stone") ringbox(0.095, STRING + 0.19, SILL - STRING - 0.19, 0.42);
material("lead") translate([X0 + 0.2, Y0 + 0.2, ROOF - 0.32]) cube([X1 - X0 - 0.4, Y1 - Y0 - 0.4, 0.32]);

P0 = [X0 - 0.1, Y0 - 0.1]; P1 = [X1 + 0.1, Y1 + 0.1];  // outer face of the parapet
// dressed blocks on one face of the parapet, in courses of 0.3
module dressed(a, b, z0, z1, s) {
  L = norm(b - a);
  rows = z1 - z0 > 0.4 ? [[z0, (z0 + z1) / 2], [(z0 + z1) / 2, z1]] : [[z0, z1]];
  stand(a, b) for (j = [0:len(rows) - 1]) let(cs = cuts(0.01, L - 0.01, 0.4, 0.7, s + 31 * j))
    for (k = [0:len(cs) - 1]) material(pick(PARAPET, r1(0, 1, s + j * 17 + k)))
      block(cs[k][0], cs[k][1], rows[j][0], rows[j][1], 0.012, s + j * 17 + k, true);
}
module parapet_face(a, b, s) dressed(a, b, STRING + 0.2, SILL, s);
parapet_face([P0[0], P0[1]], [P1[0], P0[1]], 701);
parapet_face([P1[0], P0[1]], [P1[0], P1[1]], 709);
parapet_face([P1[0], P1[1]], [P0[0], P1[1]], 719);
parapet_face([P0[0], P1[1]], [P0[0], P0[1]], 727);

// a merlon flush with the wall, its top edge cut to a slope
module merlon(x0, y0, x1, y1, s) {
  material("blackened-stone") translate([x0, y0, SILL - 0.02]) cube([x1 - x0, y1 - y0, TOP - SILL - 0.06]);
  dressed([x0, y0], [x1, y0], SILL, TOP - 0.08, s * 11 + 1);
  dressed([x1, y0], [x1, y1], SILL, TOP - 0.08, s * 11 + 2);
  dressed([x1, y1], [x0, y1], SILL, TOP - 0.08, s * 11 + 3);
  dressed([x0, y1], [x0, y0], SILL, TOP - 0.08, s * 11 + 4);
  material("sooty-stone") hull() {
    translate([x0 - 0.012, y0 - 0.012, TOP - 0.08]) cube([x1 - x0 + 0.024, y1 - y0 + 0.024, 0.01]);
    translate([x0 + 0.07, y0 + 0.07, TOP - 0.01]) cube([x1 - x0 - 0.14, y1 - y0 - 0.14, 0.01]);
  }
}
T = 0.42;
// corners (L-shaped, one piece each)
CL = 1.4;  // along x
CS = 1.25; // along y
for (cx = [0, 1], cy = [0, 1]) let(x = cx == 0 ? P0[0] : P1[0], y = cy == 0 ? P0[1] : P1[1],
    dx = cx == 0 ? 1 : -1, dy = cy == 0 ? 1 : -1) {
  merlon(min(x, x + dx * CL), min(y, y + dy * T), max(x, x + dx * CL), max(y, y + dy * T), 1);
  merlon(min(x, x + dx * (T - 0.004)), min(y + dy * 0.004, y + dy * CS), max(x, x + dx * (T - 0.004)), max(y + dy * 0.004, y + dy * CS), 2);
}
// middle merlons: street and river, and the -y side
merlon(P1[0] - T, -0.68, P1[0], 0.63, 3);
merlon(P0[0], -0.68, P0[0] + T, 0.63, 4);
merlon(-0.4, P0[1], 1.0, P0[1] + T, 6);

// the stone chimney on the +y parapet: a block, sloping in to a short neck, and its pot
material("blackened-stone") translate([-0.35, P1[1] - 0.5, SILL - 0.05]) cube([1.6, 0.49, TOP - SILL + 0.05]);
material("sooty-stone") hull() {
  translate([-0.35, P1[1] - 0.5, TOP - 0.01]) cube([1.6, 0.49, 0.01]);
  translate([0.175, P1[1] - 0.47, 9.6]) cube([0.55, 0.43, 0.01]);
}
material("sooty-stone") translate([0.175, P1[1] - 0.47, 9.6]) cube([0.55, 0.43, 0.15]);
material("clay-pot") translate([0.45, P1[1] - 0.255, 9.74]) turned([[0.15, 0], [0.12, 0.28], [0.15, 0.29], [0.15, 0.36]], 12);

// stone spouts at the string on the +y side
material("blackened-stone") for (x = [1.45, -1.9]) translate([x - 0.11, Y1, STRING - 0.04]) cube([0.22, 0.45, 0.18]);

// black drainpipe down the +y side, with a shoe at the pavement
material("black-iron") {
  translate([1.3, Y1 + 0.15, 0.12]) cylinder(r = 0.055, h = 7.7, $fn = 8);
  translate([1.17, Y1 + 0.05, 7.68]) cube([0.26, 0.2, 0.24]);
  for (z = [1.2, 2.9, 4.6, 6.3]) translate([1.22, Y1, z]) cube([0.16, 0.18, 0.06]);
  bar([1.3, Y1 + 0.15, 0.16], [1.48, Y1 + 0.19, 0.04], 0.1);
}
// old iron fitting low on the +y side
material("black-iron") {
  bar([0.5, Y1 + 0.09, 1.45], [0.5, Y1 + 0.09, 2.25], 0.07);
  bar([0.25, Y1 + 0.09, 1.55], [0.75, Y1 + 0.09, 1.55], 0.09);
}
