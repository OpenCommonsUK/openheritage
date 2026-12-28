use <openheritage-1.scad>
// What stands of the front of the Earl of Mar's house. x points away from the street behind the front, and y runs along it.
// Heights are above 65 m. The street is at 1.6 and the ground behind at 5.4.

module wall_with(top) box([5.9, -9.4, 0], [7.6, 13.4, top]);
material("weathered-stone") {
  // The vaults behind the shops, whose tops are the ground behind.
  box([1.4, -14.2, 0], [7.6, -9, 5.3]);
  box([2.6, -3.2, 0], [6, 13.4, 5.4]);
  difference() {
    union() {
      box([5.9, -14.4, 0], [7.6, -9.2, 5.6]);
      box([5.9, -9.4, 0], [7.6, 13.4, 10.4]);
      for (y = [2.1, -4.1]) translate([7.9, y, 0]) cylinder(r = 1.9, h = 10.8, $fn = 8);
    }
    translate([0, -1, 1]) stand([9, 0], [9, 1]) slab(6, 2) arch("round", 2.4, 3.6);
  }
}
