use <openheritage-1.scad>

// What stands behind the fronts of the houses on Goodramgate, in the street's own x and y, from the same zero as
// goodramgate.scad. Outlines, eaves and ridges are from the 2021 laser survey. The walls, windows and chimneys are a guess.
BRICK = "old-red-brick";
TILES = "old-clay-tile";

// A house whose first long wall runs from a to b, with the rest of it on the left. `rows` are the bottoms of its windows.
// Its ridge is halfway back, and a ridge no higher than the eaves makes the roof flat.
module back(a, b, wide, eaves, ridge, rows = [], many = 0, roof = TILES) {
  long = norm(b - a);
  translate(a) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
    openings() {
      if (ridge > eaves) material(BRICK) rotate([90, 0, 90]) linear_extrude(long) polygon([[0, -0.6], [wide, -0.6], [wide, eaves], [wide / 2, ridge], [0, eaves]]);
      else material(BRICK) box([0, 0, -0.6], [long, wide, eaves]);
      for (z = rows) for (i = [0 : 1 : many - 1]) translate([(i + 0.5) * long / many, 0, z]) opening("flat", 0.9, 1.35, depth = 0.1, fill = "sash-window", sides = "white-paint", sill = "ashlar");
      for (z = rows) for (i = [0 : 1 : many - 1]) translate([(i + 0.5) * long / many, wide, z]) rotate(180) opening("flat", 0.9, 1.35, depth = 0.1, fill = "sash-window", sides = "white-paint", sill = "ashlar");
    }
    if (ridge > eaves) material(roof) rotate([90, 0, 90]) translate([0, 0, -0.08]) linear_extrude(long + 0.16)
      polygon([[-0.2, eaves - 0.14], [wide / 2, ridge], [wide + 0.2, eaves - 0.14], [wide + 0.2, eaves], [wide / 2, ridge + 0.14], [-0.2, eaves]]);
    else material("lead") box([-0.05, -0.05, eaves], [long + 0.05, wide + 0.05, eaves + 0.1]);
  }
}
// A flat roof over a yard or a shop's back rooms, from its corners
module flat(corners, top) {
  material(BRICK) translate([0, 0, -0.6]) linear_extrude(top + 0.6) polygon(corners);
  material("lead") translate([0, 0, top]) linear_extrude(0.1) offset(delta = 0.05) polygon(corners);
}
module stack(at, top) translate([at[0], at[1], top - 2.2]) chimney([1.1, 0.6], 2.2, stone = BRICK, pots = 3);

// ------------------------------------------------------------------ The church's side
// Behind the fronts, from south to north
back([55.3, 5.2], [59.4, 13.4], 5, 8.3, 9.7, [1.2, 4.6], 2);
flat([[59, 12.1], [65.8, 12.1], [65.8, 13.2], [61.7, 14.4], [59.6, 14]], 7.4);
back([65.8, 6.5], [73, 6.5], 4.9, 8.6, 9.6, [5], 2);
back([73, 6.7], [79.8, 6.7], 4.7, 9, 10.3, [5], 2);
flat([[79.8, 7.1], [84, 7.1], [84, 10.4], [79.8, 10.4]], 5.8);
flat([[84, 7.5], [87.6, 7.5], [87.6, 10.4], [84, 10.4]], 4);
back([87.6, 7.5], [95.6, 7.5], 3.6, 5.6, 6.8, [3.4], 3);
back([95.6, 7.5], [99.8, 7.5], 4.2, 7.6, 8.4, [4.6], 1);
flat([[104, 7.4], [107.6, 7.4], [107.6, 15.6], [105, 15.6], [104, 12]], 5.6);
flat([[107.6, 7.2], [112.4, 7.2], [112.4, 12.4], [109.5, 12.4], [107.6, 10]], 3);
// The low roofs over the yards
flat([[67, 11.4], [76.3, 11.4], [76.3, 20.8], [72.4, 20.8]], 2.95);
flat([[76.3, 11.4], [82.6, 11.4], [82.6, 20.8], [76.3, 20.8]], 3.65);
back([85.2, 14], [85.2, 20.2], 2.6, 5.4, 6.3);
flat([[82.6, 10.4], [99.8, 11.7], [100, 14], [85.2, 14], [82.6, 14]], 2.95);
flat([[91.2, 14], [102.2, 14], [101.4, 19.6], [91.2, 19.6]], 3.5);
flat([[73.6, 20.8], [92.2, 20.8], [92.2, 32], [89.6, 33.4], [76.3, 39], [73.6, 34]], 4.15);
flat([[92.2, 19.6], [96, 19.6], [96, 31.6], [92.2, 32]], 4.9);
flat([[96, 19.6], [100.9, 19.6], [103.2, 25.2], [96, 28.4]], 5.6);
// The long range that runs back from the street, and the low house at its end
back([65.3, 19.6], [82.2, 47.4], 7.3, 8.1, 11, [1.2, 4.6], 7);
back([62.3, 14.1], [65.3, 19.6], 3.4, 7.2, 8.7);
back([68.2, 17.9], [73.9, 27.7], 2.2, 6, 6);
back([75, 51.7], [78.9, 47.8], 5.8, 5.2, 7.4, [1.2], 2);
// Between it and the church
back([58, 13.8], [58.8, 21.6], 5.6, 4.8, 6.4, [1.2], 2);
flat([[53.6, 22], [60, 22], [61, 27.4], [56.9, 28]], 4.2);
back([49.8, 18.9], [52.9, 25.2], 6.4, 2.7, 3.7);
back([54.9, 24], [56.9, 27.5], 9, 4.5, 4.5);
// The corner where the street bends
back([117.6, 20.7], [107.8, 15.1], 5.6, 6.6, 8.5, [1.1, 3.9], 3);
back([124.8, 8.6], [117.9, 20.4], 5.8, 6.9, 8.8, [1.1, 3.9], 4);
flat([[112.4, 7.2], [122, 7.2], [118, 14], [112.4, 12.4]], 6.1);

for (s = [[62.4, 24, 12.3], [71, 38.2, 12.3], [79, 50.5, 8.6], [76.4, 9, 11.6], [69.5, 9, 11], [97.7, 9.6, 9.8], [115.5, 16.2, 9.7], [120.6, 12.4, 10]]) stack(s, s[2]);

// ------------------------------------------------------------------ Opposite, behind 41 to 45
flat([[87.8, -12.6], [87.8, -15], [97, -15], [97, -12.6]], 5.2);
flat([[93, -12.6], [93, -14.9], [95.9, -14.9], [95.9, -12.6]], 7.9);
back([87.8, -19.4], [95.4, -19.4], 4.6, 5.8, 7.4, [1.2, 3.6], 3);
back([101.6, -21.8], [101.8, -12.6], 5, 7.2, 8.9, [1.2, 4.2], 3);
flat([[92.8, -22.6], [96.7, -22.6], [96.7, -19.4], [92.8, -19.4]], 4.3);
stack([98.9, -20.6], 10.1);
