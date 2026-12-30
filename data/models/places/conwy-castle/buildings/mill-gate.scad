use <openheritage-1.scad>
// Porth y Felin, the Mill Gate, which stands at an angle to the town wall. x is east and y north, in metres from
// 278148, 377444 on the National Grid. Heights are metres above sea level, and the last line takes 13 from them. The towers
// and walls are measured from the laser survey of 2021.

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

translate([0, 0, -13]) {
  turret([-0.2, -4.3], -82, 4.6, 11.8, 14.2, 26.8);
  turret([4.9, 6], -8, 4.7, 13, 14.5, 25.8);
  difference() {
    material(STONE) {
      box([1.1, -3.4, 11.5], [3.7, 3.4, 24]);
      battlements([[3.7, -2.6], [3.7, 2.6]], 0.5, 23.95, 24.3, 24.9, 1.4, 0.7, cap = 0.12);
      box([-3.8, -1.9, 12.5], [1.2, 1.4, 19.7]);
    }
    translate([3.7, -0.2, 13]) rotate(90) material(DRESSED) slab(12, 1) arch("pointed", 2.4, 4);
  }
}
