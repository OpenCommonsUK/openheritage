use <openheritage-1.scad>
// The red brick wall under Tower Bridge Approach, with a blind arch every few metres, and the blue and white iron parapet of the road above.
// x is east and y is north. The line and heights are from the laser survey, and the look from a photograph.

LINE = [[6.88, 65.62], [3.85, 29.75], [0, 0], [-7.42, -71.61], [-12.15, -125.39]];
TOP = 7.4;
STONE_FROM = -98.28;
module run(a, b) let (long = norm(b - a), brick = a[1] > STONE_FROM, many = floor(long / 4.6), wide = long / max(1, many)) stand(a, b) {
  openings() { material(brick ? "brick" : "ashlar") box([-0.3, 0, -1], [long + 0.3, 1.4, TOP]); if (brick) for (i = [0 : many - 1]) translate([(i + 0.5) * wide, 0, -0.5]) opening("round", wide - 1.2, 6.3, depth = 0.35, fill = "brown-brick", sides = "brick"); }
  material("ashlar") box([-0.3, -0.25, TOP - 0.02], [long + 0.3, 1.5, TOP + 0.3]);
  // The parapet: posts, a pale panel of pierced iron and blue rails
  translate([0, 0.15, TOP + 0.3]) {
    material("white-paint") box([0, 0.02, 0.2], [long, 0.12, 1]);
    material("blue-paint") { box([0, -0.08, 0], [long, 0.22, 0.2]); box([0, -0.08, 1], [long, 0.22, 1.15]); for (i = [0 : many]) box([i * wide - 0.25, -0.16, -0.5], [i * wide + 0.25, 0.3, 1.25]); }
    material("blue-paint") for (i = [0 : many - 1], k = [0 : 5]) let (x = (i + (k + 0.5) / 6) * wide) translate([x, -0.01, 0.6]) rotate([0, 45, 0]) cube([0.36, 0.05, 0.36], center = true);
    for (i = [1 : 4 : many]) translate([i * wide, 0.07, 1.25]) { material("blue-paint") turned([[0.24, 0], [0.24, 0.3], [0.1, 0.8], [0.07, 3], [0.2, 3.15], [0, 3.2]], sides = 6); material("glass") translate([0, 0, 3.2]) cylinder(r1 = 0.16, r2 = 0.28, h = 0.6, $fn = 6); material("black-iron") translate([0, 0, 3.8]) cylinder(r1 = 0.34, r2 = 0.03, h = 0.45, $fn = 6); }
  }
}
for (i = [0 : len(LINE) - 2]) run(LINE[i], LINE[i + 1]);
