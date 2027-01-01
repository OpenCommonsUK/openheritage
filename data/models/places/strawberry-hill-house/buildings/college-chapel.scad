use <openheritage-1.scad>

// The college chapel. Zero is under the middle of its roof. x runs along it, away from the road.
// Plan: OSM. Heights: L, the laser points. Windows and piers: P, a photograph from the lawn.

BRICK = "yellow-brick";
STONE = "pale-golden-stone";
EAVES = 14.3;   // L
RIDGE = 20.2;   // L
BASE = -0.8;
WEST = -15.8; EAST = 17.2; SIDE = 7.9;

module strip_window(h) opening("flat", 0.95, h, depth = 0.3, fill = "leaded-panes", sides = STONE);

openings() {
  union() {
    house([WEST, -SIDE], [EAST, SIDE], EAVES, RIDGE, walls = BRICK, roof = "brown-clay-tile", base = BASE, overhang = 0.05);
    material(BRICK) { box([-20.9, -5.6, BASE], [WEST + 0.3, 5.8, 20.5]); box([-19.6, -6.4, BASE], [-16, 6.8, 20.2]); }
    material(BRICK) box([EAST - 0.1, -7.9, BASE], [20.8, 7.7, 6.9]);
  }
  for (k = [-1, 1], i = [0 : 7]) stand(k < 0 ? [WEST, -SIDE] : [EAST, SIDE], k < 0 ? [EAST, -SIDE] : [WEST, SIDE]) translate([3.0 + i * 3.85, 0, 7.2]) strip_window(5.6);
  for (k = [-1, 1], i = [0 : 7]) stand(k < 0 ? [WEST, -SIDE] : [EAST, SIDE], k < 0 ? [EAST, -SIDE] : [WEST, SIDE]) translate([3.0 + i * 3.85, 0, 0.5]) opening("segmental", 1.7, 1.9, depth = 0.2, fill = "sash-window", sides = BRICK, rise = 0.25);
  stand([EAST, -SIDE], [EAST, SIDE]) for (i = [-2 : 2]) translate([SIDE + i * 1.45, 0, 7.6]) strip_window(8.2 - abs(i) * 0.9);
  stand([20.8, -7.9], [20.8, 7.7]) for (x = [2.6, 7.8, 13]) translate([x, 0, 0]) opening("round", 2.1, 3.4, depth = 1.8, fill = "shadow", sides = BRICK);
}
// flat piers between the windows, and the gable towards the lawn
material(BRICK) for (k = [-1, 1], i = [0 : 8]) let (x = WEST + 1.05 + i * 3.85) box([x - 0.3, k * SIDE - 0.3, BASE], [x + 0.3, k * SIDE + 0.3, EAVES + 0.3]);
material(STONE) for (i = [-2.5 : 2.5]) box([EAST, i * 1.45 - 0.2, 7], [EAST + 0.3, i * 1.45 + 0.2, 17.2 - abs(i) * 1.0]);
stand([EAST, -SIDE], [EAST, SIDE]) translate([SIDE, 0, 0]) gable(15.8, EAVES, RIDGE, walls = BRICK, coping = STONE);
material(STONE) { box([-21, -5.7, 20.4], [WEST + 0.2, 5.9, 20.6]); box([EAST, -8, 6.8], [20.95, 7.8, 7.02]); }
material("lead") box([EAST, -7.7, 6.95], [20.7, 7.5, 7.05]);
