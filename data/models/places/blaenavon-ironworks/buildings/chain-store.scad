use <openheritage-1.scad>

// In the frame of the ironworks (see balance-tower.scad). Heights are above 350 m.
UP = 10;                 // how far this ground is above the yard, where heights are counted from
AT = [66, -43];
FRONT = 63.4;
BACK = 69;
FLOOR = 11.2;
VAULTS = [[-41, 5.3, 15], [-46.4, 5.3, 14.8]];  // the middle of each, its width and the height of its top
WALL = "darkened-stone";

module end(wide, top) hull() {
  translate([-wide / 2, 0]) square([wide, 1.4]);
  translate([0, 1.3]) scale([wide / 2, top - FLOOR - 1.3]) circle(1, $fn = 32);
}

translate([-AT[0], -AT[1], -UP]) for (a = VAULTS) translate([FRONT, a[0], FLOOR]) rotate([90, 0, 90]) {
  difference() {
    union() {
      material(WALL) translate([0, -0.8, 0]) linear_extrude(BACK - FRONT) intersection() {
        translate([0, 0.8]) end(a[1], a[2]);
        translate([-4, 0]) square([8, 8]);
      }
      material(WALL) translate([-a[1] / 2, -1.5, 0]) cube([a[1], 2, BACK - FRONT]);
      material("rough-turf") translate([0, 0.12, 0.9]) linear_extrude(BACK - FRONT - 1) intersection() {
        end(a[1] - 0.3, a[2]);
        translate([-4, 1.9]) square([8, 8]);
      }
    }
    material("shadow") translate([0, 0.7, -1]) linear_extrude(4) translate([-0.85, 0]) square([1.7, 1.25]);
  }
  material("shadow") translate([-0.85, 0.7, 0.25]) cube([1.7, 1.25, 0.05]);
  material("worn-grey-stone") translate([-1.1, 1.95, -0.05]) cube([2.2, 0.25, 0.4]);
}
