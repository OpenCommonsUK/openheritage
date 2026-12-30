use <openheritage-1.scad>

// Walls and roofs are from the 2021 laser survey, windows from photographs. x runs down the hill along Church Road, and the
// front that people see from the road faces -y.
WALL = "buff-sandstone";
TRIM = "worn-grey-stone";
ROOF = "slate";

module y_window(x, z, wide = 1.15, high = 2, blind = false) translate([x, 0, z]) {
  if (blind) material("render") slab(0.05, 0.01) arch("pointed", wide, high);
  else {
    material("window-glass") slab(0.05, 0.01) arch("pointed", wide, high);
    material("white-paint") slab(0.05, 0.05) {
      difference() { arch("pointed", wide, high); translate([0, 0.07]) arch("pointed", wide - 0.14, high - 0.18); }
      translate([-wide / 2, high * 0.42]) square([wide, 0.05]);
      translate([-0.035, 0]) square([0.07, high * 0.62]);
      for (s = [-1, 1]) hull() { translate([0, high * 0.6]) circle(0.035, $fn = 6); translate([s * wide * 0.24, high * 0.86]) circle(0.035, $fn = 6); }
    }
  }
  material(TRIM) slab(0.05, 0.05) difference() { translate([0, -0.1]) arch("pointed", wide + 0.4, high + 0.32); arch("pointed", wide, high); }
}

// The school of 1816: a hall with a taller house at each end
part("school") {
  house([0, -4], [19, 3.4], 5, 7, WALL, ROOF);
  house([17.6, -8.6], [24.6, 3.6], 5.8, 7.3, WALL, ROOF, along = "y", hip = 3.4, overhang = 0.4);
  house([-5, -9], [0.4, 4], 5.8, 7.3, WALL, ROOF, along = "y", hip = 2.7, overhang = 0.4);
  house([7.2, -4.7], [10.8, 0], 5.3, 6.6, WALL, ROOF, along = "y");
  stand([0.4, -4], [17.6, -4]) for (x = [1.6, 3.6, 5.6, 12, 14, 16]) y_window(x, 1.4, 1.15, 2.4);
  stand([7.2, -4.7], [10.8, -4.7]) y_window(1.8, 1.2, 1.2, 2.6);
  stand([17.6, -8.6], [24.6, -8.6]) for (z = [0.6, 3.3]) y_window(3.5, z);
  stand([-5, -9], [0.4, -9]) for (z = [0.6, 3.3]) y_window(2.7, z);
  stand([24.6, -8.6], [24.6, 3.6]) {
    for (x = [2.2, 10]) y_window(x, 0.6);
    for (x = [2.2, 6.1, 10]) y_window(x, 3.3, blind = x == 2.2);
    translate([6.1, 0, 0]) { material("white-paint") slab(0.05, 0.03) arch("pointed", 1.1, 2.4); material(TRIM) slab(0.05, 0.05) difference() { arch("pointed", 1.6, 2.75); arch("pointed", 1.1, 2.4); } }
  }
  translate([0.2, -0.8, 6.4]) chimney([1.6, 0.8], 2, "buff-sandstone", 3);
}
// The modern hall between the two old schools
part("link") {
  material("cladding") box([-12.4, -9, -1], [-4.8, 3.6, 5.2]);
  material("glass-wall") box([-12.6, -13, -1], [-7, -8.9, 4.9]);
  material("grey-paint") box([-12.9, -13.3, 4.9], [-4.6, 3.8, 5.3]);
}
// The infants' school of 1849, higher up
part("infants-school") {
  house([-32, 0], [-11.8, 9.8], 7.3, 10.8, WALL, ROOF);
  house([-21.8, -6.6], [-12.6, 3], 7, 10.4, WALL, ROOF, along = "y");
  stand([-21.8, -6.6], [-12.6, -6.6]) {
    material("window-glass") translate([4.6, 0, 4]) slab(0.05, 0.01) arch("flat", 2.6, 2.8);
    material("white-paint") translate([4.6, 0, 4]) slab(0.05, 0.05) { for (x = [-1.3, -0.45, 0.4, 1.25]) translate([x, 0]) square([0.08, 2.8]); for (y = [0, 1.9, 2.72]) translate([-1.3, y]) square([2.63, 0.08]); }
    material(TRIM) translate([4.6, 0, 3.8]) slab(0.05, 0.04) difference() { translate([-1.6, 0]) square([3.2, 3.3]); translate([-1.3, 0.2]) square([2.6, 2.8]); }
  }
  material("pale-golden-stone") translate([-17.2, -6.7, 0]) rotate([90, 0, 0]) linear_extrude(0.12) polygon([[-4.9, 6.9], [0, 10.35], [4.9, 6.9], [4.9, 7.2], [0, 10.7], [-4.9, 7.2]]);
  // The bell in its little arch
  translate([-17.2, -6.4, 10.3]) {
    material(WALL) difference() { box([-0.7, -0.3, 0], [0.7, 0.3, 1.7]); translate([0, 1, 0.3]) rotate([90, 0, 0]) linear_extrude(2) arch("pointed", 0.75, 1.2); }
    material(TRIM) hull() { box([-0.8, -0.35, 1.6], [0.8, 0.35, 1.65]); box([-0.05, -0.35, 2.4], [0.05, 0.35, 2.45]); }
    material(TRIM) { box([-0.06, -0.06, 2.4], [0.06, 0.06, 3.1]); box([-0.25, -0.06, 2.75], [0.25, 0.06, 2.87]); }
    material("bronze") translate([0, 0, 0.75]) cylinder(r1 = 0.25, r2 = 0.1, h = 0.4, $fn = 12);
  }
  stand([-32, 0], [-21.8, 0]) for (x = [2.5, 7]) y_window(x, 4, 1.2, 2.3);
  stand([-11.8, 9.8], [-32, 9.8]) for (x = [3, 7, 11, 15]) y_window(x, 4.2, 1.2, 2.3);
}
