use <openheritage-1.scad>

// Goodramgate itself, and the fronts of the houses beyond Lady Row. x runs north along the street and y to the north-west,
// from the same zero as Lady Row. Kerbs, house fronts, eaves and ridges are read from the 2021 laser survey, every 2 m.
// What stands behind the fronts is in goodramgate-backs.scad. Colours and windows are from photographs that look along the street, so how many windows there are is partly a guess.

GLASS = "window-glass";

// ------------------------------------------------------------------ The road
// [x, front of the houses on the church's side, front of those opposite, height of the ground]
STREET = [[-34, 11.3, 3.2, 0.3], [-26, 8.3, -0.3, 0.2], [-18, 5.2, -3.4, 0.1], [-10, 2.6, -5, -0.02], [-5, 1.2, -5.8, -0.05], [-1.7, 0.35, -7.2, -0.06], [2, 0.1, -8.2, -0.05],
  [10, 0.1, -8.6, -0.1], [20, 0.1, -8.2, -0.16], [30, 0.1, -7.3, -0.26], [36, 0.1, -6.3, -0.27], [39.4, 0.6, -6.1, -0.28], [41, 1.95, -6.05, -0.29], [58, 1.95, -6.05, -0.25],
  [66, 1.2, -6.1, -0.18], [76, 0.7, -6.1, -0.17], [90, 0.8, -6.1, -0.19], [104, 0.7, -6.5, -0.2], [112, 0.7, -7.2, -0.2], [124.2, 0.7, -9.2, -0.2], [136, -2, -9.9, -0.2]];
function kerb(s) = min(s[1], 0.1 + (s[0] < -1.7 ? s[1] - 0.1 : 0)) - 1.85;
function far_kerb(s) = s[2] + 1.6;
module ribbon(low, high, top) for (i = [0 : len(STREET) - 2]) hull() for (s = [STREET[i], STREET[i + 1]]) translate([s[0], low(s), s[3] - 0.5]) cube([0.01, high(s) - low(s), 0.5 + top]);

material("concrete") ribbon(function(s) far_kerb(s) - 0.1, function(s) kerb(s) + 0.05, 0.06);
material("worn-flagstone") {
  ribbon(function(s) kerb(s) + 0.14, function(s) s[1] + 0.1, 0.17);
  ribbon(function(s) s[2] - 0.1, function(s) far_kerb(s) - 0.14, 0.17);
}
// The joints between the flags of the pavement by the houses. Where each one lies is a guess.
function street_at(x, i = 1) = x <= STREET[i][0] || i == len(STREET) - 1 ? let (a = STREET[i - 1], b = STREET[i]) a + (b - a) * (x - a[0]) / (b[0] - a[0]) : street_at(x, i + 1);
material("dark-timber") {
  for (x = [-9 : 0.85 : 40]) { s = street_at(x); translate([x, kerb(s) + 0.15, s[3]]) cube([0.018, s[1] - kerb(s) - 0.1, 0.174]); }
  ribbon(function(s) (kerb(s) + s[1]) / 2 + 0.05, function(s) (kerb(s) + s[1]) / 2 + 0.068, 0.174);
}
material("bare-rock") {
  ribbon(function(s) kerb(s), function(s) kerb(s) + 0.15, 0.17);
  ribbon(function(s) far_kerb(s) - 0.15, function(s) far_kerb(s), 0.17);
}
// Double yellow lines
material("yellow-paint") for (d = [0.25, 0.5]) {
  ribbon(function(s) kerb(s) - d, function(s) kerb(s) - d + 0.09, 0.07);
  ribbon(function(s) far_kerb(s) + d - 0.09, function(s) far_kerb(s) + d, 0.07);
}

// ------------------------------------------------------------------ The houses
// A house on the street from x0 to x1, with its front at `y`. `up` lists the bottoms of its rows of windows.
module front_house(x0, x1, y, eaves, ridge, deep, wall, roof, many, up, shop, high = 1.35, far = false) {
  side = far ? -1 : 1;
  mid = (x0 + x1) / 2;
  long = x1 - x0;
  translate([mid, y, 0]) rotate(far ? 180 : 0) {
    openings() {
      material(wall) rotate([90, 0, 90]) translate([0, 0, -long / 2]) linear_extrude(long) polygon([[0, -0.6], [deep * 2, -0.6], [deep * 2, eaves], [deep, ridge], [0, eaves]]);
      for (z = up) for (i = [0 : many - 1]) translate([(i - (many - 1) / 2) * long / many, 0, z]) opening("flat", 0.85, high, depth = 0.12, fill = "sash-window", sides = "white-paint", sill = "ashlar");
    }
    material(roof) rotate([90, 0, 90]) translate([0, 0, -long / 2 - 0.05]) linear_extrude(long + 0.1)
      polygon([[-0.3, eaves - 0.2], [deep, ridge], [deep * 2 + 0.3, eaves - 0.2], [deep * 2 + 0.3, eaves - 0.05], [deep, ridge + 0.15], [-0.3, eaves - 0.05]]);
    material("white-paint") box([-long / 2, -0.36, eaves - 0.24], [long / 2, -0.26, eaves - 0.12]);
    // The shopfront
    material(shop) {
      box([-long / 2 + 0.1, -0.2, 2.6], [long / 2 - 0.1, 0.1, 3.05]);
      box([-long / 2 + 0.05, -0.32, 3.05], [long / 2 - 0.05, 0.1, 3.15]);
      box([-long / 2 + 0.1, -0.1, -0.6], [long / 2 - 0.1, 0.1, 0.45]);
      for (i = [0 : 4]) translate([-long / 2 + 0.1 + i * (long - 0.4) / 4, -0.12, -0.3]) cube([0.2, 0.2, 3]);
    }
    material(GLASS) for (i = [0 : 3]) box([-long / 2 + 0.3 + i * (long - 0.4) / 4, -0.05, 0.45], [-long / 2 + 0.1 + (i + 1) * (long - 0.4) / 4, 0.1, 2.6]);
  }
  translate([x0 + 0.5, y + side * deep, ridge - 0.7]) chimney([0.7, 1.3], 2, stone = "old-red-brick", pots = 3);
}

// Beyond Lady Row, on the same side
front_house(40.3, 48.6, 1.95, 8.35, 10.9, 3.3, "cream-paint", "old-clay-tile", 3, [3.6, 5.9], "dark-timber");
front_house(48.6, 57.8, 1.95, 8.3, 9.9, 2.7, "white-paint", "clay-tile", 4, [3.6, 6], "red-sandstone", 1.1);
front_house(57.8, 65.8, 1.75, 10.4, 13, 5.2, "brick", "slate", 3, [3.8, 7], "iron", 1.9);
front_house(65.8, 73, 1.05, 10, 11.4, 2.7, "white-paint", "slate", 3, [3.8, 6.6], "white-paint", 1.6);
front_house(73, 79.8, 0.75, 9.3, 10.6, 3, "cream-paint", "clay-tile", 3, [3.8, 6.5], "dark-timber", 1.4);
front_house(79.8, 84, 0.7, 6, 7.8, 3.2, "white-paint", "clay-tile", 3, [3.6], "iron", 1.2);
front_house(84, 90, 0.7, 9.6, 11, 3.4, "cream-paint", "slate", 3, [3.8, 6.4], "dark-timber", 1.4);
front_house(90, 99.8, 0.6, 7.2, 9, 3.5, "white-paint", "clay-tile", 3, [3.7], "red-sandstone", 1.3);
front_house(99.8, 104, 0.6, 9.6, 12.5, 6.2, "cream-paint", "slate", 2, [3.7, 6.7], "dark-timber", 1.6);
front_house(104, 107.6, 0.6, 5.4, 6.3, 3.4, "brick", "slate", 2, [3.6], "dark-timber", 1.2);
front_house(107.6, 124, 0.6, 7.8, 9.2, 3.3, "white-paint", "clay-tile", 7, [3.6, 5.6], "iron", 1.2);
// Opposite. The first one is tall, with a steep roof
front_house(33.8, 40.4, -6.35, 14, 19.8, 6.5, "old-red-brick", "slate", 3, [3.9, 7.2, 10.6], "red-sandstone", 1.7, far = true);
front_house(87.8, 102, -5.9, 7.1, 10.1, 3.4, "cream-paint", "clay-tile", 6, [3.7, 5.4], "dark-timber", 1, far = true);
translate([102, -6.2, 0]) rotate(-5.1) front_house(0, 10, 0, 7.2, 9.6, 3.8, "white-paint", "clay-tile", 4, [3.7, 5.4], "iron", 1, far = true);
translate([112, -7.1, 0]) rotate(-9.6) front_house(0, 10.2, 0, 7, 8.6, 3.4, "cream-paint", "clay-tile", 4, [3.7, 5.4], "dark-timber", 1, far = true);
// The houses that close the view, where the street bends
translate([143.6, -10, 0]) rotate(-66.4) front_house(-13, 13, 0, 5.9, 8.2, 3.3, "white-paint", "clay-tile", 9, [3.7], "dark-timber", 1.2);
front_house(40.5, 51.8, -6.1, 9.2, 11.2, 3.6, "white-paint", "slate", 4, [3.8, 6.3], "dark-timber", 1.4, far = true);
front_house(51.8, 60, -6.1, 8.6, 10.7, 3.2, "brick", "clay-tile", 3, [3.8, 6.2], "iron", 1.4, far = true);
front_house(60, 69, -6.1, 8.3, 9.8, 2.6, "cream-paint", "clay-tile", 4, [3.7, 6], "door", 1.3, far = true);
front_house(69, 79, -6.1, 7.1, 9.6, 3.2, "white-paint", "clay-tile", 4, [3.7, 5.5], "dark-timber", 1, far = true);
front_house(79, 87.8, -6.1, 7.2, 10, 3.3, "brick", "clay-tile", 4, [3.7, 5.5], "iron", 1, far = true);
