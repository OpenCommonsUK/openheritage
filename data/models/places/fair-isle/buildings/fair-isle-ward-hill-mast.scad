use <openheritage-1.scad>

// The radio mast near the top of Ward Hill: a thin steel lattice with its dishes, and a hut at its foot. Zero is where
// OpenStreetMap maps it. No photograph in our set shows it close, so its height and shape are a guess.

material("lead") {
  for (a = [0, 120, 240]) rotate(a) hull() { translate([1.3, 0, -1]) cylinder(r = 0.08, h = 0.1, $fn = 5); translate([0.45, 0, 16]) cylinder(r = 0.06, h = 0.1, $fn = 5); }
  for (z = [0 : 2 : 14], a = [0, 120, 240]) let (s = 1.3 - 0.85 * z / 17, t = 1.3 - 0.85 * (z + 2) / 17)
    hull() { rotate(a) translate([s, 0, z]) sphere(r = 0.04, $fn = 4); rotate(a + 120) translate([t, 0, z + 2]) sphere(r = 0.04, $fn = 4); }
  translate([0, 0, 16]) cylinder(r = 0.05, h = 2.5, $fn = 5);
}
material("fresh-white-paint") for (a = [20, 150]) rotate(a) translate([0.7, 0, 13.5]) rotate([0, 90, 0]) cylinder(r = 0.6, h = 0.25, $fn = 14);
material("concrete") translate([2.4, -1.5, -1]) cube([2.6, 3.0, 3.2]);
