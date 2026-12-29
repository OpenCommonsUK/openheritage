// The Vennel. Lengths are in metres, and zero is 68.8 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// The steps go up along y. Each row is the distance up the lane and the height of the ground there.
LANE = [[-14.5, -2.75], [-8, -1.55], [-3.5, 0], [1.5, 0.25], [5, 1], [10, 2.6], [16, 3.5], [23, 4.7], [28, 5.8], [31.5, 6.7], [35, 7.15], [40, 8.35]];
LEFT = -1.65;
RIGHT = 1.65;
RISE = 0.16;

// One flight: steps for the first two thirds, then a landing. commons-133285062 shows them from the foot of the lane.
module flight(a, b) let (n = max(1, round((b[1] - a[1]) / RISE)), run = (b[0] - a[0]) * 0.68 / n, up = (b[1] - a[1]) / n) for (i = [0 : n - 1]) {
  box([LEFT - 0.1, a[0] + i * run, a[1] - 1.4], [RIGHT + 0.1, b[0], a[1] + (i + 1) * up + 0.1]);
  // The worn front edge of each step.
  box([LEFT - 0.1, a[0] + i * run - 0.03, a[1] + (i + 1) * up + 0.03], [RIGHT + 0.1, a[0] + i * run + 0.05, a[1] + (i + 1) * up + 0.11]);
}
material("darkened-stone") for (i = [0 : len(LANE) - 2]) flight(LANE[i], LANE[i + 1]);

// The height of the steps at a place along the lane.
function floor_at(y) = lookup(y, LANE) + 0.1;

// The rough walls on each side: from, to, how far in and out, the heights of the top at each end.
module side(from, to, inner, outer, low, high) material(WALL) hull() for (e = [[from, low], [to, high]]) box([min(inner, outer), e[0] - 0.01, floor_at(from) - 1.6], [max(inner, outer), e[0] + 0.01, e[1]]);
side(-18.5, -3.2, LEFT + 0.14, -1.9, 6.5, 7);
side(-16.4, -3, 0.62, 1.4, 6.5, 7);
side(-3, 4.6, RIGHT - 0.14, 1.9, 7, 7);
side(-3.2, 4.2, LEFT, -2.4, 5.4, 5.3);
side(4.2, 13.6, LEFT, -2.3, 5.3, 5.8);
side(22.6, 33, LEFT, -2.3, 8.7, 9.1);
side(33, 40, LEFT, -2.2, 8.9, 9.2);
// The bank on the other side is held up by a wall, with a gap below it where a way goes in under the house.
side(4.6, 17.4, RIGHT, 4.2, 7, 7.3);
side(17.4, 26, RIGHT, 4.2, 6.6, 7);
side(26, 34, RIGHT, 2.3, 7.4, 8.8);
// A coping of flat stones.
module coping(from, to, x, low, high) material("dark-stone") hull() for (e = [[from, low], [to, high]]) box([x - 0.42, e[0] - 0.01, e[1] - 0.02], [x + 0.42, e[0] + 0.01, e[1] + 0.12]);
coping(-3.2, 4.2, -2.03, 5.4, 5.3);
coping(4.2, 13.6, -1.98, 5.3, 5.8);
coping(22.6, 33, -1.98, 8.7, 9.1);
coping(33, 40, -1.93, 8.9, 9.2);
coping(4.6, 17.4, 2.05, 7, 7.3);
coping(17.4, 26, 2.05, 6.6, 7);
coping(26, 34, 1.98, 7.4, 8.8);

// A handrail runs up the middle on black posts, level over each landing, and there is a rail on each wall.
module rail(x, high, every, thick, stuff) for (i = [0 : len(LANE) - 2]) let (a = LANE[i], b = LANE[i + 1], top = a[0] + (b[0] - a[0]) * 0.68, n = ceil((top - a[0]) / every)) material(stuff) {
  bar([x, a[0] + 0.2, a[1] + high + 0.25], [x, top, b[1] + high], thick);
  for (k = [0 : n]) let (y = a[0] + 0.2 + (top - a[0] - 0.2) * k / n) bar([x, y, a[1] - 0.2 + (b[1] - a[1]) * k / n], [x, y, a[1] + high + 0.25 + (b[1] - a[1] - 0.25) * k / n], thick);
}
// Each piece slopes up with the steps, then drops to the next post.
for (i = [0 : len(LANE) - 2]) let (a = LANE[i], b = LANE[i + 1], n = max(2, round((b[0] - a[0]) / 1.7))) material("black-iron") for (k = [0 : n - 1])
  let (y = a[0] + (b[0] - a[0]) * k / n, next = a[0] + (b[0] - a[0]) * (k + 1) / n - 0.12) { bar([0, y, floor_at(y) - 0.3], [0, y, floor_at(y) + 0.9], 0.07); bar([0, y, floor_at(y) + 0.9], [0, next, floor_at(next) + 1.12], 0.06); bar([0, next, floor_at(next) + 1.12], [0, next, floor_at(next) - 0.3], 0.07); }
for (x = [LEFT + 0.12, RIGHT - 0.12]) for (i = [3 : len(LANE) - 2]) let (a = LANE[i], b = LANE[i + 1], top = a[0] + (b[0] - a[0]) * 0.68) material("lead") bar([x, a[0] + 0.2, a[1] + 1.2], [x, top, b[1] + 0.95], 0.045);

// Lamps beside the steps.
translate([1.3, 25.3, floor_at(25.3)]) material("black-iron") { cylinder(r1 = 0.09, r2 = 0.05, h = 3.8, $fn = 10); translate([0, 0, 3.75]) cylinder(r1 = 0.12, r2 = 0.24, h = 0.5, $fn = 6); translate([0, 0, 4.25]) cylinder(r1 = 0.28, r2 = 0.03, h = 0.25, $fn = 6); }
translate([1.25, 11.5, floor_at(11.5)]) material("black-iron") { cylinder(r1 = 0.09, r2 = 0.05, h = 3.8, $fn = 10); translate([0, 0, 3.75]) cylinder(r1 = 0.12, r2 = 0.24, h = 0.5, $fn = 6); translate([0, 0, 4.25]) cylinder(r1 = 0.28, r2 = 0.03, h = 0.25, $fn = 6); }
