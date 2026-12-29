use <openheritage-1.scad>

// What stands behind the fronts of 41 to 45 Goodramgate, in the street's own x and y, as goodramgate-backs.scad is.
// Outlines, eaves and ridges are from the 2021 laser survey. The walls, windows and chimneys are a guess.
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

// From the street's zero to this file's own
translate([-95, 10, 0]) {
  flat([[87.8, -12.6], [87.8, -15], [97, -15], [97, -12.6]], 5.2);
  flat([[93, -12.6], [93, -14.9], [95.9, -14.9], [95.9, -12.6]], 7.9);
  back([87.8, -19.4], [95.4, -19.4], 4.6, 5.8, 7.4, [1.2, 3.6], 3);
  back([101.6, -21.8], [101.8, -12.6], 5, 7.2, 8.9, [1.2, 4.2], 3);
  flat([[92.8, -22.6], [96.7, -22.6], [96.7, -19.4], [92.8, -19.4]], 4.3);
  stack([98.9, -20.6], 10.1);
}
