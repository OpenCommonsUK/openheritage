use <openheritage-1.scad>

// The Haa, the old laird's house: two whitewashed storeys with crow-stepped gables, a chimney on each, a stone-slab roof
// yellowed with lichen, and a low wing on its east end. Zero is the middle of the outline on OpenStreetMap, and x runs
// east. Heights are judged from photographs.

WALLS = "white-render";
ROOF = "weathered-slate";
EAVES = 5.0;
RIDGE = 7.6;

module sash(wide = 0.8, high = 1.2) opening("flat", wide, high, depth = 0.18, fill = "sash-window", sides = WALLS);

openings() {
  union() {
    house([-7.5, -4.3], [2.5, 4.3], EAVES, RIDGE, walls = WALLS, roof = ROOF, overhang = 0.05);
    house([2.4, -4.3], [7.5, 3.0], 2.7, 4.3, walls = WALLS, roof = ROOF, overhang = 0.15);
  }
  for (x = [-5.9, -2.5, 0.9]) {
    stand([-7.5, -4.3], [2.5, -4.3]) translate([x + 7.5, 0, 3.0]) sash();
    stand([-7.5, -4.3], [2.5, -4.3]) translate([x + 7.5, 0, 0.7]) sash(0.8, 1.1);
  }
  stand([-7.5, -4.3], [2.5, -4.3]) translate([3.3, 0, 0]) opening("flat", 0.9, 2.0, depth = 0.2, fill = "door", sides = WALLS);
  stand([-7.5, 4.3], [-7.5, -4.3]) translate([3.0, 0, 0.8]) sash(0.6, 0.9);
  stand([2.4, -4.3], [7.5, -4.3]) translate([1.6, 0, 0.8]) sash(0.7, 0.9);
  stand([2.4, -4.3], [7.5, -4.3]) translate([3.6, 0, 0]) opening("flat", 0.9, 2.0, depth = 0.2, fill = "door", sides = WALLS);
}

// Crow steps up each gable of the house
material(WALLS) for (x = [-7.5, 2.1], k = [0 : 6], s = [-1, 1])
  translate([x, s * (4.3 - k * 0.62) - (s > 0 ? 0.62 : 0), EAVES - 0.6]) cube([0.4, 0.62, 0.85 + k * 0.375]);

translate([-7.3, 0, RIDGE - 0.5]) chimney([0.55, 1.5], 1.8, stone = WALLS, pots = 1);
translate([2.3, 0, RIDGE - 0.5]) chimney([0.55, 1.2], 1.6, stone = WALLS, pots = 1);
