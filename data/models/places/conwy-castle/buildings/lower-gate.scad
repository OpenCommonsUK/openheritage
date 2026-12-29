use <openheritage-1.scad>
// Porth Isaf, the Lower Gate, which opens on the quay. x is east and y north, in metres from 278222, 377664 on the National
// Grid. Heights are metres above sea level, and the last line takes 5.4 from them. The towers are measured from the laser
// survey of 2021.

STONE = "rubble";
DRESSED = "weathered-sandstone";

// The slit that archers shot through
module slit(h = 1.4, w = 0.14, deep = 0.7) material("shadow") slab(deep, 0.4) translate([-w / 2, 0]) square([w, h]);

// The curve of a tower's outside, anticlockwise, from one side of the wall round to the other
function bow(r, back, n = 20) = concat([[-back, -r]], [for (i = [0 : n]) r * [cos(-90 + i * 180 / n), sin(-90 + i * 180 / n)]], [[-back, r]]);

module turret(at, turn, r, low, high, top, thick = 1.3, closed = false) translate([at[0], at[1], 0]) rotate(turn) {
  walk = top - 1.4;
  back = 2.6;
  difference() {
    material(STONE) {
      translate([0, 0, low - 1]) linear_extrude(walk - low + 1) polygon(bow(r, back));
      hull() {
        translate([0, 0, low - 1]) linear_extrude(0.1) polygon(bow(r + 0.35, back));
        translate([0, 0, low + 2.5]) linear_extrude(0.1) polygon(bow(r, back));
      }
    }
    material(STONE) translate([0, 0, high]) linear_extrude(40) union() {
      circle(r = r - thick, $fn = 28);
      if (!closed) translate([-back - 1, thick - r]) square([back + 1, 2 * (r - thick)]);
    }
    for (a = [-50, 0, 50], z = [max(low + 2.5, high + 0.4), walk - 2.6]) rotate(a + 90) translate([0, -r, z]) slit(1.5, 0.14, 0.9);
  }
  material(STONE) battlements(bow(r, back), 0.5, walk - 0.05, walk + 0.7, top, 1.6, 0.7, cap = 0.15);
}

translate([0, 0, -5.4]) {
  turret([-3.7, 3.5], 45, 4.1, 5.2, 5.8, 16.3);
  turret([3.8, -3.4], 45, 4.1, 5.2, 5.8, 17.6);
  rotate(135) difference() {
    material(STONE) {
      box([-2.6, 0, 4], [2.6, 2.6, 14.6]);
      battlements([[-2, 0], [2, 0]], 0.5, 14.55, 15, 15.9, 1.4, 0.7, cap = 0.12);
    }
    translate([0, 0, 5.1]) material(DRESSED) slab(9, 1) arch("pointed", 2.6, 4);
  }
}
