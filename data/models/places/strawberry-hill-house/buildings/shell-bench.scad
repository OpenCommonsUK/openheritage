use <openheritage-1.scad>

// The seat like a giant scallop shell. Its size is judged from a photograph, beside an ordinary seat height of 0.45 m.
WIDE = 2.3;
HIGH = 2.05;
RIBS = 17;

function edge(a) = [cos(a) * WIDE / 2 * (a < 20 || a > 160 ? 0.93 : 1), 0.78 + sin(a) * (HIGH - 0.78)];
// The ribbed back, leaning out towards its edge.
material("white-paint") {
  for (i = [0 : RIBS - 1]) let (a = -14 + i * 208 / RIBS, b = a + 208 / RIBS, m = (a + b) / 2)
    hull() {
      translate([0, 0.12, 0.5]) sphere(0.07, $fn = 6);
      for (c = [a, b]) translate([edge(c)[0], 0.34 - 0.18 * abs(cos(c)), edge(c)[1]]) sphere(0.03, $fn = 6);
      translate([edge(m)[0] * 1.03, 0.42 - 0.2 * abs(cos(m)), 0.78 + (edge(m)[1] - 0.78) * 1.04]) sphere(0.055, $fn = 6);
    }
  // the seat, its foot and the scrolls at its ends
  translate([0, -0.05, 0.42]) linear_extrude(0.1) scale([1.06, 0.48]) circle(1, $fn = 24);
  box([-1.15, -0.5, -0.2], [1.15, 0.35, 0.08]);
  for (k = [-1, 1]) { hull() { translate([k * 0.92, -0.32, 0.05]) cylinder(r = 0.1, h = 0.1, $fn = 10); translate([k * 0.78, -0.25, 0.4]) cylinder(r = 0.1, h = 0.05, $fn = 10); }
    translate([k * 1.02, -0.1, 0.66]) rotate([90, 0, 0]) cylinder(r = 0.15, h = 0.5, center = true, $fn = 12);
    translate([k * 1.0, -0.1, 0.5]) box([-0.06, -0.25, -0.05], [0.06, 0.3, 0.1]); }
  difference() { translate([0, -0.1, 0.42]) scale([0.42, 0.34, 0.34]) sphere(1, $fn = 16); box([-1, -1, 0.44], [1, 1, 1]); }
}
