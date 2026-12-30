use <openheritage-1.scad>

// The pillbox at Connaught Gardens, Sidmouth. Metres. x runs along the path in front of it and y runs back from the path.
// Zero is the path below the middle of its face. Trees hide it from the laser survey, so its size is from photographs, with the plaque
// and the wall for scale.
C = "brown-concrete";
FACE = [[-1.5, 2.6], [1.3, 2.6], [2.5, 3.5], [2.5, 6], [-2.7, 6], [-2.7, 3.5]];
openings() {
  material(C) translate([0, 0, 0.2]) linear_extrude(1.9) polygon(FACE);
  stand(FACE[0], FACE[1]) translate([1.4, 0, 1.02]) opening("flat", 2.3, 0.34, depth = 0.7, fill = "shadow", sides = C);
}
material(C) { translate([0, 0, 2.05]) linear_extrude(0.08) offset(delta = 0.04) polygon(FACE); translate([0, 0, 0.4]) linear_extrude(0.5) offset(delta = 0.3) polygon(FACE);
  box([-3.9, 4, 0.2], [-2.6, 5.8, 1.95]); box([2.4, 4.2, 0.2], [3.6, 5.8, 1.85]); }
material("short-grass") translate([0, 0, 2.12]) linear_extrude(0.14, scale = 0.8) offset(delta = -0.15) polygon(FACE);
material("blue-paint") translate([-0.15, 2.6, 1.72]) rotate([90, 0, 0]) scale([0.7, 1, 1]) cylinder(r = 0.36, h = 0.04, $fn = 24);
material("white-paint") translate([-0.15, 2.555, 1.72]) for (i = [-3 : 3]) box([-0.14 + abs(i) * 0.015, -0.005, i * 0.07], [0.14 - abs(i) * 0.015, 0, i * 0.07 + 0.02]);
// The flint wall that holds up the beds in front of it, and the slab between them
material("flint") box([-6.5, 0, -0.4], [5.5, 0.4, 0.72]);
for (k = [0 : 27]) material("flint") translate([-6.3 + k * 0.43, 0.2, 0.7]) scale([1.3, 1.1, 0.6]) sphere(r = 0.18, $fn = 6);
material("paving") box([-0.75, 0.4, 0.3], [0.75, 2.7, 0.7]);
material("bare-earth") for (s = [[-4.2, -0.75], [0.75, 4]]) hull() { box([s[0], 0.4, 0.2], [s[1], 0.42, 0.6]); box([s[0], 2.5, 0.2], [s[1], 2.6, 0.8]); }
for (i = [0 : 90]) let (r = rands(0, 1, 3, i + 5), x = (i % 2 == 0 ? -4.1 : 0.85) + 3.1 * r[0], y = 0.55 + 1.9 * r[1]) translate([x, y, 0.62 + 0.1 * y]) {
  material("climbing-leaves") sphere(r = 0.12, $fn = 5);
  material(i % 3 == 0 ? "bright-orange-brick" : "yellow-paint") translate([0, 0, 0.1]) sphere(r = 0.055, $fn = 5);
}
