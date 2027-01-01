use <openheritage-1.scad>
// The walls along The Sands, and round the grass on the north side of the gatehouse. They share its zero point and axes: x
// runs along the lane to the east, and y north. Each joint is [x, y, height of the ground, height of the wall], from the
// laser survey of 2018. The thickness, the coping, the lamp and the sign are from the photograph commons-122563482.

STONE = "stained-rubble";
COPING = "lichened-stone";
THICK = 0.45;

WEST_NORTH = [[-74.5, 8.6, -0.21, 1.05], [-66, 7.8, -0.33, 1.15], [-57, 6.9, -0.28, 1.27], [-45, 5.5, -0.33, 1.25], [-30, 4.8, -0.26, 1.53], [-20, 4.2, -0.06, 1.47], [-11.4, 3.9, 0.02, 1.67]];
WEST_SOUTH = [[-74.5, 1.3, -0.25, 1.04], [-66, 0.6, -0.31, 1.18], [-57, 0, -0.28, 1.33], [-48, -0.7, -0.47, 1.33], [-38, -1.5, -0.32, 1.34], [-25, -2.4, -0.1, 1.37], [-11.4, -3.4, 0.21, 1.35]];
ENCLOSURE = [[14.5, 4.8, 0.51, 1.58], [14.4, 9.5, 0.43, 1.52], [14.4, 14.2, 0.24, 1.7], [5, 14.3, 0.2, 1.6], [-5, 14.3, -0.17, 1.85], [-14.1, 14.2, -0.37, 1.94], [-14, 9, -0.05, 1.72], [-14, 4, 0.07, 1.65]];
EAST_NORTH = [[12.2, 4.6, 0.38, 1.58], [20, 4.6, 0.17, 1.53], [30, 4.8, 0.04, 1.72], [43, 4.9, 0.04, 1.61], [50, 5.6, -0.03, 1.68], [56, 6.6, 0.08, 1.62], [64, 7.8, 0.33, 1.36], [71, 8.5, 0.46, 1.11]];
EAST_SOUTH = [[12.2, -5, 0.19, 1.64], [20, -4.6, 0.15, 1.6], [30, -4.2, 0.06, 1.53], [40, -3.8, 0.07, 1.67]];

// A wall through these joints, with rounded stones along the top
module lane_wall(joints) for (i = [0 : len(joints) - 2]) let (a = joints[i], b = joints[i + 1], along = atan2(b[1] - a[1], b[0] - a[0])) {
  material(STONE) hull() for (p = [a, b]) translate([p[0], p[1], p[2]]) rotate(along)
    translate([-0.02, -THICK / 2, -0.6]) cube([0.04, THICK, p[3] + 0.4]);
  material(COPING) hull() for (p = [a, b]) translate([p[0], p[1], p[2] + p[3] - 0.2]) rotate(along)
    rotate([90, 0, 90]) translate([0, 0, -0.02]) linear_extrude(0.04)
      polygon([[-0.28, 0], [0.28, 0], [0.25, 0.1], [0.14, 0.18], [0, 0.21], [-0.14, 0.18], [-0.25, 0.1]]);
}
for (joints = [WEST_NORTH, WEST_SOUTH, ENCLOSURE, EAST_NORTH, EAST_SOUTH]) lane_wall(joints);

// The lamp beside the gatehouse
translate([15.2, -4.3, 0]) {
  material("iron") translate([0, 0, -0.3]) cylinder(r1 = 0.07, r2 = 0.045, h = 6.1, $fn = 10);
  material("iron") translate([0, 0, 5.75]) cylinder(r1 = 0.08, r2 = 0.3, h = 0.16, $fn = 16);
  material("white-paint") translate([0, 0, 5.9]) cylinder(r1 = 0.3, r2 = 0.24, h = 0.2, $fn = 16);
}

// The speed limit, which faces traffic going west
translate([24.6, -3.9, 0]) {
  material("iron") translate([0, 0, -0.3]) cylinder(r = 0.04, h = 3.5, $fn = 8);
  rotate(90) translate([0, -0.05, 2.95]) {
    material("dark-red-paint") slab(0.03) circle(0.3, $fn = 24);
    material("white-paint") slab(0, 0.005) circle(0.22, $fn = 24);
    material("black-iron") slab(0, 0.01) {
      translate([-0.16, -0.11]) for (bit = [[0, 0, 0.13, 0.035], [0, 0.09, 0.13, 0.035], [0, 0.185, 0.13, 0.035], [0, 0, 0.035, 0.11], [0.095, 0.1, 0.035, 0.11]])
        translate([bit[0], bit[1]]) square([bit[2], bit[3]]);
      translate([0.02, -0.11]) difference() { square([0.14, 0.22]); translate([0.035, 0.035]) square([0.07, 0.15]); }
    }
  }
}
