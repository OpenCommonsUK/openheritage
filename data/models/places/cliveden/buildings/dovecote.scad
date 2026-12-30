use <openheritage-1.scad>

// The round dovecote at the end of the forecourt wall: bands of brick and stone below, and two eight-sided storeys of wood above.
// Its place, its width and its heights are from the laser survey, and everything else from a photograph taken from the forecourt.
RADIUS = 1.22;
STONE = "weathered-stone";
WOOD = "dark-timber";
module drum(low, high, radius, mat) material(mat) translate([0, 0, low]) cylinder(r = radius, h = high - low, $fn = 32);
module eight(low, high, r1, r2, mat) material(mat) translate([0, 0, low]) rotate(22.5) cylinder(r1 = r1, r2 = r2, h = high - low, $fn = 8);
module round_it(count, from = 0) for (i = [0 : count - 1]) rotate(from + i * 360 / count) children();

// Bands of brick and stone.
drum(-0.5, 3.6, RADIUS, "brick");
for (band = [[0.64, 0.9], [1.3, 1.62], [2.18, 2.44], [2.92, 3.14]]) drum(band[0], band[1], RADIUS + 0.015, STONE);
drum(3.12, 3.24, RADIUS + 0.09, STONE);
drum(3.22, 3.42, RADIUS + 0.04, STONE);
// A narrow slit with stone round it.
rotate(110) { material(STONE) box([RADIUS - 0.2, -0.2, 1.6], [RADIUS + 0.03, 0.2, 2.2]); material("shadow") box([RADIUS - 0.1, -0.05, 1.68], [RADIUS + 0.04, 0.05, 2.14]); }
// The ring of slits, with squares of brick between them.
drum(3.4, 4.35, RADIUS + 0.02, STONE);
round_it(10) {
  material("shadow") box([RADIUS - 0.1, -0.045, 3.56], [RADIUS + 0.03, 0.045, 4.06]);
  rotate(18) material("brick") for (y = [-1, 0, 1]) rotate(y * 5) box([RADIUS - 0.1, -0.075, 3.58], [RADIUS + 0.025, 0.075, 4.06]);
}
// The frieze of round shields and flutes, and a deep cornice with a row of small teeth.
drum(4.33, 4.42, RADIUS + 0.07, STONE);
drum(4.4, 4.98, RADIUS + 0.02, STONE);
round_it(8, 11) {
  translate([RADIUS + 0.01, 0, 4.7]) rotate([0, 90, 0]) material("carved-stone") { cylinder(r = 0.17, h = 0.03, $fn = 16); cylinder(r = 0.11, h = 0.05, $fn = 14); cylinder(r1 = 0.05, r2 = 0.02, h = 0.09, $fn = 10); }
  for (a = [-4, 0, 4]) rotate(22.5 + a) material(STONE) box([RADIUS, -0.022, 4.5], [RADIUS + 0.045, 0.022, 4.92]);
}
round_it(56) material(STONE) box([RADIUS, -0.03, 4.98], [RADIUS + 0.11, 0.03, 5.05]);
material(STONE) translate([0, 0, 5.04]) turned([[RADIUS + 0.12, 0], [RADIUS + 0.17, 0.05], [RADIUS + 0.24, 0.14], [RADIUS + 0.24, 0.19], [RADIUS + 0.05, 0.36], [RADIUS - 0.05, 0.4]], sides = 32);
// The lower storey of wood, with sloping boards.
eight(5.42, 6.2, 1.13, 1.09, WOOD);
eight(5.4, 5.5, 1.2, 1.17, "lead");
for (i = [0 : 7]) rotate(i * 45) {
  for (k = [0 : 3]) material("louvres") hull() { box([1.02, -0.42, 5.52 + k * 0.165], [1.09, 0.42, 5.54 + k * 0.165]); box([0.99, -0.42, 5.66 + k * 0.165], [1.03, 0.42, 5.67 + k * 0.165]); }
  rotate(22.5) material(WOOD) box([1.02, -0.045, 5.45], [1.15, 0.045, 6.2]);
}
eight(6.14, 6.24, 1.2, 1.2, WOOD);
eight(6.22, 6.72, 1.25, 0.98, "dark-clay-tile");
// The upper storey leans out, with two rows of holes and ledges for the doves.
eight(6.7, 7.72, 0.96, 1.05, WOOD);
for (i = [0 : 7]) rotate(i * 45) {
  for (z = [6.84, 7.2]) let (out = 0.89 + (z - 6.7) * 0.085) {
    material("louvres") {
      box([out - 0.05, -0.4 - (z - 6.7) * 0.06, z - 0.03], [out + 0.12, 0.4 + (z - 6.7) * 0.06, z + 0.02]);
      box([out - 0.02, -0.03, z], [out + 0.06, 0.03, z + 0.34]);
      for (y = [-0.2, 0.2]) box([out - 0.05, y - 0.15, z + 0.05], [out + 0.03, y + 0.15, z + 0.3]);
    }
    material("shadow") for (y = [-0.2, 0.2]) translate([out + 0.02, y, z + 0.12]) rotate([90, 0, 90]) linear_extrude(0.02) union() { circle(r = 0.065, $fn = 10); translate([-0.065, -0.07]) square([0.13, 0.07]); }
  }
  rotate(22.5) material(WOOD) hull() { box([0.92, -0.04, 6.7], [1.01, 0.04, 6.72]); box([1.02, -0.04, 7.7], [1.11, 0.04, 7.72]); }
}
eight(7.68, 7.82, 1.12, 1.16, WOOD);
// A steep tiled roof that flares at its foot, and a ball on a stem.
eight(7.8, 8.02, 1.24, 1.08, "dark-clay-tile");
eight(8.01, 9.55, 1.08, 0.08, "dark-clay-tile");
material("lead") translate([0, 0, 9.46]) { turned([[0.14, 0], [0.06, 0.16], [0.13, 0.22], [0.05, 0.27], [0.05, 0.42], [0.09, 0.46], [0.05, 0.5]], sides = 10); translate([0, 0, 0.62]) sphere(r = 0.15, $fn = 14); }
// The end of the wall, with a balustrade along its top. North of here ivy hides it.
translate([0, 1, 0]) { material("brick") box([-0.25, 0, -0.5], [0.25, 2.2, 3.1]); material(STONE) { box([-0.38, 0, 3.1], [0.38, 2.2, 3.35]); box([-0.3, 0, 3.35], [0.3, 0.6, 4.55]); box([-0.35, 0, 4.5], [0.35, 2.2, 4.75]); for (y = [0.8 : 0.24 : 2.1]) translate([0, y, 3.35]) turned([[0.08, 0], [0.05, 0.15], [0.1, 0.45], [0.05, 0.9], [0.09, 1.17]], sides = 8); } }
