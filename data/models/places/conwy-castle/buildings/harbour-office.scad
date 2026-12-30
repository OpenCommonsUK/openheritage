use <openheritage-1.scad>
// The Harbour Master's Office. x looks out over the quay, in metres from the middle of the house. Heights are metres above sea
// level, and the last line takes 7.6 from them. The walls and roof are measured from the laser survey of 2021, and the windows
// are from photographs and Cadw's description.

WALL = "concrete";

// A bay window that stands out from the gable, of painted wood
module oriel(z, h) translate([4.6, 0.3, z]) {
  shape = [[0, -1.05], [0.6, -0.6], [0.6, 0.6], [0, 1.05]];
  material("white-paint") for (t = [-0.45, h]) translate([0, 0, t]) linear_extrude(0.45) polygon(shape);
  material("sash-window") linear_extrude(h) offset(delta = -0.06) polygon(shape);
  material("white-paint") for (p = [[0.6, -0.6], [0.6, 0], [0.6, 0.6]]) translate([p[0] - 0.04, p[1], 0]) cylinder(r = 0.07, h = h, $fn = 8);
  material("slate") translate([0, 0, h + 0.45]) linear_extrude(0.3, scale = 0.5) polygon(shape);
}

translate([0, 0, -7.6]) {
  openings() {
    material(WALL) {
      box([-4.6, -2.6, 6], [4.6, 2.8, 12.2]);
      for (x = [-4.6, 4.2]) translate([x, 0.3, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[-2.9, 12.1], [2.9, 12.1], [0, 13.8]]);
    }
    // Towards the little gate
    stand([-4.6, -2.6], [4.6, -2.6]) {
      translate([5, 0, 7.7]) opening("flat", 0.95, 2, depth = 0.15, fill = "dark-timber", sides = "dark-timber");
      translate([2, 0, 10]) opening("flat", 0.95, 2, depth = 0.15, fill = "dark-timber", sides = "dark-timber");
      translate([5.4, 0, 10.5]) opening("flat", 1.2, 1, depth = 0.12, fill = "sash-window", sides = "white-paint");
    }
  }
  // Steps to the upper floor
  material("rubble") for (i = [0 : 11]) box([-0.9 + i * -0.13 - 0.2, -3.7, 6], [-0.9 + i * -0.13 + 1.3 - i * 0.02, -2.6, 7.8 + i * 0.19]);
  material("slate") translate([-4.7, 0.3, 0]) rotate([90, 0, 90]) linear_extrude(9.5) polygon([[-3.15, 11.95], [-3.15, 12.1], [0, 13.95], [3.15, 12.1], [3.15, 11.95], [0, 13.75]]);
  oriel(8.5, 1.1);
  oriel(10.9, 1.3);
}
