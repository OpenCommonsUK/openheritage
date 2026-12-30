use <openheritage-1.scad>

// In the frame of the ironworks (see balance-tower.scad). Heights are above 350 m. Every low wall here is what is left of a
// building that stood in the yard.
BRICK = "brown-brick";
STONE = "whinstone";
WALLSTONE = "dark-rubble";
IRON = "rail";

module low(path, thick, base, top, stone) for (i = [0 : len(path) - 2]) material(stone)
  hull() for (p = [path[i], path[i + 1]]) translate([p[0], p[1], base]) cylinder(d = thick, h = (len(p) > 2 ? p[2] : top) - base, $fn = 8);

part("cupolas") {
  // The base of the foundry's cupola furnace, and the curved wall round it
  material(BRICK) hull() for (p = [[-2.6, -14.2], [-1.6, -20.6], [1.2, -18.2], [2.4, -14.2]]) translate([p[0], p[1], -0.4]) cylinder(d = 1, h = 1.4, $fn = 10);
  low([[-3.2, -13.8, 1.6], [-2.6, -20, 1.2], [-1.6, -21, 1.1], [0.6, -19.4, 1.1], [2.8, -15.6, 1.2]], 0.6, -0.4, 1.2, BRICK);
  low([[-1.4, -13.2, 3], [0.2, -12.4, 3.9], [0.4, -14.6, 2.5], [3.6, -14.4, 2.3]], 0.9, -0.4, 2.6, WALLSTONE);
  material("shadow") translate([0.6, -12.7, 1]) cylinder(r = 0.95, h = 2.9, $fn = 16);
  material(IRON) for (z = [2.7, 3.8]) translate([0.6, -12.7, z]) cylinder(r = 1.05, h = 0.15, $fn = 16);
  // In front of the cast house
  low([[5.6, -12.2], [5.6, -15], [14.2, -15.6], [14.2, -12]], 0.5, -0.4, 1.1, BRICK);
  material(BRICK) translate([15.9, -13.9, -0.4]) difference() { cylinder(r = 1.3, h = 1.6, $fn = 16); translate([0, 0, 1.2]) cylinder(r = 0.95, h = 1, $fn = 16); }
}
part("columns") {
  for (p = [[11.8, -16.8, 2.4], [15.6, -16, 4.8]]) translate([p[0], p[1], 0]) material("black-iron")
    turned([[0.34, -0.3], [0.34, 0.15], [0.22, 0.3], [0.2, p[2] - 0.2], [0.27, p[2] - 0.1], [0.27, p[2]]], 14);
  material(IRON) for (i = [0 : 3]) translate([6.8 + (i % 2) * 1.5, -17.2 - floor(i / 2) * 1.1, 0.05]) difference() { cube([1.3, 0.55, 0.55]); translate([-0.1, 0.12, 0.12]) cube([2, 0.31, 0.31]); }
}
part("casting-floors") {
  // Turf on the floors of the cast houses that have gone, held by low walls
  low([[17.4, -12.2, 1.9], [26.4, -12.6, 1.9], [26.4, -8, 1.7]], 0.7, -0.5, 1.9, STONE);
  low([[27, 4, 2], [20, 7, 2.2]], 0.6, 0, 2, STONE);
  low([[33.2, 5, 2.3], [33.2, -11.4, 2.9], [40, -12.6, 2.9], [50.6, -11, 2.3], [50.8, 0, 2.5]], 0.8, 0, 2.8, STONE);
  low([[33.2, 5, 2.4], [36, 6.6, 2.6]], 0.7, 0, 2.6, STONE);
  low([[29, 8.2, 2.6], [32.4, 8, 2.9]], 0.6, 0, 2.6, BRICK);
}
part("ruined-walls") {
  low([[-18.4, 6.4, 2.6], [-18.4, -2, 3.4], [-17.6, -5.6, 2.4]], 0.8, -0.3, 3, WALLSTONE);
  low([[-15.6, 6, 3], [-15.4, -1, 3.8]], 0.7, -0.3, 3, WALLSTONE);
}
part("tramway") {
  // Rails of the narrow tramway to the foot of the lift
  P = [[10, -22.4], [24, -21], [36, -18.8], [46, -17.6], [54.4, -17.6]];
  Z = [0.12, 0.4, 0.9, 1.15, 1.2];
  for (i = [0 : 3]) let (d = (P[i + 1] - P[i]) / norm(P[i + 1] - P[i]), n = [-d[1], d[0]] * 0.45) for (s = [-1, 1])
    material(IRON) hull() { translate([each (P[i] + n * s), Z[i] - 0.3]) cube([0.07, 0.07, 0.42]); translate([each (P[i + 1] + n * s), Z[i + 1] - 0.3]) cube([0.07, 0.07, 0.42]); }
  // The gates and posts at the foot of the tower
  material("black-boards") {
    for (v = [-20.4 : 1.7 : -12]) box([50.8, v - 0.07, 0.8], [50.95, v + 0.07, 2.3]);
    for (z = [1.35, 2.1]) box([50.84, -20.4, z], [50.92, -12, z + 0.09]);
  }
}
part("long-wall") {
  // The wall that holds up the track from the balance tower round to the cottages, with pale coping
  W = [[57.6, -25.8, 13.6], [57.4, -30, 13.1], [57, -34, 12.3], [56, -39, 11.5], [54.4, -43.6, 10.6], [51.4, -46, 10], [47, -47.4, 9.5], [42, -47.8, 8.9], [36, -47.8, 8.3], [31, -47.2, 7.7]];
  for (i = [0 : len(W) - 2]) let (a = W[i], b = W[i + 1]) {
    material("dark-rubble") hull() for (p = [a, b]) translate([p[0], p[1], 5.6]) cylinder(d = 0.75, h = p[2] - 5.75, $fn = 8);
    material("lichened-coping") hull() for (p = [a, b]) translate([p[0], p[1], p[2] - 0.15]) cylinder(d = 0.9, h = 0.15, $fn = 8);
  }
}
