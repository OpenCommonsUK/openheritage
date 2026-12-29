use <openheritage-1.scad>

// The stone beside the Salcombe Regis Thorn, in its small walled garden at a crossroads.
//
// Metres. The road is at -y. Zero is the ground in the middle. The sizes are judged from a photograph.

LONG = 7.2;
DEEP = 3.4;
LOW = 0.7;        // the wall beside the road
BACK = 0.95;      // the wall behind

// A rough wall with stones standing on end along the top
module wall(from, to, high) stand(from, to) material("dark-rubble") {
  long = norm(to - from);
  uneven = rands(0, 1, 200, long * 7 + high);
  box([0, 0, -0.6], [long, 0.35, high]);
  for (i = [0 : floor((long - 0.2) / 0.24)]) let (wide = 0.16 + 0.2 * uneven[4 * i], tall = 0.1 + 0.26 * uneven[4 * i + 1])
    translate([0.14 + i * 0.24 + 0.08 * uneven[4 * i + 2], 0.17, high - 0.03]) rotate([0, 24 * uneven[4 * i + 3] - 12, 40 * uneven[4 * i + 2] - 20])
      rough_stone([wide, 0.3, tall], 11 * i + round(long * 10), taper = 0.45, sunk = 0.08);
}

wall([-LONG / 2, -DEEP / 2], [LONG / 2, -DEEP / 2], LOW);
wall([LONG / 2, -DEEP / 2], [LONG / 2 - 0.6, DEEP / 2], LOW + 0.1);
wall([-LONG / 2 + 0.6, DEEP / 2], [-LONG / 2, -DEEP / 2], LOW + 0.1);
wall([-LONG / 2 + 0.6, DEEP / 2 - 0.35], [LONG / 2 - 0.6, DEEP / 2 - 0.35], BACK);
material("grass") linear_extrude(0.12) polygon([[-LONG / 2 + 0.3, -DEEP / 2 + 0.2], [LONG / 2 - 0.3, -DEEP / 2 + 0.2], [LONG / 2 - 0.8, DEEP / 2 - 0.2], [-LONG / 2 + 0.8, DEEP / 2 - 0.2]]);

// The stone, with a low pointed top and lines of lettering
translate([0.55, 0.45, 0]) {
  material("carved-stone") rotate([90, 0, 0]) linear_extrude(0.16) polygon([[-0.6, -0.3], [0.6, -0.3], [0.6, 1.4], [0, 1.62], [-0.6, 1.4]]);
  material("shadow") for (k = [0 : 8]) box([-0.45 + 0.05 * (k % 2), -0.165, 0.42 + k * 0.105], [0.45 - 0.05 * (k % 3), -0.15, 0.435 + k * 0.105]);
}
