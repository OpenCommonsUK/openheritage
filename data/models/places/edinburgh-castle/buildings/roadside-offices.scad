// Building beside the castle road. Lengths are in metres, and zero is 113 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
BASE = -3;
EAVES = 6.2;
// The blank back wall, along the road up to the Portcullis Gate: x, y and the height of its top, which climbs with the road.
ROAD = [[-24, 0.9, 10.4], [-17.2, -2.7, 9.9], [-11.5, -5.5, 9.2], [-2, -6.5, 8], [11, -7.1, 7.4], [21.5, -7.2, 6.6]];

module block(from, to, eaves, ridge) {
  material(WALL) box([from[0], from[1], BASE], [to[0], to[1], eaves]);
  material("slate") hull() { box([from[0] - 0.15, from[1] - 0.15, eaves], [to[0] + 0.15, to[1] + 0.15, eaves + 0.1]); box([from[0] + 2.6, (from[1] + to[1]) / 2 - 0.05, ridge - 0.1], [to[0] - 2.6, (from[1] + to[1]) / 2 + 0.05, ridge]); }
}
openings() {
  union() { block([-14.2, -5.5], [18.3, 2], EAVES, 7.9); block([-22, -1.8], [-12.6, 7.2], 6.3, 7.7); }
  // Windows look out over the ditch. None shows in a photograph, so their places are a guess.
  translate([18.3, 2, 0]) rotate(180) for (x = [2 : 3.6 : 30], z = [0.8, 3.9]) translate([x, 0, z]) opening("flat", 1, 1.6, 0.15, fill = "sash-window", ring = "dark-stone", ring_width = 0.18);
}
for (i = [0 : len(ROAD) - 2]) for (q = [["sooty-rubble", -0.35, 0.65, BASE, -0.12], ["dark-stone", -0.45, 0.75, -0.14, 0.02]]) material(q[0]) hull() for (e = [i, i + 1]) let (a = ROAD[i], b = ROAD[i + 1], p = ROAD[e])
  translate([p[0], p[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) box([-0.1, q[1], q[3] == BASE ? BASE : p[2] + q[3]], [0.1, q[2], p[2] + q[4]]);
for (c = [[-13.1, -4.2, 9.6], [-5, -4.6, 8.9], [-20.4, 2.3, 9.4]]) { material(WALL) box([c[0] - 0.5, c[1] - 0.35, 5], [c[0] + 0.5, c[1] + 0.35, c[2] - 0.6]); material("clay-pot") for (s = [-0.25, 0.25]) translate([c[0] + s, c[1], c[2] - 0.65]) cylinder(r1 = 0.13, r2 = 0.1, h = 0.6, $fn = 10); }
