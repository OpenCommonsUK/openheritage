use <openheritage-1.scad>

// Its own frame: p runs north-east and q north-west, turned with the houses. Heights are above 350 m. The walls and roofs are
// from the 2021 laser survey. Windows and doors are where photographs show them.
UP = 2;                 // how far this ground is above the yard, where heights are counted from
AT = [4, 0];
WALL = "old-plaster";
ROOF = "slate";
IRON = "maroon-paint";
SILL = "worn-grey-stone";
CHIMNEY = "worn-brick";

// An iron window of small panes, with a brick arch above, for the wall that `stand` has set up
module pane_window(x, z, wide, high, across = 4, up = 4, colour = IRON) translate([x, 0, z]) {
  material("shadow") translate([0, -0.02, 0]) slab(0.02) translate([-wide / 2, 0]) square([wide, high]);
  material(colour) translate([0, -0.02, 0]) {
    slab(0.02, 0.06) difference() { arch("segmental", wide + 0.1, high + 0.05, 0.12); translate([0, 0.05]) arch("segmental", wide - 0.08, high - 0.06, 0.1); }
    for (i = [1 : across - 1]) translate([wide * (i / across - 0.5) - 0.018, -0.045, 0.03]) cube([0.036, 0.04, high - 0.08]);
    for (j = [1 : up - 1]) translate([-wide / 2, -0.045, high * j / up - 0.018]) cube([wide, 0.04, 0.036]);
  }
  material(SILL) translate([-wide / 2 - 0.12, -0.12, -0.14]) cube([wide + 0.24, 0.16, 0.14]);
}
module door(x, z, wide = 0.95, high = 2, colour = "dark-red-paint") translate([x, 0, z]) {
  material(colour) slab(0.05, 0.03) arch("segmental", wide, high, 0.14);
  material("shadow") slab(0.02, 0.045) translate([-wide / 2, high * 0.52]) square([wide, 0.03]);
}
module privy(x, z) translate([x, 0, z]) {
  material("sage-paint") box([-0.85, -1.1, -0.5], [0.85, 0.1, 1.75]);
  material("shadow") box([-0.02, -1.12, 0], [0.02, -1.05, 1.7]);
  material("red-paint") hull() { box([-0.95, -1.25, 1.75], [0.95, -1.2, 1.8]); box([-0.95, 0, 2.05], [0.95, 0.05, 2.1]); }
}

translate([-AT[0], -AT[1], -UP]) {
  // The south row, Engine Row: four houses, with the long roofs of two outhouses behind
  part("engine-row") {
    house([-12.9, -10.2], [-6, 13.7], 7.55, 10.3, WALL, ROOF, along = "y", base = 2);
    lean_to([-6.1, 1.6], [-2.4, 11], 5.9, 8, WALL, ROOF, up = "-x", base = 2.5);
    lean_to([-6.1, -8], [-2.4, -1.4], 5.9, 8, WALL, ROOF, up = "-x", base = 2.5);
    stand([-12.9, 13.7], [-12.9, -10.2]) for (i = [0 : 3]) let (x = i * 5.85 + 0.2, g = 3.45 + i * 0.14) {
      for (w = [1.3, 4.6]) { pane_window(x + w, g + 0.75, 1, 1.25); pane_window(x + w, 6.1, 1, 1.15); }
      door(x + 2.95, g);
    }
    stand([-6, -10.2], [-6, 13.7]) for (x = [10.4, 22.6]) pane_window(x, 6.2, 0.9, 0.9, 4, 3);
    stand([-2.4, 11], [-6, 11]) pane_window(1.8, 4.6, 0.6, 0.6, 2, 2);
    stand([-2.4, -8], [-2.4, 11]) for (x = [2, 5, 11.6, 16.5]) pane_window(x, 4.7, 0.6, 0.6, 2, 2);
    translate([-9.4, 13.1, 9.4]) chimney([0.8, 1], 1.9, CHIMNEY, 1);
    translate([-9.4, 1.8, 9.7]) chimney([1, 1.5], 1.5, CHIMNEY, 3);
    // Low front gardens
    material("worn-brick") {
      box([-15.4, -9, 2.5], [-15.1, 9.6, 4.35]);
      for (q = [9.3, 3.2, -2.8]) box([-15.4, q, 2.5], [-13.6, q + 0.3, 4.3]);
    }
  }
  // The east range, with the company shop at its near end, three floors high
  part("east-range") {
    house([-13.1, -16.4], [21, -10], 10.7, 13.1, WALL, ROOF, base = 2.5);
    lean_to([-3.4, -20.6], [15, -16.3], 9.9, 11.4, WALL, ROOF, base = 5);
    stand([-13.1, -10], [-13.1, -16.4]) {
      pane_window(3.5, 4.8, 1.05, 1.9, 4, 6);
      pane_window(3.5, 7.6, 1.05, 1.8, 4, 6);
      pane_window(3.5, 10, 1, 1.45, 4, 5);
      door(5.3, 3.9, 0.95, 2.1);
    }
    stand([17, -10], [-3, -10]) {
      for (p = [13.3, 9.3, 6.5, 3.1, 0.8, -1.2]) pane_window(17 - p, 9.2, 0.85, 1.05, 3, 3);
      for (p = [13.3, 9.3, 6.5, 3.1, -1.2]) pane_window(17 - p, 6.8, 0.85, 1.15, 3, 3);
      for (p = [16.2, 11.9, 10.6, 5.2, 4.2, -0.1]) door(17 - p, 5.85);
      for (p = [7.6, 2]) privy(17 - p, 5.8);
    }
    stand([-13.1, -16.4], [-3.4, -16.4]) {
      for (x = [1.6, 7]) pane_window(x, 9.8, 0.8, 0.6, 3, 2);
      door(4.4, 5.2, 0.95, 2);
      for (x = [5.9, 8.8]) pane_window(x, 6, 0.6, 0.6, 2, 2);
    }
    // The broken wall with a curved top, seen from the road
    material(WALL) translate([-3.4, -16.4, 0]) rotate([90, 0, -90]) linear_extrude(0.6)
      polygon([[0, 4], [4.6, 4], [4.6, 9], [4.4, 10.6], [3.6, 11.9], [2.6, 12.6], [1.8, 12.6], [0.9, 11.9], [0, 11.4]]);
    stand([-3.4, -20.6], [15, -20.6]) for (x = [3.4, 8, 13]) pane_window(x, 8.7, 0.8, 0.8, 3, 2);
    for (p = [1, 8, 15.8]) translate([p, -13.2, 12.5]) chimney([1.4, 0.9], 1.7, CHIMNEY, 2);
    translate([-6, -12.4, 12.1]) chimney([1.2, 0.8], 1.3, "weathered-stone", 0);
  }
  // The north row
  part("north-row") {
    house([16.8, -16], [24.1, 17.6], 10.25, 13.5, WALL, ROOF, along = "y", base = 5);
    stand([16.8, 17.6], [16.8, -10]) for (i = [0 : 3]) let (x = i * 6.75 + 0.3, g = 6.35 - i * 0.1) {
      for (w = [1.5, 5.2]) { pane_window(x + w, g + 0.8, 1.1, 1.2); pane_window(x + w, 8.95, 1.1, 1.05, 4, 3); }
      door(x + 3.35, g, colour = "red-paint");
    }
    stand([24.1, -16], [24.1, 17.6]) for (x = [5, 14, 22, 30.5]) pane_window(x, 9.1, 0.8, 0.8, 3, 2);
    for (q = [16.9, 9, 3.2, -4]) translate([20.4, q, 12.7]) chimney([0.9, q > 16 ? 0.8 : 1.3], 1.8, CHIMNEY, q > 16 ? 1 : 3);
  }
  // The foot of the great chimney of the engine house, with the steps and the pump beside it
  part("stack-base") {
    material("stained-grey-stone") difference() { box([2.4, 0.8, 4.5], [11.6, 9.1, 6.85]); box([3.4, 1.8, 6.55], [10.6, 8.1, 8]); }
    material("rough-turf") box([3.3, 1.7, 5.5], [10.7, 8.2, 6.7]);
    material("concrete") for (i = [0 : 3]) box([12.4 - i * -0.3, 2.4 + i * 0.3, 5], [15 - i * 0.3, 5 - i * 0.3, 6.2 + i * 0.2]);
    material("black-iron") { translate([13.7, 3.7, 6.6]) cylinder(r = 0.09, h = 1.1, $fn = 10); bar([13.7, 3.7, 7.6], [14.3, 3.7, 7.1], 0.05); }
    material("timber") bar([12, 5.6, 5.8], [12, 5.6, 9.2], 0.14);
    material("grey-boards") translate([13.2, -2.6, 0]) { box([-0.9, -0.6, 6.1], [0.9, 0.6, 7]); hull() { box([-1, -0.75, 7], [1, 0.75, 7.05]); box([-1, -0.03, 7.45], [1, 0.03, 7.5]); } }
  }
}
