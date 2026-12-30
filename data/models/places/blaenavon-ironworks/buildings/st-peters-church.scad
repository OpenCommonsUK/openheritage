use <openheritage-1.scad>

// Walls and roofs are from the 2021 laser survey, windows from photographs. x runs from the west tower to the chancel.
WALL = "buff-sandstone";
TRIM = "worn-grey-stone";
ROOF = "slate";
TOWER = [[-12.6, -3.7], [-5.2, 3.6]];
TOWER_TOP = 15.6;

// A pointed window with bars that branch like a Y
module y_window(x, z, wide, high) translate([x, 0, z]) {
  material("window-glass") slab(0.05, 0.01) arch("pointed", wide, high);
  material("white-paint") slab(0.05, 0.06) {
    difference() { arch("pointed", wide, high); translate([0, 0.08]) arch("pointed", wide - 0.16, high - 0.2); }
    for (h = [high * 0.3, high * 0.6]) translate([-wide / 2, h]) square([wide, 0.06]);
    translate([-0.04, 0]) square([0.08, high * 0.62]);
    for (s = [-1, 1]) hull() { translate([0, high * 0.6]) circle(0.04, $fn = 6); translate([s * wide * 0.24, high * 0.86]) circle(0.04, $fn = 6); }
  }
  material(TRIM) slab(0.05, 0.05) difference() { translate([0, -0.12]) arch("pointed", wide + 0.44, high + 0.36); arch("pointed", wide, high); }
}
module gothic_door(x, z) translate([x, 0, z]) {
  material("white-paint") slab(0.05, 0.02) arch("pointed", 1.2, 2.5);
  material(TRIM) slab(0.05, 0.05) difference() { arch("pointed", 1.7, 2.85); arch("pointed", 1.2, 2.5); }
}

house([-12.6, -6.5], [13, 6.4], 6, 10.4, WALL, ROOF);
house([12.9, -3.7], [19.6, 3.7], 5, 8.6, WALL, ROOF);
lean_to([13, 3.6], [19, 7.4], 3.4, 5.2, WALL, ROOF, up = "-y");
for (x = [12.85, 19.5]) material(TRIM) let (h = x > 15 ? 8.6 : 10.4, e = x > 15 ? 5 : 6, w = x > 15 ? 3.9 : 6.7)
  translate([x + 0.2, 0, 0]) rotate([90, 0, -90]) linear_extrude(0.35) polygon([[-w, e], [0, h + 0.1], [w, e], [w, e + 0.3], [0, h + 0.4], [-w, e + 0.3]]);
material("weathered-stone") { box([19.4, -0.06, 8.9], [19.52, 0.06, 9.9]); box([19.4, -0.3, 9.45], [19.52, 0.3, 9.57]); }

for (side = [[[-12.6, -6.5], [13, -6.5]], [[13, 6.4], [-12.6, 6.4]]]) stand(side[0], side[1]) {
  for (i = [0 : 3]) y_window(side[0][0] < 0 ? 9.6 + i * 4.3 : 3.1 + i * 4.3, 1.5, 1.6, 3.5);
  y_window(side[0][0] < 0 ? 3 : 22.6, 1.5, 1.6, 3.4);
  gothic_door(side[0][0] < 0 ? 6.1 : 19.5, 0.1);
}
stand([13, -3.7], [19.6, -3.7]) for (x = [1.9, 4.7]) y_window(x, 1.6, 1.1, 2.6);
stand([19.6, -3.7], [19.6, 3.7]) y_window(3.7, 1.7, 2.6, 4);

// The tower
material(WALL) box([TOWER[0][0], TOWER[0][1], -1], [TOWER[1][0], TOWER[1][1], TOWER_TOP]);
material(TRIM) for (z = [6.2, 10.6, TOWER_TOP - 0.2]) box([TOWER[0][0] - 0.1, TOWER[0][1] - 0.1, z], [TOWER[1][0] + 0.1, TOWER[1][1] + 0.1, z + 0.2]);
material(WALL) battlements([TOWER[0], [TOWER[1][0], TOWER[0][1]], TOWER[1], [TOWER[0][0], TOWER[1][1]]], 0.4, TOWER_TOP - 0.1, TOWER_TOP + 0.6, 17, merlon = 0.9, gap = 0.7, closed = true);
translate([(TOWER[0][0] + TOWER[1][0]) / 2, 0, TOWER_TOP]) {
  material("dark-slate") rotate([0, 0, 45]) cylinder(r1 = 2.3, r2 = 0.05, h = 5.4, $fn = 4);
  material("gilding") { cylinder(r = 0.04, h = 7.4, $fn = 6); translate([-0.5, -0.03, 6.4]) cube([1, 0.06, 0.3]); }
}
C = [[TOWER[0], [TOWER[1][0], TOWER[0][1]], 7.4], [[TOWER[1][0], TOWER[0][1]], TOWER[1], 7.3], [TOWER[1], [TOWER[0][0], TOWER[1][1]], 7.4], [[TOWER[0][0], TOWER[1][1]], TOWER[0], 7.3]];
for (s = C) stand(s[0], s[1]) translate([s[2] / 2, 0, 11.6]) {
  material("louvres") slab(0.05, 0.01) arch("pointed", 1.2, 2.5);
  material(TRIM) slab(0.05, 0.05) difference() { arch("pointed", 1.7, 2.85); arch("pointed", 1.2, 2.5); }
}
for (i = [0, 2]) stand(C[i][0], C[i][1]) material(TRIM) translate([3.7, 0, 7.2]) slab(0.05, 0.04) arch("pointed", 1.2, 2.3);
stand(C[0][0], C[0][1]) material("sky-blue-paint") for (x = [2.2, 5.2]) translate([x, -0.05, 9.4]) { box([-0.1, -0.05, 0], [0.1, 0.05, 0.9]); box([-0.4, -0.05, 0.35], [0.4, 0.05, 0.55]); }
