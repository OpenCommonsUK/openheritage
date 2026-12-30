// Wellhouse Tower. Lengths are in metres, and zero is 49 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// The ruin of a small tower at the foot of the rock, and the walls that climb from it.
part("tower") {
  // Its corners point along x and y. The south-east side is low, where the rock comes up against it.
  material(WALL) translate([-0.9, 0.4, 0]) rotate(38) {
    ruined_wall([-2, -2], [2.2, -2], 1.1, [[0.0, 7.2], [1.1, 7.6], [2.1, 7.2], [3.2, 7.8], [4.2, 8.4]], base = -1.5);
    ruined_wall([2, -2.2], [2, 2.2], 1.1, [[0.0, 8.2], [1.2, 8.6], [2.5, 8.8], [3.4, 8.6], [4.4, 8.2]], base = -1.5);
    ruined_wall([2.2, 2], [-2.2, 2], 1.1, [[0.0, 8.3], [1.2, 8.5], [2.5, 8.2], [3.4, 8], [4.4, 7.8]], base = -1.5);
    ruined_wall([-2, 2.2], [-2, -2.2], 1.1, [[0.0, 7.9], [1.2, 8.1], [2.5, 7.8], [3.4, 7.2], [4.4, 7]], base = -1.5);
    box([-1.6, -1.6, -1.5], [1.6, 1.6, 7.6]);
  }
}
part("walls") material(WALL) {
  ruined_wall([-0.9, -2.8], [-0.4, -4.5], 1, [[0.0, 7.4], [0.9, 8.4], [1.8, 10]], base = 2);
  ruined_wall([0, -4], [0.3, -8], 1.5, [[0.0, 9.6], [1.3, 10.6], [2.5, 10.8], [4, 10]], base = 2);
  ruined_wall([-1.6, -7.2], [-8, -7.9], 1.2, [[0.0, 9.6], [1.5, 10.6], [3.0, 10.9], [4.6, 10.8], [6.4, 10.5]], base = 2);
}
