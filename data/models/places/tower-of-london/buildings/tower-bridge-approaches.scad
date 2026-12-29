use <openheritage-1.scad>
// The roads up to Tower Bridge, with the stone gate on each bank. x runs along the road from the middle of the river, to the south, and y across it.
// Zero is sea level. The line and the slope are from the laser survey, and the look from photographs.
WALL = "warm-granite";
DRESSED = "caen-stone";
module flat(y, thick) translate([0, y + thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) children();
// The approach behind a gate, from the gate to `end`: a row of arches in both sides, blue ironwork instead of a parapet, and lamps
module approach(low, end, fall, through, side) {
  function road(x) = low + (x - 142) / (end - 142) * (fall - low);
  material(WALL) difference() {
    flat(0, 20.4) polygon([[142, 3], [end, 3], [end, fall], [142, low]]);
    for (a = through) translate([a[0], 20, 3.5]) rotate([90, 0, 0]) linear_extrude(40) arch("segmental", a[1], a[2], 1.6);
  }
  // close-set arches, tall and narrow, with doors in them
  for (y = side, k = [0 : floor((end - 160) / 3.9)]) let (x = 159 + k * 3.9, top = road(x) - 0.5, high = top - 5.5) translate([x, y * 10.2, 4.6]) rotate(y < 0 ? 0 : 180) {
    material("damp-ragstone") slab(0.02, 0.6) difference() { translate([-1.95, -1.6]) square([3.9, top - 3]); translate([0, -1.7]) arch("round", 2.9, high + 1.7); }
    material("granite") slab(0.02, 0.66) difference() { arch("round", 3.5, high + 0.3); translate([0, -0.1]) arch("round", 2.9, high + 0.1); }
    material(["dark-red-paint", "dark-timber", "dark-timber", "deep-blue-paint", "dark-brown-brick"][k % 5]) slab(0.02, 0.06) arch("round", 2.95, high);
  }
  // a big pale pier at the river end of them, with the arms of the City on the ironwork over it
  for (y = side) let (x = 156, top = road(x)) translate([x, y * 10.2, 0]) rotate(y < 0 ? 0 : 180) {
    material("ashlar") { box([-1.1, -1, 3], [1.1, 0.4, top - 0.3]); box([-1.35, -1.25, 3], [1.35, 0.4, 5.4]); box([-1.3, -1.2, top - 0.9], [1.3, 0.4, top - 0.3]); }
    material("deep-blue-paint") { box([-1.15, -1, top - 0.3], [1.15, 0.4, top + 1.6]); box([-1.35, -1.2, top + 1.6], [1.35, 0.5, top + 1.85]); }
    translate([0, -1, top]) { material("lead") slab(0.02, 0.06) translate([-0.85, 0]) square([1.7, 1.35]); material("white-paint") slab(0.02, 0.1) polygon([[-0.4, 1.2], [0.4, 1.2], [0.4, 0.6], [0, 0.15], [-0.4, 0.6]]); material("dark-red-paint") slab(0.02, 0.13) { translate([-0.06, 0.25]) square([0.12, 0.95]); translate([-0.4, 0.75]) square([0.8, 0.12]); } }
  }
  material("tarmac") flat(0, 13) polygon([[142, low - 0.3], [end, fall - 0.3], [end, fall + 0.02], [142, low + 0.02]]);
  material("paving") for (y = [-8.2, 8.2]) flat(y, 3.4) polygon([[142, low - 0.3], [end, fall - 0.3], [end, fall + 0.15], [142, low + 0.15]]);
  for (y = [-10.1, 10.1]) {
    material("deep-blue-paint") { flat(y, 0.5) { polygon([[142, low], [end, fall], [end, fall + 0.3], [142, low + 0.3]]); polygon([[142, low + 1.15], [end, fall + 1.15], [end, fall + 1.35], [142, low + 1.35]]); }
      for (x = [142.5 : 3.6 : end]) translate([x - 0.35, y - 0.35, road(x)]) cube([0.7, 0.7, 1.5]); }
    // pierced panels of silver ironwork
    material("lead") for (x = [142.85 : 3.6 : end - 3], j = [0 : 3], d = [0, 1]) let (w = 0.725) hull() for (e = [0, 1]) translate([x + (j + e) * w, y - 0.04, road(x) + 0.3 + (d == e ? 0 : 0.76)]) cube([0.01, 0.08, 0.09]);
    for (x = [146.1 : 21.6 : end]) translate([x, y, road(x) + 1.5]) lamp();
  }
}
module gate(low) {
  difference() {
    material(WALL) box([-4.4, -12.4, -4], [4.4, 12.4, 27]);
    material(DRESSED) translate([-7, 0, low - 0.1]) rotate([90, 0, 90]) linear_extrude(14) arch("pointed", 11, 11);
  }
  material("tarmac") box([-4.6, -5.5, low - 0.6], [4.6, 5.5, low]);
  for (t = [90, 270]) face(t, 4.4) material(DRESSED) { translate([0, 0, low]) slab(0.1, 0.3) difference() { arch("pointed", 12.4, 11.8); arch("pointed", 11, 11); } }
  for (t = [0, 180]) face(t, 12.4) for (z = [low + 1.5, low + 7]) translate([0, 0, z]) window(1, 3, 1, 2);
  material(DRESSED) {
    for (z = [low + 0.2, 25.6]) difference() { box([-4.6, -12.6, z], [4.6, 12.6, z + 0.4]); if (z < 20) box([-9, -5.6, z - 1], [9, 5.6, z + 1]); }
    battlements([[-4.4, -12.4], [4.4, -12.4], [4.4, 12.4], [-4.4, 12.4]], 0.45, 26.8, 27.7, 28.6, merlon = 0.9, gap = 0.6, closed = true);
  }
  for (x = [-4, 4], y = [-9.6, 9.6]) translate([x, y, 0]) {
    material(WALL) octagon(1.6, -4, 28);
    material(DRESSED) { octagon(1.8, 25.6, 26); octagon(2, 27.4, 28.3); battlements([for (a = [22.5 : 45 : 337.5]) 1.85 * [cos(a), sin(a)]], 0.3, 28.2, 28.8, 29.4, merlon = 0.5, gap = 0.45, closed = true); }
  }
  // The stones that hold out the parapet, and a gable over the arch on each side
  material(DRESSED) for (y = [-7.6 : 0.95 : 7.6], x = [-4.75, 4.4]) translate([x, y - 0.2, 25]) cube([0.35, 0.4, 0.7]);
  for (t = [90, 270]) face(t, 4.4) { gable(5, 26.8, 29.4, 32.4); translate([0, 0, 27.4]) window(1.9, 2.4, 2, 2); for (x = [-2.2, 2.2]) translate([x, 0, 23]) window(0.9, 1.6, 1, 1); }
  // The steep roof, with a finial at each end
  material("weathered-lead") hull() { box([-3.4, -8, 26.8], [3.4, 8, 26.9]); box([-0.2, -5.4, 33.6], [0.2, 5.4, 33.7]); }
  material("black-iron") for (y = [-5.2, 5.2]) translate([0, y, 33.5]) cylinder(r1 = 0.12, r2 = 0.03, h = 2.6, $fn = 6);
}
module window(wide, high, lights = 2, rows = 2, pointed = false) {
  material(DRESSED) {
    slab(0.05, 0.12) difference() {
      if (pointed) arch("pointed", wide + 0.5, high + 0.35); else translate([-wide / 2 - 0.25, -0.25]) square([wide + 0.5, high + 0.5]);
      if (pointed) arch("pointed", wide, high); else translate([-wide / 2, 0]) square([wide, high]);
    }
    for (i = [1 : 1 : lights - 1]) translate([-wide / 2 + i * wide / lights - 0.09, -0.1, 0]) cube([0.18, 0.12, high * (pointed ? 0.86 : 1)]);
    for (i = [1 : 1 : rows - 1]) translate([-wide / 2, -0.1, i * high / rows - 0.08]) cube([wide, 0.12, 0.16]);
  }
  material("shadow") slab(0.05, 0.03) if (pointed) arch("pointed", wide, high); else translate([-wide / 2, 0]) square([wide, high]);
}
module gable(wide, low, eaves, top) {
  material(DRESSED) slab(1, 0) polygon([[-wide / 2, low], [wide / 2, low], [wide / 2, eaves], [0.35, top], [-0.35, top], [-wide / 2, eaves]]);
  material("lead") translate([0, 1, 0]) rotate([90, 0, 180]) mirror([0, 0, 1]) mirror([1, 0, 0]) translate([0, 0, -4]) linear_extrude(4) polygon([[-wide / 2 + 0.2, low], [wide / 2 - 0.2, low], [wide / 2 - 0.2, eaves - 0.2], [0, top - 0.5], [-wide / 2 + 0.2, eaves - 0.2]]);
}
GATE = 138.4;          // the middle of each gate on the banks
module line(a, b, wide) let (d = (b - a) / norm(b - a) * wide / 2, s = [-d[1], d[0]]) polygon([a - s, b - s, b + s, a + s]);
module octagon(r, from, to, sides = 10) translate([0, 0, from]) rotate(180 / sides) cylinder(r = r, h = to - from, $fn = sides);
module face(turn, out) rotate(turn) translate([0, -out, 0]) children();
module lamp() {
  material("turquoise-paint") turned([[0.32, 0], [0.32, 0.3], [0.16, 0.6], [0.2, 0.9], [0.08, 1.4], [0.07, 3.2], [0.16, 3.3], [0.02, 3.4]], sides = 8);
  material("glass") translate([0, 0, 3.4]) cylinder(r1 = 0.16, r2 = 0.28, h = 0.6, $fn = 6);
  material("black-iron") translate([0, 0, 4]) cylinder(r1 = 0.34, r2 = 0.03, h = 0.45, $fn = 6);
}

translate([GATE, 0, 0]) gate(11); translate([-GATE, 0, 0]) gate(11.8); approach(10.8, 214, 8.7, [[151, 9, 5.6]], [-1, 1]); rotate(180) approach(11.8, 206, 10.6, [[151, 8, 5.8]], [-1]);
