use <openheritage-1.scad>

// Two boxes, one of grey boards and one of glass, under a thin waving roof on slender columns that lean a little.
// Zero is the ground under the middle of the roof. y runs along it, towards the north.
WIDE = 35.8;   // of the roof, fitted to the laser survey
LONG = 78.4;
THICK = 0.12;  // of the roof's edge, from photographs
PIERCED = 1.5;  // how wide the edge with holes in it is, from photographs
// The top of the roof above the ground, from the laser survey: a row for each step along y, from the south, and a number for each step along x.
HEIGHTS = [
  [7.88, 7.83, 7.69, 7.48, 7.17, 6.75, 6.33, 6.06, 5.91],
  [7.95, 8.05, 7.85, 7.56, 7.19, 6.74, 6.34, 6.20, 5.98],
  [7.89, 7.95, 7.69, 7.34, 6.91, 6.44, 6.15, 6.11, 5.98],
  [7.82, 7.81, 7.49, 7.08, 6.60, 6.20, 6.02, 6.08, 6.07],
  [7.68, 7.66, 7.26, 6.82, 6.32, 6.03, 5.95, 6.12, 6.19],
  [7.54, 7.44, 6.99, 6.48, 6.08, 5.92, 5.95, 6.21, 6.39],
  [7.34, 7.19, 6.68, 6.21, 5.94, 5.87, 5.99, 6.36, 6.61],
  [7.09, 6.91, 6.36, 5.98, 5.79, 5.83, 6.06, 6.55, 6.78],
  [6.82, 6.58, 6.08, 5.81, 5.73, 5.89, 6.22, 6.77, 7.01],
  [6.51, 6.24, 5.86, 5.68, 5.72, 5.96, 6.41, 6.99, 7.18],
  [6.13, 5.95, 5.67, 5.57, 5.75, 6.09, 6.65, 7.21, 7.37],
  [5.81, 5.72, 5.53, 5.59, 5.83, 6.29, 6.88, 7.41, 7.60],
  [5.52, 5.55, 5.48, 5.62, 5.98, 6.54, 7.12, 7.59, 7.71],
  [5.30, 5.44, 5.48, 5.72, 6.19, 6.80, 7.33, 7.80, 7.87],
  [5.12, 5.13, 5.32, 5.61, 6.18, 6.78, 7.33, 7.73, 7.93],
];
function between(list, at) = let (i = min(floor(at), len(list) - 2)) list[i] * (1 - at + i) + list[i + 1] * (at - i);
function clamp(v, top) = max(0, min(top, v));
roof = function(x, y) between(between(HEIGHTS, clamp((y / LONG + 0.5) * 14, 14)), clamp((x / WIDE + 0.5) * 8, 8));

// Each box: from, to, height.
BOARDS = [[-12.5, -34.5], [13, -5.5], 4.4];
GLASS = [[-12.5, 5.5], [13, 34.5], 4.4];
KIOSK = [[-14.6, -2.2], [-9.6, 2.2], 3.2];
PANE = 1.45;

module sheet(across, along, lift = 0) {
  at = function(i, j, down) let (x = (WIDE / 2 - PIERCED) * (2 * i / across - 1), y = (LONG / 2 - PIERCED) * (2 * j / along - 1)) [x, y, roof(x, y) - down - lift];
  row = across + 1;
  many = row * (along + 1);
  id = function(i, j) j * row + i;
  edge = concat([for (i = [0 : across]) id(i, 0)], [for (j = [1 : along]) id(across, j)], [for (i = [across - 1 : -1 : 0]) id(i, along)], [for (j = [along - 1 : -1 : 1]) id(0, j)]);
  polyhedron(
    concat([for (j = [0 : along], i = [0 : across]) at(i, j, 0)], [for (j = [0 : along], i = [0 : across]) at(i, j, THICK)]),
    concat(
      [for (j = [0 : along - 1], i = [0 : across - 1]) [id(i, j), id(i, j + 1), id(i + 1, j)]],
      [for (j = [0 : along - 1], i = [0 : across - 1]) [id(i + 1, j), id(i, j + 1), id(i + 1, j + 1)]],
      [for (j = [0 : along - 1], i = [0 : across - 1]) [many + id(i, j), many + id(i + 1, j), many + id(i, j + 1)]],
      [for (j = [0 : along - 1], i = [0 : across - 1]) [many + id(i + 1, j), many + id(i + 1, j + 1), many + id(i, j + 1)]],
      [for (i = [0 : len(edge) - 1]) let (a = edge[i], b = edge[(i + 1) % len(edge)]) [a, b, many + a]],
      [for (i = [0 : len(edge) - 1]) let (a = edge[i], b = edge[(i + 1) % len(edge)]) [b, many + b, many + a]]
    )
  );
}

// The edge of the roof, where light comes through: thin strips with gaps between them, and a rim.
module pierced() {
  // Plates of many sizes, with holes of many sizes between them, like leaves.
  plate = function(x, y, a, b) let (z = roof(x, y) - THICK / 2) [[x - a / 2, y - b / 2, z - 0.05], [x + a / 2, y + b / 2, z + 0.05]];
  many = 170;
  for (s = [-1, 1], k = [0 : 4]) {
    r = rands(0, 1, many * 4, 300 + k * 7 + s);
    for (i = [0 : many - 1]) if (r[i * 4] > 0.16) {
      p = plate(s * (WIDE / 2 - 0.12 - PIERCED * (k + 0.2 + 0.6 * r[i * 4 + 1]) / 5), -LONG / 2 + (i + 0.5 + 0.5 * (r[i * 4 + 2] - 0.5)) * LONG / many, 0.2 + 0.2 * r[i * 4 + 3], 0.2 + 0.28 * r[i * 4 + 1]);
      box(p[0], p[1]);
    }
  }
  for (s = [-1, 1], k = [0 : 4]) {
    r = rands(0, 1, 280, 400 + k * 7 + s);
    for (i = [0 : 69]) if (r[i * 4] > 0.16) {
      p = plate(-WIDE / 2 + (i + 0.5 + 0.5 * (r[i * 4 + 2] - 0.5)) * WIDE / 70, s * (LONG / 2 - 0.12 - PIERCED * (k + 0.2 + 0.6 * r[i * 4 + 1]) / 5), 0.2 + 0.28 * r[i * 4 + 1], 0.2 + 0.2 * r[i * 4 + 3]);
      box(p[0], p[1]);
    }
  }
  w = WIDE / 2 - 0.06;
  l = LONG / 2 - 0.06;
  at = function(x, y) [x, y, roof(x, y) - THICK / 2];
  for (s = [-1, 1]) {
    for (d = [0]) {
      for (k = [0 : 41]) bar(at(s * (w - d), -l + k * l / 21), at(s * (w - d), -l + (k + 1) * l / 21), 0.12);
      for (k = [0 : 15]) bar(at(-w + k * w / 8, s * (l - d)), at(-w + (k + 1) * w / 8, s * (l - d)), 0.12);
    }
  }
}

// A square steel column that leans by a few degrees at most.
module column(x, y, seed) {
  lean = rands(-0.7, 0.7, 2, seed);
  upright = seed % 3 == 0 ? 0.2 : 1;
  top = [x + lean[0] * upright, y + lean[1] * upright];
  bar([x, y, -0.3], [top[0], top[1], roof(top[0], top[1]) - THICK / 2], 0.11);
}

// Doorways in the boards, whose ends hang down unevenly over each. `out` is the side they face.
module doorway(y, wide, out) {
  x = out < 0 ? BOARDS[0][0] : BOARDS[1][0];
  drops = rands(-0.5, 0.35, ceil(wide / 0.22), round(y * 7) + 90);
  material("shadow") for (i = [0 : len(drops) - 1])
    box([x + (out < 0 ? -0.04 : 0), y + i * 0.22, 0.06], [x + (out < 0 ? 0 : 0.04), y + (i + 1) * 0.22, 2.55 + drops[i]]);
}

part("roof") {
  material("black-iron") {
    sheet(16, 42);  // dark underneath
    pierced();
  }
  material("cladding") scale([0.985, 0.993, 1]) sheet(16, 42, -THICK - 0.02);
}
part("columns") material("cladding") {
  for (side = [0, 1], i = [0 : 65]) column((side == 0 ? -1 : 1) * (15.5 + (i % 3) * 0.7), -37.5 + i * 75 / 65, i + side * 70 + 1);
  for (end = [0, 1], i = [0 : 25]) column(-14 + i * 28 / 25, (end == 0 ? -1 : 1) * (36.6 + (i % 2) * 1), i + end * 50 + 201);
  for (side = [0, 1], i = [0 : 12]) column(-11 + i * 22 / 12, (side == 0 ? -1 : 1) * 3.8, i + side * 50 + 401);
}
part("timber-box") {
  material("grey-boards") box([BOARDS[0][0], BOARDS[0][1], -0.4], [BOARDS[1][0], BOARDS[1][1], BOARDS[2]]);
  for (y = [-29, -20.5, -12.5]) doorway(y, 2.2, -1);
  for (y = [-31.5, -24, -11]) doorway(y, 2.2, 1);
}
part("glass-box") {
  material("cladding") {
    box([GLASS[0][0], GLASS[0][1], GLASS[2] - 0.35], [GLASS[1][0], GLASS[1][1], GLASS[2]]);
    box([GLASS[0][0], GLASS[0][1], -0.4], [GLASS[1][0], GLASS[1][1], 0.12]);
    for (x = [GLASS[0][0], GLASS[1][0] - 0.08], y = [GLASS[0][1] : PANE : GLASS[1][1]]) box([x, y, 0.12], [x + 0.08, y + 0.08, GLASS[2] - 0.35]);
    for (y = [GLASS[0][1], GLASS[1][1] - 0.08], x = [GLASS[0][0] : PANE : GLASS[1][0]]) box([x, y, 0.12], [x + 0.08, y + 0.08, GLASS[2] - 0.35]);
  }
  material("glass") box([GLASS[0][0] + 0.05, GLASS[0][1] + 0.05, 0.1], [GLASS[1][0] - 0.05, GLASS[1][1] - 0.05, GLASS[2] - 0.3]);
}
part("ticket-office") material("cladding") box([KIOSK[0][0], KIOSK[0][1], -0.4], [KIOSK[1][0], KIOSK[1][1], KIOSK[2]]);
part("platform") material("paving") box([-WIDE / 2 - 0.5, -LONG / 2, -0.5], [WIDE / 2 + 0.5, LONG / 2, 0.18]);
