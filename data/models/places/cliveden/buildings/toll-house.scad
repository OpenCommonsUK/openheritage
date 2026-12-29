use <openheritage-1.scad>

// The toll keeper's house of 1867, with eight sides and two storeys, beside the north end of the bridge. The garden and the
// river are towards minus y, and the bridge is on the right. Its width and heights are from the laser survey, where trees
// hide part of it, and the rest is from a photograph taken from the bridge.
HALF = 3.35;
EAVES = 6;
PEAK = 7.75;
SIDE = 2 * HALF * tan(22.5);

module ring(r, low, high) translate([0, 0, low]) rotate(22.5) cylinder(r = r / cos(22.5), h = high - low, $fn = 8);
openings() {
  material("brick") ring(HALF, -0.5, EAVES);
  for (k = [0 : 7]) rotate(k * 45) translate([0, -HALF, 0]) {
    if (k % 2 == 0 || k == 7 || k == 1) translate([0, 0, 3.75]) opening("flat", 0.85, 1.45, fill = "sash-window", sides = "white-paint", sill = "ashlar");
    if (k == 0) opening("flat", 0.85, 2, fill = "white-paint", sides = "white-paint");
    if (k % 2 == 0 && k > 0) translate([0, 0, 0.9]) opening("flat", 0.85, 1.35, fill = "sash-window", sides = "white-paint", sill = "ashlar");
  }
}
// Shallow brick strips at the corners, the stone band, and the bricks set out under the eaves.
material("brick") {
  for (k = [0 : 7]) rotate(k * 45 + 22.5) translate([0, -HALF / cos(22.5), 0]) translate([0, 0.08, -0.5]) cylinder(r = 0.22, h = EAVES + 0.45, $fn = 8);
  ring(HALF + 0.08, EAVES - 0.22, EAVES);
  for (k = [0 : 7], i = [-5 : 5]) rotate(k * 45) translate([i * SIDE / 11, -HALF, 0]) box([-0.06, -0.08, EAVES - 0.34], [0.06, 0, EAVES - 0.2]);
}
material("ashlar") ring(HALF + 0.17, 2.95, 3.2);
// The door has six panels, with a small window among them, and a step.
translate([0, -HALF + 0.12, 0]) { material("cream-paint") for (x = [-0.18, 0.18], z = [[0.15, 0.6], [0.7, 1.2]]) box([x - 0.13, -0.03, z[0]], [x + 0.13, 0.05, z[1]]); material("shadow") box([-0.13, -0.035, 1.4], [0.13, 0.05, 1.75]); material("black-iron") box([0.3, -0.05, 0.98], [0.34, 0.05, 1.12]); }
material("ashlar") box([-0.6, -HALF - 0.35, -0.4], [0.6, -HALF, 0.02]);
// Creepers climb beside the door.
material("rough-turf") for (i = [0 : 26]) let (r = rands(0, 1, 3, i)) translate([-0.75 - 0.35 * r[0], -HALF - 0.1, 4.6 * r[1]]) scale([0.16, 0.08, 0.22]) sphere(r = 1, $fn = 6);
material("hedge") for (i = [0 : 9]) let (r = rands(-1, 1, 3, i + 50)) translate([-1.5 + 0.55 * r[0], -HALF - 0.75 + 0.35 * r[1], 0.55 + 0.35 * r[2]]) sphere(r = 0.5, $fn = 7);
material("iron") ring(HALF + 0.42, EAVES - 0.02, EAVES + 0.08);
material("slate") translate([0, 0, EAVES + 0.06]) rotate(22.5) cylinder(r1 = (HALF + 0.4) / cos(22.5), r2 = 0.3, h = PEAK - EAVES, $fn = 8);
material("brown-clay-tile") for (k = [0 : 7]) rotate(k * 45 + 22.5) bar([0, -(HALF + 0.38) / cos(22.5), EAVES + 0.1], [0, -0.3, PEAK + 0.08], 0.16);
// One round chimney in the middle, with rings of brick.
material("lead") translate([0, 0, PEAK - 0.35]) cylinder(r = 0.72, h = 0.4, $fn = 12);
material("brick") translate([0, 0, PEAK - 0.2]) { cylinder(r = 0.55, h = 2.3, $fn = 12); translate([0, 0, 1.25]) cylinder(r = 0.62, h = 0.12, $fn = 12); translate([0, 0, 1.95]) cylinder(r = 0.64, h = 0.3, $fn = 12); }
material("clay-pot") for (s = [-1, 1]) translate([s * 0.22, 0, PEAK + 2]) cylinder(r1 = 0.15, r2 = 0.12, h = 0.5, $fn = 10);
