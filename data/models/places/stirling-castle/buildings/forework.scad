use <openheritage-1.scad>
// x runs along the front of the gatehouse, towards the east, and y inwards, towards the Outer Close. Heights are above 97 m.
// The ground in front is at about -0.8 at the gate, and falls to -5.5 at the east end.

// A parapet between two points, with its outside on the right: solid up to `low`, then merlons up to `top`.
module battlement(from, to, thick, base, low, top, merlon = 1.0, gap = 0.6) {
  long = norm(to - from);
  count = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / count;
  stand(from, to) slab(thick) {
    translate([0, base]) square([long, low - base]);
    for (i = [0 : count]) translate([i * step, low - 0.01]) square([merlon, top - low]);
  }
}
module round_tower(at, r) translate([at[0], at[1], 0]) {
  cylinder(r = r, h = 12, center = true, $fn = 40);
  translate([0, 0, 5.2]) cylinder(r1 = r, r2 = r + 0.3, h = 0.4, $fn = 40);
  translate([0, 0, 5.6]) difference() {
    cylinder(r = r + 0.3, h = 2.1, $fn = 40);
    translate([0, 0, 0.7]) cylinder(r = r - 0.15, h = 3, $fn = 40);
    for (a = [0 : 36 : 359]) rotate(a) box([0, -0.28, 1.4], [r + 1, 0.28, 3]);
  }
}

TOWERS = [[-6.9, -1.2], [6.6, -1.6]];
material("weathered-stone") {
  // The gatehouse: a block between two drum towers, with the way through under it.
  difference() {
    union() {
      box([-5.6, 0.1, -3], [6.5, 7.6, 6.3]);
      for (t = TOWERS) round_tower(t, 3);
    }
    stand([0, 0], [1, 0]) translate([0, 8, 0]) slab(1, 9) translate([0.3, -0.9]) arch("round", 3.2, 4.4);
    for (x = [-3, 3.5]) stand([0, 0], [1, 0]) slab(9, 1) translate([x, -0.9]) arch("round", 1.2, 2.5);
  }
  battlement([-5, -0.1], [5, -0.1], 0.5, 5.3, 7, 7.7);
  battlement([6.7, 7.8], [-5.8, 7.8], 0.4, 5.6, 7, 7.7);
  // The curtain wall between the gatehouse and the Prince's Tower, which has a walk along its western half.
  stand([-39.4, 8.9], [-18.5, 7.9]) slab(3.6) translate([0, -4.5]) square([21, 10.7]);
  battlement([-39.4, 8.9], [-18.5, 7.9], 0.6, 5, 7.9, 8.7, 1.3, 0.7);
  battlement([-18.5, 7.9], [-5.4, 7.2], 1, -4, 6, 6.7, 1.3, 0.7);
  // What is left of the round tower between them
  translate([-15.6, 8, -4]) cylinder(r = 4.2, h = 4.4, $fn = 32);
}
