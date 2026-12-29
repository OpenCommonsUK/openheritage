use <openheritage-1.scad>
// The houses in the corner of Tower Green. x runs along the south range, from the Bell Tower, and y back to the green. The other range
// turns the corner. Lengths and heights are from the laser survey, and the fronts from photographs. Heights are above the zero in the
// facts, and the green is at GREEN.
GREEN = 0.4;

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

// One bay of a timber-framed front, w wide, between two heights: white plaster, posts, curved braces and a leaded window
module bay(w, from, to, glass = 0.42, brace = true) {
  high = to - from;
  translate([0, 0, from]) {
    material("white-paint") slab(0.05, 0.02) square([w, high]);
    material("dark-timber") slab(0.05, 0.09) {
      square([w, 0.24]); translate([0, high - 0.22]) square([w, 0.22]);
      for (x = [0, w - 0.22]) translate([x, 0]) square([0.22, high]);
      for (side = [0, 1]) translate([w / 2, 0]) mirror([side, 0]) {
        translate([w * glass / 2, 0]) square([0.17, high]);
        if (brace) polygon([[w / 2 - 0.15, high * 0.42], [w / 2 - 0.15, high * 0.55], [w * 0.36, high * 0.72], [w * glass / 2 + 0.1, high * 0.96], [w * glass / 2 + 0.1, high * 0.82], [w * 0.36, high * 0.58]]);
        if (brace) polygon([[w / 2 - 0.15, high * 0.34], [w / 2 - 0.15, high * 0.46], [w * 0.36, high * 0.28], [w * glass / 2 + 0.1, high * 0.18], [w * glass / 2 + 0.1, high * 0.05], [w * 0.36, high * 0.14]]);
      }
    }
    material("leaded-panes") slab(0.03, 0.11) translate([w / 2 - w * glass / 2 + 0.05, high * 0.3]) square([w * glass - 0.1, high * 0.58]);
  }
}
// A timber-framed gable on top of a bay, with its little tiled roof running back
module timber_gable(w, from, high, back) {
  translate([0, 0, from]) {
    material("white-paint") slab(0.05, 0.02) polygon([[0, 0], [w, 0], [w / 2, high]]);
    material("dark-timber") slab(0.05, 0.1) {
      square([w, 0.24]);
      translate([w * 0.2, high * 0.38]) square([w * 0.6, 0.18]);
      for (x = [0.33, 0.62]) translate([x * w, 0]) square([0.17, high * 0.4]);
      for (side = [0, 1]) translate([w / 2, 0]) mirror([side, 0]) polygon([[0, high], [0, high - 0.45], [w / 2 - 0.45, 0], [w / 2, 0]]);
    }
    material("leaded-panes") slab(0.03, 0.12) translate([w * 0.37, high * 0.12]) square([w * 0.25, high * 0.28]);
  }
  little_roof(w, from, high, back);
}
module little_roof(w, from, high, back) translate([0, back, from]) rotate([90, 0, 0]) material("brown-clay-tile") linear_extrude(back + 0.3)
  polygon([[-0.15, -0.1], [w / 2, high], [w + 0.15, -0.1], [w + 0.15, 0.14], [w / 2, high + 0.24], [-0.15, 0.14]]);
module fill(w, from, high, back, walls) material(walls) translate([0, back, from]) rotate([90, 0, 0]) linear_extrude(back) polygon([[0, 0], [w, 0], [w / 2, high]]);
// A roof along the houses: from eaves to eaves with its ridge between
module roof(from, to, eaves, ridge) material("brown-clay-tile") translate([from[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(to[0] - from[0]) polygon([[from[1] - 0.25, eaves - 0.15], [ridge[0], ridge[1]], [to[1] + 0.25, eaves - 0.15]]);
module gabled(from, to, eaves, ridge, base, walls) material(walls) translate([from[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(to[0] - from[0]) polygon([[from[1], base], [from[1], eaves - 0.1], [ridge[0], ridge[1] - 0.15], [to[1], eaves - 0.1], [to[1], base]]);
module entrance(wide = 1.1, high = 2.3, fill = "dark-green-paint") { material("white-paint") { slab(0.02, 0.08) translate([-wide / 2 - 0.22, 0]) square([wide + 0.44, high + 0.4]); box([-wide / 2 - 0.4, -0.35, high + 0.4], [wide / 2 + 0.4, 0, high + 0.55]); } material(fill) slab(0.02, 0.12) translate([-wide / 2, 0]) square([wide, high]); }

// The south range: brick towards the river, on top of the castle's inner wall
FRONT = 1; BACK = 12.6;
module green(x) translate([x, BACK, 0]) rotate(180) children();   // x is the right end of a piece, as seen from the green
HOUSES = [[6.2, 13.4, 9.3, 12.2], [13.4, 19.5, 9.3, 12.3], [19.5, 25.6, 9.2, 11.9]];
for (h = HOUSES) translate([h[0], 0, 0]) let (w = h[1] - h[0]) {
  material("brown-brick") translate([0, BACK, 0]) rotate([90, 0, 0]) linear_extrude(BACK - FRONT) polygon([[0, -5], [w, -5], [w, h[2]], [w / 2, h[3]], [0, h[2]]]);
  translate([0, FRONT, 0]) little_roof(w, h[2], h[3] - h[2], BACK - FRONT + 0.3);
}
for (h = HOUSES) green(h[1]) let (w = h[1] - h[0]) {
  bay(w, GREEN + 2.9, GREEN + 5.9, 0.6);
  bay(w, GREEN + 5.9, h[2], 0.42);
  timber_gable(w, h[2], h[3] - h[2], 0.1);
  material("brown-brick") slab(0.02, 0.1) translate([0, GREEN]) square([w, 2.95]);
  translate([0, -0.1, 0]) for (x = [0.2, 0.75]) translate([x * w, 0, GREEN + 0.9]) sash(1.2, 1.5);
  translate([0.48 * w, -0.1, GREEN]) entrance(1, 2.1);
}
// The narrow white piece, and the tall brick house with a flat front
gabled([25.6, FRONT], [27.6, BACK - 0.6], 6.6, [7, 9], -5, "white-paint");
material("brown-brick") box([25.5, FRONT - 0.05, 0], [27.7, FRONT + 1, 8.6]);
// Towards the river the brick stands on the stone of the castle wall
material("buff-ragstone") box([6, FRONT - 0.35, -5], [43.3, FRONT + 0.2, 1.6]);
material("caen-stone") for (x = [9, 13, 17.6, 23, 31, 38]) translate([x, FRONT - 0.35, -0.9]) slab(0.02, 0.06) square([1.3, 1.7]);
material("sash-window") for (x = [9, 13, 17.6, 23, 31, 38]) translate([x, FRONT - 0.35, -0.9]) slab(0.02, 0.09) translate([0.16, 0.16]) square([0.98, 1.38]);
roof([25.6, FRONT], [27.6, BACK - 0.6], 6.6, [7, 9.1]);
green(27.6) for (z = [1, 3.8]) translate([1, 0.6, GREEN + z]) sash(1.1, 1.4);
material("brown-brick") {
  box([27.6, FRONT, -5], [34.6, BACK, 10.4]);
  translate([27.6, BACK, 10.3]) rotate([90, 0, 0]) linear_extrude(BACK - FRONT) polygon([[1, 0], [6, 0], [4.6, 1.9], [2.4, 1.9]]);
}
translate([28.6, FRONT, 0]) little_roof(5, 10.4, 2.1, BACK - FRONT);
green(34.6) {
  for (z = [[3.6, 1.9], [6.8, 1.7]], x = [2.2, 5.2]) translate([x, 0, GREEN + z[0]]) sash(1.15, z[1]);
  translate([5.2, 0, GREEN + 0.8]) sash(1.8, 1.6);
  translate([1.8, 0, GREEN]) entrance();
  translate([3.5, 0, 10.6]) sash(1.4, 0.8);
  material("caen-stone") for (z = [3.1, 6.3, 10.2]) box([0, -0.07, GREEN + z], [7, 0, GREEN + z + 0.14]);
}
// The cottage at the end, brick below and timber in its gable
material("brown-brick") box([34.6, FRONT, -5], [43.2, BACK + 0.6, 6.4]);
translate([34.6, FRONT, 0]) { fill(8.6, 6.4, 4.4, BACK - FRONT + 0.6, "white-paint"); little_roof(8.6, 6.4, 4.4, BACK - FRONT + 0.9); }
translate([34.6, FRONT, 0]) timber_gable(8.6, 6.4, 4.4, 0.1);
translate([43.2, BACK + 0.6, 0]) rotate(180) {
  timber_gable(8.6, 6.4, 4.4, 0.1);
  for (x = [2.2, 6.4]) translate([x, 0, GREEN + 0.9]) sash(1.5, 1.3, "segmental");
  translate([4.3, 0, GREEN + 3.5]) sash(1.8, 1.4);
  for (x = [0.9, 4.4]) translate([x, 0, GREEN]) entrance(0.95, 2);
}
// The windows and the parapet towards the river
for (x = [8, 11.6, 15, 18, 22, 24.6, 29.4, 32.6, 36.6, 40.8], z = [2.6, 5.8]) translate([x, FRONT, z]) if (x < 34 || z < 5) sash(1.15, 1.9);
material("brown-brick") for (h = [[6.2, 13.4, 9.9], [13.4, 19.5, 10.2], [19.5, 25.6, 9.8], [27.6, 34.6, 10.9]]) box([h[0], FRONT - 0.12, h[2] - 0.9], [h[1], FRONT + 0.1, h[2]]);
material("caen-stone") for (h = [[6.2, 13.4, 9.9], [13.4, 19.5, 10.2], [19.5, 25.6, 9.8], [27.6, 34.6, 10.9]]) box([h[0], FRONT - 0.25, h[2]], [h[1], FRONT + 0.2, h[2] + 0.18]);
for (c = [[13.4, 9], [13.4, 4], [19.5, 5.6], [27.6, 9], [27.6, 5], [34.6, 8], [40, 4]]) translate([c[0], c[1], 8.6]) chimney([1, 1.9], 5, "brown-brick", pots = 3);

// The west range. Here x runs north along its front, from the corner to the Beauchamp Tower, and y is back from the green
translate([5.02, 16.06, 0]) rotate(93.4) {
  E = 9.1;
  gabled([-6.5, -1.6], [18.4, 5], E, [1.5, 12.4], -3, "brown-brick");
  roof([-6.5, -1.6], [18.4, 5], E, [1.5, 12.5]);
  material("brown-brick") box([-2, -3, -1], [5, -1.5, GREEN + 3]);
  material("lead") box([-2, -3.1, GREEN + 3], [5, -1.5, GREEN + 3.12]);
  for (b = [[-5.4, 0.4], [0.4, 4.8], [4.8, 9.6], [9.6, 14.4]]) translate([b[0], -1.6, 0]) let (w = b[1] - b[0], last = b[0] > 9) {
    material("white-paint") slab(0.02, 0.03) translate([0, GREEN + 3.1]) square([w, 2.9]);
    if (last) bay(w, GREEN + 3, GREEN + 6, 0.42);
    else { for (x = [0.27, 0.73]) translate([x * w, 0, GREEN + 3.6]) sash(1.05, 1.8); material("white-paint") slab(0.02, 0.18) if (b[0] > 0 && b[0] < 2) translate([w / 2, GREEN + 5.7]) arch("segmental", w * 0.42, 0.5, 0.45); else polygon([[0.24 * w, GREEN + 5.7], [0.76 * w, GREEN + 5.7], [0.5 * w, GREEN + 6.2]]); }
    bay(w, GREEN + 6, E, 0.38);
    timber_gable(w, E, 2.5, 3.2);
    translate([0, b[0] < 4 ? -1.4 : 0, GREEN]) for (x = [0.3, 0.74]) if (!last) translate([x * w, 0, 0.9]) sash(0.95, 1.6, "segmental"); else if (x > 0.5) translate([x * w, 0, 0]) entrance(1.3, 2.4);
  }
  material("black-iron") for (z = [GREEN + 3.6, GREEN + 4.1]) box([-2, -3.05, z], [5, -3, z + 0.05]);
  material("black-iron") for (x = [-2 : 0.35 : 5]) box([x, -3.05, GREEN + 3.1], [x + 0.03, -3.01, GREEN + 4.1]);
  // The white piece between the timber and the brick
  translate([14.4, -1.6, 0]) { material("white-paint") { box([0, -0.05, GREEN], [4, 0.4, 9.3]); for (z = [3, 6.2]) box([0, -0.2, GREEN + z], [4, 0, GREEN + z + 0.15]); box([-0.1, -0.35, 9.2], [4, 0.4, 9.45]); } for (z = [3.8, 6.9]) translate([1.4, -0.06, GREEN + z]) sash(1, 1.5); // the glazed porch
    material("white-paint") { box([0, -1.5, GREEN + 2.7], [4.1, 0, GREEN + 2.95]); for (x = [0.1, 1.2, 2.4, 3.7]) box([x, -1.35, GREEN], [x + 0.12, -1.23, GREEN + 2.7]); } material("sash-window") box([0.15, -1.3, GREEN + 0.3], [3.75, -1.26, GREEN + 2.7]); }

  // The brick house with three gables
  gabled([18.4, -1], [32, 6], 9.9, [2.4, 12.6], -3, "brown-brick");
  roof([18.4, -1], [32, 6], 9.9, [2.4, 12.7]);
  for (x = [20.7, 24.9, 29.3]) translate([x - 1.9, -1, 0]) { fill(3.8, 9.7, 2.3, 3, "brown-brick"); little_roof(3.8, 9.7, 2.3, 3.2); translate([1.9, 0, 9.9]) sash(1.3, 0.95); }
  translate([0, -1, GREEN]) {
    for (x = [19.8, 22.4, 25.1, 27.6, 30.2]) { translate([x, 0, 3.9]) sash(1.15, 1.9); translate([x, 0, 7.1]) sash(1.15, 1.3); if (x < 21 || (x > 25 && x < 28)) translate([x, 0, 0.9]) sash(1.15, 1.7); }
    for (x = [22.4, 30.2]) translate([x, 0, 0]) entrance(1, 2.3);
    material("brown-brick") for (z = [3.1, 6.4, 9]) box([18.4, -0.08, z], [32, 0.1, z + 0.18]);
  }
  for (c = [[-2.6, 5.2], [2.6, 5.2], [7, 5.2], [18.4, 1.5], [26.6, 2.4], [11.4, 4.4]]) translate([c[0], c[1], 9]) chimney([1.6, 0.9], 5, "brown-brick", pots = 3);
}
