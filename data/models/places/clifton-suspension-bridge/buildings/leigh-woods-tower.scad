use <openheritage-1.scad>
// The tower on the Leigh Woods side, on its great abutment, from Jason Cartwright's model for OpenCities
// Zero is 80 m above sea level, and heights below are above sea level, as in the laser survey. x runs along the bridge towards Clifton and y across it. The zero point is the middle of the tower.
STONE = "dark-rubble";
PALE = "portland-stone";
TRIM = "warm-cream-paint";  // the cornice
RED = "worn-red-sandstone";
BAND = "brown-rubble";
CHAIN = 3.17;           // how far the chains are from the middle of the road
ROAD = 79.9;            // the height of the road at the tower (laser survey)

// One tower, with its foot at the road. Its walls lean in, and its openings run right through it
FOOT = [4.9, 7.3];      // half its size at the road, along the bridge and across it
TOP = [3.85, 5.25];     // and at the height of the cap
WALL = 22.9;            // where the cap begins to flare out
HIGH = 26;              // to the very top: 86 feet, as published and as in the laser survey
function lean(i, h) = FOOT[i] + (TOP[i] - FOOT[i]) * max(0, h) / WALL;

module ring(out, low, high) hull() {
  translate([0, 0, low]) linear_extrude(0.01) square(2 * [lean(0, low) + out, lean(1, low) + out], center = true);
  translate([0, 0, high - 0.01]) linear_extrude(0.01) square(2 * [lean(0, high) + out, lean(1, high) + out], center = true);
}
// Something flat, drawn as [across, height], that runs along the bridge or across it
module through(long) translate([-long / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(long) children();
module sideways(long) translate([0, long / 2, 0]) rotate([90, 0, 0]) linear_extrude(long) children();
module mirrored(half) polygon(concat([for (p = half) p], [for (i = [len(half) - 1 : -1 : 0]) [-half[i][0], half[i][1]]]));

LOWER = concat([[3.15, -1]], [for (a = [0 : 15 : 90]) [3.15 * cos(a), 6.6 + 1.7 * sin(a)]]);
// The tall arch is more pointed than on the Clifton tower
TALL = [for (h = [9.8 : 0.86 : 18.41]) [max(0.05, 2.45 * pow(max(0, 1 - pow((h - 9.8) / 8.6, 2)), 0.62)), h]];
module tower() {
  difference() {
    union() {
      material(STONE) hull() { ring(0, -0.6, 0); ring(0, 20.2, 20.3); }
      material(PALE) ring(0, 20.3, WALL);
    }
    material(STONE) {
      through(30) mirrored(LOWER);
      through(30) mirrored(TALL);
    }
    material(PALE) through(30) translate([-1.5, 20.9]) square([3, 1.7]);
    // The holes that the chains go through, and a wide one in each side under the cap
    material("shadow") {
      for (x = [-1, 1], y = [-CHAIN, CHAIN]) translate([x * 4, y, 21.65]) cube([1.6, 1.1, 1.75], center = true);
      for (y = [-1, 1]) translate([0, y * 5.3, 21.75]) cube([3.4, 1, 1.3], center = true);
    }
  }
  // A pale band at the balcony, one under the cap, and the cap, which flares out
  material(PALE) {
    difference() { ring(0.1, 8.9, 9.5); translate([-10, -2.6, 8]) cube([20, 5.2, 3]); }
    ring(0.12, 20.2, 20.75);
    for (x = [-1, 1]) translate([x * (lean(0, 9.8) - 0.2), 0, 10.1]) cube([0.35, 5, 0.7], center = true);
  }
  material(TRIM) for (r = [[0.08, 22.5, 23.5], [0.2, 23.5, 23.95]]) ring(r[0], r[1], r[2]);
  material(TRIM) {
    hull() { ring(0.26, 23.9, 23.95); ring(0.75, 24.8, 24.85); }
    ring(0.82, 24.85, HIGH);
  }
}

// A block whose sides may lean, from rings of [x0, x1, y0, y1, height], and a low wall on the edge of a terrace
module block(rings) for (i = [0 : len(rings) - 2]) hull() for (j = [0, 1]) let (r = rings[i + j]) translate([r[0], r[2], r[4] - j * 0.01]) cube([r[1] - r[0], r[3] - r[2], 0.01]);
module wall(points, from = -0.3, high = 1.2) for (i = [0 : len(points) - 2]) let (a = points[i], b = points[i + 1]) {
  material(BAND) hull() for (p = [a, b]) translate([p[0], p[1], ROAD + from + (high - from) / 2]) cube([0.4, 0.4, high - from], center = true);
  material(PALE) hull() for (p = [a, b]) translate([p[0], p[1], ROAD + high + 0.06]) cube([0.55, 0.55, 0.14], center = true);
}

FLAT = ROAD - 0.25;
module terrace(r) translate([r[0], r[2], FLAT - 0.1]) cube([r[1] - r[0], r[3] - r[2], 0.2]);
translate([0, 0, -80]) {
translate([0, 0, ROAD]) tower();

// The abutment, a cliff of red sandstone with a darker band at its top, and the causeway behind it (sizes from the laser survey)
material(RED) block([[-10.6, 12.5, -13.6, 13.4, 40], [-10.2, 12, -12.9, 12.7, 60], [-9.7, 11.1, -12.1, 11.9, FLAT - 2.6]]);
material(BAND) {
  block([[-10.1, 11.5, -12.5, 12.3, FLAT - 2.6], [-10.1, 11.5, -12.5, 12.3, FLAT - 1.8]]);
  block([[-9.7, 11.1, -12.1, 11.9, FLAT - 1.8], [-9.7, 11.1, -12.1, 11.9, FLAT]]);
  block([[-37, -9.5, -9.8, 9.6, 58], [-37, -9.5, -9.3, 9.1, FLAT + 0.05]]);
}
material("paving") { terrace([-9.6, 11, -12, 11.8]); terrace([-37, -9.6, -9.1, 8.9]); }
material("tarmac") translate([-37, -3, FLAT]) cube([48, 6, 0.27]);
material("paving") for (y = [-1, 1]) translate([-37, y > 0 ? 3 : -5, FLAT]) cube([32, 2, 0.4]);
for (y = [[-11.9, -9.1, -5], [11.7, 8.9, 5]]) wall([[10.9, y[2]], [10.9, y[0]], [-9.5, y[0]], [-9.5, y[1]], [-37, y[1]]]);
}
