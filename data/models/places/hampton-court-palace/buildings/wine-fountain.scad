use <openheritage-1.scad>

// The wine fountain in Clock Court at Hampton Court Palace.
//
// Metres. Zero is the middle of the fountain. The size, the panels and the lions' heads follow a photograph. Its place is an estimate.

STONE = "ashlar";

hexagon = function(r) [for (i = [0 : 5]) r * [cos(i * 60), sin(i * 60)]];
material("timber") for (s = [[3.4, 0.35], [2.6, 0.7]]) translate([0, 0, -0.2]) linear_extrude(s[1] + 0.2) polygon(hexagon(s[0]));
material(STONE) {
  translate([0, 0, 0.6]) linear_extrude(0.45) polygon(hexagon(1.95));
  translate([0, 0, 1]) linear_extrude(1.2) polygon(hexagon(1.7));
  translate([0, 0, 2.1]) linear_extrude(0.5) difference() {
    polygon(hexagon(1.95));
    polygon(hexagon(1.7));
  }
  translate([0, 0, 2.1]) linear_extrude(0.2) polygon(hexagon(1.8));
  translate([0, 0, 2.2]) linear_extrude(1.6) polygon(hexagon(1.2));
  translate([0, 0, 3.7]) linear_extrude(0.18) polygon(hexagon(1.4));
  translate([0, 0, 3.8]) linear_extrude(0.55) polygon(hexagon(0.85));
  translate([0, 0, 4.3]) linear_extrude(0.14) polygon(hexagon(1.0));
  translate([0, 0, 4.4]) linear_extrude(0.3) polygon(hexagon(0.6));
}
material("lead") translate([0, 0, 4.7]) turned([[0.62, 0], [0.5, 0.18], [0.2, 0.3], [0.05, 0.35]], 6);
for (i = [0 : 5]) rotate(i * 60 + 30) {
  material("red-paint") {
    translate([1.7 * cos(30) - 0.02, -0.62, 1.15]) cube([0.06, 1.24, 0.85]);
    translate([1.2 * cos(30) - 0.02, -0.42, 2.4]) cube([0.06, 0.84, 1.15]);
  }
  material("gold-paint") for (h = [[1.7, 1.6, 0.16], [1.2, 3.1, 0.13], [0.85, 4.05, 0.09]]) translate([h[0] * cos(30) + 0.03, 0, h[1]]) sphere(h[2], $fn = 8);
}
material("gold-paint") translate([0, 0, 5]) turned([[0.1, 0], [0.16, 0.2], [0.08, 0.38], [0.1, 0.5], [0.02, 0.62]], 6);

// Grasses and flowers round the upper basin
material("hedge") for (i = [0 : 17]) let (a = i * 20 + 7) translate([1.5 * cos(a), 1.5 * sin(a), 2.3]) rotate([12 * sin(i * 77), 12 * cos(i * 50), 0]) cylinder(r1 = 0.09, r2 = 0.01, h = 0.65, $fn = 4);
