use <openheritage-1.scad>
// The house over the gate, called the Mint. x runs along its ridge, towards the south-east, and y down towards the
// Nether Bailey. Heights are above 95 m.

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
material("weathered-stone") {
  difference() {
    union() {
      along_x(-5.3, 4.9) polygon([[-7.3, -3], [4, -3], [4, 8.4], [-2.2, 12.2], [-7.3, 8.6]]);
      for (x = [-5.3, 4.4]) along_x(x, x + 0.5) polygon([[-7.4, 8], [-7.4, 9], [-2.6, 12.8], [-1.8, 12.8], [4.1, 8.8], [4.1, 8]]);
      // The wall with the gate in it, and its walk
      box([-7, 3.9, -7], [5.4, 7.9, 7]);
      difference() {
        box([-7, 3.9, 6.9], [5.4, 8, 8.2]);
        box([-6.5, 4.4, 6], [4.9, 7.4, 9]);
        for (x = [-5.6 : 1.7 : 4]) box([x, 7, 7.7], [x + 0.6, 9, 9]);
      }
    }
    // The passage through
    translate([-1, -9, -5]) slab(18, 1) arch("round", 2.5, 3.6);
  }
  box([2.8, -4.4, 9], [4.9, -2, 13.6]);
}
material("slate") along_x(-4.85, 4.45) polygon([[-7.4, 8.5], [-2.2, 12.2], [4.1, 8.35], [4.1, 8.5], [-2.2, 12.35], [-7.4, 8.65]]);
