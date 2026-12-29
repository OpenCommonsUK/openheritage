use <openheritage-1.scad>
// What stands of the front of the Earl of Mar's house. x points out to the street, y runs along the front, towards the
// north. Heights are above 65 m. The street is at 1.2 to 2 and the ground behind at 5.4. Walls are from the laser survey.

STREET = 1.4;
BACK = 5.4;
TOP = 10.8;
TOWERS = [[9, 1.1], [8.8, -5.6]];
STONE = "weathered-stone";

module front() stand([8.4, -14.7], [8.4, 14.6]) translate([14.7, 0, 0]) children();  // x is then y, along the street

material(STONE) {
  difference() {
    union() {
      // The vaults, whose tops are the ground behind
      box([-1, 3.5, 0], [7, 14.6, BACK]);
      box([2.8, -1, 0], [7, 3.6, BACK]);
      box([2, -14.8, 0], [8.2, -6, BACK]);
      box([6.9, -8.6, 0], [8.4, 14.6, TOP]);
      for (t = TOWERS) translate([t[0], t[1], 0]) rotate(22.5) cylinder(r = 1.88, h = TOP, $fn = 8);
    }
    // The way through between the towers
    front() translate([-2.4, 7, 1]) slab(8, 9) arch("round", 2.7, 4.4);
    // The doors and the barred window beside the south tower, from commons-56889831
    front() translate([-10.9, 0, STREET - 0.1]) slab(0.4, 1) arch("flat", 1, 1.9);
    front() translate([-9.4, 0, STREET + 0.95]) slab(0.4, 1) arch("flat", 0.7, 0.9);
    stand([10.55, -7], [10.55, -4]) translate([1.4, 0, STREET - 0.1]) slab(0.3, 1) arch("flat", 1.15, 2.1);
  }
  // The broken top of the wall
  front() translate([0, 1.2, 0]) rotate([90, 0, 0]) linear_extrude(0.8)
    polygon([[2.6, TOP - 0.2], [2.6, TOP], [4.1, TOP + 0.12], [5.2, TOP + 0.02], [6.6, TOP + 0.25], [8.3, TOP + 0.05], [9.7, TOP + 0.2], [11.4, TOP + 0.35], [12.6, TOP + 0.1], [14.5, TOP + 0.2], [14.5, TOP - 0.2]]);
  // String-courses, and the mouldings over the doors
  for (z = [5.7, TOP - 0.35]) {
    box([8.3, 2.5, z], [8.55, 14.65, z + 0.18]);
    for (t = TOWERS) translate([t[0], t[1], z]) rotate(22.5) cylinder(r = 2, h = 0.18, $fn = 8);
  }
  front() translate([-10.9, 0, 0]) box([-0.75, -0.2, STREET + 1.85], [0.75, 0.1, STREET + 2.05]);
  front() translate([-9.4, 0, 0]) {
    box([-0.55, -0.12, STREET + 0.8], [0.55, 0.1, STREET + 0.95]);
    for (s = [-1, 1]) translate([s * 0.46, 0, STREET + 0.95]) cylinder(r = 0.1, h = 0.95, $fn = 8);
  }
  stand([10.55, -7], [10.55, -4]) translate([1.4, 0, 0]) {
    box([-0.72, -0.12, STREET + 2.1], [0.72, 0.2, STREET + 2.55]);
    box([-0.78, -0.18, STREET + 2.5], [0.78, 0.2, STREET + 2.62]);
  }
}
material("timber") {
  front() translate([-10.9, 0.3, STREET - 0.1]) slab(0.06) arch("flat", 1, 1.9);
  stand([10.55, -7], [10.55, -4]) translate([1.4, 0.2, STREET - 0.1]) slab(0.06) arch("flat", 1.15, 2.1);
}
material("shadow") front() translate([-9.4, 0.3, STREET + 0.95]) slab(0.06) arch("flat", 0.7, 0.9);
material("black-iron") front() translate([-9.4, 0.1, 0]) for (i = [-2 : 2]) box([i * 0.13 - 0.012, 0, STREET + 0.95], [i * 0.13 + 0.012, 0.024, STREET + 1.85]);
