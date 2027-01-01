use <openheritage-1.scad>

// The hedges, the standing stone, the posts and the seat of the memorial garden. Zero is the middle of the rings.

INNER = 8.5;  // the middle of each clipped hedge, from the laser survey
OUTER = 11.4;
POSTS = 6.3;

function ring(r, from, to, n) = [for (i = [0 : n]) let (a = from + (to - from) * i / n) [r * cos(a), r * sin(a)]];

hedge(ring(INNER, 96, 236, 14), 0.7, 0.9);
hedge(ring(OUTER, 100, 205, 12), 0.8, 1.0);

// The standing stone, dark and cut at a slope
translate([-0.4, 0.3, 0]) rotate(35) material("dark-slate") rotate([90, 0, 0]) translate([0, 0, -0.07]) linear_extrude(0.14)
  polygon([[-0.22, -0.4], [0.24, -0.4], [0.2, 1.75], [-0.12, 1.35]]);

// Short posts with a rope between them, along the north-east side of the gravel
at = ring(POSTS, 5, 100, 11);
for (p = at) translate([p[0], p[1], 0]) material("red-brown-clay-tile") {
  box([-0.05, -0.05, -0.3], [0.05, 0.05, 0.62]);
  box([-0.13, -0.06, 0.62], [0.13, 0.06, 0.66]);
}
material("larch-boards") for (i = [0 : len(at) - 2]) let (a = at[i], b = at[i + 1], m = (a + b) / 2) {
  bar([a[0], a[1], 0.55], [m[0], m[1], 0.38], 0.025);
  bar([m[0], m[1], 0.38], [b[0], b[1], 0.55], 0.025);
}

// A seat of heavy timber on the south side
rotate(-75) translate([5.6, 0, 0]) material("silvered-timber") {
  box([-0.2, -0.9, 0.36], [0.2, 0.9, 0.46]);
  for (y = [-0.6, 0.6]) box([-0.16, y - 0.12, -0.3], [0.16, y + 0.12, 0.36]);
}
