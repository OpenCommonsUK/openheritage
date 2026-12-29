use <openheritage-1.scad>

// The old cross in the churchyard: four worn steps, a short shaft and a round head with a sundial on it. The height is
// from the laser survey, and the shapes are measured from a photograph. The top of the cross has gone.
STEPS = [[1.25, 0.22], [0.92, 0.44], [0.62, 0.68], [0.33, 0.88]];   // radius, and height of the top
SHAFT = 1.55;
TOP = 2.05;

// A worn round step, whose edge sags and bulges
module worn(r, low, high, seed, n = 22) let (j = rands(0, 1, n * 2, seed)) hull() {
  translate([0, 0, low]) linear_extrude(0.02) polygon([for (i = [0 : n - 1]) (r + 0.05 * j[i]) * [cos(360 * i / n), sin(360 * i / n)]]);
  for (i = [0 : n - 1]) translate([(r - 0.05 + 0.05 * j[i]) * cos(360 * i / n), (r - 0.05 + 0.05 * j[i]) * sin(360 * i / n), high - 0.09 * j[i + n]]) cube(0.02);
  translate([0, 0, high]) cylinder(r = r * 0.7, h = 0.02, $fn = 12);
}
material("lichened-stone") for (i = [0 : 3]) worn(STEPS[i][0], i == 0 ? -0.3 : STEPS[i - 1][1] - 0.08, STEPS[i][1], i + 5, 26);
// Moss on the steps, in patches
material("rough-turf") for (i = [0 : 2]) for (k = [0 : 260]) let (r = rands(0, 1, 5, k + 140 * i), out = STEPS[i + 1][0] + (STEPS[i][0] - STEPS[i + 1][0] - 0.12) * r[0], a = 360 * r[1])
  translate([out * cos(a), out * sin(a), STEPS[i][1] - 0.03]) rotate(180 * r[2]) scale([0.1 + 0.14 * r[3], 0.1 + 0.1 * r[4], 0.045]) sphere(r = 1, $fn = 6);
material("weathered-stone") {
  translate([0, 0, 0.8]) rotate(45) cylinder(r = 0.135, h = SHAFT - 0.75, $fn = 4);
  translate([0, 0, SHAFT]) turned([[0.15, -0.03], [0.24, 0.1], [0.27, 0.2], [0.26, 0.34], [0.2, 0.46], [0.11, 0.52], [0, 0.54]], sides = 24);
}
material("lead") translate([0, 0, SHAFT + 0.24]) cylinder(r = 0.278, h = 0.035, $fn = 24);
