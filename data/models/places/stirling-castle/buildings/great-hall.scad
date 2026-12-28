use <openheritage-1.scad>
// x runs across the hall, towards the east side, and y along it, towards the north. Heights are above 98 m.

// A parapet between two points, with its outside on the right: solid up to `low`, then merlons up to `top`.
module battlement(from, to, thick, base, low, top, merlon = 1.25, gap = 0.75) {
  long = norm(to - from);
  count = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / count;
  stand(from, to) slab(thick) {
    translate([0, base]) square([long, low - base]);
    for (i = [0 : count]) translate([i * step, low - 0.01]) square([merlon, top - low]);
  }
}

// A stack on a wall head.
module stack(from, to, top) {
  box([from[0], from[1], 12], [to[0], to[1], top]);
  box([from[0] - 0.12, from[1] - 0.12, top - 0.45], [to[0] + 0.12, to[1] + 0.12, top - 0.2]);
}

W = -3.7;
E = 11.4;
S = -24.9;
N = 18.9;

material("render") {
  box([W, S, -2], [E, N, 13]);
  // The gables, a step above the slates.
  for (y = [[S + 0.9, S + 1.9], [13.6, 14.6]]) stand([W, y[0]], [E, y[0]]) slab(y[1] - y[0])
    polygon(concat([[1, 13]], [for (i = [0 : 7]) each [[1 + i * 0.82, 14.4 + i * 1.0], [1 + (i + 1) * 0.82, 14.4 + i * 1.0]]],
      [for (i = [7 : -1 : 0]) each [[14.1 - (i + 1) * 0.82, 14.4 + i * 1.0], [14.1 - i * 0.82, 14.4 + i * 1.0]]], [[14.1, 13]]));
  // The cap-houses over the stairs, at the north end and on the east side.
  box([0, 14.2, 12], [6.9, 17.9, 21]);
  box([7.8, 5.5, 12], [E + 0.3, 11, 21]);
  stack([W + 0.1, 1.5], [W + 1.4, 4.1], 21.9);
  stack([W + 0.1, -11.2], [W + 1.4, -9.2], 21.9);
  stack([9.2, -8.7], [10.7, -6.7], 21.9);
  // The two bay windows beside the dais.
  box([-6.3, -21, -2], [W + 0.1, -13.7, 13]);
  box([E - 0.1, -21, -2], [13.3, -13.7, 13]);
}
material("slate") translate([0, 13.7, 0]) rotate([90, 0, 0]) linear_extrude(13.7 - S - 1.8)
  polygon([[W + 1.1, 12.9], [W + 1.1, 13.4], [3.85, 20.5], [E - 1.1, 13.4], [E - 1.1, 12.9]]);
material("render") {
  o = 0.3;
  battlement([W - o, N + o], [W - o, -13.7], 0.45, 12.7, 13.9, 14.8);
  battlement([W - o, -21], [W - o, S - o], 0.45, 12.7, 13.9, 14.8);
  battlement([W - o, S - o], [E + o, S - o], 0.45, 12.7, 13.9, 14.8);
  battlement([E + o, S - o], [E + o, -21], 0.45, 12.7, 13.9, 14.8);
  battlement([E + o, -13.7], [E + o, N + o], 0.45, 12.7, 13.9, 14.8);
  battlement([E + o, N + o], [W - o, N + o], 0.45, 12.7, 13.9, 14.8);
  battlement([-6.6, -13.4], [-6.6, -21.3], 0.45, 12.7, 13.9, 14.8);
  battlement([-6.6, -21.3], [W, -21.3], 0.45, 12.7, 13.9, 14.8);
  battlement([W, -13.4], [-6.6, -13.4], 0.45, 12.7, 13.9, 14.8);
  battlement([13.6, -21.3], [13.6, -13.4], 0.45, 12.7, 13.9, 14.8);
  battlement([E, -21.3], [13.6, -21.3], 0.45, 12.7, 13.9, 14.8);
  battlement([13.6, -13.4], [E, -13.4], 0.45, 12.7, 13.9, 14.8);
  for (c = [[[0, 14.2], [6.9, 17.9]], [[7.8, 5.5], [E + 0.3, 11]]]) {
    a = c[0];
    b = c[1];
    battlement(a, [b[0], a[1]], 0.35, 20.9, 21.5, 22, 0.8, 0.5);
    battlement([b[0], a[1]], b, 0.35, 20.9, 21.5, 22, 0.8, 0.5);
    battlement(b, [a[0], b[1]], 0.35, 20.9, 21.5, 22, 0.8, 0.5);
    battlement([a[0], b[1]], a, 0.35, 20.9, 21.5, 22, 0.8, 0.5);
  }
}
