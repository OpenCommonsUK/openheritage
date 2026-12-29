// The estate bridge over the River Tern, on the drive from the mansion. Lengths are in metres. x runs along the bridge, from
// the west to the east, and y runs to the north, upstream. Zero is in the middle, at the height of the water above the little
// weir, 43.1 m above the sea. The road and the parapets are where the laser survey found them, and the rest is from a
// photograph of the south side.

use <openheritage-1.scad>

HALF_LENGTH = 8.2;
HALF_WIDTH = 2.15;
ROAD = 2.6;               // in the middle. It falls towards both ends
FALL = 0.5;
PARAPET = 1.15;
ARCH = [5.8, 2];          // its width, and the height of its top
SPRING = -0.9;
PILLARS = [3.55, 7.6];    // the flat pillars beside the arch, and at the ends
STONE = "grinshill-stone";

function road(x) = ROAD - FALL * x * x / HALF_LENGTH / HALF_LENGTH;
module along(low, high, n = 16) {
  xs = [for (i = [0 : n]) -HALF_LENGTH + 2 * HALF_LENGTH * i / n];
  polygon([for (x = xs) [x, road(x) + low], for (i = [n : -1 : 0]) [xs[i], road(xs[i]) + high]]);
}
module both_sides() for (side = [0, 1]) mirror([0, side, 0]) translate([0, -HALF_WIDTH, 0]) children();

material(STONE) translate([0, -HALF_WIDTH, 0]) slab(2 * HALF_WIDTH) difference() {
  polygon([[-HALF_LENGTH, -2.5], for (i = [-8 : 8]) [i * HALF_LENGTH / 8, road(i * HALF_LENGTH / 8)], [HALF_LENGTH, -2.5]]);
  translate([0, SPRING]) scale([ARCH[0] / 2, ARCH[1] - SPRING]) circle(1, $fn = 48);
  translate([-ARCH[0] / 2, -5]) square([ARCH[0], 5 + SPRING]);
}
both_sides() material(STONE) {
  slab(0.35) along(-0.1, PARAPET - 0.1);
  slab(0.4, 0.07) along(PARAPET - 0.13, PARAPET);
  slab(0.1, 0.12) along(-0.2, 0.02);
  slab(0.1, 0.06) difference() {
    translate([0, SPRING]) scale([ARCH[0] / 2 + 0.45, ARCH[1] - SPRING + 0.4]) circle(1, $fn = 48);
    translate([0, SPRING]) scale([ARCH[0] / 2, ARCH[1] - SPRING]) circle(1, $fn = 48);
    translate([-9, -9 + SPRING]) square([18, 9]);
  }
  for (side = [-1, 1]) {
    x = side * PILLARS[0];
    box([x - 0.42, -0.25, -2.5], [x + 0.42, 0.4, road(x) + PARAPET + 0.03]);
    box([x - 0.5, -0.33, road(x) - 0.2], [x + 0.5, 0.1, road(x) + 0.02]);
    // The pillars at the ends have a low pointed cap.
    end = side * PILLARS[1];
    box([end - 0.5, -0.3, -2], [end + 0.5, 0.6, road(end) + PARAPET + 0.1]);
    box([end - 0.6, -0.4, road(end) + PARAPET + 0.05], [end + 0.6, 0.7, road(end) + PARAPET + 0.2]);
    hull() {
      box([end - 0.55, -0.35, road(end) + PARAPET + 0.19], [end + 0.55, 0.65, road(end) + PARAPET + 0.21]);
      box([end - 0.05, 0.1, road(end) + PARAPET + 0.4], [end + 0.05, 0.2, road(end) + PARAPET + 0.42]);
    }
  }
}
material("paving") translate([0, -HALF_WIDTH + 0.3, 0]) slab(2 * HALF_WIDTH - 0.6) along(-0.1, 0.03);
// The water drops over a little weir on the south side of the arch.
material("white-water") hull() {
  box([-ARCH[0] / 2 + 0.05, -HALF_WIDTH + 0.05, -0.02], [ARCH[0] / 2 - 0.05, -HALF_WIDTH + 0.3, 0.04]);
  box([-ARCH[0] / 2 + 0.05, -HALF_WIDTH - 0.35, -0.65], [ARCH[0] / 2 - 0.05, -HALF_WIDTH - 0.2, -0.6]);
}
