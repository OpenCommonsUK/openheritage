use <openheritage-1.scad>

// The Frog Stone, Salcombe Hill.
//
// Metres. x runs along the stone, with its high blunt back at -x and its low nose at +x. Zero is the ground below it.
// Its shape is from two photographs, and its size is judged from the bench beside it.

ALONG = 48;    // slices along the stone
ROUND = 36;    // points over the top of each slice
BENCH = [3.7, 2.6, -1];   // the ground there is a metre lower than under the stone
START = -1.28;
END = 1.27;

// How it changes along x: half its width, and the height of its top
function smooth(x, table, r = 0.05) = (lookup(x - r, table) + 2 * lookup(x, table) + lookup(x + r, table)) / 4;
function wide(x) = smooth(x, [[START, 0.3], [-1.22, 0.42], [-0.95, 0.6], [-0.5, 0.72], [0, 0.76], [0.5, 0.7], [0.9, 0.58], [1.15, 0.42], [END, 0.2]]);
function high(x) = smooth(x, [[START, 0.72], [-1.2, 0.9], [-0.95, 1.02], [-0.58, 1.18], [-0.22, 1.2], [0.02, 1.16], [0.41, 1.08], [0.75, 1.03], [1, 0.87], [1.19, 0.66], [END, 0.45]]);

// The beds in the rock slope along it, and stand out as long smooth ridges
function ridge(x, a) = 0.045 * sin(a * 6 + x * 75) + 0.025 * sin(a * 13 + x * 110 + 40) + 0.012 * sin(a * 23 - x * 60);
// Both ends lean out over their feet, the back most of all
function foot(x) = x < 0 ? 0.3 * pow(-x / 1.28, 3) : -0.15 * pow(x / 1.27, 3);
function spot(i, k) = let (
    x = START + (END - START) * i / ALONG,
    a = 180 * k / ROUND,
    out = 1 + ridge(x, a),
    lift = pow(sin(a), 0.7),
    ground = k == 0 || k == ROUND
  ) [x + (1 - min(1, lift * 1.4)) * foot(x), -cos(a) * wide(x) * out * (0.8 + 0.2 * min(1, lift * 2.2)), ground ? -0.35 : high(x) * lift * out];

module boulder() {
  row = ROUND + 1;
  points = [for (i = [0 : ALONG], k = [0 : ROUND]) spot(i, k)];
  polyhedron(points, concat(
    [for (i = [0 : ALONG - 1], k = [0 : ROUND - 1]) each [
      [i * row + k, i * row + k + 1, (i + 1) * row + k], [i * row + k + 1, (i + 1) * row + k + 1, (i + 1) * row + k]]],
    [for (i = [0 : ALONG - 1]) each [
      [i * row, (i + 1) * row, i * row + ROUND], [(i + 1) * row, (i + 1) * row + ROUND, i * row + ROUND]]],
    [[for (k = [ROUND : -1 : 0]) k], [for (k = [0 : ROUND]) ALONG * row + k]]
  ), convexity = 4);
}

material("dark-sandstone") boulder();

// The bench beside it, a plank on two legs. How far away it stands is judged from the photograph
translate(BENCH) rotate(-20) material("timber") {
  box([-1.2, -0.15, 0.5], [1.2, 0.15, 0.56]);
  for (x = [-0.95, 0.95]) box([x - 0.035, -0.1, -0.5], [x + 0.035, 0.1, 0.5]);
}
