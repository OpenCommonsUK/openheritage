use <openheritage-1.scad>

// The weir at the end of the lake: a long slope of stone that the river runs down, between two walls, with a wooden bridge above.
// The slope, the distance across, the bridge's height and both water levels are from the laser survey. The walls and
// fences are drawn from a photograph. Zero is the level of the river below, and the water runs towards minus y.
HALF_WIDTH = 7.9;        // to the outside of each wall
SLOPE = [[-3, 4], [-0.5, 3.98], [2, 3.7], [5, 3.2], [8, 2.25], [11, 1.25], [14, 0.25], [15.5, -0.1]];  // [how far down, height] of the water
WALL_TOPS = [[-3, 6.5], [2, 6.5], [5, 5.4], [8, 4.4], [11, 3.6], [14, 2.2], [16, 1.9]];
WALLS = [1.6, 2.7];      // on the right bank and the left. They are drawn thick, because the banks on the map are less steep than
                         // the real ones and would come through thinner walls
BRIDGE = [2.32, 6.5];    // width, from OpenStreetMap, and the height of its deck
RAIL = 1.05;

function ends(line) = [for (p = line) [-p[0], p[1]]];
module along_the_water(line, wide, low) rotate([90, 0, 90]) linear_extrude(wide, center = true)
  polygon(concat(ends(line), [[-line[len(line) - 1][0], low], [-line[0][0], low]]));
function at(line, d, i = 1) = d <= line[i][0] || i == len(line) - 1
  ? line[i - 1][1] + (line[i][1] - line[i - 1][1]) * (d - line[i - 1][0]) / (line[i][0] - line[i - 1][0]) : at(line, d, i + 1);

// The stone under the water, and the white water in small uneven steps.
material("weathered-stone") along_the_water([for (p = SLOPE) [p[0], p[1] - 0.12]], 2 * HALF_WIDTH - 0.4, -1.5);
material("white-water") for (row = [0 : 31], i = [0 : 7]) let (d = -0.6 + row * 0.52, wide = (2 * HALF_WIDTH - 1) / 8, r = rands(0, 1, 1, row * 8 + i)[0])
  box([-HALF_WIDTH + 0.5 + i * wide - 0.02, -d - 0.62 - 0.2 * r, at(SLOPE, d) - 0.7], [-HALF_WIDTH + 0.5 + (i + 1) * wide + 0.02, -d, at(SLOPE, d) + 0.07 * r]);
for (side = [-1, 1]) let (thick = WALLS[(side + 1) / 2]) {
  material("weathered-stone") translate([side * (HALF_WIDTH - thick / 2), 0, 0]) along_the_water(WALL_TOPS, thick, -1.5);
  material("ashlar") translate([side * (HALF_WIDTH - thick / 2), 0, 0]) difference() {
    along_the_water([for (p = WALL_TOPS) [p[0], p[1] + 0.12]], thick + 0.14, 0);
    along_the_water([for (p = concat([[-4, 6.5]], WALL_TOPS, [[17, 1.9]])) [p[0], p[1] - 0.02]], thick + 1, -2);
  }
  // The fence that follows each wall down.
  material("timber") translate([side * (HALF_WIDTH - 0.2), 0, 0]) {
    for (d = [1.6 : 2.4 : 16]) box([-0.07, -d - 0.07, at(WALL_TOPS, d) - 1.5], [0.07, -d + 0.07, at(WALL_TOPS, d) + RAIL]);
    for (d = [1.6 : 2.4 : 13.7], high = [0.4, 0.72, RAIL - 0.02])
      bar([0, -d, at(WALL_TOPS, d) + high], [0, -d - 2.4, at(WALL_TOPS, d + 2.4) + high], 0.1);
  }
}
// The bridge.
material("timber") {
  box([-HALF_WIDTH, -BRIDGE[0] / 2, BRIDGE[1] - 0.12], [HALF_WIDTH, BRIDGE[0] / 2, BRIDGE[1]]);
  for (y = [-0.8, 0.8]) box([-HALF_WIDTH + 0.5, y - 0.12, BRIDGE[1] - 0.45], [HALF_WIDTH - 0.5, y + 0.12, BRIDGE[1] - 0.1]);
  for (side = [-1, 1]) {
    for (i = [0 : 7]) translate([-HALF_WIDTH + i * 2 * HALF_WIDTH / 7, side * BRIDGE[0] / 2, 0]) box([-0.06, -0.06, BRIDGE[1] - 0.4], [0.06, 0.06, BRIDGE[1] + RAIL]);
    for (high = [0.4, 0.72, RAIL - 0.02]) bar([-HALF_WIDTH, side * BRIDGE[0] / 2, BRIDGE[1] + high], [HALF_WIDTH, side * BRIDGE[0] / 2, BRIDGE[1] + high], 0.1);
  }
}
