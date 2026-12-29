use <openheritage-1.scad>
// The west barbican of Conwy Castle, the first way in from the town: a terrace behind a wall with small round turrets, a
// gate at its north end, and the stone pier that the ramp and the drawbridge led to. x is east and y north, in metres from
// 278325, 377455 on the National Grid. Heights are metres above sea level, and the last line takes 26 from them. Positions
// and heights are measured from the laser survey of 2021.

STONE = "rubble";
DRESSED = "weathered-sandstone";

function ring(at, r, n = 24) = [for (i = [0 : n - 1]) at + r * [cos(i * 360 / n), sin(i * 360 / n)]];

// A small round turret, solid up to its walk
module turret(at, r, foot, top) material(STONE) {
  translate([0, 0, foot]) linear_extrude(top - 1.4 - foot) polygon(ring(at, r));
  battlements(ring(at, r), 0.45, top - 1.45, top - 0.8, top, 1.1, 0.55, closed = true, cap = 0.15);
}

// A wall along a line, with the outside on the right
module wall(line, foot, top, thick = 1.5) material(STONE) {
  battlements(line, thick, foot, top - 1.5, top - 1.3, 60, 0.5, cap = 0);
  battlements(line, 0.5, top - 1.35, top - 0.7, top, 1.4, 0.65, cap = 0.15);
}

module gate() difference() {
  union() {
    turret([-6.5, 18.2], 1.8, 14, 27.9);
    turret([-1.2, 20.2], 1.8, 17, 28.1);
    material(STONE) translate([-6.5, 18.2, 15]) rotate(20.7) box([0, -0.9, 0], [5.6, 0.9, 12.4]);
  }
  translate([-6.5, 18.2, 22.6]) rotate(200.7) translate([-2.85, -0.9, 0]) material(DRESSED) slab(4, 1.5) arch("pointed", 1.7, 3.2);
}

translate([0, 0, -26]) {
  gate();
  wall([[-5.9, 17], [-5.9, 13]], 14, 27.3, 2.2);
  material(STONE) translate([0, 0, 14]) linear_extrude(14.4) polygon([[-7, 7.4], [-3, 7], [-2.8, 13], [-6, 13], [-7, 11]]);
  wall([[-3, 7.2], [-2, 3], [-0.8, 0]], 16, 27.3, 1.8);
  turret([0.2, -2.9], 2.3, 16, 28.9);
  wall([[1.7, -4.8], [1.9, -7], [1.9, -13]], 17, 27.5, 1.6);
  turret([3, -14.9], 2.3, 15, 28.8);
  // The pier for the drawbridge
  difference() {
    material(STONE) translate([0, 0, 11]) linear_extrude(9.9) polygon([[-8, 28.8], [-8, 23], [-3.2, 23], [-4, 29]]);
    material(STONE) translate([0, 0, 20]) linear_extrude(9) polygon([[-7.5, 30], [-7.5, 22], [-3.8, 22], [-4.5, 30]]);
  }
}
