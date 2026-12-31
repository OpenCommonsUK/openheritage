use <openheritage-1.scad>

// Heights are metres above the sea (laser survey); x runs east along the church, y north.
WALL = "ragstone";            // the older work: small rough stones, grey and buff
NEW = "granite-courses";           // the work of the 1870s
DRESS = "pale-granite";
BUFF = "golden-stone";       // the orange-lichened parapets of the Lady Chapel
FLAT = "pale-granite"; // flat roofs and terraces
COURT = "pale-granite";      // the smooth floor of the south-east court

// The ground as built (ground.png) less 0.5 m, every 2 m from x -32, y -26. Walls end here, so none hangs below the rock.
GROUND = [
  [37.8,38.9,39.8,40.9,41.7,36.4,37.2,37.5,37.7,38.1,38.8,38.2,35.7,35.3,34.9,34.8,34.9,34.8,33.9,33.6,32.3,31.2,30.2,30.0,29.2,28.4,28.1,28.0,27.8,27.3,27.7,27.9,27.6,27.5,29.7],
  [42.7,43.3,43.8,44.0,44.3,45.1,43.6,43.7,44.5,45.8,47.0,43.0,39.8,38.5,38.1,38.3,38.8,39.3,38.4,38.0,37.6,36.5,35.1,34.5,33.9,33.3,32.9,31.5,29.9,29.2,29.0,29.3,29.8,31.4,33.5],
  [43.7,44.2,44.6,44.9,45.2,46.3,47.4,48.1,48.5,48.7,48.8,49.0,45.6,44.1,44.0,43.5,46.8,46.5,43.8,43.5,42.0,41.5,40.4,40.7,41.3,40.7,38.6,38.1,36.2,33.5,32.4,33.1,35.6,36.0,35.0],
  [45.2,45.6,45.8,45.9,46.3,47.2,48.3,49.4,50.1,50.2,50.2,50.4,50.6,50.7,50.1,49.9,50.8,50.9,49.9,48.0,46.2,48.1,48.9,48.4,47.7,45.2,42.6,42.1,40.4,38.0,35.9,36.1,38.9,37.4,35.9],
  [47.3,47.3,47.4,47.6,48.2,49.2,50.3,51.7,52.5,52.6,52.5,52.3,52.0,52.3,52.6,53.3,53.5,52.9,49.5,48.7,48.7,49.2,48.3,47.3,48.6,46.3,45.2,43.9,41.8,40.2,38.5,40.1,38.3,36.0,36.4],
  [49.4,49.3,49.0,49.2,49.7,50.6,52.1,53.4,54.2,54.5,54.2,53.6,53.3,53.8,54.4,55.2,55.5,55.6,52.1,52.8,51.3,50.6,50.0,49.1,48.8,49.2,49.8,49.4,45.4,42.7,41.2,42.6,41.4,37.7,36.9],
  [50.6,50.6,50.4,50.3,50.8,52.1,53.4,54.5,55.9,56.3,55.6,54.7,54.4,55.0,56.0,57.0,57.4,57.4,57.5,58.1,57.1,58.1,60.5,55.2,53.9,55.7,57.9,56.0,50.5,45.3,42.8,42.8,42.9,41.4,38.1],
  [51.7,51.8,51.7,51.8,52.4,53.4,54.7,56.3,57.7,57.6,56.5,55.7,55.6,56.3,57.6,58.8,59.2,59.2,59.3,59.8,60.7,61.5,62.0,62.1,62.1,62.0,62.1,58.8,52.0,46.4,43.0,42.7,42.8,42.3,41.4],
  [52.8,53.1,53.4,53.7,53.9,54.6,56.0,57.5,58.6,58.6,57.5,56.8,56.8,57.6,59.1,60.4,61.1,61.1,61.0,61.3,61.8,62.1,62.1,62.1,62.1,62.1,62.1,60.0,52.7,47.0,43.2,42.7,43.5,42.4,42.0],
  [54.1,54.4,54.8,55.2,55.5,56.2,57.2,58.3,59.1,59.4,58.6,57.8,58.0,59.0,60.5,61.7,62.1,62.1,62.1,62.1,62.2,62.2,62.1,62.1,62.1,62.1,62.1,61.1,50.5,47.9,44.7,43.0,42.9,42.7,42.6],
  [55.3,55.5,55.7,56.0,56.5,57.3,57.9,58.8,59.6,60.2,59.6,58.8,59.1,60.4,61.8,62.5,62.4,62.2,62.1,62.2,62.2,62.2,62.1,62.1,62.1,62.1,62.1,62.0,51.4,48.4,49.3,47.0,43.0,42.2,41.3],
  [55.7,55.8,55.9,56.2,57.2,58.4,58.6,59.3,60.1,60.9,60.6,59.8,60.3,61.8,62.8,62.9,62.7,62.5,62.5,62.4,62.3,62.2,62.1,62.1,62.1,62.1,62.1,58.5,51.9,49.0,50.8,51.4,48.7,45.3,42.2],
  [56.0,56.0,56.2,56.4,57.5,59.2,59.4,59.7,60.5,61.4,61.5,61.0,61.8,62.9,63.3,63.2,63.0,62.9,62.9,62.8,62.6,62.4,62.2,62.1,62.1,62.1,62.0,58.1,52.7,51.7,52.5,52.3,52.1,50.8,46.9],
  [56.2,56.3,56.4,56.7,57.9,59.7,60.4,60.6,61.1,61.9,62.2,62.2,63.1,63.6,63.6,63.5,63.3,63.3,63.3,63.2,63.0,62.7,62.4,62.2,62.1,62.1,62.1,61.0,57.2,52.4,53.1,52.9,52.6,52.3,51.5],
  [56.4,56.5,56.6,57.1,58.2,60.0,61.2,61.4,61.7,62.3,62.9,63.4,63.9,64.0,63.9,63.7,63.6,63.7,63.7,63.6,63.3,63.0,62.7,62.3,62.1,62.1,62.0,60.9,55.2,52.8,53.5,53.3,53.0,52.7,52.2],
  [56.8,56.8,57.1,57.8,59.1,60.5,61.4,61.9,62.3,62.7,63.4,64.1,64.3,64.3,64.2,64.0,64.0,64.1,64.1,63.9,63.7,63.4,63.0,62.4,62.0,61.9,61.8,61.1,54.3,53.0,53.7,53.5,53.3,52.9,52.4],
  [57.7,58.0,58.3,58.9,59.9,60.7,61.3,61.9,62.4,63.0,63.6,64.3,64.4,64.4,64.3,64.2,64.2,64.3,64.3,64.2,64.0,63.7,63.2,62.3,61.5,61.4,61.2,60.5,54.8,54.7,54.1,53.7,53.4,53.1,52.6],
  [58.0,58.5,59.0,59.5,60.0,60.5,61.3,62.0,62.7,63.3,64.0,64.2,64.2,64.3,64.2,64.2,64.2,64.2,64.2,64.1,64.1,63.9,63.4,62.0,61.2,60.8,60.6,59.5,56.5,54.9,54.3,54.1,53.8,53.5,53.0],
  [57.6,58.2,58.8,59.1,59.4,59.8,60.3,61.5,62.7,63.6,64.1,64.2,64.2,64.2,64.2,64.2,64.1,64.1,64.1,64.1,64.1,64.0,63.4,61.9,60.7,60.3,59.9,58.6,56.4,54.9,54.5,54.4,54.2,54.0,53.7],
  [57.2,57.7,58.3,58.5,58.7,58.9,59.3,60.3,61.7,63.0,63.9,64.2,64.2,64.2,64.2,64.1,64.1,64.1,64.1,64.0,63.8,63.4,62.7,61.5,60.3,59.8,59.2,57.9,56.0,54.9,54.8,54.7,54.6,54.3,54.0],
  [56.7,57.2,57.6,58.0,58.1,58.2,58.5,59.2,60.3,61.9,63.4,64.1,64.1,63.9,63.0,63.6,63.5,63.6,63.8,63.0,61.5,59.9,59.2,59.9,59.6,59.1,58.4,57.3,55.7,55.1,55.0,54.7,54.6,54.5,54.1],
  [56.2,56.6,57.0,57.4,57.7,57.8,57.9,58.2,58.9,60.6,62.2,62.4,62.1,61.4,59.0,60.3,59.3,58.4,57.7,57.8,57.6,57.2,57.2,57.8,57.8,57.5,56.8,56.1,55.3,55.0,54.8,54.6,54.4,54.4,54.1],
  [55.7,56.0,56.4,56.8,57.3,57.7,57.7,57.8,58.2,59.4,60.3,60.3,60.2,59.3,58.4,57.2,57.2,57.6,58.2,58.2,57.9,57.1,56.6,56.1,55.6,55.4,55.2,55.0,54.8,54.7,54.5,54.4,54.3,54.2,54.0],
  [54.8,55.0,55.4,56.0,56.6,57.5,57.7,57.8,57.9,58.3,58.5,58.8,58.7,58.1,57.5,57.0,56.7,56.8,56.6,56.6,56.3,55.9,55.7,55.4,55.1,55.0,54.9,54.7,54.6,54.5,54.4,54.3,54.2,54.1,53.9],
  [53.7,54.2,54.4,54.9,55.4,56.4,56.6,57.3,57.3,57.2,57.1,57.3,57.1,56.8,56.6,55.8,55.6,56.1,56.4,56.3,56.0,55.7,55.4,55.1,54.9,54.8,54.7,54.6,54.4,54.3,54.3,54.1,54.1,54.0,53.9],
  [52.2,52.4,52.8,52.7,51.7,50.9,49.7,48.6,52.8,53.8,54.6,55.9,55.9,55.9,55.6,55.1,55.3,56.0,56.3,56.2,55.9,55.5,55.1,54.9,54.7,54.6,54.4,54.2,54.1,54.1,54.1,54.1,54.1,54.0,53.8],
  [50.4,50.6,50.8,49.6,48.6,48.1,47.4,47.2,47.4,47.7,49.9,52.8,55.1,55.1,55.0,54.9,55.2,55.9,56.0,55.9,55.6,55.2,54.8,54.6,54.4,54.0,53.9,53.6,53.4,53.4,53.6,53.7,53.9,53.9,53.7],
  [49.3,49.3,49.2,49.0,48.8,48.2,47.6,47.8,47.6,47.5,48.4,49.4,54.5,54.7,54.8,54.9,55.0,55.3,55.2,55.2,55.0,54.5,54.2,53.9,53.7,53.1,53.0,52.8,52.6,52.6,52.5,53.0,53.5,53.5,52.9],
  [49.0,48.6,48.4,48.3,48.1,47.8,47.5,47.3,47.4,47.9,48.4,46.9,53.3,54.0,54.4,54.7,54.9,55.0,54.9,54.8,54.5,53.8,53.2,52.8,52.4,52.2,52.0,51.9,51.7,51.5,51.3,51.6,52.3,52.2,51.6],
  [49.2,48.7,48.3,48.1,47.8,47.5,47.1,46.8,46.8,46.8,47.0,45.8,47.2,52.6,53.9,54.3,54.6,54.4,53.9,53.6,53.2,52.7,52.3,51.9,51.6,51.4,51.2,51.1,50.9,50.4,50.1,50.1,50.3,50.4,50.3],
];
module under_ground() {
  nx = len(GROUND[0]); ny = len(GROUND); n = nx * ny;
  pts = concat([ for (j = [0:ny-1]) for (i = [0:nx-1]) [-32 + 2*i, -26 + 2*j, GROUND[j][i]] ],
               [ for (j = [0:ny-1]) for (i = [0:nx-1]) [-32 + 2*i, -26 + 2*j, 20] ]);
  top = [ for (j = [0:ny-2]) for (i = [0:nx-2]) let (a = j*nx+i) each [[a, a+nx, a+nx+1], [a, a+nx+1, a+1]] ];
  bottom = [ for (f = top) [f[0]+n, f[2]+n, f[1]+n] ];
  rim = concat([ for (i = [0:nx-2]) [i, i+1] ], [ for (j = [0:ny-2]) [j*nx+nx-1, j*nx+2*nx-1] ],
               [ for (i = [nx-2:-1:0]) [(ny-1)*nx+i+1, (ny-1)*nx+i] ], [ for (j = [ny-2:-1:0]) [(j+1)*nx, j*nx] ]);
  sides = [ for (e = rim) [e[0], e[1], e[1]+n, e[0]+n] ];
  material(WALL) polyhedron(pts, concat(top, bottom, sides), convexity = 6);
}

// A window is [distance along the face, sill, width, height, lights, kind].
// The face runs from a to b with the outside on the right.
module holes(a, b, list, depth = 0.22, fill = "leaded-panes") {
  for (w = list) stand(a, b) translate([w[0], 0, w[1]])
    opening(w[5] == undef ? "flat" : w[5], w[2], w[3], depth = depth, fill = fill, sides = DRESS,
            ring = (w[5] == undef ? undef : DRESS), ring_width = 0.18);
}
module bars(a, b, list, stone = DRESS) {
  material(stone) stand(a, b) for (w = list) translate([w[0], 0, w[1]]) {
    if (w[4] > 1) for (i = [1 : w[4] - 1]) translate([-w[2] / 2 + i * w[2] / w[4], 0.1, w[3] / 2])
      cube([0.11, 0.14, w[3] - (w[5] == undef ? 0 : 0.5)], center = true);
    if (w[5] == undef) {
      box([-w[2] / 2 - 0.16, -0.09, w[3]], [w[2] / 2 + 0.16, 0.05, w[3] + 0.16]);  // head
      box([-w[2] / 2 - 0.12, -0.11, -0.14], [w[2] / 2 + 0.12, 0.05, 0.01]);        // sill
    }
  }
}
module block(x0, y0, x1, y1, z0, z1, stone = WALL) { material(stone) box([x0, y0, z0], [x1, y1, z1]); }
module paving(x0, y0, x1, y1, z) { material(FLAT) box([x0 + 0.2, y0 + 0.2, z - 0.1], [x1 - 0.2, y1 - 0.2, z + 0.06]); }
function rect(x0, y0, x1, y1, e = 0.1) = [[x0 - e, y0 - e], [x1 + e, y0 - e], [x1 + e, y1 + e], [x0 - e, y1 + e]];
// embattled parapet standing on a flat roof at z
module crenels(path, z, high = 1, closed = true, stone = WALL, merlon = 1.1, gap = 0.6) {
  material(stone) battlements(path, 0.45, z - 0.35, z + high * 0.55, z + high, merlon = merlon, gap = gap, closed = closed, cap = 0);
  material(DRESS) for (i = [0 : len(path) - (closed ? 1 : 2)]) bar([path[i][0], path[i][1], z - 0.25], [path[(i + 1) % len(path)][0], path[(i + 1) % len(path)][1], z - 0.25], 0.22);
}
module cross(p, h = 1.2) { material(DRESS) translate(p) { box([-0.1, -0.1, 0], [0.1, 0.1, h]); box([-0.12, -0.4, h * 0.55], [0.12, 0.4, h * 0.75]); } }
// a tall round or eight-sided chimney, from z0 to its top
module flue(p, z0, top, r = 0.55, sides = 8, stone = DRESS) {
  material(stone) translate([p[0], p[1], z0]) {
    cylinder(r = r * 1.45, h = (top - z0) * 0.3, $fn = sides);
    translate([0, 0, (top - z0) * 0.3 - 0.01]) cylinder(r1 = r * 1.45, r2 = r, h = 0.7, $fn = sides);
    cylinder(r = r, h = top - z0, $fn = sides);
    translate([0, 0, top - z0 - 1]) cylinder(r = r * 1.2, h = 0.2, $fn = sides);
    translate([0, 0, top - z0 - 0.35]) cylinder(r1 = r, r2 = r * 1.3, h = 0.25, $fn = sides);
    translate([0, 0, top - z0 - 0.11]) cylinder(r = r * 1.3, h = 0.35, $fn = sides);
  }
}

// ---------- church ----------
C_N = [ for (x = [-3.4, -0.2, 4.6, 7.6]) [9.9 - x, 67.8, 1.1, 2.4, 2, "pointed"] ];  // commons-202902297
DOOR = -8.4;               // the middle of the great north door
C_S = [ for (x = [-10, -6.5, 5.5, 8]) [x + 14, 68.4, 1.2, 2.9, 2, "pointed"] ];
C_E = [ [3.15, 68.3, 1.2, 3, 2, "pointed"], [6.35, 68.3, 1.2, 3, 2, "pointed"] ];
module church() {
  openings() {
    union() {
      block(-14, -3.5, 9.95, 6, 58, 72.3);
      stand([10, -3.5], [10, 6]) translate([4.75, 0, 0])
        gable(9.5, 72.3, 75, WALL, coping = DRESS, up = 0.4, thick = 0.5, foot = 66);
    }
    holes([9.9, 6], [-14, 6], C_N);
    stand([9.9, 6], [-14, 6]) {
      translate([9.9 - DOOR, 0, 66]) opening("pointed", 2, 2.7, depth = 0.7, fill = "shadow", sides = DRESS, ring = DRESS, ring_width = 0.3);
      translate([0.9, 0, 64.7]) opening("pointed", 1, 2.1, depth = 0.6, fill = "shadow", sides = DRESS, ring = DRESS);
    }
    holes([-14, -3.5], [9.9, -3.5], C_S);
    holes([10, -3.5], [10, 6], C_E);
    stand([10, -3.5], [10, 6]) translate([4.75, 0, 71.7]) opening("circle", 2.1, 2.1, depth = 0.25, fill = "leaded-panes", sides = DRESS, ring = DRESS);
  }
  bars([9.9, 6], [-14, 6], C_N); bars([-14, -3.5], [9.9, -3.5], C_S); bars([10, -3.5], [10, 6], C_E);
  // the north door: a square moulded frame round the arch, on a platform with steps and balustrades
  material(DRESS) stand([9.9, 6], [-14, 6]) translate([9.9 - DOOR, 0, 0]) {
    for (i = [0 : 1]) for (x = [-1, 1]) box([x * (1.75 + i * 0.3) - 0.15, -0.14 - i * 0.12, 66], [x * (1.75 + i * 0.3) + 0.15, 0.05, 69.6 + i * 0.3]);
    for (i = [0 : 1]) box([-1.9 - i * 0.3, -0.14 - i * 0.12, 69.3 + i * 0.3], [1.9 + i * 0.3, 0.05, 69.6 + i * 0.3]);
  }
  material("worn-flagstone") {
    box([DOOR - 2.3, 5.9, 60], [DOOR + 1.6, 8, 65.95]);
    for (i = [0 : 6]) box([DOOR + 1.55, 5.95, 60], [DOOR + 1.9 + i * 0.34, 7.9, 65.75 - i * 0.18]);
  }
  balustrade([[DOOR - 2.2, 7.85, 65.95], [DOOR + 1.6, 7.85, 65.95], [DOOR + 4, 7.85, 64.75]], height = 1, stone = DRESS, gap = 0.32, pier = 3);
  // stones that stand out over the heads of the windows
  material(DRESS) for (f = [[[9.9, 6], [-14, 6], C_N], [[-14, -3.5], [9.9, -3.5], C_S], [[10, -3.5], [10, 6], C_E]]) stand(f[0], f[1]) for (w = f[2])
    for (k = [-1, 1]) { bar([w[0] + k * (w[2] / 2 + 0.2), -0.08, w[1] + w[3] * 0.62], [w[0] + k * w[2] * 0.3, -0.08, w[1] + w[3] * 0.93], 0.16);
      bar([w[0] + k * w[2] * 0.3, -0.08, w[1] + w[3] * 0.93], [w[0], -0.08, w[1] + w[3] + 0.28], 0.16); }
  // wheel tracery of the rose window
  material(DRESS) translate([9.88, 1.25, 72.75]) for (a = [0 : 30 : 150]) rotate([a, 0, 0]) cube([0.1, 2.1, 0.09], center = true);
  house([-13.6, -3.1], [-2.6, 5.55], 72.2, 74, walls = WALL, roof = "slate", overhang = 0, base = 71.5);
  house([2.6, -3.1], [9.6, 5.55], 72.2, 75, walls = WALL, roof = "slate", overhang = 0, base = 71.5);
  for (s = [[[-14, -3.6], [9.9, -3.6]], [[9.9, 6.1], [-14, 6.1]]]) crenels(s, 72.3, 0.75, false);
  cross([9.75, 1.25, 75.4]);
}

// ---------- tower, stair turret and flag ----------
// The Union flag as thin plates, each a little thicker than the one under it so that both faces show them.
module plate(w, h, t, turn = 0) { rotate([0, turn, 0]) cube([w, t, h], center = true); }
module union_flag(w, h) {
  d = norm([w, h]); a = atan2(h, w);
  material("deep-blue-paint") plate(w, h, 0.08);
  intersection() {
    material("fresh-white-paint") plate(w, h, 0.2);
    for (t = [a, -a]) material("fresh-white-paint") plate(d, h * 0.2, 0.11 + t * 0.0001, t);
  }
  intersection() {
    material("red-paint") plate(w, h, 0.2);
    for (t = [a, -a]) material("red-paint") plate(d, h * 0.08, 0.13 + t * 0.0001, t);
  }
  material("fresh-white-paint") { plate(w, h * 0.34, 0.15); plate(h * 0.34, h, 0.152); }
  material("red-paint") { plate(w + 0.002, h * 0.2, 0.17); plate(h * 0.2, h + 0.002, 0.172); }
}
BELL = [1.1, 75.8, 1.1, 1.8, 2, "pointed"];
module tower_() {
  openings() {
    block(-2.9, -2.5, 2.6, 4.85, 66, 80.6);
    holes([-2.9, -2.5], [2.6, -2.5], [[2.8, BELL[1], BELL[2], BELL[3], 2, "pointed"]], fill = "louvres");
    holes([2.6, 4.85], [-2.9, 4.85], [[3.6, BELL[1], BELL[2], BELL[3], 2, "pointed"]], fill = "louvres");
    holes([2.6, -2.5], [2.6, 4.85], [[2.8, BELL[1], BELL[2], BELL[3], 2, "pointed"]], fill = "louvres");
    holes([-2.9, 4.85], [-2.9, -2.5], [[3.6, BELL[1], BELL[2], BELL[3], 2, "pointed"]], fill = "louvres");
  }
  bars([-2.9, -2.5], [2.6, -2.5], [[2.8, 75.8, 1.1, 1.8, 2, "pointed"]]);
  bars([2.6, -2.5], [2.6, 4.85], [[2.8, 75.8, 1.1, 1.8, 2, "pointed"]]);
  bars([-2.9, 4.85], [-2.9, -2.5], [[3.6, 75.8, 1.1, 1.8, 2, "pointed"]]);
  paving(-2.9, -2.5, 2.6, 4.85, 80.55);
  crenels(rect(-2.9, -2.5, 2.6, 4.85, 0.12), 80.6, 0.8, merlon = 0.9, gap = 0.55);
  block(1.1, 2.9, 3.5, 6.04, 72, 82.2);
  crenels(rect(1.1, 2.9, 3.5, 6.04, 0.1), 82.2, 0.9, merlon = 0.6, gap = 0.4);
  material("white-paint") bar([2.3, 4.6, 82], [2.3, 4.6, 88.5], 0.14);
  translate([3.9, 4.6, 87.5]) union_flag(3, 1.8);
}

// ---------- the west (entrance) range ----------
W_C = [ [2.2, 66.3, 2, 1.5, 3], [6.9, 66.9, 2.6, 1.5, 4] ];
W_N = [ [4, 69.6, 1.8, 1.7, 3], [3.2, 65.4, 1.2, 1.7, 2] ];
W_NN = [ [2.5, 69.6, 1.8, 1.6, 3], [2.5, 58.2, 1.8, 3, 3, "round"], [1.2, 54, 0.9, 1.4, 2] ];
W_S = [ [2.1, 68.2, 1.2, 1.8, 2, "pointed"], [2.1, 59.5, 0.7, 1.2, 1] ];
module west_range() {
  block(-14.1, -5, -12, -2.9, 54, 68.7);  // the low corner between the library and the hall
  openings() { union() { block(-19, -5, -14, 16, 54, 72.05); block(-14.1, -3, -12, 5.9, 54, 72.05); block(-14.1, 5.8, -13.1, 16, 54, 72.05); block(-13.2, 5.8, -12.3, 11.2, 54, 70.2); }
    holes([-19, 8], [-19, -1], W_C);
    stand([-19, 8], [-19, -1]) translate([3.6, 0, 61.6]) opening("pointed", 1.3, 2.3, depth = 0.5, fill = "door", sides = DRESS, ring = DRESS, ring_width = 0.3);
  }
  bars([-19, 8], [-19, -1], W_C);
  material(DRESS) stand([-19, 8], [-19, -1]) { box([1.3, -0.14, 62], [2.6, 0.05, 63.3]); box([0, -0.2, 64.6], [9, 0.05, 64.85]); }
  // small slits in the merlons
  material("window-glass") stand([-19.12, 8], [-19.12, -1]) for (a = [1 : 1.7 : 8]) box([a, -0.03, 71.7], [a + 0.3, 0.1, 72.05]);
  crenels([[-19.1, -5.1], [-13.9, -5.1], [-13.9, -3.1], [-11.9, -3.1], [-11.9, 6], [-13, 6], [-13, 16.1], [-19.1, 16.1]], 72.05, 0.55);
  // north tower with shaped gables
  openings() {
    union() {
      block(-21.95, 8, -17, 15.95, 54, 72);
      stand([-22, 16], [-22, 8]) translate([4, 0, 0]) gable(8, 72, 74.8, WALL, coping = DRESS, kind = "shaped", up = 0.3, thick = 0.5, foot = 54);
      stand([-17, 16], [-22, 16]) translate([2.5, 0, 0]) gable(5, 72, 74.4, WALL, coping = DRESS, kind = "shaped", up = 0.3, thick = 0.5, foot = 54);
    }
    holes([-22, 16], [-22, 8], W_N);
    holes([-17, 16], [-22, 16], W_NN);
  }
  bars([-22, 16], [-22, 8], W_N); bars([-17, 16], [-22, 16], W_NN);
  house([-21.6, 8.4], [-17, 15.6], 71.9, 73, walls = WALL, roof = "slate", overhang = 0, base = 70);
  flue([-21.6, 12], 73.5, 76.4, 0.42);
  flue([-19.5, 15.6], 73, 75.8, 0.42);
  stand([-22, 16], [-22, 8]) translate([7.1, 0, 0]) material(WALL) buttress(1.5, [[1.3, 63.5], [0.7, 68]], base = 54);
  // oriel above the arched window on the north face
  stand([-17, 16], [-22, 16]) translate([2.5, 0, 0]) {
    material(DRESS) for (i = [0 : 2]) box([-0.7 - i * 0.2, -0.3 - i * 0.2, 62.3 + i * 0.3], [0.7 + i * 0.2, 0.1, 62.65 + i * 0.3]);
    bay(2.4, 0.8, 65.6, DRESS, foot = 63.1) translate([0, 0, 63.5]) mullioned_window($wide - 0.2, 1.4, lights = 2, stone = DRESS);
  }
  // south tower with its oriel on corbels
  openings() { block(-21.8, -5.05, -18, -0.8, 53, 70.6); holes([-21.8, -0.8], [-21.8, -5.05], W_S);
    holes([-21.8, -5.05], [-18, -5.05], [[2.5, 67.5, 1.2, 1.7, 2]]); }
  bars([-21.8, -0.8], [-21.8, -5.05], W_S); bars([-21.8, -5.05], [-18, -5.05], [[2.5, 67.5, 1.2, 1.7, 2]]);
  stand([-21.8, -0.8], [-21.8, -5.05]) translate([2.1, 0, 0]) {
    material(DRESS) for (i = [0 : 3]) box([-0.6 - i * 0.18, -0.25 - i * 0.2, 62.2 + i * 0.32], [0.6 + i * 0.18, 0.1, 62.56 + i * 0.32]);
    bay(2.3, 0.9, 66.3, DRESS, rise = 0.5, foot = 63.45) translate([0, 0, 63.9]) mullioned_window($wide - 0.18, 1.8, lights = 2, stone = DRESS);
  }
  crenels(rect(-21.8, -5.05, -18, -0.8), 70.6, 1.2, merlon = 0.8, gap = 0.5);
  flue([-18.6, -1.2], 70, 76, 0.55);
  flue([-18.4, -4.6], 70, 75.4, 0.55);
  flue([-18.6, 8.2], 70, 76.2, 0.42);
}

// ---------- south-west block and library ----------
SW_W = [ [3.9, 62.6, 2, 1.5, 3], [2, 57.5, 0.9, 1.3, 2], [5.5, 57.5, 0.9, 1.3, 2] ];
SW_S = [ [2, 62.5, 1.2, 1.5, 2], [5, 62.5, 1.2, 1.5, 2], [2, 57.5, 0.8, 1.3, 1], [5, 57.5, 1.2, 1.5, 2] ];
LIB_S = [ [2.5, 63.8, 1.3, 1.5, 2], [7, 63.8, 1.3, 1.5, 2], [3.5, 59.5, 0.8, 1.2, 1], [7.5, 59.5, 0.8, 1.2, 1] ];
module south_west() {
  openings() {
    union() {
      house([-20, -11], [-14, -4.6], 66, 68.6, walls = WALL, roof = "slate", along = "y", base = 49);
      stand([-20, -11], [-14, -11]) translate([3, 0, 0]) gable(6, 66, 68.6, WALL, coping = DRESS, up = 0.35, foot = 49);
    }
    holes([-20, -4.6], [-20, -11], SW_W); holes([-20, -11], [-14, -11], SW_S);
  }
  bars([-20, -4.6], [-20, -11], SW_W); bars([-20, -11], [-14, -11], SW_S);
  openings() {
    union() {
      house([-14.2, -13.05], [-3.6, -4.6], 66.5, 70, walls = WALL, roof = "slate", along = "y", base = 49);
      stand([-14.2, -13.05], [-3.6, -13.05]) translate([5.3, 0, 0]) gable(10.6, 66.5, 70, WALL, coping = DRESS, up = 0.35, foot = 49);
    }
    holes([-14.2, -13.05], [-3.6, -13.05], LIB_S);
  }
  bars([-14.2, -13.05], [-3.6, -13.05], LIB_S);
  flue([-8.9, -5.2], 69, 72.6, 0.45);
}

// ---------- Chevy Chase Room and its plain south wall ----------
CH_S = [ for (x = [-4, -1, 2, 4.6]) [x + 6, 64.6, 0.6, 1.3, 1, "round"], [5, 61.3, 0.6, 1.2, 1, "round"], [8.4, 61.6, 0.6, 1.2, 1, "round"],
         [3, 56.5, 0.8, 1.1, 1], [8, 56.5, 0.8, 1.1, 1] ];
G_E = [ [2.9, 63.3, 2.6, 1.3, 4] ];
module chevy() {
  openings() { block(-6, -15.7, 12, -9, 32, 66.4);
    holes([-6, -15.7], [12, -15.7], CH_S);
    stand([-6, -15.7], [12, -15.7]) translate([14.3, 0, 58.6]) opening("round", 3.2, 3.6, depth = 1.6, fill = "shadow", sides = DRESS, ring = DRESS, ring_width = 0.35);
  }
  bars([-6, -15.7], [12, -15.7], CH_S);
  stand([-6, -15.7], [12, -15.7]) translate([14.3, 0, 0]) {
    material(DRESS) for (i = [0 : 2]) box([-0.7 - i * 0.25, -0.3 - i * 0.22, 62.9 + i * 0.3], [0.7 + i * 0.25, 0.1, 63.25 + i * 0.3]);
    bay(2.6, 0.95, 66.4, DRESS, rise = 0.5, foot = 63.7) translate([0, 0, 64.2]) mullioned_window($wide - 0.2, 1.6, lights = 2, stone = DRESS);
  }
  house([-5.55, -15.25], [11.55, -9.6], 66.7, 68.6, walls = WALL, roof = "slate", overhang = 0, base = 66);
  crenels(rect(-6, -15.7, 12, -9), 66.4, 1);
  // the gabled end on the court, with its oriel, a wide window below and an eight-sided chimney
  openings() {
    union() {
      material(NEW) box([11.6, -15.7, 55], [12.35, -8, 66.6]);
      material(NEW) box([11.6, -9.2, 66], [12.35, -8, 67.2]);
      stand([12.35, -15.7], [12.35, -8]) translate([2.9, 0, 0]) gable(5.8, 66.6, 69.7, NEW, coping = DRESS, up = 0.3, thick = 0.75, foot = 62);
    }
    holes([12.35, -15.7], [12.35, -8], G_E);
  }
  bars([12.35, -15.7], [12.35, -8], G_E);
  stand([12.35, -15.7], [12.35, -8]) translate([2.9, 0, 0]) {
    material(DRESS) for (i = [0 : 1]) box([-0.8 - i * 0.2, -0.16 - i * 0.18, 64.95 + i * 0.2], [0.8 + i * 0.2, 0.1, 65.2 + i * 0.2]);
    bay(2.1, 0.45, 67.4, DRESS, rise = 0.3, foot = 65.35) translate([0, 0, 65.55]) mullioned_window($wide - 0.16, 1.6, lights = 2, stone = DRESS);
    material(DRESS) { box([-0.16, 0.2, 69.8], [0.16, 0.5, 70.7]); translate([0, 0.35, 70.7]) cylinder(r1 = 0.24, r2 = 0.05, h = 0.4, $fn = 6); }
  }
  flue([11.3, -9.4], 65.5, 71.9, 0.42);
  translate([6, -13, 68]) chimney_stack([1.1, 0.8], 4, stone = WALL, cap = "moulded", trim = DRESS, pots = 1);
  // three small wings on the north side, and the courtyard floor
  house([-3.9, -9.2], [-0.4, -5.3], 66.9, 68.7, walls = WALL, roof = "slate", along = "y", base = 55);
  house([7.1, -10.5], [10.7, -7], 66.7, 68.9, walls = WALL, roof = "slate", along = "y", base = 55);
  block(2, -9.3, 5.7, -7, 55, 66.8); paving(2, -9.3, 5.7, -7, 66.9);
  block(-3.8, -8.2, 12.3, -5.2, 50, 63);
}

// ---------- link south of the church, rooms east of it ----------
R_E = [ [2, 63.9, 1.4, 1.7, 2], [5.2, 63.9, 0.9, 1.5, 1] ];
R_S = [ [1.6, 63.8, 1.4, 1.8, 2], [3.8, 63.8, 0.9, 1.8, 1] ];
module rooms() {
  block(-4.05, -5.5, 10.2, -3.3, 55, 66.6);
  paving(-4.05, -5.5, 10.2, -3.3, 66.7);
  crenels([[-4, -5.6], [10, -5.6]], 66.6, 0.7, false);
  openings() { block(10, -4.2, 15, 5.9, 55, 67.1); holes([15, -4.2], [15, 5.9], R_E); holes([10, -4.2], [15, -4.2], R_S); }
  bars([15, -4.2], [15, 5.9], R_E); bars([10, -4.2], [15, -4.2], R_S);
  paving(10, -4.2, 15, 5.9, 67.1);
  crenels(rect(10, -4.2, 15, 5.9), 67.1, 1, merlon = 0.8, gap = 0.5);
}

// ---------- Lady Chapel (the Blue Drawing Rooms) and its terrace ----------
TER = [[13, 3.6], [26.6, 3.6], [28, 6], [28, 12.3], [25.8, 14.6], [13, 14.6]];
ARCH_N = [ for (x = [15.6, 19.6, 23.4]) [25.8 - x, 58, 2.3, 5.6] ];
LC_N = [ for (x = [15.6, 19.2, 22.8]) [25 - x, 65.8, 1.7, 3.6, 2, "pointed"] ];
LC_S = [ for (x = [18.6, 22.6]) [x - 13, 65.9, 1.7, 3.5, 2, "pointed"] ];
LC_E = [ [3.5, 65.2, 2.5, 3.8, 3, "pointed"] ];
module lady_chapel() {
  openings() {
    material(NEW) translate([0, 0, 52]) linear_extrude(13.1) polygon(TER);
    for (w = ARCH_N) stand([25.8, 14.6], [13, 14.6]) translate([w[0], 0, w[1]]) opening("pointed", w[2], w[3], depth = 1.4, fill = "shadow", sides = DRESS, ring = DRESS, ring_width = 0.35);
    for (a = [6.9, 9.4, 11.9]) stand([13, 3.6], [26.6, 3.6]) translate([a, 0, 62.75]) opening("four-centred", 1.9, 1.5, depth = 1, fill = "shadow", sides = DRESS, ring = DRESS);
  }
  material(FLAT) translate([0, 0, 65]) linear_extrude(0.16) offset(delta = -0.25) polygon(TER);
  balustrade([[19.2, 3.8, 65.1], [26.5, 3.8, 65.1], [27.8, 6.1, 65.1], [27.8, 12.2, 65.1], [25.7, 14.4, 65.1], [13, 14.4, 65.1]], height = 1.1, stone = DRESS, gap = 0.45, pier = 3.4, kind = "square");
  for (p = [[26.5, 3.8], [27.8, 12.2], [25.7, 14.4]]) translate([p[0], p[1], 66]) material(DRESS) pinnacle(0.4, 1.5);
  // the stair up from the roof terrace
  material(DRESS) for (i = [0 : 7]) box([16.9, 0.6 + i * 0.38, 62.8], [18.8, 3.7, 63.25 + i * 0.25]);
  for (x = [16.9, 18.8]) material(DRESS) { bar([x, 0.6, 64.1], [x, 3.7, 66], 0.22); for (i = [0 : 6]) bar([x, 0.8 + i * 0.44, 63], [x, 0.8 + i * 0.44, 64.2 + i * 0.27], 0.14); }
  openings() {
    union() {
      block(13, 6.05, 24.95, 12.95, 64.5, 69.6);
      stand([25, 6], [25, 13]) translate([3.5, 0, 0]) gable(7, 69.6, 72, WALL, coping = BUFF, up = 0.7, thick = 0.5, foot = 64.5);
    }
    holes([25, 13], [13, 13], LC_N); holes([13, 6], [25, 6], LC_S); holes([25, 6], [25, 13], LC_E);
  }
  bars([25, 13], [13, 13], LC_N); bars([13, 6], [25, 6], LC_S); bars([25, 6], [25, 13], LC_E);
  // the carved panel under the cross: a moulded frame with a shield, two supporters and a crest
  stand([25, 6], [25, 13]) translate([3.5, 0, 0]) {
    material(BUFF) {
      box([-1.15, -0.08, 69.25], [1.15, 0.05, 70.75]);
      for (z = [69.2, 70.72]) box([-1.3, -0.18, z], [1.3, 0, z + 0.13]);
      for (x = [-1.3, 1.17]) box([x, -0.16, 69.2], [x + 0.13, 0, 70.85]);
    }
    material("carved-stone") {
      translate([0, -0.12, 70]) rotate([90, 0, 0]) cylinder(r = 0.45, h = 0.1, center = true, $fn = 10);
      for (x = [-0.72, 0.72]) box([x - 0.16, -0.17, 69.45], [x + 0.16, -0.05, 70.4]);
      box([-0.25, -0.17, 70.4], [0.25, -0.05, 70.72]);
    }
  }
  // ogee hoods
  for (f = [[[25, 13], [13, 13], LC_N], [[13, 6], [25, 6], LC_S], [[25, 6], [25, 13], LC_E]])
    material(BUFF) stand(f[0], f[1]) for (w = f[2]) translate([w[0], -0.1, w[1] + w[3]]) {
      for (s = [-1, 1]) { bar([s * (w[2] / 2 + 0.2), 0, -1], [s * w[2] * 0.28, 0, 0.1], 0.18); bar([s * w[2] * 0.28, 0, 0.1], [0, 0, 0.65], 0.16); }
    }
  house([13.3, 6.45], [24.5, 12.55], 69.5, 71.5, walls = WALL, roof = "slate", overhang = 0, base = 69);
  // pierced parapet of buff stone
  for (p = [[[13, 5.9], [24.6, 5.9]], [[24.6, 13.1], [13, 13.1]]]) material(BUFF) {
    battlements(p, 0.3, 69.3, 70.1, 70.8, merlon = 0.75, gap = 0.25, cap = 0.08);
  }
  for (y = [5.86, 13.14]) material("shadow") for (x = [13.45 : 1 : 24]) translate([x, y, 70.35]) cube([0.24, 0.06, 0.34], center = true);
  cross([24.75, 9.5, 72.7], 1.3);
  // the lower part to its west, with its own small gable
  openings() {
    union() {
      block(8, 6, 13.1, 12.95, 58, 69);
      stand([13, 13], [8, 13]) translate([2.5, 0, 0]) gable(5, 69, 71.4, WALL, coping = BUFF, up = 0.35, thick = 0.5, foot = 58);
    }
    stand([13, 13], [8, 13]) translate([3.3, 0, 65]) opening("four-centred", 1.3, 2.4, depth = 0.35, fill = "door", sides = DRESS, ring = DRESS);
  }
  house([8, 6], [13, 12.55], 68.9, 70.8, walls = WALL, roof = "slate", along = "y", overhang = 0, base = 68);
  flue([14.3, 5.2], 63, 76.2, 0.72);
}

// ---------- north terrace and the north-west service wing ----------
NT = concat([ for (x = [-4.8, -1.4, 2, 5.4]) for (d = [-0.45, 0.45]) [9 - x + d, 60.8, 0.65, 2.1, 1, "pointed"] ],
            [ for (x = [-4.8, -1.4, 2, 5.4]) [9 - x, 56.8, 1, 1.4, 2] ]);
function row(at, z, w = 1.1, h = 1.4, n = 2) = [ for (a = at) [a, z, w, h, n] ];
SA_N = [ [1, 59, 1.15, 1.1, 2], [2.1, 62.5, 0.6, 1.2, 1], [2.7, 56.7, 1.1, 1.25, 2], [4.9, 56.8, 1.15, 1.3, 2] ];
SA_W = [ [2.3, 62.3, 1.15, 1.1, 2], [6.1, 62.3, 0.6, 1.1, 1], [8.7, 62.3, 1.15, 1.1, 2], [1.8, 58.9, 0.6, 1.05, 1], [6.1, 58.9, 0.6, 1.05, 1] ];
SB_N = concat(row([3.2, 6.2], 61.4, 1.15, 1.1), row([3.2, 6.2], 58.4, 1.15, 1.15));
SB_E = concat(row([2, 5.4], 61.4, 1.15, 1.1), row([2, 5.4], 58.4, 1.15, 1.15));
module service_front() {
  // the north front: a stepped gable that carries a chimney, two shallow bays on corbels and a buttress
  material(NEW) translate([0, 27.02, 0]) rotate([90, 0, 0]) linear_extrude(0.7)
    polygon([[-13.6, 64], [-13.6, 65.6], [-13.1, 65.6], [-12.4, 67.2], [-11.95, 68.6], [-11.05, 68.6], [-10.6, 67.2], [-9.9, 65.6], [-9.4, 65.6], [-9.4, 64]]);
  material(NEW) box([-12.1, 25.2, 64], [-10.9, 27, 68.6]);
  flue([-11.5, 26.1], 67.6, 71, 0.42, 8, NEW);
  stand([-7, 27], [-15, 27]) {
    for (b = [[2.1, 1.5], [6, 1.7]]) translate([b[0], 0, 0]) {
      material(DRESS) for (i = [0 : 1]) box([-b[1] / 2 - 0.35 + i * 0.1, -0.2 - i * 0.16, 61 + i * 0.35], [b[1] / 2 + 0.35 - i * 0.1, 0.1, 61.4 + i * 0.35]);
      bay(b[1], 0.42, 64.3, NEW, rise = 0.25, foot = 61.75) translate([0, 0, 62.4]) mullioned_window($wide - 0.15, 1.3, lights = b[0] < 3 ? 1 : 2, stone = DRESS);
    }
    translate([3.75, 0, 0]) material(DRESS) buttress(0.75, [[0.75, 57], [0.45, 60.4]], base = 44);
    material(DRESS) for (z = [61, 64.35]) box([0, -0.1, z], [8, 0.05, z + 0.2]);
  }
  material(DRESS) stand([-15.05, 27], [-15.05, 16.5]) box([0, -0.1, 64.35], [10.4, 0.05, 64.55]);
  // the corner turret
  material(NEW) translate([-14.9, 26.8, 60.3]) { cylinder(r1 = 0.25, r2 = 0.85, h = 0.9, $fn = 8); translate([0, 0, 0.9]) cylinder(r = 0.85, h = 4.8, $fn = 8); }
  material(DRESS) for (z = [61, 64.35, 65.3]) translate([-14.9, 26.8, z]) cylinder(r = 0.98, h = 0.2, $fn = 8);
  crenels([ for (i = [0 : 7]) [-14.9 + 0.85 * cos(i * 45), 26.8 + 0.85 * sin(i * 45)] ], 65.6, 0.75, stone = NEW, merlon = 0.4, gap = 0.26);
  // the long pier of masonry down the crag
  material(WALL) hull() { box([-14.4, 26, 53.5], [-13.2, 27.5, 53.6]); box([-14.7, 26, 40], [-12.8, 28.8, 40.1]); }
  // two low blocks with battlements against the west side
  for (y = [[17, 20.2], [21.3, 24.2]]) { block(-17.5, y[0], -15, y[1], 50, 60.1, NEW); crenels([[-15, y[0]], [-17.5, y[0]], [-17.5, y[1]], [-15, y[1]]], 60.1, 0.7, false, NEW, 0.7, 0.4); }
}
module north_range() {
  openings() { block(-15, 5.5, 9, 17, 50, 64.65); holes([9, 17], [-7, 17], NT); }
  bars([9, 17], [-7, 17], NT);
  paving(-15, 5.9, 9, 17, 64.68);
  material("worn-flagstone") box([-6.8, 6.1, 64.6], [8.8, 16.5, 64.76]);
  material(DRESS) box([-6.8, 16.45, 64.3], [9, 17.08, 64.75]);
  balustrade([[-6.8, 16.75, 64.72], [8.8, 16.75, 64.72]], height = 1, stone = DRESS, gap = 0.36, pier = 5.2);
  openings() { block(-15.05, 16.5, -7, 27, 40, 64.65, NEW);
    holes([-7, 27], [-15, 27], SA_N); holes([-15, 27], [-15, 16.5], SA_W); }
  bars([-7, 27], [-15, 27], SA_N); bars([-15, 27], [-15, 16.5], SA_W);
  openings() { block(-7.2, 19.5, 0, 26.95, 40, 64.1, NEW);
    holes([0, 27], [-7, 27], SB_N); holes([0, 19.5], [0, 27], SB_E); holes([-7, 19.5], [0, 19.5], SB_N); }
  bars([0, 27], [-7, 27], SB_N); bars([0, 19.5], [0, 27], SB_E); bars([-7, 19.5], [0, 19.5], SB_N);
  paving(-15, 16.6, -7, 27, 64.7); paving(-7.2, 19.5, 0, 27, 64.15);
  crenels([[-7.1, 27], [-15.05, 27], [-15.05, 17]], 64.65, 0.8, false, NEW, 0.9, 0.55);
  crenels([[0, 19.6], [0, 26.95], [-6.9, 26.95]], 64.1, 0.8, false, NEW, 0.9, 0.55);
  service_front();
  // the stair up to the terrace, on the east side of the service wing
  for (i = [0 : 11]) block(0.1, 25 - (i + 1) * 0.62, 1.9, 25 - i * 0.62, 40, 57 + (i + 1) * 0.4, DRESS);
  material(WALL) hull() { box([1.9, 24.6, 40], [2.2, 25, 58]); box([1.9, 17.4, 40], [2.2, 17.8, 62.6]); }
}

// ---------- the south-east wing of the 1870s ----------
function octagon(c, r) = [ for (i = [0 : 7]) [c[0] + r * cos(i * 45 - 112.5), c[1] + r * sin(i * 45 - 112.5)] ];
R8 = 2.25;
// windows on the faces of an eight-sided turret
module turret(c, z0, faces) {
  p = octagon(c, R8);
  side = 2 * R8 * sin(22.5);
  openings() {
    material(NEW) translate([0, 0, z0]) linear_extrude(63.3 - z0) polygon(p);
    for (i = faces) holes(p[i], p[(i + 1) % 8], [[side / 2, 56.3, 0.8, 2.2, 1, "flat"], [side / 2, 60, 0.85, 2.3, 1, "round"]]);
  }
  for (i = faces) bars(p[i], p[(i + 1) % 8], [[side / 2, 57.5, 0.8, 0.1, 1, "flat"], [side / 2, 61.2, 0.85, 0.1, 1, "flat"]]);
  material(DRESS) for (z = [55.5, 59.2, 62.7]) translate([0, 0, z]) linear_extrude(0.3) polygon(octagon(c, R8 + 0.18));
  crenels(octagon(c, R8 + 0.12), 63.3, 0.95, stone = NEW, merlon = 0.75, gap = 0.45);
}
SE_S = [ for (z = [46, 50.3, 54.6, 58.2]) for (a = [1.4, 3, 4.6]) [a, z, 0.9, z > 57 ? 1.7 : 1.9, 1] ];
SE_T = [ for (a = [1.4, 3, 4.6]) [a, 61.4, 0.8, 1.4, 1, "round"] ];
SE_E = concat(
  [ for (z = [52.3, 56.1, 59.9]) each [[15.1, z, 0.9, 1.8, 2], [17.3, z, 1.6, 1.8, 3], [19.8, z, 1.6, 1.8, 3], [22, z, 0.9, 1.8, 2]] ],
  [ for (z = [50, 54, 58]) [4, z, 1.2, 1.8, 2] ]);
RT = [25.75, -10.1]; RR = 3.3;
function facet(a, r) = [RT + r * cos(11.25) * [cos(a), sin(a)] + 0.55 * [sin(a), -cos(a)], RT + r * cos(11.25) * [cos(a), sin(a)] - 0.55 * [sin(a), -cos(a)]];
module ring(r, z0, h) { translate([RT[0], RT[1], z0]) cylinder(r = r, h = h, $fn = 16); }
module south_east() {
  openings() { block(15.6, -19, 26, -7, 32, 62.6, NEW); holes([17, -19], [26, -19], SE_S); holes([17, -19], [26, -19], SE_T); }
  bars([17, -19], [26, -19], SE_S); bars([17, -19], [26, -19], SE_T);
  openings() { block(12, -15.5, 25.95, 4.2, 32, 62.57, NEW); holes([25.97, -19], [25.97, 4], SE_E); }
  bars([25.97, -19], [25.97, 4], SE_E);
  material(COURT) { box([15.8, -18.8, 62.45], [25.8, -7, 62.69]); box([12.1, -15.3, 62.45], [25.7, 4, 62.67]); }
  // round steps up to the two corner turrets (commons-55104150)
  for (c = [[17.2, -18.8], [25, -18]]) for (i = [0 : 2]) material(DRESS) intersection() { translate([c[0], c[1], 62.6]) cylinder(r = 3.15 - i * 0.4, h = 0.22 + i * 0.2, $fn = 24); translate([15.9, -18.7, 62]) cube([9.8, 8, 2]); }
  crenels([[19, -19.1], [24, -19.1]], 62.65, 1.1, false, NEW, 0.9, 0.5);
  crenels([[26.1, -19], [26.1, 3.6]], 62.65, 1.1, false, NEW, 0.9, 0.5);
  material(DRESS) for (z = [55.2, 58.9]) { box([25.9, -6.5, z], [26.14, 4.3, z + 0.25]); box([25.9, -18, z], [26.14, -12, z + 0.25]); box([18.5, -19.14, z - 1.2], [24, -18.9, z - 0.95]); }
  // the balcony on great corbels between the two turrets
  material(DRESS) {
    box([18.8, -20, 60.55], [23.8, -18.9, 60.95]);
    for (x = [19.4, 20.7, 22, 23.2]) for (i = [0 : 2]) box([x - 0.18, -19.3 - i * 0.22, 58.9 + i * 0.55], [x + 0.18, -18.9, 59.55 + i * 0.55]);
  }
  balustrade([[19, -19.85, 60.9], [23.6, -19.85, 60.9]], height = 1, stone = DRESS, gap = 0.35, pier = 5, kind = "square");
  turret([17.2, -18.8], 32, [7, 0, 1]);
  turret([25, -18], 55.4, [7, 0, 1, 2, 3]);
  // the corbelled foot of the south-east turret, and the buttress below it
  material(NEW) translate([25, -18, 52.8]) rotate(22.5) cylinder(r1 = 1.1, r2 = R8, h = 2.8, $fn = 8);
  // the sloping buttress under the south-east turret, down to the crag
  for (s = [[23.2, 26.8, 21.2, 20.7, 47], [23.6, 26.4, 20.4, 19.9, 50.4], [24, 26, 19.7, 19, 53.4]]) {
    material(NEW) hull() { box([s[0] - 0.25, -s[2], 32], [s[1] + 0.25, -17, 44]); box([s[0], -s[3], s[4] - 0.7], [s[1], -17, s[4] - 0.6]); }
    material(DRESS) hull() { box([s[0] - 0.06, -s[3] - 0.08, s[4] - 0.62], [s[1] + 0.06, -17, s[4] - 0.56]); box([s[0] - 0.06, -s[3] + 0.8, s[4]], [s[1] + 0.06, -17, s[4] + 0.06]); }
  }
  block(16, -21, 18.4, -19, 32, 51, NEW);
  // the lean-to porch at the foot of the east face
  openings() { lean_to([25.8, -17.6], [29, -12.4], 47.4, 50, walls = NEW, roof = "slate", up = "-x", base = 32);
    stand([29, -17.6], [29, -12.4]) translate([1.8, 0, 44]) opening("pointed", 1.5, 2.6, depth = 0.4, fill = "door", sides = DRESS, ring = DRESS);
    holes([29, -17.6], [29, -12.4], [[3.8, 45.3, 0.5, 0.9, 1]]); }
  // the round tower
  openings() {
    material(NEW) ring(RR, 32, 29.6);
    for (a = [-56.25, -11.25, 33.75]) holes(facet(a, RR)[0], facet(a, RR)[1], [for (z = [48.5, 52.6, 56.7]) [0.55, z, 0.6, 1.8, 1, "round"]]);
  }
  material(DRESS) { ring(RR + 0.2, 55, 0.25); for (a = [0 : 22.5 : 340]) translate([RT[0], RT[1], 0]) rotate(a) for (i = [0 : 1]) box([RR - 0.3, -0.2, 60.1 + i * 0.6], [RR + 0.3 + i * 0.35, 0.2, 60.75 + i * 0.6]); }
  material(NEW) ring(RR + 0.75, 61.25, 1.6);
  crenels([for (i = [0 : 15]) RT + (RR + 0.85) * [cos(i * 22.5), sin(i * 22.5)]], 62.8, 0.85, stone = NEW, merlon = 0.9, gap = 0.6);
  openings() { material(NEW) ring(2.8, 62, 4.3); for (a = [-56.25, 33.75]) holes(facet(a, 2.8)[0], facet(a, 2.8)[1], [[0.55, 63.6, 0.6, 1.4, 1, "round"]]); }
  crenels([for (i = [0 : 15]) RT + 2.9 * [cos(i * 22.5), sin(i * 22.5)]], 66.3, 1, stone = NEW, merlon = 0.75, gap = 0.45);
  // Two great chimneys beside it, each on a sloping buttress with an archway through (commons-130378336, commons-113963508)
  for (k = [[1, 75], [-1, 74]]) translate([RT[0] - 0.55, RT[1] + k[0] * 3.75, 0]) scale([1, k[0], 1]) {
    material(NEW) difference() {
      translate([-0.8, 0, 0]) rotate([90, 0, 90]) linear_extrude(1.6)
        polygon([[-1.4, 62], [3.3, 62], [3.3, 64.1], [2.9, 64.5], [0.85, 68], [0.85, 68.4], [-0.85, 68.4], [-0.85, 67.2], [-1.4, 66.6]]);
      translate([-1, -0.75, 62.65]) rotate([90, 0, 90]) linear_extrude(2) polygon([[-0.42, 0], [0.42, 0], [0.42, 1.8], [0.25, 2.25], [0, 2.45], [-0.25, 2.25], [-0.42, 1.8]]);
    }
    // weathered courses on the slope
    material(DRESS) for (i = [0 : 5]) hull() { translate([-0.86, 0.95 + i * 0.36, 67.85 - i * 0.62]) cube([1.72, 0.1, 0.12]); translate([-0.86, 1.36 + i * 0.36, 67.1 - i * 0.62]) cube([1.72, 0.1, 0.1]); }
    material(DRESS) translate([-0.9, -0.95, 68.3]) cube([1.8, 1.9, 0.2]);
    flue([0, 0], 68.3, k[1], 0.68);
  }
  // the recessed link with its three traceried windows
  openings() { block(10, -16, 15.8, -10, 32, 63.1, NEW); holes([10, -16], [15.8, -16], [for (a = [1.4, 2.9, 4.4]) [a, 58.8, 1.25, 3.2, 2, "pointed"]]);
    holes([10, -16], [15.8, -16], [[2, 55, 0.9, 1.4, 2], [4, 55, 0.9, 1.4, 2]]); }
  bars([10, -16], [15.8, -16], [for (a = [1.4, 2.9, 4.4]) [a, 58.8, 1.25, 3.2, 2, "pointed"]]);
  bars([10, -16], [15.8, -16], [[2, 55, 0.9, 1.4, 2], [4, 55, 0.9, 1.4, 2]]);
  material(DRESS) box([10.4, -16.15, 62.2], [15.4, -15.9, 62.45]);
  crenels([[11.9, -16.1], [15.5, -16.1]], 63.1, 0.7, false, NEW, 0.8, 0.45);
}

translate([0, 0, -57.15]) {  // the survey puts it all 15 cm lower than the heights written here
  part("church") difference() { church(); under_ground(); }
  part("tower") difference() { tower_(); under_ground(); }
  part("west-range") difference() { west_range(); under_ground(); }
  part("south-west-block") difference() { south_west(); under_ground(); }
  part("chevy-chase-room") difference() { chevy(); under_ground(); }
  part("rooms") difference() { rooms(); under_ground(); }
  part("lady-chapel") difference() { lady_chapel(); under_ground(); }
  part("north-range") difference() { north_range(); under_ground(); }
  part("south-east-wing") { difference() { south_east(); under_ground(); } }
}
