// Little Castle House. Lengths are in metres, and zero is the ground at the point in the building file. The shape and the
// heights are from the laser survey, and the windows are from photographs of the tower that show it behind.

use <openheritage-1.scad>

WALL = [[17.69, -0.1], [19.76, 0.34], [20.47, 19.0]];  // the wall from its corner to the museum, from OpenStreetMap

house([4.4, 0], [16, 8], 6.2, 9.4, walls = "white-render", roof = "slate", along = "x", hip = 4.0, base = -0.8);
house([4.4, 0], [11, 8], 6.2, 9.4, walls = "white-render", roof = "slate", along = "x", base = -0.8);
house([1, 1.6], [4.8, 8], 5.7, 7.0, walls = "white-render", roof = "slate", along = "x", base = -0.8);
translate([5.2, 4.6, 5.73]) chimney([0.9, 1.4], 4.75, stone = "white-render");
stand([0, 0], [16, 0]) {
  for (w = [[6.2, 3.9, 0.9, 1.2], [9, 1.0, 1, 1.1], [9, 3.8, 0.9, 1.1], [12.6, 3.5, 0.6, 0.7], [13.9, 3.2, 1.1, 1.2], [13.6, 5.1, 0.9, 0.8]])
    translate([w[0], 0, w[1]]) casement_window(w[2], w[3], lights = 2, panes = [1, 1], sill = "render");
}
for (i = [0, 1]) material("old-red-brick") ruined_wall(WALL[i], WALL[i + 1], 0.35, [[0, 2.35], [30, 2.35]], base = -0.6);
