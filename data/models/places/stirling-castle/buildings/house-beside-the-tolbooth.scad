use <openheritage-1.scad>
// x runs along the street, down the hill towards the Tolbooth, and y towards the street. Heights are above 59 m. Walls, roof,
// chimneys and the round stair are from the laser survey. The end wall is from commons-178183899, which shows the street
// front only from the side, so its windows are a guess.

LOW = -4.9;
END = 4.6;
STREET = 6.2;
BACK = -6.2;
RIDGE = [-1, 16];
STREET_EAVES = 10.8;
BACK_EAVES = 12.9;
STAIR = [5.7, -1.3];

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module end_wall(up = 0) polygon([[BACK, -1.5], [STREET, -1.5], [STREET, STREET_EAVES + up], [RIDGE[0], RIDGE[1] + up], [BACK, BACK_EAVES + up]]);

material("dark-stone") {
  along_x(LOW, END - 0.3) end_wall();
  box([LOW, -2.4, 15], [LOW + 1.2, 2.4, 17.2]);
  // Dressed corner between the end and the street
  for (i = [0 : 15]) box([END - 0.35 - (i % 2) * 0.25, STREET - 0.05, i * 0.68 - 0.3], [END + 0.05, STREET + 0.05, i * 0.68 + 0.3]);
}
material("slate") along_x(LOW + 0.1, END - 0.4) polygon([[STREET + 0.2, STREET_EAVES - 0.1], [RIDGE[0], RIDGE[1]], [BACK - 0.2, BACK_EAVES - 0.1], [BACK - 0.2, BACK_EAVES + 0.05],
  [RIDGE[0], RIDGE[1] + 0.15], [STREET + 0.2, STREET_EAVES + 0.05]]);

// The rendered end, with a broad chimney over the middle of it
material("render") {
  along_x(END - 0.5, END) end_wall(0.35);
  box([END - 1.2, -3.2, 13], [END + 0.01, 2.2, 17]);
  box([END - 1.3, -3.3, 16.8], [END + 0.1, 2.3, 17]);
  translate([STAIR[0], STAIR[1], -1.5]) cylinder(r = 1.95, h = 11.2, $fn = 40);
  box([END - 0.5, STAIR[1] - 1.95, -1.5], [STAIR[0], STAIR[1] + 1.95, 9.7]);
}
material("clay-pot") for (i = [0 : 7]) translate([END - 0.6, -2.8 + i * 0.65, 17]) cylinder(r1 = 0.15, r2 = 0.12, h = 0.6, $fn = 10);
material("slate") {
  translate([STAIR[0], STAIR[1], 9.65]) cylinder(r1 = 2.2, r2 = 0.05, h = 2.1, $fn = 40);
  hull() {
    box([END - 0.1, STAIR[1] - 2, 9.6], [STAIR[0], STAIR[1] + 2, 9.65]);
    box([END - 0.1, STAIR[1] - 0.05, 11.7], [STAIR[0], STAIR[1] + 0.05, 11.75]);
  }
}
module sash(w, h) {
  material("sash-window") translate([0, -0.02, 0]) slab(0.06) arch("flat", w, h);
  material("white-paint") slab(0.02, 0.04) difference() {
    arch("flat", w, h);
    translate([0, 0.08]) arch("flat", w - 0.16, h - 0.16);
  }
}
// The end wall, from the back towards the street
stand([END, BACK], [END, STREET]) {
  translate([7.2, 0, 13.4]) sash(0.55, 1);
  translate([8.5, 0, 7.6]) material("shadow") translate([0, -0.02, 0]) slab(0.05) arch("flat", 0.4, 0.45);
  translate([9.7, 0, 1]) sash(1.2, 2.3);
  translate([7.3, 0, -0.1]) material("navy-door") translate([0, -0.02, 0]) slab(0.06) arch("flat", 0.9, 2.2);
}
translate([STAIR[0], STAIR[1], 0]) rotate(70) for (z = [4.4, 8]) stand([1.93, 0], [1.93, 1]) translate([0, 0, z]) sash(0.55, 1.3);
stand([END, STREET], [LOW, STREET]) {
  for (z = [1, 4.6, 8.1]) for (x = [1.8, 4.7, 7.7]) if (z > 2 || x != 4.7) translate([x, 0, z]) {
    sash(1.05, 1.9);
    material("weathered-stone") for (k = [-0.16, 1.9]) box([-0.68, -0.05, k], [0.68, 0.05, k + 0.16]);
  }
  translate([4.7, 0, 0.1]) material("door") translate([0, -0.02, 0]) slab(0.06) arch("flat", 1, 2.1);
}
// A low building behind
material("dark-stone") along_x(LOW, -1) polygon([[BACK + 0.1, -1.5], [BACK + 0.1, 6.9], [-11, 5.2], [-11, -1.5]]);
material("slate") along_x(LOW - 0.1, -0.9) polygon([[BACK + 0.1, 6.95], [BACK + 0.1, 7.1], [-11.2, 5.3], [-11.2, 5.15]]);
