use <openheritage-1.scad>
// The mussel sculpture on the quay, in metres from its foot. It is drawn from a photograph, and its height is worked out from
// the people and the wall near it.

// One shell: its middle, its length, and how it leans
module shell(p, long, lean, turn) translate(p) rotate([0, lean, turn]) hull() {
  scale([0.32, 0.45, 1]) sphere(r = long / 2, $fn = 14);
  translate([0, 0, -long * 0.42]) sphere(r = long * 0.09, $fn = 8);
}
material("wet-rock") {
  for (s = [
    [[0.25, 0.1, 0.4], 0.95, 15, 0], [[-0.3, 0.15, 0.55], 1, -14, 20], [[0, -0.32, 0.45], 0.95, 4, 90], [[0.05, 0.35, 0.5], 1, -6, 90], [[-0.3, -0.2, 0.9], 0.7, 40, 40],
    [[0.2, -0.2, 0.95], 1, 8, 60], [[-0.2, 0.2, 1.2], 0.9, -10, 10], [[0.25, 0.15, 1.3], 0.95, 12, -20], [[-0.1, -0.25, 1.4], 0.8, -30, 80], [[0.1, 0.1, 1.7], 0.9, 50, 30],
    [[-0.12, -0.05, 2], 0.95, -8, 50], [[0.15, 0, 2.05], 1, 10, 100]]) shell(s[0], s[1], s[2], s[3]);
}
material("dark-rock") translate([0, 0, -0.2]) cylinder(r1 = 0.4, r2 = 0.12, h = 2.1, $fn = 10);
