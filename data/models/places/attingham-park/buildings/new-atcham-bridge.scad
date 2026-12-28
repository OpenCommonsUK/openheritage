// The new Atcham Bridge, which carries the main road over the Severn. Lengths are in metres. x runs along the bridge, from the
// west to the east, and y runs to the north, upstream. Zero is under its highest point, at the height of the water, 42.9 m
// above the sea. The road and the parapets are
// where the laser survey found them. The lamp posts, and what holds the road up, aren't drawn yet.

use <openheritage-1.scad>

HALF_LENGTH = 72;
SIDES = [-5.9, 7.5];      // the outsides of the parapets
CROWN = 6.5;              // the road at its highest point
PARAPET = 0.95;

function road(x) = CROWN - 0.0195 * (sqrt(x * x + 200) - 14.1);
module along(low, high) {
  xs = [for (i = [0 : 32]) -HALF_LENGTH + 2 * HALF_LENGTH * i / 32];
  polygon([for (x = xs) [x, road(x) + low], for (i = [32 : -1 : 0]) [xs[i], road(xs[i]) + high]]);
}

material("concrete") translate([0, SIDES[0], 0]) slab(SIDES[1] - SIDES[0]) along(-0.9, 0);
material("concrete") for (y = [SIDES[0], SIDES[1] - 0.4]) translate([0, y, 0]) slab(0.4) along(-0.1, PARAPET);
material("paving") translate([0, SIDES[0] + 0.3, 0]) slab(SIDES[1] - SIDES[0] - 0.6) along(-0.1, 0.03);
