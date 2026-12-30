use <openheritage-1.scad>

// The two parterres of the upper garden. Zero is u -65 on the axis. Places and sizes are by eye. The pattern is
// that of the one in commons-127816552, simplified. No photograph shows the other, so it is taken to be the same.

SIDE = 18;
TALL = 0.4;             // the box
CENTRES = [-47, 47];
// box: dark sides with the lighter clipped top
module box_hedge(height) {
  material("hedge") translate([0, 0, -0.3]) linear_extrude(height + 0.24) children();
  material("clipped-top") translate([0, 0, height - 0.06]) linear_extrude(0.06) children();
}

WIDE = 0.35;
function curve(p, a, b, c, d, t) = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
function smooth(p, steps = 5) = [for (i = [0 : len(p) - 2], s = [0 : steps - 1])
  curve(p, p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)], s / steps), p[len(p) - 1]];
module line(p) for (i = [0 : len(p) - 2]) hull() {
  translate(p[i]) circle(d = WIDE, $fn = 8);
  translate(p[i + 1]) circle(d = WIDE, $fn = 8);
}
// One corner. x and y run from the middle of the parterre to its sides
module corner() {
  line([[8.8, 1.3], [8.8, 8.8], [1.3, 8.8]]);                       // the straight outside
  line(smooth([[8.8, 1.3], [6.6, 2.9], [4.5, 4.5], [2.9, 6.6], [1.3, 8.8]]));  // the side towards the middle
  line(smooth([[8.1, 3.1], [6.9, 4.4], [6.5, 5.6], [6.7, 6.7], [5.6, 6.5], [4.4, 6.9], [3.1, 8.1]]));  // two wavy lines side by side
  line(smooth([[8.2, 4.1], [7.5, 5.0], [7.2, 6.0], [7.3, 7.3], [6.0, 7.2], [5.0, 7.5], [4.1, 8.2]]));
  line(smooth([[8.5, 8.5], [8.5, 7.6], [7.7, 7.3], [7.3, 7.7], [7.6, 8.5], [8.5, 8.5]]));  // the loop in the corner
}
module pattern() for (a = [0 : 90 : 270]) rotate(a) {
  corner();
  // a bed on each side of the little tree, straight towards the outside and curved towards the middle
  line(smooth([[4.6, -2.3], [3.7, -1.6], [3.3, 0], [3.7, 1.6], [4.6, 2.3]]));
  line([[4.6, -2.3], [4.9, 0], [4.6, 2.3]]);
}

for (v = CENTRES) translate([0, v, 0]) {
  box_hedge(TALL) pattern();
  // the small clipped tree in the middle
  material("bark") translate([0, 0, -0.3]) cylinder(r = 0.1, h = 0.7, $fn = 8);
  material("hedge") translate([0, 0, 0.3]) turned([[0.3, 0], [0.6, 0.35], [0.45, 1.0], [0.05, 1.7]], 10);
}
