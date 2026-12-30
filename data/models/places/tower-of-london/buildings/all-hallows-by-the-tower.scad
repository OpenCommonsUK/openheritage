use <openheritage-1.scad>
// x runs along the church to the east and y across it, turned from the National Grid. Heights and the shape of the tower are from the
// laser survey, and the east end from a photograph. The windows of the sides are guesses.

// Windows along each long side of an outline: rows of [sill, width, height, kind], with `step` between them
module fronts(outline, rows, step, least = 7) for (i = [0 : len(outline) - 1]) let (a = outline[i], b = outline[(i + 1) % len(outline)], long = norm(b - a), many = floor((long - 1) / step))
  if (long > least) stand(a, b) for (k = [0 : many - 1], r = rows) translate([long / 2 + (k - (many - 1) / 2) * step, 0, r[0]]) pane(r[1], r[2], r[3]);
module pane(wide, high, kind = "flat") {
  material("ashlar") { slab(0.02, 0.07) if (kind == "flat") translate([-wide / 2 - 0.18, -0.18]) square([wide + 0.36, high + 0.36]); else arch(kind, wide + 0.4, high + 0.2); }
  material("sash-window") slab(0.02, 0.1) arch(kind, wide, high);
}
module column(r, high, base = 0.5) { turned([[r * 1.35, 0], [r * 1.35, base * 0.5], [r, base], [r * 0.86, high - r * 2], [r * 1.3, high - r * 0.5], [r * 1.35, high]], sides = 14); }
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

module tall(wide, high, many) { material("ashlar") slab(0.05, 0.1) arch("segmental", wide + 0.6, high + 0.35, 0.8); material("shadow") slab(0.05, 0.13) intersection() { arch("segmental", wide, high, 0.7); for (i = [0 : many - 1], z = [0, high * 0.5]) translate([-wide / 2 + (i + 0.5) * wide / many, z]) translate([-(wide / many - 0.16) / 2, 0]) square([wide / many - 0.16, high * 0.5 - 0.16]); } }
// The nave with its low curved roof, and the aisles
module nave(from, to, grow = 0) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) polygon([[-5 - grow, 12.2 - 0.6 * grow], [-5 - grow, 12.4], [-3, 13.5 + grow], [0, 14.4 + grow], [3, 13.5 + grow], [5 + grow, 12.4], [5 + grow, 12.2 - 0.6 * grow]]);
material("buff-ragstone") { box([-19.2, -4.2, -1], [13.6, 5.7, 12.3]); box([-10, -11.6, -1], [13.2, -5, 7.4]); box([-11, 5, -1], [14, 11, 7.4]); }
material("lead") { translate([0, 0.75, 0]) nave(-19.3, 13.4, 0.2); box([-9.8, -11.4, 7.35], [13, -4.5, 7.5]); box([-10.8, 6, 7.35], [13.8, 10.8, 7.5]); }
material("ashlar") { box([-10.1, -11.8, 7.2], [13.4, -11.4, 7.9]); box([-11.1, 10.8, 7.2], [14.2, 11.2, 7.9]); }
for (i = [0 : 5]) { translate([-7.6 + i * 3.9, -11.6, 2.2]) tall(2.2, 3.8, 3); translate([-7.6 + i * 3.9, 11, 2.2]) rotate(180) tall(2.2, 3.8, 3); translate([0, 0.75, 0]) for (s = [0, 180]) rotate(s) translate([-9.6 + i * 3.9, -4.95, 8.4]) tall(2, 3, 3); }
// The brick east end, with its tall window, the arms in the gable and a cross
translate([13.6, 0.75, 0]) rotate(90) {
  GABLE = [[-5.9, -1], [5.9, -1], [5.7, 12.4], [2.8, 14.8], [-2.8, 14.8], [-5.7, 12.4]];
  material("dark-brown-brick") slab(0.4, 0.3) polygon(GABLE);
  // the brickwork stands out in panels on each side of the arms
  material("brown-brick") slab(0.4, 0.38) for (s = [-1, 1]) difference() { polygon([[s * 1.5, 12.7], [s * 5.2, 12.7], [s * 2.6, 14.6], [s * 1.5, 14.6]]); polygon([[s * 1.75, 12.9], [s * 4.5, 12.9], [s * 2.5, 14.4], [s * 1.75, 14.4]]); }
  material("ashlar") {
    slab(0.4, 0.5) { for (s = [-1, 1]) polygon([[s * 6, 12.3], [s * 5.6, 12.9], [s * 2.8, 15.25], [s * 2.8, 14.75], [s * 5.5, 12.4]]); translate([-2.9, 14.75]) square([5.8, 0.3]); }
    slab(0.4, 0.42) { translate([-5.8, 12.2]) square([2.4, 0.22]); translate([3.4, 12.2]) square([2.4, 0.22]); }
    // little stone knobs up the slopes, and a parapet pierced with crosses between two posts
    for (s = [-1, 1], k = [0 : 6]) translate([s * (5.5 - k * 0.42), -0.1, 13.1 + k * 0.35]) rotate([0, 45, 0]) cube([0.28, 0.5, 0.28], center = true);
    for (s = [-1, 1]) box([s * 5.95 - 0.3, -0.75, 12.1], [s * 5.95 + 0.3, 0, 12.6]);
    slab(0.2, 0.2) { for (s = [-1, 1]) polygon([[s * 2.9, 15], [s * 2.6, 15], [s * 2.6, 15.9], [s * 2.9, 15.7]]);
      polygon([[-2.9, 15.7], [0, 16.4], [2.9, 15.7], [2.9, 15.95], [0, 16.7], [-2.9, 15.95]]);
      for (k = [-2 : 2]) translate([k * 1.05, 0]) let (h = 15.95 + 0.35 * (1 - abs(k) / 2)) { polygon([[-0.5, 15], [-0.35, 15], [0.5, h], [0.35, h]]); polygon([[0.5, 15], [0.35, 15], [-0.5, h], [-0.35, h]]); }
      translate([-0.11, 16.4]) square([0.22, 2.1]); translate([-0.62, 17.6]) square([1.24, 0.22]); }
  }
  // the arms: a shield between two beasts, under a crest
  translate([0, -0.3, 12.55]) material("carved-stone") { slab(0.02, 0.12) translate([-1.35, 0]) square([2.7, 2.1]); slab(0.02, 0.26) { polygon([[-0.42, 1.25], [0.42, 1.25], [0.42, 0.7], [0, 0.25], [-0.42, 0.7]]); translate([0, 1.6]) circle(r = 0.28, $fn = 8); translate([-1.1, 0.1]) square([2.2, 0.14]); }
    for (s = [-1, 1]) translate([s * 0.85, -0.12, 0.9]) { scale([0.6, 0.4, 1.5]) sphere(0.38, $fn = 8); translate([-s * 0.1, -0.05, 0.65]) sphere(0.2, $fn = 7); } }
  // the tall square-headed window: six lights, with small pointed heads, in two rows
  translate([0, -0.3, 1.6]) {
    material("ashlar") { slab(0.05, 0.22) difference() { translate([-3.4, -0.3]) square([6.8, 10.7]); square_hole(); } box([-3.7, -0.4, 10.3], [3.7, 0, 10.55]); slab(0.05, 0.16) { for (i = [1 : 5]) translate([-3 + i - 0.08, 0]) square([0.16, 10]); for (z = [3.3, 6.5]) translate([-3, z]) square([6, 0.16]);
      for (i = [0 : 5]) translate([-2.5 + i, 8.6]) difference() { translate([-0.5, 0]) square([1, 1.4]); translate([0, -0.1]) arch("pointed", 0.84, 1.25, 0.7); } } }
    material("leaded-panes") slab(0.05, 0.05) square_hole();
  }
}
module square_hole() translate([-3, 0]) square([6, 10]);
for (y = [-8.2, 8.7]) translate([y < 0 ? 13.2 : 14, y, 2]) rotate(90) tall(3, 4.2, 4);
// The west end, and the brick tower with its green copper spire
material("buff-ragstone") { box([-19.6, -9.4, -1], [-10, -4, 10.4]); box([-21.2, 5, -1], [-12.6, 17.2, 9]); }
material("lead") { box([-19.4, -9.2, 10.35], [-10, -4.4, 10.5]); translate([0, 17.4, 9]) rotate([90, 0, 0]) linear_extrude(11.6) polygon([[-21.4, 0], [-12.4, 0], [-12.4, 0.5], [-19, 2.5], [-21.4, 1]]); }
translate([-22.6, 0.4, 0]) {
  material("brown-brick") box([-3.3, -3.3, -1], [3.3, 3.3, 22.5]);
  material("ashlar") { for (z = [8, 15, 21.6]) box([-3.45, -3.45, z], [3.45, 3.45, z + 0.3]); for (x = [-3.3, 3.3], y = [-3.3, 3.3]) translate([x, y, 11]) cube([0.6, 0.6, 24], center = true);
    difference() { box([-3.3, -3.3, 22.4], [3.3, 3.3, 23.8]); box([-2.9, -2.9, 22.3], [2.9, 2.9, 24]); } }
  for (a = [0 : 90 : 270]) rotate(a) { material("ashlar") translate([0, -3.3, 16.4]) slab(0.02, 0.1) arch("round", 2.2, 4.3); material("louvres") translate([0, -3.3, 16.7]) slab(0.02, 0.14) arch("round", 1.6, 3.7); translate([0, -3.3, 10]) pane(1.2, 2.4, "round"); }
  material("white-paint") translate([0, 0, 22.5]) for (a = [22.5 : 45 : 360]) rotate(a) translate([1.7, 0, 0]) cylinder(r = 0.22, h = 4.6, $fn = 8);
  material("green-lead") { translate([0, 0, 22.4]) cylinder(r = 2.5, h = 0.6, $fn = 16); translate([0, 0, 27]) turned([[2.3, 0], [2.2, 0.4], [1.5, 1.6], [1.1, 3], [0.6, 6], [0.05, 11.5]], sides = 8); }
}
