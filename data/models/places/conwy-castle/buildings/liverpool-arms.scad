use <openheritage-1.scad>
// The Liverpool Arms, built through the town wall beside the Lower Gate. Minus y looks out over the quay, and x is to the right
// as you face it, in metres from the middle of the house. Heights are metres above sea level, and the last line takes 5 from
// them. The walls and roof are measured from the laser survey of 2021, and the windows are from photographs.

WALL = "cream-paint";
FRAME = "pale-blue-render";
FRONT = -4.4;

module sash(w = 1.1, h = 1.7) opening("flat", w, h, depth = 0.12, fill = "sash-window", sides = "white-paint", ring = FRAME, ring_width = 0.2, proud = 0.03, sill = FRAME);

translate([0, 0, -5]) {
  openings() {
    material(WALL) {
      box([-6.3, FRONT, 4], [1.3, 5.2, 11.6]);
      for (y = [FRONT, 4.8]) translate([-2.5, y + 0.4, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[-3.8, 11.5], [3.8, 11.5], [0, 14.3]]);
      box([1.2, -3, 4], [3.6, 5.2, 12]);
      box([1.2, FRONT + 0.4, 4], [4.6, 0, 7.4]);
      translate([-8.9, FRONT + 0.6, 0]) rotate([90, 0, 90]) linear_extrude(2.7) polygon([[0, 4], [4, 4], [4, 8.4], [0, 7]]);
    }
    translate([-2.5, FRONT, 0]) {
      for (x = [-1.9, 1.9]) translate([x, 0, 11]) sash(0.9, 1.1);
      for (x = [-2.2, 0, 2.2]) translate([x, 0, 8.3]) sash(1.1, 1.5);
      for (x = [-2.2, 2.2]) translate([x, 0, 5.8]) sash(1.2, 1.4);
      translate([0, 0, 5]) opening("flat", 1.1, 2.1, depth = 0.25, fill = "navy-door", sides = FRAME, ring = FRAME, ring_width = 0.22);
    }
    translate([-7.6, FRONT + 0.6, 5.7]) sash(0.8, 1.2);
    // Towards the High Street, inside the wall
    stand([3.6, 5.2], [-6.3, 5.2]) translate([5, 0, 6]) opening("flat", 1, 2.1, depth = 0.2, fill = "navy-door", sides = FRAME);
  }
  material(FRAME) {
    translate([-2.5, FRONT, 7.25]) rotate([90, 0, 0]) linear_extrude(0.25) polygon([[-0.9, 0], [0.9, 0], [0, 0.4]]);
    box([-6.3, FRONT - 0.04, 7.75], [1.3, FRONT + 0.02, 7.95]);
    box([-6.3, FRONT - 0.04, 4], [1.3, FRONT + 0.02, 5.4]);
  }
  material("slate") {
    translate([-2.5, 5.3, 0]) rotate([90, 0, 0]) linear_extrude(9.95) polygon([[-4.1, 11.35], [0, 14.4], [4.1, 11.35], [4.1, 11.15], [0, 14.2], [-4.1, 11.15]]);
    translate([-9, FRONT + 0.5, 0]) rotate([90, 0, 90]) linear_extrude(2.8) polygon([[-0.2, 6.95], [4.1, 8.45], [4.1, 8.6], [-0.2, 7.1]]);
    box([1.2, -3.1, 12], [3.7, 5.3, 12.1]);
  }
  translate([0.9, -1.4, 11.8]) chimney([1, 1.5], 2.7, stone = "rubble", pots = 2);
}
