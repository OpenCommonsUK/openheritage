use <openheritage-1.scad>
WALL = "rock-faced-stone";
W = 5.2;                  // half its length and half its depth
D = 2.9;
EAVES = 2.9;
openings() {
  house([-W, -D], [W, D], EAVES, 4.9, walls = WALL, roof = "dark-slate", hip = 2.9, overhang = 0.2);
  stand([W, D], [-W, D]) {
    for (x = [2.1, W * 2 - 2.1]) translate([x, 0, 0]) opening("flat", 1.7, 2.3, fill = "dark-green-paint", sides = "ashlar", ring = "weathered-stone", ring_width = 0.25);
    translate([W, 0, 0.9]) opening("flat", 2, 1.4, fill = "weathered-stone", sides = "ashlar", ring = "weathered-stone", ring_width = 0.25, sill = "ashlar");
  }
}
