use <openheritage-1.scad>

// The round lily pond in the flower garden, inside a low fence of iron hoops. The laser survey shows the top of the fence and
// the tall plants in the middle, and the rest is from a photograph.
ACROSS = 3.3;
HIGH = 0.5;
HOOPS = 26;

material("weathered-stone") translate([0, 0, -0.3]) linear_extrude(0.36) difference() { circle(d = ACROSS, $fn = 40); circle(d = ACROSS - 0.5, $fn = 40); }
material("shadow") translate([0, 0, -0.2]) cylinder(d = ACROSS - 0.45, h = 0.22, $fn = 40);
material("black-iron") for (i = [0 : HOOPS - 1]) rotate(i * 360 / HOOPS) for (k = [0 : 5]) let (
  at = function(k) let (a = 180 * k / 6, side = -cos(a) * 360 / HOOPS, r = ACROSS / 2) [r * cos(side), r * sin(side), HIGH * pow(sin(a), 0.7)]
) bar(at(k), at(k + 1), 0.025);
material("hedge") for (i = [0 : 17]) let (r = rands(0, 1, 3, i + 5)) translate([(0.5 + 0.8 * r[0]) * cos(i * 137), (0.5 + 0.8 * r[0]) * sin(i * 137), 0.02]) cylinder(r = 0.11 + 0.06 * r[1], h = 0.02, $fn = 9);
// Reeds and tall leaves in the middle
material("hedge") for (i = [0 : 25]) let (r = rands(0, 1, 3, i + 90)) hull() {
  translate([0.4 * cos(i * 137) * r[0], 0.4 * sin(i * 137) * r[0], 0]) cylinder(r = 0.03, h = 0.02, $fn = 4);
  translate([0.75 * cos(i * 137) * r[0], 0.75 * sin(i * 137) * r[0], 0.6 + 0.6 * r[1]]) cylinder(r = 0.008, h = 0.02, $fn = 4);
}
