use <openheritage-1.scad>

// A palm house in the middle of a long glasshouse, which leans on a brick wall with sheds behind it. The wall runs along x.
// Plan, slopes and heights are from the laser survey. The glazing, the lantern and the small roof over the door are drawn
// from photographs. The back of the sheds is plain because no photograph shows it.
ENDS = [-1.6, 134.6];          // of the glass
PALM = [62, 72];               // the sides of the palm house
MIDDLE = 67;
WALL = [5.9, 6.3, 5.2];        // front, back and top of the long wall
FLOOR = 0.38;
RANGE_FRONT = 0.4;
RANGE_GLASS = [1.2, 2.05, 4.75];  // top of the brick, bottom of the roof, top of the roof
BAY = 1.505;
// The palm house, from the wall round its front and back again. Each point of the lantern is above and behind one of these.
FRONT = [[62, 6.1], [62, -0.3], [64.55, -3], [69.45, -3], [72, -0.3], [72, 6.1]];
LANTERN = [[66, 6.1], [66, 2.5], [66.47, 2], [67.53, 2], [68, 2.5], [68, 6.1]];
SILL = 1;
TRANSOM = 2.82;
EAVES = 3.7;
LANTERN_FOOT = 6.05;
LANTERN_EAVES = 6.72;
LANTERN_RIDGE = 7.3;
BACK = [6.1, 11.8];            // the tall glass roof behind the lantern
BACK_EAVES = 5.2;
BACK_RIDGE = 8.3;
DOOR = 0.93;                   // half its width
PANELS = [[0, 0.32, 1], [0, 1 / 3, 2 / 3, 1], [0, 0.31, 0.69, 1], [0, 1 / 3, 2 / 3, 1], [0, 0.68, 1]];  // where the posts stand

function at(p, z) = [p[0], p[1], z];
function between(a, b, t) = a + (b - a) * t;

// A thin sheet with straight edges. Its points go anticlockwise as you look at it.
module sheet(points, thick = 0.02) {
  n = len(points);
  across = cross(points[1] - points[0], points[2] - points[0]);
  back = [for (p = points) p - thick * across / norm(across)];
  polyhedron(concat(points, back), concat(
    [[for (i = [n - 1 : -1 : 0]) i]], [[for (i = [0 : n - 1]) n + i]],
    [for (i = [0 : n - 1]) [i, (i + 1) % n, n + (i + 1) % n, n + i]]));
}

// One pane from a line at the bottom to a line at the top, a little smaller so that a bar covers each edge.
module pane(a, b, c, d) material("glass")
  sheet([between(a, b, 0.012), between(a, b, 0.988), between(d, c, 0.988), between(d, c, 0.012)]);

// A slope of glass with white bars, cut into `n` panes.
module glass_slope(a, b, c, d, n, thick = 0.05) {
  for (i = [0 : n - 1]) pane(between(a, b, i / n), between(a, b, (i + 1) / n), between(d, c, (i + 1) / n), between(d, c, i / n));
  material("white-paint") for (i = [0 : n]) bar(between(a, b, i / n), between(d, c, i / n), i % n == 0 ? 0.09 : thick);
}

module range(from, to) {
  n = round((to - from) / BAY);
  step = (to - from) / n;
  material("brick") box([from, 0.3, -1], [to, 0.55, RANGE_GLASS[0]]);
  for (i = [0 : n - 1]) let (x0 = from + i * step, x1 = x0 + step) {
    pane([x0, RANGE_FRONT, RANGE_GLASS[0]], [x1, RANGE_FRONT, RANGE_GLASS[0]], [x1, RANGE_FRONT, RANGE_GLASS[1]], [x0, RANGE_FRONT, RANGE_GLASS[1]]);
    pane([x0, RANGE_FRONT, RANGE_GLASS[1]], [x1, RANGE_FRONT, RANGE_GLASS[1]], [x1, WALL[0], RANGE_GLASS[2]], [x0, WALL[0], RANGE_GLASS[2]]);
  }
  material("white-paint") {
    for (i = [0 : n]) let (x = from + i * step, wide = i % 2 == 0 ? 0.1 : 0.05) {
      bar([x, RANGE_FRONT, RANGE_GLASS[1]], [x, WALL[0], RANGE_GLASS[2]], wide);
      box([x - 0.04, RANGE_FRONT - 0.05, RANGE_GLASS[0]], [x + 0.04, RANGE_FRONT + 0.03, RANGE_GLASS[1]]);
    }
    box([from, RANGE_FRONT - 0.12, RANGE_GLASS[1] - 0.07], [to, RANGE_FRONT + 0.05, RANGE_GLASS[1] + 0.06]);  // gutter
    box([from, RANGE_FRONT - 0.08, RANGE_GLASS[0] - 0.02], [to, RANGE_FRONT + 0.05, RANGE_GLASS[0] + 0.07]);
    box([from, WALL[0] - 0.12, RANGE_GLASS[2] - 0.05], [to, WALL[0] + 0.03, RANGE_GLASS[2] + 0.1]);
    box([from, WALL[0] - 0.02, FLOOR], [to, WALL[0] + 0.01, RANGE_GLASS[2]]);  // the wall is white inside
  }
  // The two ends, and glass walls across the inside.
  rooms = round((to - from) / 12.6);
  for (i = [0 : rooms]) let (x = from + i * (to - from) / rooms) {
    material("glass") stand([x, WALL[0]], [x, RANGE_FRONT]) slab(0.02)
      polygon([[0.05, FLOOR], [5.45, FLOOR], [5.45, RANGE_GLASS[1]], [0.05, RANGE_GLASS[2] - 0.03]]);
    material("white-paint") for (y = [RANGE_FRONT, 1.5, 2.6, 3.7, 4.8])
      box([x - 0.04, y, FLOOR], [x + 0.04, y + 0.07, RANGE_GLASS[1] + (y - RANGE_FRONT) * 0.49]);
  }
  material("paving") box([from, 0.5, -0.5], [to, WALL[0], FLOOR]);
  material("hedge") box([from + 0.4, 0.9, FLOOR - 0.1], [to - 0.4, 3.3, FLOOR + 0.45]);
}

module front_wall(i) {
  a = FRONT[i];
  b = FRONT[i + 1];
  posts = PANELS[i];
  for (k = [0 : len(posts) - 2]) let (p = between(a, b, posts[k]), q = between(a, b, posts[k + 1]), door = i == 2 && k == 1) {
    if (!door) {
      material("brick") stand(p, q) box([-0.01, 0, -1], [norm(q - p) + 0.01, 0.25, SILL]);
      pane(at(p, SILL), at(q, SILL), at(q, TRANSOM), at(p, TRANSOM));
      material("white-paint") for (t = [1 / 3, 2 / 3]) bar(at(between(p, q, t), SILL), at(between(p, q, t), TRANSOM), 0.035);
    }
    pane(at(p, TRANSOM), at(q, TRANSOM), at(q, EAVES), at(p, EAVES));
    material("white-paint") {
      for (t = [1 : 5]) bar(at(between(p, q, t / 6), TRANSOM), at(between(p, q, t / 6), EAVES), 0.03);
      for (t = [1, 2]) bar(at(p, between(TRANSOM, EAVES, t / 3)), at(q, between(TRANSOM, EAVES, t / 3)), 0.03);
      if (!door) bar(at(p, SILL + 0.03), at(q, SILL + 0.03), 0.13);
      bar(at(p, TRANSOM), at(q, TRANSOM), 0.1);
    }
  }
  material("white-paint") {
    for (t = posts) let (p = between(a, b, t)) bar(at(p, i == 2 && abs(p[0] - MIDDLE) < 1 ? FLOOR : SILL), at(p, EAVES), 0.13);
    bar(at(a, EAVES), at(b, EAVES), 0.2);
  }
}

module palm_house() {
  for (i = [0 : 4]) {
    front_wall(i);
    foot = [at(FRONT[i], EAVES), at(FRONT[i + 1], EAVES)];
    top = [at(LANTERN[i], LANTERN_FOOT), at(LANTERN[i + 1], LANTERN_FOOT)];
    n = i == 0 || i == 4 ? 10 : i == 2 ? 8 : 6;
    glass_slope(foot[0], foot[1], top[1], top[0], n, thick = 0.035);
    material("white-paint") for (t = [0.25, 0.5, 0.75]) bar(between(foot[0], top[0], t), between(foot[1], top[1], t), 0.03);
    // The lantern: a band of upright glass with its own small roof.
    glass_slope(top[0], top[1], at(LANTERN[i + 1], LANTERN_EAVES), at(LANTERN[i], LANTERN_EAVES), i == 0 || i == 4 ? 5 : 2, thick = 0.04);
    material("white-paint") {
      bar(top[0], top[1], 0.1);
      bar(at(LANTERN[i], LANTERN_EAVES), at(LANTERN[i + 1], LANTERN_EAVES), 0.14);
    }
    ridge = [MIDDLE, 3.2, LANTERN_RIDGE];
    if (i == 0) glass_slope(at(LANTERN[0], LANTERN_EAVES), at(LANTERN[1], LANTERN_EAVES), ridge, [MIDDLE, BACK[0], LANTERN_RIDGE], 5);
    else if (i == 4) glass_slope(at(LANTERN[4], LANTERN_EAVES), at(LANTERN[5], LANTERN_EAVES), [MIDDLE, BACK[0], LANTERN_RIDGE], ridge, 5);
    else {
      material("glass") sheet([at(LANTERN[i], LANTERN_EAVES), at(LANTERN[i + 1], LANTERN_EAVES), ridge]);
      material("white-paint") bar(at(LANTERN[i + 1], LANTERN_EAVES), ridge, 0.06);
    }
  }
  material("white-paint") {
    bar([MIDDLE, 3.1, LANTERN_RIDGE], [MIDDLE, BACK[0], LANTERN_RIDGE], 0.1);
    translate([MIDDLE, 3.2, LANTERN_RIDGE]) cylinder(d1 = 0.1, d2 = 0.02, h = 0.4, $fn = 8);
  }
  // The small pointed roof over the door.
  translate([MIDDLE, FRONT[2][1] - 0.06, EAVES]) {
    material("glass") slab(0.02) polygon([[-0.98, 0.05], [0.98, 0.05], [0, 1.02]]);
    material("white-paint") {
      for (side = [-1, 1]) bar([side * 1.02, 0, 0.05], [0, 0, 1.07], 0.09);
      for (x = [-0.6, -0.3, 0, 0.3, 0.6]) bar([x, 0, 0], [x, 0, 1.02 - abs(x)], 0.03);
      translate([0, 0, 1.05]) cylinder(d1 = 0.09, d2 = 0.03, h = 0.35, $fn = 8);
    }
    for (side = [-1, 1]) material("glass") {
      if (side < 0) sheet([[0, 0, 1.05], [0, 2.2, 1.05], [-1, 0, 0.05]]);
      else sheet([[0, 0, 1.05], [1, 0, 0.05], [0, 2.2, 1.05]]);
    }
    material("white-paint") bar([0, 0, 1.07], [0, 2.2, 1.07], 0.06);
  }
  material("paving") {
    translate([0, 0, -0.5]) linear_extrude(0.5 + FLOOR) offset(delta = -0.1) polygon(concat(FRONT, [[72, BACK[1]], [62, BACK[1]]]));
    box([MIDDLE - 1.15, -3.45, -0.6], [MIDDLE + 1.15, -2.95, 0.2]);
    box([MIDDLE - 1.3, -3.85, -0.6], [MIDDLE + 1.3, -3.4, 0]);
  }
}

module tall_glass_roof() {
  outline = [[-5, 5.2 - BACK_EAVES], [5, 5.2 - BACK_EAVES], [0, BACK_RIDGE - BACK_EAVES]];
  for (side = [0, 1]) translate([MIDDLE, 0, 0]) mirror([side, 0, 0]) {
    n = 9;
    for (i = [0 : n - 1]) let (y0 = between(BACK[0], BACK[1], i / n), y1 = between(BACK[0], BACK[1], (i + 1) / n)) {
      pane([5, y0, BACK_EAVES], [5, y1, BACK_EAVES], [0, y1, BACK_RIDGE], [0, y0, BACK_RIDGE]);
      material("white-paint") bar([5, y0, BACK_EAVES], [0, y0, BACK_RIDGE], i == 0 ? 0.13 : 0.05);
    }
    // The upright glass between this roof and the one in front of it.
    for (k = [0 : 9]) let (x0 = k * 0.5 + 0.01, x1 = x0 + 0.48) {
      material("glass") translate([0, BACK[0], 0]) slab(0.02) polygon([for (x = [x0, x1]) [x, foot_of_gable(x)], for (x = [x1, x0]) [x, BACK_RIDGE - 0.62 * x]]);
      material("white-paint") bar([x0, BACK[0], foot_of_gable(x0)], [x0, BACK[0], BACK_RIDGE - 0.62 * x0], 0.045);
    }
    material("brick") box([5, WALL[0], -1], [5.4, BACK[1] + 0.3, BACK_EAVES]);
  }
  material("white-paint") box([MIDDLE - 0.08, BACK[0], BACK_RIDGE - 0.05], [MIDDLE + 0.08, BACK[1], BACK_RIDGE + 0.08]);
  material("brick") {
    translate([MIDDLE, BACK[1], 0]) slab(0.35) polygon([[-5.4, -1], [5.4, -1], [5.4, BACK_EAVES + 0.1], [0, BACK_RIDGE + 0.2], [-5.4, BACK_EAVES + 0.1]]);
    // The boiler chimney.
    translate([MIDDLE + 0.2, BACK[1] + 0.65, 0]) for (stage = [[0.42, -1, 9.9], [0.47, 9.85, 10.05], [0.4, 10, 11.6], [0.46, 11.55, 11.75], [0.52, 11.7, 12.1]])
      box([-stage[0], -stage[0], stage[1]], [stage[0], stage[0], stage[2]]);
  }
}
function foot_of_gable(x) = x < 1 ? LANTERN_FOOT : LANTERN_FOOT - (x - 1) * (LANTERN_FOOT - EAVES) / 4;

module sheds() {
  material("brick") for (x = [[-2.2, PALM[0]], [PALM[1], 135]]) box([x[0], WALL[0], -1], [x[1], WALL[1], WALL[2]]);
  // Each has its ends, how far back it goes, and its low and high edge.
  for (shed = [[13.6, 46.2, 10.5, 3.1, 5], [46.2, 61.6, 9.8, 2.6, 4.55], [72.4, 130.6, 10.5, 2.9, 4.85]])
    lean_to([shed[0], WALL[1]], [shed[1], shed[2]], shed[3], shed[4], "brick", "slate", up = "-y", base = -1);
  lean_to([61.7, BACK[1] + 0.35], [72.2, 15.2], 3, 5.45, "brick", "slate", up = "-y", base = -1);
  // The laser survey and the photographs show these four chimneys.
  for (stack = [[47, 6.45, 6.4], [58, 6.6, 6.6], [64, 12.3, 7.9], [70.9, 12.3, 7.9]])
    translate([stack[0], stack[1], 4]) chimney([0.6, 0.6], stack[2] - 4, pots = 1);
}

// A palm: a guess at what is growing inside.
module palm(x, y, high) translate([x, y, FLOOR]) {
  material("dark-timber") cylinder(r1 = 0.1, r2 = 0.07, h = high * 0.62, $fn = 7);
  material("hedge") for (turn = [0 : 45 : 315]) rotate(turn) {
    sheet([[0, 0, high * 0.6], [0.9, -0.22, high], [1.6, 0, high * 0.8], [0.9, 0.22, high]], thick = 0.03);
  }
}

range(ENDS[0], PALM[0]);
range(PALM[1], ENDS[1]);
palm_house();
tall_glass_roof();
sheds();
for (p = [[64, 1.4, 2.6], [70, 1.7, 2.9], [64.6, 4.6, 3.6], [69.6, 4.7, 3.3], [65, 9, 4.6], [69.4, 9.2, 4.2]]) palm(p[0], p[1], p[2]);
// The stone trough inside the door.
translate([MIDDLE, -1.6, FLOOR]) {
  material("ashlar") {
    box([-0.35, -0.25, 0], [0.35, 0.25, 0.12]);
    box([-0.2, -0.16, 0.1], [0.2, 0.16, 0.6]);
    box([-0.6, -0.35, 0.55], [0.6, 0.35, 0.95]);
  }
  material("hedge") translate([0, 0, 0.94]) scale([0.55, 0.33, 0.45]) dome(1, 1, sides = 10, rings = 3);
}
