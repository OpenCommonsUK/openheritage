use <openheritage-1.scad>
// The arches under the east side of Tower Bridge Approach, along St Katharine's Way, and the blue iron parapet above them.
// x is east and y is north. Zero is sea level. The line and heights are from the laser survey, and the look from a photograph.

LINE = [[-7, -61], [-4.4, -40], [-2.2, -20], [0, 0], [2, 20], [4.2, 40], [6, 60], [7.6, 78]];
STREET = [5.5, 6.0, 6.4, 6.9, 7.5, 8.1, 8.7, 9.2];   // the height of the street at each point
TOP = 10.2;
DOORS = ["dark-red-paint", "dark-timber", "dark-timber", "deep-blue-paint", "dark-brown-brick", "dark-timber"];
module run(i) let (a = LINE[i], b = LINE[i + 1], long = norm(b - a), many = round(long / 3.9), wide = long / many) stand(a, b) {
  openings() {
    union() { material("damp-ragstone") box([0, 0, -0.5], [long, 1.2, TOP - 0.5]); material("granite") box([0, -0.12, TOP - 0.5], [long, 1.3, TOP]); }
    union() for (k = [0 : many - 1]) let (low = STREET[i] + (STREET[i + 1] - STREET[i]) * (k + 0.5) / many, high = TOP - 0.75 - low) if (high > 1.6) translate([(k + 0.5) * wide, 0, low - 0.2])
      opening("round", 2.9, high, 0.75, fill = DOORS[(i * 3 + k) % len(DOORS)], sides = "damp-ragstone", ring = "granite", ring_width = 0.35);
  }
  translate([0, 0.3, TOP]) {
    material("deep-blue-paint") { box([0, -0.1, 0], [long, 0.24, 0.25]); box([0, -0.1, 1.15], [long, 0.24, 1.35]); for (k = [0 : many]) box([k * wide - 0.35, -0.2, -0.3], [k * wide + 0.35, 0.34, 1.5]); }
    // pierced panels of silver ironwork
    material("lead") for (k = [0 : many - 1], j = [0 : 4]) let (w = (wide - 0.7) / 5) translate([k * wide + 0.35 + j * w, 0, 0.25]) for (d = [[0, 0.9], [0.9, 0]]) hull() { translate([0, 0.02, d[0] - 0.045]) cube([0.01, 0.08, 0.09]); translate([w - 0.01, 0.02, d[1] - 0.045]) cube([0.01, 0.08, 0.09]); }
    for (k = [1 : 4 : many]) translate([k * wide, 0.07, 1.5]) { material("turquoise-paint") turned([[0.26, 0], [0.26, 0.4], [0.1, 0.9], [0.07, 3], [0.2, 3.15], [0, 3.2]], sides = 6); material("glass") translate([0, 0, 3.2]) cylinder(r1 = 0.16, r2 = 0.28, h = 0.6, $fn = 6); material("black-iron") translate([0, 0, 3.8]) cylinder(r1 = 0.34, r2 = 0.03, h = 0.45, $fn = 6); }
  }
}
for (i = [0 : len(LINE) - 2]) run(i);
// The big pale pier at the river end, with the arms of the City on it, where the parapet begins to slope
stand(LINE[0], LINE[1]) { material("ashlar") { box([-1.6, -0.45, -0.5], [0.5, 1.4, TOP + 0.1]); box([-1.8, -0.65, STREET[0] - 0.4], [0.7, 1.4, STREET[0] + 0.7]); box([-1.75, -0.6, TOP - 0.55], [0.65, 1.5, TOP - 0.1]); }
  material("deep-blue-paint") { box([-1.6, -0.45, TOP + 0.1], [0.5, 0.9, TOP + 1.75]); box([-1.8, -0.6, TOP + 1.75], [0.7, 1, TOP + 1.95]); }
  translate([-0.55, -0.45, TOP + 0.3]) { material("white-paint") slab(0.02, 0.05) translate([-0.8, 0]) square([1.6, 1.3]); material("dark-red-paint") slab(0.02, 0.08) { translate([-0.1, 0.15]) square([0.2, 1]); translate([-0.45, 0.6]) square([0.9, 0.2]); } }
}
