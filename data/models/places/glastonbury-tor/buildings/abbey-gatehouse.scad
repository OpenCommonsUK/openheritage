// The abbey's gatehouse on Magdalene Street. Lengths are in metres. The front faces minus y, on to the street, so x runs to
// the south. Zero is on the front, 17.1 m above the sea. The roof and plan are from the laser survey, the front from a photograph.

use <openheritage-1.scad>

STONE = "weathered-stone";
RUBBLE = "ragstone";
TILE = "red-brown-clay-tile";
GLASS = "leaded-panes";
DEEP = 8.5;
NORTH = -11.1;
SOUTH = 3;
EAVES = 6.5;
RIDGE = 9.95;

// A window with upright bars and one across.
module window(width, height) opening("flat", width, height, depth = 0.2, fill = GLASS, sides = STONE, ring = STONE, ring_width = 0.12, proud = 0.03);
module bars(width, height, lights) material(STONE) {
  for (i = [1 : lights - 1]) box([-width / 2 + i * width / lights - 0.05, 0.03, 0], [-width / 2 + i * width / lights + 0.05, 0.18, height]);
  box([-width / 2, 0.04, height * 0.5 - 0.05], [width / 2, 0.17, height * 0.5 + 0.05]);
}
// The bay between x -8 and -4.6: [from, to] of its three sides, with how many lights each has.
BAY = [[[-8.1, 0], [-7.4, -0.95], 1], [[-7.4, -0.95], [-5.3, -0.95], 4], [[-5.3, -0.95], [-4.6, 0], 1]];

difference() {
  openings() {
    union() {
      material(RUBBLE) box([NORTH, 0, -0.5], [-3, DEEP, EAVES]);
      material(STONE) box([-3.1, -0.05, -0.5], [SOUTH, DEEP, EAVES]);
    }
    translate([0, -0.05, 0]) opening("segmental", 4.4, 5.3, depth = DEEP + 1, sides = STONE, ring = STONE, ring_width = 0.4, proud = 0.12, rise = 1.9);
    translate([0, DEEP, 0]) rotate(180) opening("segmental", 4.4, 5.3, depth = 1, sides = STONE, ring = STONE, ring_width = 0.4, proud = 0.12, rise = 1.9);
    translate([-3.75, 0, 0]) opening("pointed", 1.15, 3.1, depth = 0.5, fill = "door", sides = STONE, ring = STONE, ring_width = 0.18);
    for (z = [1.6, 4.5]) { translate([-9.2, 0, z]) window(0.95, 1.35); }
    translate([-3.8, 0, 4.7]) window(0.95, 1.4);
    translate([-4.2, DEEP, 1.5]) rotate(180) window(1.6, 1.3);
    translate([-4.2, DEEP, 4.4]) rotate(180) window(1.6, 1.3);
  }
}
for (z = [1.6, 4.5]) translate([-9.2, 0, z]) bars(0.95, 1.35, 2);
translate([-3.8, 0, 4.7]) bars(0.95, 1.4, 2);
for (z = [1.5, 4.4]) translate([-4.2, DEEP, z]) rotate(180) bars(1.6, 1.3, 3);
// The bay, two storeys high with little battlements.
openings() {
  material(STONE) translate([0, 0, -0.5]) linear_extrude(7) polygon([[-8.1, 0.1], [-7.4, -0.95], [-5.3, -0.95], [-4.6, 0.1]]);
  for (b = BAY, z = [1.55, 4.45]) stand(b[0], b[1]) translate([norm(b[1] - b[0]) / 2, 0, z]) window(norm(b[1] - b[0]) - 0.35, z < 2 ? 1.4 : 1.55);
}
for (b = BAY, z = [1.55, 4.45]) stand(b[0], b[1]) translate([norm(b[1] - b[0]) / 2, 0, z]) bars(norm(b[1] - b[0]) - 0.35, z < 2 ? 1.4 : 1.55, b[2] + 1);
material(STONE) {
  battlements([[-8.1, 0], [-7.4, -0.95], [-5.3, -0.95], [-4.6, 0]], 0.25, 6.3, 6.6, 6.9, merlon = 0.4, gap = 0.3, cap = 0.06);
  for (b = BAY, z = [3.2, 6.25]) stand(b[0], b[1]) box([-0.05, -0.1, z], [norm(b[1] - b[0]) + 0.05, 0.1, z + 0.14]);
  for (x = [-2.75, 2.65]) translate([x, -0.05, 0]) buttress(0.65, [[0.75, 5]]);
}
// The tiled roof slopes back at the south end, and gets less steep near its edge. The ridge runs along x.
module roof_at(x, y, z, x2, y2) box([x, y, z - 0.12], [x2, y2, z]);
material(TILE) {
  hull() { roof_at(NORTH, -0.3, EAVES, SOUTH + 0.2, DEEP + 0.3); roof_at(NORTH, 1.5, 7, SOUTH - 0.6, DEEP - 1.2); }
  hull() { roof_at(NORTH, 1.45, 7, SOUTH - 0.6, DEEP - 1.2); roof_at(NORTH, 4.3, RIDGE, SOUTH - 2, 4.4); }
}
// Another range runs back from the north end.
house([-12, 1.5], [-6.6, 10.5], 7.4, RIDGE, RUBBLE, TILE, along = "y", overhang = 0.15);
// Oak doors stand open inside the arch.
material("dark-timber") for (s = [-1, 1]) box([s * 2.08 - 0.06, 1.4, 0.05], [s * 2.08 + 0.06, 3.5, 4]);
material("paving") box([-2.2, 0, -0.4], [2.2, DEEP, 0.02]);
translate([-1.5, 4.4, RIDGE - 0.5]) chimney([0.7, 0.7], 1.6, stone = "old-red-brick", pots = 0);
// The green banner of the abbey, on the pier beside the arch.
material("dark-green-paint") box([2.62, -0.95, 2.4], [2.68, -0.5, 5.4]);
