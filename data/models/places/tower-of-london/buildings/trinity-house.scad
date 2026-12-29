use <openheritage-1.scad>
// x is east and y is north. Heights are from the laser survey, and the south front from a photograph.

// Windows along each long side of an outline: rows of [sill, width, height, kind], with `step` between them
module fronts(outline, rows, step, least = 7) for (i = [0 : len(outline) - 1]) let (a = outline[i], b = outline[(i + 1) % len(outline)], long = norm(b - a), many = floor((long - 1) / step))
  if (long > least) stand(a, b) for (k = [0 : many - 1], r = rows) translate([long / 2 + (k - (many - 1) / 2) * step, 0, r[0]]) pane(r[1], r[2], r[3]);
module pane(wide, high, kind = "flat") {
  material("ashlar") { slab(0.02, 0.07) if (kind == "flat") translate([-wide / 2 - 0.18, -0.18]) square([wide + 0.36, high + 0.36]); else arch(kind, wide + 0.4, high + 0.2); }
  material("sash-window") slab(0.02, 0.1) arch(kind, wide, high);
}
module column(r, high, base = 0.5) { turned([[r * 1.35, 0], [r * 1.35, base * 0.5], [r, base], [r * 0.86, high - r * 2], [r * 1.3, high - r * 0.5], [r * 1.35, high]], sides = 14); }
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

OUTLINE = [[-24.66, 9.14], [-22.47, -10.22], [4.8, -6.07], [4.34, -2.73], [10.27, -1.93], [13.32, -4.35], [20.09, -3.43], [22.62, -0.39], [20.31, 13.02], [17.17, 15.54], [15.45, 15.33], [7.79, 14.14], [-11.74, 11.14], [-23.17, 9.38]];
FRONT = [[-22.5, -10.2], [4.8, -6.1]];
module shape() difference() { polygon(OUTLINE); translate([4.6, -20]) square([5.2, 20.6]); }  // with the yard beside the front
material("portland-stone") {
  translate([0, 0, -1]) linear_extrude(14.4) shape();
  box([10.4, -3.4, 0], [20.2, 13, 14.6]);
  for (z = [[4.6, 0.12, 0.35], [12.2, 0.35, 0.5], [13.2, 0.2, 0.4]]) translate([0, 0, z[0]]) linear_extrude(z[2]) offset(delta = z[1]) shape();
}
material("slate") { for (k = [0 : 3]) translate([0, 0, 13.4]) linear_extrude(0.2 * (k + 1)) offset(delta = -0.6 - k) shape(); translate([0, 0, 14.6]) linear_extrude(0.35) translate([10.8, -3]) square([9, 15.6]); }
material("lead") box([-13, 1.4, 13], [-7, 9.6, 16.6]);  // a taller piece in the middle of the roof
// The main front: arched windows below, and tall ones between half columns above, with a three-part window at each end
stand(FRONT[0], FRONT[1]) {
  material("portland-stone") { for (z = [0.3 : 0.62 : 4.2]) box([0, -0.12, z], [27.6, 0, z + 0.52]); box([-0.2, -0.6, 4.6], [27.8, 0, 4.95]); box([-0.2, -0.55, 12.05], [27.8, 0, 12.5]); }
  for (i = [0 : 6]) translate([2.6 + i * 3.73, 0, 0]) {
    if (i == 3) { material("portland-stone") slab(0.02, 0.2) arch("round", 2.4, 4); material("dark-timber") slab(0.02, 0.24) arch("round", 1.6, 3.4); } else translate([0, -0.12, 1.1]) { material("portland-stone") slab(0.02, 0.05) arch("round", 2.3, 3.05); translate([0, -0.05, 0]) sash(1.5, 2.6, "round"); }
    material("balustrade") translate([0, 0, 4.95]) box([-1.1, -0.35, 0], [1.1, 0, 0.62]);
    translate([0, 0, 5.4]) if (i == 0 || i == 6) { translate([0, 0, 0.2]) { for (x = [-1.35, 0, 1.35]) translate([x, 0, 0]) sash(abs(x) > 1 ? 0.7 : 1.5, 4.2); material("portland-stone") for (x = [-0.92, 0.92]) translate([x, -0.12, -0.1]) cylinder(r = 0.12, h = 4.4, $fn = 8); } material("carved-stone") { box([-1.8, -0.14, 5], [1.8, 0, 6.2]); for (x = [-1.2, 0, 1.2]) translate([x, -0.1, 5.6]) sphere(0.32, $fn = 8); } }
    else { sash(1.4, 3.6); material("carved-stone") box([-0.8, -0.1, 4.8], [0.8, 0, 6]); }
  }
  // half columns on the ledge, in pairs towards the ends, with scrolls at their tops
  for (x = [0.45, 4.35, 5.15, 8.2, 11.9, 15.7, 19.4, 22.45, 23.25, 27.15]) translate([x, -0.3, 4.95]) material("portland-stone") {
    box([-0.45, -0.3, 0], [0.45, 0.3, 0.6]); translate([0, 0, 0.6]) column(0.33, 6.2, 0.3); box([-0.48, -0.36, 6.95], [0.48, 0.3, 7.12]);
    for (s = [-1, 1]) translate([s * 0.36, 0.25, 6.72]) rotate([90, 0, 0]) cylinder(r = 0.2, h = 0.58, $fn = 10);
  }
  material("black-iron") { for (z = [0.3, 1.2]) box([0, -3.4, z], [27.6, -3.35, z + 0.05]); for (x = [0 : 0.35 : 27.6]) if (x < 12.4 || x > 15.2) box([x, -3.4, 0], [x + 0.04, -3.36, 1.4]); }
}
stand(OUTLINE[len(OUTLINE) - 1] == FRONT[0] ? FRONT[0] : [-24.9, 8.1], FRONT[0]) for (i = [0 : 3]) translate([3 + i * 4.3, 0, 0]) { translate([0, 0, 1.1]) sash(1.3, 2.5, "round"); translate([0, 0, 5.6]) sash(1.3, 3.2); translate([0, 0, 10]) sash(1.2, 1.7); }
for (i = [0 : len(OUTLINE) - 1]) let (p = OUTLINE[i], q = OUTLINE[(i + 1) % len(OUTLINE)], long = norm(q - p)) if (long > 5 && p[0] > 4) stand(p, q) for (k = [0 : floor(long / 3.2) - 1]) translate([1.6 + k * 3.2, 0, 0]) { translate([0, 0, 1.1]) sash(1.3, 2.5); translate([0, 0, 5.6]) sash(1.3, 3); translate([0, 0, 9.8]) sash(1.2, 1.6); }
