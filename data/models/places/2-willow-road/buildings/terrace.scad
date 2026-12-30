use <openheritage-1.scad>

// Lengths: laser survey and the 2025 front photographs (about 38.4 px to the metre).
BRICK = "worn-brick";       // red 1.32 times its green; 1.2 to 1.35 in the photographs
BLUE = "pale-blue-render"; // fronts of the two columns
GREY = "aluminium";        // blue-grey glazing bars of the clerestory and end doors
W = 22.3;  D = 11.95;  ROOF = 8.5;  PARAPET = 8.85;
BASE = -3.6;
SOFFIT = 2.33;            // underside of first floor
LEDGE = 2.52;             // top of concrete ledge
REC = [2.0, 21.15];       // long first-floor window, outer
REC_TOP = 5.77;           // top of white surround
GLAZE = 0.9;              // back of the recess, from the width of its white sides in commons-175151372
DOORY = 2.6;              // front doors of 1 and 3, from the same photograph and commons-174162331
SIDE = 3.6;               // depth of the open strip beside number 1's garage (a guess: daylight shows through)
TRANSOM = [4.7, 4.88];    // rail between the end doors and their clerestory
BOX = [5.08, 18.35];      // projecting middle window
BOXY = -0.42;             // its front
SILL = 3.05;  RAIL = 4.72;
WIN_X = [2.68, 5.65, 8.6, 11.65, 14.57, 17.5, 20.45];  // upper windows
WIN = [1.38, 1.36];  WIN_Z = 6.6;
BALC = [[1.65, 4.85], [18.45, 21.25]];
BF = -0.8;                // balcony fronts

module bx(x0, x1, y0, y1, z0, z1) box([x0, y0, z0], [x1, y1, z1]);
module mbx(m, x0, x1, y0, y1, z0, z1) material(m) bx(x0, x1, y0, y1, z0, z1);
module outline() polygon([[0, 0], [W, 0], [W, D], [2.3, D]]);

// ---------- main body ----------
material(BRICK) difference() {
  translate([0, 0, BASE]) linear_extrude(PARAPET - BASE) outline();
  translate([0, 0, ROOF]) linear_extrude(1) offset(delta = -0.25) outline();
  bx(-1, W + 1, -1, 1.2, 0, SOFFIT + 0.02);          // set-back ground floor
  bx(4.85, 7.2, 1, DOORY + 0.1, 0, SOFFIT + 0.02);   // deep porches of 1 and 3
  bx(16.1, 18.5, 1, DOORY + 0.1, 0, SOFFIT + 0.02);
  bx(-1, BALC[0][0] + 0.1, 1, SIDE, 0, SOFFIT + 0.02);
  bx(REC[0], REC[1], -1, GLAZE + 0.1, LEDGE - 0.02, REC_TOP);
  for (x = WIN_X) bx(x - WIN[0]/2 + 0.04, x + WIN[0]/2 - 0.04, -1, 0.12, WIN_Z + 0.04, WIN_Z + WIN[1] - 0.04);
  for (w = back_windows()) bx(w[0], w[1], D - 0.14, D + 1, w[2], w[3]);
}
// flat roof and thin dark coping
material("lead") translate([0, 0, ROOF - 0.05]) linear_extrude(0.08) offset(delta = -0.2) outline();
material("dark-slate") translate([0, 0, PARAPET - 0.04]) linear_extrude(0.12) difference() {
  offset(delta = 0.07) outline();
  offset(delta = -0.28) outline();
}

// ---------- seven upper windows ----------
for (x = WIN_X) translate([x, 0, WIN_Z]) {
  w = WIN[0]; h = WIN[1];
  material("concrete") difference() {
    bx(-w/2, w/2, -0.09, 0.06, 0, h);
    bx(-w/2 + 0.09, w/2 - 0.09, -1, 1, 0.11, h - 0.09);
  }
  mbx("window-glass", -w/2 + 0.08, w/2 - 0.08, 0.03, 0.14, 0.08, h - 0.08);
  material("fresh-white-paint") {
    difference() {
      bx(-w/2 + 0.08, w/2 - 0.08, -0.05, 0.045, 0.1, h - 0.08);
      bx(-w/2 + 0.145, w/2 - 0.145, -1, 1, 0.165, h - 0.145);
    }
    bx(-0.03, 0.03, -0.06, 0.04, 0.13, h - 0.11);
  }
}

// ---------- long first-floor window ----------
// white concrete surround
material("fresh-white-paint") {
  bx(REC[0], REC[1], -0.12, GLAZE + 0.05, 5.65, REC_TOP + 0.03);
  bx(REC[0], REC[0] + 0.13, -0.11, GLAZE + 0.06, LEDGE, 5.7);
  bx(REC[1] - 0.13, REC[1], -0.11, GLAZE + 0.06, LEDGE, 5.7);
}
// balcony floors inside the recess
for (e = [[REC[0], 5.05], [18.38, REC[1]]]) mbx("concrete", e[0], e[1], 0.1, GLAZE + 0.05, 2.45, 2.54);
// glass behind everything
mbx("window-glass", 2.1, 7.2, GLAZE, GLAZE + 0.06, LEDGE, 5.67);
mbx("window-glass", 7.2, 16.15, GLAZE + 0.005, GLAZE + 0.065, LEDGE, 5.67);
mbx("window-glass", 16.15, 21.05, GLAZE, GLAZE + 0.06, LEDGE, 5.67);

module vbar(m, x, t, y, z0, z1) mbx(m, x - t/2, x + t/2, y - 0.07, y + 0.02, z0, z1);
module curtain(x0, x1, y, z0, z1) {
  // one sheet in shallow, slightly uneven folds about 0.15 m apart
  n = 6 * max(2, round((x1 - x0) / 0.15));
  s = (x1 - x0) / n;
  material("white-render") translate([0, 0, z0]) linear_extrude(z1 - z0) polygon(concat(
    [for (i = [0:n]) [x0 + i*s, y - 0.031 - 0.011*sin(60*i) - 0.005*sin(23*i + 40)]], [[x1, y + 0.01], [x0, y + 0.01]]));
  // the hollows of the folds, a little greyer than the cloth and of uneven width
  for (i = [0:n/6 - 1]) mbx("aluminium", x0 + (6*i + 3.1)*s, x0 + (6*i + 5.9)*s, y - 0.029 - 0.006*sin(97*i + 20), y, z0 + 0.005, z1 - 0.005);
}

// clerestory: ends, 10 panes at number 1 and 9 at number 3
for (e = [[2.14, 7.07, 10], [16.27, 21.01, 9]]) {
  for (i = [0:e[2]]) vbar(GREY, e[0] + i*(e[1]-e[0])/e[2], 0.055, GLAZE, 4.8, 5.67);
  mbx(GREY, e[0], e[1], GLAZE - 0.09, GLAZE + 0.03, TRANSOM[0], TRANSOM[1]);
  mbx(GREY, e[0], e[1], GLAZE - 0.06, GLAZE + 0.03, 5.6, 5.66);
}
// clerestory: middle, panes in groups of 2, 6, 2, 6, 2
PW = (16.02 - 7.33 - 4*0.16) / 18;
GR = [[7.33, 2], [7.33 + 2*PW + 0.16, 6], [7.33 + 8*PW + 0.32, 2], [7.33 + 10*PW + 0.48, 6], [7.33 + 16*PW + 0.64, 2]];
for (g = GR) for (i = [0:g[1]]) vbar(GREY, g[0] + i*PW, 0.05, GLAZE, RAIL, 5.67);
for (i = [1:4]) mbx(GREY, GR[i][0] - 0.16, GR[i][0], GLAZE - 0.1, GLAZE + 0.03, RAIL, 5.67);
mbx(GREY, 7.33, 16.02, GLAZE - 0.06, GLAZE + 0.03, 5.6, 5.66);
for (i = [0, 2, 4]) curtain(GR[i][0], GR[i][0] + (i == 2 ? 1.5 : 2)*PW, GLAZE - 0.005, RAIL, 5.6);
curtain(GR[1][0] + 5*PW, GR[1][0] + 6*PW, GLAZE - 0.005, RAIL, 5.6);

// tall glazed doors behind the two balconies
// their bars stand under those of the clerestory, with one more at the edge of the door
for (xs = [[2.14, 2.633, 3.126, 3.619, 4.112, 4.42, 5.03], [18.4, 19.14, 19.43, 19.957, 20.483, 21.01]]) {
  for (x = xs) vbar(GREY, x, 0.06, GLAZE, LEDGE, 4.75);
  mbx(GREY, xs[0], xs[len(xs)-1], GLAZE - 0.06, GLAZE + 0.03, LEDGE, 2.68);
}

// two columns: pale blue in front, with white sides
for (x = [7.2, 16.15]) {
  mbx("fresh-white-paint", x - 0.13, x + 0.13, -0.06, GLAZE + 0.04, LEDGE, 5.68);
  mbx(BLUE, x - 0.137, x + 0.137, -0.1, -0.03, RAIL, 5.68);
}

// projecting middle window
GY = BOXY + 0.06;          // face of its glass
mbx("window-glass", BOX[0] + 0.03, BOX[1] - 0.03, GY, GY + 0.04, SILL + 0.05, RAIL - 0.03);
// solid white ends and top
for (x = BOX) mbx("fresh-white-paint", x - 0.035, x + 0.035, GY + 0.03, GLAZE + 0.02, LEDGE, RAIL + 0.01);
mbx("fresh-white-paint", BOX[0], BOX[1], GY + 0.06, GLAZE + 0.01, RAIL - 0.03, RAIL + 0.02);
material("fresh-white-paint") {
  bx(BOX[0] - 0.04, BOX[1] + 0.04, BOXY - 0.04, GY + 0.08, RAIL - 0.04, RAIL + 0.055);   // top rail
  bx(BOX[0] - 0.05, BOX[1] + 0.05, BOXY - 0.05, GLAZE, SILL - 0.06, SILL + 0.075);      // sill
  for (x = BOX) bx(x - 0.055, x + 0.055, BOXY - 0.02, GY + 0.07, SILL, RAIL);
}
// blue columns seen in the lower window
for (x = [7.2, 16.15]) mbx(BLUE, x - 0.135, x + 0.135, GY - 0.045, GY + 0.01, SILL + 0.05, RAIL - 0.03);
// end panes
for (e = [[BOX[0] + 0.055, 7.065], [16.285, BOX[1] - 0.055]]) material("fresh-white-paint") difference() {
  bx(e[0], e[1], GY - 0.05, GY + 0.01, SILL + 0.06, RAIL - 0.02);
  bx(e[0] + 0.07, e[1] - 0.07, -2, 2, SILL + 0.14, RAIL - 0.09);
}
// middle: casement 0.9, pane 3.0, casement 0.9, pane 3.0, casement 0.9
CAS = [7.34, 11.22, 15.11];
for (x = CAS) {
  curtain(x + 0.05, x + (x == CAS[1] ? 0.62 : 0.84), GY - 0.004, SILL + 0.1, RAIL - 0.08);
  material("fresh-white-paint") {
    difference() {
      bx(x, x + 0.9, GY - 0.06, GY + 0.01, SILL + 0.05, RAIL - 0.02);
      bx(x + 0.07, x + 0.83, -2, 2, SILL + 0.13, RAIL - 0.09);
    }
    bx(x + 0.04, x + 0.86, GY - 0.055, GY, 3.88, 3.94);
  }
}
curtain(10.62, 11.2, GY - 0.004, SILL + 0.1, RAIL - 0.08);
// a few of the things on the sill: pots, a vase of dried stems
for (p = [[8.6, 0.12, 0.22], [9.1, 0.17, 0.3], [9.9, 0.09, 0.34], [12.5, 0.14, 0.12], [13.4, 0.08, 0.2], [14.3, 0.13, 0.16]])
  material("carved-dark-stone") translate([p[0], GY - 0.07, SILL + 0.07]) turned([[p[1]*0.5, 0], [p[1], p[2]*0.5], [p[1]*0.45, p[2]]], 10);
material("dry-grass") for (a = [-35, -18, 0, 16, 32]) bar([9.1, GY - 0.07, 3.4], [9.1 + 0.5*sin(a), GY - 0.07, 3.4 + 0.5*cos(a)], 0.025);
// number plate on the sill
mbx("dark-blue-paint", 10.8, 11.02, GY - 0.075, GY - 0.02, 3.12, 3.34);
module two(x, y, z, w, h, t) material("fresh-white-paint") {   // a figure 2
  for (j = [0, 1, 2]) bx(x - w/2, x + w/2, y - 0.012, y + 0.01, z + j*(h - t)/2, z + j*(h - t)/2 + t);
  bx(x + w/2 - t, x + w/2, y - 0.011, y + 0.01, z + h/2, z + h - 0.001);
  bx(x - w/2, x - w/2 + t, y - 0.011, y + 0.01, z + 0.001, z + h/2);
}
two(10.91, GY - 0.075, 3.16, 0.09, 0.14, 0.022);

// ---------- brick band, ledge, balconies ----------
mbx(BRICK, BALC[0][1] - 0.02, BALC[1][0] + 0.02, -0.4, 0.15, 2.45, SILL - 0.02);
mbx("weathered-concrete", BALC[0][1] - 0.05, BALC[1][0] + 0.05, -0.46, 0.2, SOFFIT, LEDGE);
for (e = [[0.05, BALC[0][0]], [BALC[1][1], W + 0.03]]) mbx("weathered-concrete", e[0], e[1], -0.06, 0.2, SOFFIT, LEDGE);
material("white-render") translate([0, 0, SOFFIT - 0.015]) linear_extrude(0.045) intersection() {
  offset(delta = -0.03) outline();
  union() {
    square([W, 1.25]);
    translate([4.8, 0]) square([2.5, DOORY + 0.15]);
    translate([16, 0]) square([2.55, DOORY + 0.15]);
    square([1.7, SIDE + 0.05]);
  }
}

for (b = BALC) {
  a = b[0]; c = b[1];
  mbx("weathered-concrete", a - 0.06, c + 0.06, BF - 0.06, 0.15, SOFFIT + 0.003, LEDGE + 0.04);
  material(BRICK) {
    bx(a, c, BF, BF + 0.22, LEDGE, 3.15);
    bx(a, a + 0.22, BF + 0.1, 0.05, LEDGE, 3.147);
    bx(c - 0.22, c, BF + 0.1, 0.05, LEDGE, 3.147);
  }
  material("dark-slate") {
    bx(a - 0.03, c + 0.03, BF - 0.03, BF + 0.25, 3.14, 3.23);
    bx(a - 0.03, a + 0.25, BF + 0.2, 0, 3.14, 3.227);
    bx(c - 0.25, c + 0.03, BF + 0.2, 0, 3.14, 3.227);
  }
  material("aluminium") {
    // one low rail on five posts, turned back to the wall and to the great window
    left = a < W/2;
    out = left ? a + 0.08 : c - 0.08;
    in = left ? c - 0.08 : a + 0.08;
    for (i = [0:4]) translate([a + 0.08 + i*(c - a - 0.16)/4, BF + 0.1, 3.2]) cylinder(r = 0.02, h = 0.25, $fn = 6);
    bar([a + 0.06, BF + 0.1, 3.46], [c - 0.06, BF + 0.1, 3.46], 0.045);
    bar([out, BF + 0.1, 3.46], [out, 0.02, 3.46], 0.04);
    bar([in, BF + 0.1, 3.46], [left ? BOX[0] : BOX[1], -0.3, 3.46], 0.04);
  }
}
// blue-grey panels where the balconies meet the middle
for (e = [[BALC[0][1] - 0.02, 5.2], [18.17, BALC[1][0] + 0.02]]) {
  mbx("cladding", e[0], e[1], -0.56, -0.38, 2.5, 2.985);
  for (z = [2.57, 2.95]) mbx(GREY, e[0], e[1], -0.585, -0.5, z - 0.025, z + 0.025);
}

// ---------- ground floor ----------
// concrete paving under the overhang
material("concrete") {
  bx(4.86, 18.44, -0.45, 1.22, -0.5, 0.035);
  for (e = [[4.86, 7.2], [16.05, 18.44]]) bx(e[0], e[1], 1, DOORY + 0.14, -0.5, 0.034);
  bx(21.2, W - 0.02, 0, 1.22, -0.5, 0.035);
  translate([0, 0, -0.5]) linear_extrude(0.535) intersection() {
    offset(delta = -0.02) outline();
    square([1.75, SIDE + 0.04]);
  }
}
for (x = [0.3, 7.2, 10.12, 13.07, 16.1, 21.95]) material("concrete") translate([x, x < 1 || x > 21 ? 0.2 : 0, -0.5]) cylinder(r = 0.175, h = SOFFIT + 0.55, $fn = 20);

module garage(x0, x1, y, split = true) {   // narrow upright boards, about 0.11 m each
  mbx("maroon-paint", x0, x1, y, y + 0.1, -0.5, SOFFIT + 0.01);
  n = round((x1 - x0) / 0.112);
  for (i = [1:n-1]) mbx("shadow", x0 + i*(x1-x0)/n - 0.006, x0 + i*(x1-x0)/n + 0.006, y - 0.018, y + 0.02, 0.02, SOFFIT - 0.02);
  if (split) mbx("shadow", x0 + 0.43*(x1-x0) - 0.02, x0 + 0.43*(x1-x0) + 0.02, y - 0.026, y + 0.02, 0.01, SOFFIT - 0.01);
}
// end garages, forward under the balconies, with white side walls
garage(BALC[0][0] + 0.02, BALC[0][1] - 0.08, BF + 0.05);
garage(BALC[1][0] + 0.08, BALC[1][1] - 0.02, BF + 0.05, false);
mbx("white-render", BALC[0][1] - 0.1, BALC[0][1] + 0.04, BF + 0.02, DOORY + 0.15, -0.5, SOFFIT + 0.005);
mbx("white-render", BALC[1][0] - 0.04, BALC[1][0] + 0.1, BF + 0.02, DOORY + 0.15, -0.5, SOFFIT + 0.005);
// flush grey doors in them, close to the front doors
mbx(GREY, BALC[0][1], BALC[0][1] + 0.065, DOORY - 0.92, DOORY - 0.08, 0.02, 2.28);
mbx(GREY, BALC[1][0] - 0.065, BALC[1][0], DOORY - 0.92, DOORY - 0.08, 0.02, 2.28);
mbx(BRICK, BALC[0][0], BALC[0][0] + 0.15, BF + 0.14, SIDE + 0.05, -0.5, SOFFIT + 0.003);
mbx(BRICK, BALC[1][1] - 0.15, BALC[1][1], BF + 0.14, 1.25, -0.5, SOFFIT + 0.003);
// middle garages of number 2
garage(7.3, 9.98, 0.3, false);
garage(13.2, 15.96, 0.3, false);
// brick cheeks beside them
for (x = [7.18, 9.75, 13.27, 15.96]) mbx(BRICK, x, x + 0.15, 0.34, 1.25, -0.5, SOFFIT + 0.002);

// glazed panel: nx by nz panes in a frame
module screen(x0, x1, y, z0, z1, nx, nz, frame = "dark-timber", t = 0.05) {
  mbx("window-glass", x0, x1, y, y + 0.05, z0, z1);
  for (i = [0:nx]) mbx(frame, x0 + i*(x1-x0)/nx - t/2, x0 + i*(x1-x0)/nx + t/2, y - 0.05, y + 0.02, z0, z1);
  for (j = [0:nz]) mbx(frame, x0, x1, y - 0.04, y + 0.015, z0 + j*(z1-z0)/nz - t/2, z0 + j*(z1-z0)/nz + t/2);
}
// number 2: dark blue door in a timber screen
mbx("dark-timber", 9.88, 13.29, 0.96, 1.06, -0.5, SOFFIT);
screen(9.92, 11.13, 0.92, 0.08, 2.27, 3, 4);
screen(12.05, 13.26, 0.92, 0.08, 2.27, 3, 4);
mbx("dark-timber", 11.12, 12.06, 0.86, 1.0, 0, SOFFIT - 0.001);
mbx("dark-blue-paint", 11.18, 12.0, 0.84, 0.93, 0.02, 2.26);
two(11.55, 0.838, 1.78, 0.07, 0.12, 0.018);
mbx("aluminium", 11.21, 11.26, 0.8, 0.85, 1.38, 1.46);
// number 1: yellow door between glazed strips
mbx("black-iron", 4.88, 7.19, DOORY + 0.04, DOORY + 0.12, -0.02, SOFFIT);
mbx("yellow-paint", 5.6, 6.47, DOORY - 0.03, DOORY + 0.06, 0.02, 2.28);
screen(4.93, 5.55, DOORY, 0.08, 2.28, 1, 4, "black-iron");
screen(6.52, 7.14, DOORY, 0.08, 2.28, 1, 4, "black-iron");
mbx("black-iron", 6.02, 6.05, DOORY - 0.045, DOORY - 0.02, 1.76, 1.88);
for (z = [0.62, 1.15]) mbx("black-iron", 5.64, 5.68, DOORY - 0.07, DOORY - 0.02, z, z + 0.12);
// number 3: red door between glazed strips with white upright bars
mbx("black-iron", 16.1, 18.42, DOORY + 0.04, DOORY + 0.12, -0.02, SOFFIT);
mbx("carriage-red", 16.77, 17.65, DOORY - 0.03, DOORY + 0.06, 0.02, 2.28);
for (e = [[16.15, 16.72], [17.7, 18.36]]) {
  screen(e[0], e[1], DOORY, 0.08, 2.28, 1, 4, "black-iron");
  for (i = [1:4]) mbx("fresh-white-paint", e[0] + i*(e[1]-e[0])/5 - 0.012, e[0] + i*(e[1]-e[0])/5 + 0.012, DOORY - 0.015, DOORY + 0.01, 0.1, 2.26);
}
mbx("fresh-white-paint", 17.18, 17.205, DOORY - 0.045, DOORY - 0.02, 1.76, 1.88);
mbx("gold-paint", 17.52, 17.56, DOORY - 0.08, DOORY - 0.02, 0.95, 1.25);
// lamps under the soffit
for (x = [6.2, 17.1]) material("fresh-white-paint") translate([x, 2.1, SOFFIT - 0.11]) cylinder(r1 = 0.08, r2 = 0.13, h = 0.1, $fn = 14);
// small window beside number 3's garage, set back
screen(21.4, 22.0, 1.17, 1.5, 2.26, 1, 1, "fresh-white-paint");

// ---------- roof ----------
for (b = [[3.2, 5.0, 5.3, 7.6], [9.3, 11.2, 5.3, 7.7], [18.6, 21.0, 5.5, 7.7]]) {
  mbx("render", b[0], b[1], b[2], b[3], ROOF - 0.1, 9.52);
  mbx("lead", b[0] - 0.05, b[1] + 0.05, b[2] - 0.05, b[3] + 0.05, 9.5, 9.6);
}
for (v = [[7, 7, 10.3], [14.3, 6.6, 9.3], [16, 7.3, 9.8]]) material("iron") translate([v[0], v[1], ROOF - 0.1]) cylinder(r = 0.08, h = v[2] - ROOF + 0.1, $fn = 8);

// ---------- back ----------
// Which windows there are, and their order, are seen in a photograph that isn't openly licensed. Their sizes are judged
// by eye within the measured wall. The balconies stand where the laser survey finds them.
// Each window begins at its side nearest number 3, and its lights are listed from there: [x, bottom, top, widths].
LONG = [0.5, 1.7, 0.4, 0.5, 1.7, 0.4, 0.5, 1.6, 0.4];          // the long window at the top
DOORS = [for (i = [0:9]) 0.77];                                // glazed doors to the main balcony
BACK = [
  [21.5, 6.5, 7.75, [0.6, 1.2]], [18.9, 6.5, 7.75, [0.5, 1.5, 0.5]], [15.6, 6.5, 7.75, LONG],
  [6.7, 6.5, 7.75, [0.5, 0.8]], [4.6, 6.5, 7.75, [0.9, 0.5]],
  [21.5, 3.6, 4.85, [0.55, 0.55]], [19.9, 3.8, 5.42, [0.65, 1.35, 0.6]], [15.6, 2.92, 5.42, DOORS],
  [6.1, 3.8, 5.42, [0.5, 0.8, 0.7]], [3.5, 3.4, 4.6, [0.45]], [3.4, 4.95, 5.2, [0.25]],
  [21.5, 0.75, 1.95, [0.6, 1.2]], [18.9, 0.15, 1.95, [0.6, 0.65, 0.65, 0.6]],
  [15.1, 0.75, 1.95, [0.4, 1.0, 0.4]], [12.5, 0.75, 1.95, [0.4, 0.95, 0.4]], [10.0, 0.75, 1.95, [0.4, 1.0, 0.4]],
  [6.7, 0.75, 1.95, [0.6, 2.2, 0.7]],
];
GARDEN = [15.2, 7.9, -2.55, -0.35];                            // timber screen of number 2's garden room
function total(v, n) = n == 0 ? 0 : v[n - 1] + total(v, n - 1);
function back_windows() = concat(
  [for (w = BACK) [w[0] - total(w[3], len(w[3])), w[0], w[1], w[2]]], [[GARDEN[1], GARDEN[0], GARDEN[2], GARDEN[3]]]);

module cloth(x0, x1, z0, z1) {   // a curtain drawn to one side, behind the frame
  n = max(2, round((x1 - x0) / 0.12));
  s = (x1 - x0) / n;
  mbx("white-render", x0, x1, D - 0.09, D - 0.07, z0, z1);
  for (i = [0:n - 1]) mbx("aluminium", x0 + (i + 0.6)*s, x0 + (i + 0.85)*s, D - 0.08, D - 0.066, z0, z1);
}
for (w = BACK) {
  n = len(w[3]);
  end = w[0] - total(w[3], n);
  mbx("window-glass", end, w[0], D - 0.12, D - 0.08, w[1], w[2]);
  for (i = [0:n]) mbx("fresh-white-paint", w[0] - total(w[3], i) - 0.03, w[0] - total(w[3], i) + 0.03, D - 0.11, D + 0.01, w[1], w[2]);
  for (z = [w[1] + 0.03, w[2] - 0.03]) mbx("fresh-white-paint", end, w[0], D - 0.115, D + 0.005, z - 0.03, z + 0.03);
}
for (c = [[15.1, 15.55, 6.5], [12.5, 13.0, 6.5], [9.9, 10.4, 6.5], [7.95, 8.3, 6.5]]) cloth(c[0], c[1], c[2] + 0.06, 7.69);
for (c = [[15.1, 15.55], [13.0, 13.6], [10.3, 10.75], [7.95, 8.4], [19.4, 19.85], [4.15, 4.5]])
  cloth(c[0], c[1], c[0] < 15.6 && c[0] > 7 ? 2.98 : 3.86, 5.36);
for (x = [14.75, 13.35, 12.15, 10.8, 9.65, 8.25, 18.45, 16.45]) cloth(x, x + 0.33, x > 16 ? 0.21 : 0.81, 1.89);
// pale glass panels under the two tall windows
for (e = [[17.3, 19.9], [4.1, 6.1]]) {
  mbx("fresh-white-paint", e[0] - 0.03, e[1] + 0.03, D - 0.05, D + 0.01, 2.62, 3.8);
  mbx("pale-blue-render", e[0] + 0.03, e[1] - 0.03, D - 0.02, D + 0.02, 2.68, 3.77);
}

// thin course over the main floor, and the edges of the concrete floors
mbx("lead", 4.0, 20.3, D - 0.05, D + 0.12, 5.5, 5.6);
for (e = [[15.9, 20.3], [4.0, 7.2]]) mbx("weathered-concrete", e[0], e[1], D - 0.05, D + 0.16, 2.46, 2.6);
mbx("weathered-concrete", 4.0, 15.4, D - 0.05, D + 0.12, -0.35, -0.2);

// garden room of number 2: warm timber, with small lights along the top
mbx("window-glass", GARDEN[1], GARDEN[0], D - 0.12, D - 0.08, GARDEN[2], GARDEN[3]);
for (z = [GARDEN[2] + 0.06, -0.78, GARDEN[3] - 0.05]) mbx("larch-boards", GARDEN[1], GARDEN[0], D - 0.11, D + 0.02, z - 0.05, z + 0.05);
for (x = [7.95, 9.7, 11.5, 13.35, 15.15]) mbx("larch-boards", x - 0.05, x + 0.05, D - 0.105, D + 0.015, GARDEN[2], GARDEN[3]);
mbx("larch-boards", 9.75, 9.95, D - 0.1, D, GARDEN[2], -0.78);
for (c = [[14.75, 15.1], [12.55, 13.25], [10.05, 10.7]]) cloth(c[0], c[1], GARDEN[2] + 0.12, -0.84);

// balconies: concrete floors, wire mesh and a timber handrail. [from, to, floor, how far out]
for (t = [[7.2, 15.9, 2.9, 1.3], [16.0, 18.7, 0.1, 1.0]]) {
  y = D + t[3];
  mbx("weathered-concrete", t[0], t[1], D - 0.05, y, t[2] - 0.2, t[2]);
  material("aluminium") {   // fine square mesh, drawn several times coarser than it is
    for (z = [t[2] + 0.18 : 0.13 : t[2] + 0.78]) {
      bx(t[0] + 0.05, t[1] - 0.05, y - 0.066, y - 0.058, z, z + 0.008);
      for (x = [t[0] + 0.05, t[1] - 0.06]) bx(x, x + 0.008, D, y - 0.06, z, z + 0.008);
    }
    for (x = [t[0] + 0.13 : 0.13 : t[1] - 0.1]) bx(x, x + 0.008, y - 0.066, y - 0.058, t[2] + 0.1, t[2] + 0.82);
    for (v = [D + 0.13 : 0.13 : y - 0.1], x = [t[0] + 0.05, t[1] - 0.06]) bx(x, x + 0.008, v, v + 0.008, t[2] + 0.1, t[2] + 0.82);
  }
  n = round((t[1] - t[0]) / 1.45);
  material("aluminium") {
    for (i = [0:n]) let (x = t[0] + 0.06 + i*(t[1] - t[0] - 0.12)/n) bar([x, y - 0.06, t[2] - 0.05], [x, y - 0.06, t[2] + 1], 0.04);
    for (z = [0.1, 0.82]) bar([t[0] + 0.06, y - 0.06, t[2] + z], [t[1] - 0.06, y - 0.06, t[2] + z], 0.03);
  }
  material("dark-timber") {
    bx(t[0], t[1], y - 0.1, y - 0.02, t[2] + 0.98, t[2] + 1.04);
    for (x = [t[0], t[1] - 0.08]) bx(x, x + 0.08, D, y - 0.05, t[2] + 0.98, t[2] + 1.039);
  }
}
