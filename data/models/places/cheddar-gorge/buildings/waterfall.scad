// The double waterfall below Daghole Pond, where the Cheddar Yeo falls over two curved weirs.
// Lengths are in metres, x is east, and zero is the top of the water in the pond, at the corner where the weirs meet.

use <openheritage-1.scad>

BASIN = -1.1;   // laser survey: the pond is at 19.65 m above the sea, the basin at about 18.6 and the pool at 17.9
POOL = -1.75;
// OpenStreetMap's lines of the weirs, with the fall on the right on the way along them
UPPER = [[-15.6, 11.3], [-9.1, 8.6], [-3.5, 6.6], [-0.5, 2.2], [0, 0]];
LOWER = [[-11.6, -5.6], [-5.3, -2.8], [0, 0]];
SIDE = [[0, 0], [0.8, -1.6], [1.7, -3.3]];
WALL = [[-15.6, 11.3], [-12.4, 7.2], [-10.2, 4], [-9.2, 1.1], [-9.5, -2.7], [-11.6, -5.6]];

// a sheet of water that curves over the edge of a weir and falls to `low`, with foam at its foot
module fall(path, high, low) for (k = [0 : len(path) - 2]) {
  long = norm(path[k + 1] - path[k]);
  curve = [[0.35, high + 0.03], [0.05, high + 0.02], [-0.12, high - 0.06], [-0.24, high - 0.3], [-0.34, low - 0.1]];
  stand(path[k], path[k + 1]) {
    material("white-water") translate([-0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(long + 0.1)
      polygon(concat(curve, [[0.35, low - 0.1]]));
    material("white-water") translate([-0.05, -0.95, low - 0.2]) cube([long + 0.1, 0.75, 0.24]);
    material("weathered-concrete") translate([-0.1, 0.3, low - 1]) cube([long + 0.2, 0.35, high - low + 0.9]);
  }
}
fall(UPPER, 0, BASIN);
fall(LOWER, BASIN + 0.05, POOL);
fall(SIDE, 0, POOL);

// the rough stone wall round the basin, and its white railing
for (k = [0 : len(WALL) - 2]) stand(WALL[k + 1], WALL[k]) material("rubble")
  translate([-0.15, -0.25, POOL - 1]) cube([norm(WALL[k + 1] - WALL[k]) + 0.3, 0.45, 0.65 - POOL]);
railings([for (p = WALL) [p[0], p[1], -0.35]], 0.9, "white-paint", gap = 0.3, post = 3, heads = "balls");
