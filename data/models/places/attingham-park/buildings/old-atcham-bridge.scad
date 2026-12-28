// The Old Atcham Bridge over the Severn. Lengths are in metres. x runs along the bridge, from the west to the east, and y runs
// to the north, upstream. Zero is under its highest point, at the height of the water, 42.9 m above the sea. The line and rise of the road and the
// parapets are where the laser survey found them.

use <openheritage-1.scad>

HALF_WIDTH = 3.6;
ENDS = [-49, 46];
CROWN = 8.7;                // the road at its highest point
PARAPET = 1.05;
WALL = 0.42;                // thickness of a parapet
PEDIMENT = [2.6, 2.4];      // half its width, and its height above the road
ARCHES = [[-38, 7.6], [-26.2, 9.2], [-13.4, 10.6], [0.6, 11.6], [14.6, 10.6], [27.4, 9.2], [39.2, 7.6]];  // middle and width
SPRING = 0.6;               // where the arches begin
STONE = "red-sandstone";

function road(x) = CROWN - 0.058 * (sqrt(x * x + 64) - 8);
function rise(a) = min(a[1] / 2, road(a[0]) - SPRING - 1.1);

module along(low, high) {
  xs = [for (i = [0 : 38]) ENDS[0] + (ENDS[1] - ENDS[0]) * i / 38];
  polygon([for (x = xs) [x, road(x) + low], for (i = [38 : -1 : 0]) [xs[i], road(xs[i]) + high]]);
}
module both_sides() for (side = [0, 180]) rotate(side) translate([0, -HALF_WIDTH, 0]) children();
module hole(a, more = 0) translate([a[0], SPRING]) {
  intersection() {
    scale([a[1] / 2 + more, rise(a) + more]) circle(1, $fn = 40);
    translate([-20, 0]) square([40, 20]);
  }
  translate([-a[1] / 2 - more, -5]) square([a[1] + 2 * more, 5.01]);
}

material(STONE) translate([0, -HALF_WIDTH, 0]) slab(2 * HALF_WIDTH) difference() {
  polygon([[ENDS[0], -2.5], [ENDS[0], road(ENDS[0])], for (x = [ENDS[0] + 2 : 2.5 : ENDS[1] - 1]) [x, road(x)], [ENDS[1], road(ENDS[1])], [ENDS[1], -2.5]]);
  for (a = ARCHES) hole(a);
}
material(STONE) {
  translate([0, -HALF_WIDTH, 0]) slab(WALL) along(-0.1, PARAPET);
  translate([0, HALF_WIDTH - WALL, 0]) slab(WALL) along(-0.1, PARAPET);
}
material("paving") translate([0, -HALF_WIDTH + 0.3, 0]) slab(2 * HALF_WIDTH - 0.6) along(-0.1, 0.03);
