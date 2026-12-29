use <openheritage-1.scad>
// Conwy Lifeboat Station. x looks out over the quay and y goes along it towards the town, in metres from 278334, 377547 on the
// National Grid. Heights are metres above sea level, and the last line takes 6.4 from them. The walls and roofs are measured
// from the laser survey of 2021, and the front is from a photograph.

WALL = "concrete";
BLUE = "deep-blue-paint";

translate([0, 0, -6.4]) {
  openings() {
    material(WALL) {
      box([-5.4, 2, 5], [3.8, 7, 10.3]);
      for (x = [-5.4, 3.4]) translate([x, 5.4, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[-3.4, 5], [1.6, 5], [3.1, 10.2], [0, 13.2], [-3.4, 10]]);
      box([-5.8, 6.9, 5], [2.3, 12.4, 8.8]);
      translate([-1.75, 12.4, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[-4, 8.7], [4, 8.7], [0, 12.6]]);
    }
    stand([3.8, 2], [3.8, 7]) translate([2.8, 0, 6.4]) opening("flat", 3, 2.7, depth = 0.4, fill = "deep-blue-paint", sides = BLUE, ring = BLUE, ring_width = 0.15);
    stand([2.3, 6.9], [2.3, 12.4]) translate([2.8, 0, 6.9]) opening("flat", 4.4, 2.1, depth = 0.1, fill = "window-glass", sides = BLUE);
  }
  // Panels of the garage door, and posts between the shop's windows
  material(BLUE) {
    for (y = [7.4, 8.5, 9.7, 10.9, 12]) box([2.25, y - 0.05, 6.9], [2.36, y + 0.05, 9]);
    box([2.2, 6.95, 8.9], [2.5, 12.45, 9.3]);
  }
  // The blue boarded gable, with a window under it
  material(BLUE) {
    box([3.7, 4.2, 9.7], [4.4, 6.6, 12.4]);
    translate([3.7, 5.4, 0]) rotate([90, 0, 90]) linear_extrude(0.7) polygon([[-1.2, 12.3], [1.2, 12.3], [0, 13.8]]);
    for (y = [4.35 : 0.3 : 6.5]) box([4.38, y - 0.03, 11.1], [4.44, y + 0.03, 12.6]);
  }
  material("sash-window") box([4.36, 4.5, 9.9], [4.43, 6.3, 11]);
  material("slate") {
    translate([-5.5, 5.4, 0]) rotate([90, 0, 90]) linear_extrude(9.5) polygon([[-3.8, 9.7], [-3.8, 9.9], [0, 13.4], [2, 11.6], [2, 11.4], [0, 13.2]]);
    translate([1.5, 5.4, 0]) rotate([90, 0, 90]) linear_extrude(3.2) polygon([[-1.5, 12.05], [0, 13.95], [1.5, 12.05], [1.5, 11.9], [0, 13.75], [-1.5, 11.9]]);
    translate([-1.75, 12.5, 0]) rotate([90, 0, 0]) linear_extrude(6.8) polygon([[-4.4, 8.6], [-4.4, 8.75], [0, 12.95], [4.6, 8.75], [4.6, 8.6], [0, 12.8]]);
  }
  // Flagpole
  material("white-paint") bar([4.6, 5.4, 9.7], [4.6, 5.4, 18.5], 0.05);
}
