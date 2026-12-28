use <openheritage-1.scad>

// A long weir of rough stone in two pieces, with an island between them. Water falls over it from the upper lake to the lower.
// Both lines are from OpenStreetMap, and both water levels are from the laser survey. The boulders and the steps are drawn from
// photographs, and which stones are where is a guess. Zero is the level of the lower lake.
WEIRS = [[[-3.8, -1.6], [-19.4, 5.5]], [[19.8, -2.5], [5.3, -1.2]]];  // the water falls to the right of the way between these
UPPER = 0.91;
SILL = 1.8;              // from front to back
STEPS = 4;
STEP = 0.5;              // how far each one stands out from the one above
PIECE = 0.7;             // length of each stone or stretch of water along the weir

module fall(length, seed) {
  count = floor(length / PIECE);
  uneven = rands(0, 1, count * (STEPS + 2), seed);
  material("bare-rock") box([-0.8, -0.5, -1.6], [length + 0.8, SILL - 0.6, UPPER - 0.04]);
  for (i = [0 : count - 1]) {
    dry = uneven[i] > 0.78;
    x = i * length / count;
    material(dry ? "bare-rock" : "white-water") for (k = [0 : STEPS - 1]) let (r = uneven[(k + 1) * count + i])
      box([x - 0.03, -0.45 - STEP * (k + 0.55 + 0.6 * r), -1], [x + length / count + 0.03, 0.3, UPPER * (1 - (k + 0.25 * r) / STEPS) + (dry ? 0.12 : 0.02)]);
    // Stones that stand out of the water.
    if (uneven[(STEPS + 1) * count + i] > 0.5) material("bare-rock") let (r = uneven[(STEPS + 1) * count + i])
      translate([x, -0.7 - 2.6 * (r - 0.5) * 2, 0]) rotate(r * 900) rough_stone([0.9, 0.6, 0.35 + UPPER * (1.4 - 1.3 * r)], seed + i, sunk = 0.8);
  }
  // Boulders at the ends.
  material("bare-rock") for (end = [0, 1], i = [0 : 4]) let (r = rands(0, 1, 4, seed + 100 * end + i))
    translate([end * length + (end * 2 - 1) * (0.1 + 1.1 * r[0]), -2.2 + i * 0.95, 0]) rotate(r[1] * 360) rough_stone([1.9, 1.3, 0.9 + 0.6 * r[2]], seed + 10 * i + end, sunk = 1);
}

for (i = [0, 1]) let (from = WEIRS[i][0], to = WEIRS[i][1]) stand(from, to) fall(norm(to - from), 11 + 300 * i);
