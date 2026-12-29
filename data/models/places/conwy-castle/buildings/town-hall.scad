use <openheritage-1.scad>
// The former town hall and library. x goes from Castle Street towards the quay, and y towards the High Street, in metres from
// 278225, 377640 on the National Grid. Heights are metres above sea level, and the last line takes 6 from them. The walls and
// roofs are measured from the laser survey of 2021. The side towards the quay is from a photograph, and the front on Castle
// Street from Cadw's description.

STONE_ = "rubble";
FRAME = "buff-sandstone";
GREY = "weathered-concrete";
FOOT = 4;

// A window with stone bars, for `openings()`: so many lights side by side, and a bar across if `cross`
module lights(n, w, h, kind = "flat", cross = false, glass = "lattice-window", ring = 0.14) {
  opening(kind, w, h, depth = 0.22, fill = glass, sides = FRAME, ring = FRAME, ring_width = ring, proud = 0.04, sill = FRAME);
  if (!$hole) material(FRAME) {
    if (n > 1) for (i = [1 : n - 1]) box([-w / 2 + i * w / n - 0.05, 0.04, 0], [-w / 2 + i * w / n + 0.05, 0.24, kind == "flat" ? h : h - w * 0.35]);
    if (cross) box([-w / 2, 0.04, h * 0.62], [w / 2, 0.24, h * 0.62 + 0.1]);
  }
}

translate([0, 0, -6]) {
  // The upper floor of ribbed concrete, built after the fire. Its roof is lower in the middle.
  material(GREY) translate([0, 18.5, 0]) rotate([90, 0, 0]) linear_extrude(16)
    polygon([[-14.2, 13.2], [11.2, 13.2], [11.2, 20.9], [4, 20.1], [-14.2, 20.8]]);
  material("lead") translate([0, 18.2, 0]) rotate([90, 0, 0]) linear_extrude(15.4) polygon([[-13.8, 20.75], [4, 20.1], [10.8, 20.85], [4, 20.2], [-13.8, 20.9]]);
  material(GREY) {
    for (y = [2.8 : 0.8 : 18.4]) box([11.2, y - 0.06, 13.2], [11.26, y + 0.06, 20.8]);
    for (x = [-14 : 0.8 : 11]) box([x - 0.06, 2.44, 13.2], [x + 0.06, 2.5, 20.1]);
    box([11, 17.8, 12], [12, 19, 21.4]);
  }
  openings() {
    material(STONE_) {
      box([-14, 2.7, FOOT], [11, 18.3, 13.2]);
      box([10.9, 5.4, FOOT], [14.3, 13.6, 14.4]);
    }
    stand([14.3, 5.4], [14.3, 13.6]) translate([4.6, 0, 8]) lights(4, 4, 5, glass = "window-glass");
    stand([-14, 2.7], [11, 2.7]) for (i = [0 : 5]) translate([4 + i * 3.4, 0, 9.4]) lights(2, 1.4, 2, "round");
    stand([11, 2.7], [11, 5.4]) translate([1.2, 0, 14]) lights(1, 0.5, 1.4);
  }
  material("dark-timber") box([14.2, 7.9, 10.2], [14.4, 12.1, 10.8]);
  // The front that was left after the fire
  openings() {
    material(STONE_) {
      box([-22.6, 4.2, FOOT], [-18, 19, 14.6]);
      box([-18.1, 4.2, FOOT], [-14, 18.4, 13.6]);
      box([-23, 16.4, 11.4], [-20, 19.4, 17]);
      translate([-22.6, 10.4, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[-1.5, 14.5], [1.5, 14.5], [1.5, 16], [0, 17.4], [-1.5, 16]]);
    }
    stand([-22.6, 19], [-22.6, 4.2]) {
      translate([8.6, 0, 7.6]) opening("pointed", 2.6, 3.6, depth = 0.5, fill = "window-glass", sides = FRAME, ring = FRAME, ring_width = 0.35);
      translate([5.2, 0, 8.4]) lights(1, 0.7, 1.9, "round");
      translate([12.4, 0, 8.4]) lights(2, 1.4, 1.9, "round");
      translate([8.6, 0, 12]) lights(5, 3.4, 2.2, "round", cross = true);
    }
    stand([-18, 19], [-22.6, 19]) translate([1, 0, 11.8]) lights(1, 0.7, 1.7, "round");
  }
  material(FRAME) {
    box([-22.75, 4.1, 14.5], [-17.9, 19.1, 14.8]);
    box([-23.1, 16.3, 11.1], [-19.9, 19.5, 11.4]);
    box([-23.1, 16.3, 16.9], [-19.9, 19.5, 17.1]);
  }
  material("slate") {
    hull() { box([-22.7, 4, 14.8], [-17.9, 19.1, 14.85]); box([-20.4, 6.6, 17.6], [-20.2, 16.6, 17.7]); }
    translate([-21.5, 17.9, 17.1]) rotate(45) cylinder(r1 = 2.35, r2 = 0.05, h = 3.6, $fn = 4);
    translate([-22.7, 10.4, 0]) rotate([90, 0, 90]) linear_extrude(2.4) polygon([[-1.65, 15.9], [1.65, 15.9], [0, 17.45]]);
  }
}
