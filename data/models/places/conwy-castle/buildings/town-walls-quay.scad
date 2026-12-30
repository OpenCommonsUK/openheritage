use <openheritage-1.scad>
// The town walls of Conwy along the quay, with the arch over the road and the wall that ran out to sea. x is east and y north, in metres from 278331.7, 377535.3 on the National Grid.
// Heights are metres above sea level, and the last line takes 10 from them. The lines are from OpenStreetMap, and the heights
// and the towers are measured from the laser survey of 2021.

STONE = "rubble";
DRESSED = "weathered-sandstone";

WALL = 1.65;   // how thick the town wall is
WALK = 1.3;    // from the walk along the wall to the top of its battlements

// The slit that archers shot through
module slit(h = 1.4, w = 0.14, deep = 0.7) material("shadow") slab(deep, 0.4) translate([-w / 2, 0]) square([w, h]);

// To cut out: a way through a length of wall, so far along it, from the height of the road
module way(along, foot, kind, w, h) translate([along, 0, foot]) material(DRESSED) slab(4, 1.5) arch(kind, w, h);

// A length of wall with its battlements, in level steps. It is drawn from the outside, so it runs from b to a.
module length_(a, b, steps, end, foot, rail = true) translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) mirror([0, 1, 0]) {
  difference() {
    material(STONE) for (i = [0 : len(steps) - 1]) {
      from = steps[i][0];
      to = i + 1 < len(steps) ? steps[i + 1][0] : end;
      box([from - 0.01, 0, foot], [to + 0.01, WALL, steps[i][1] - WALK]);
      box([from, WALL - 0.1, steps[i][1] - WALK - 0.45], [to, WALL + 0.4, steps[i][1] - WALK]);  // held out on corbels
      battlements([[from, 0], [to, 0]], 0.5, steps[i][1] - WALK - 0.05, steps[i][1] - 0.6, steps[i][1], 1.8, 0.7, cap = 0.12);
    }
    children();
    for (i = [0 : len(steps) - 1]) let (from = steps[i][0], to = i + 1 < len(steps) ? steps[i + 1][0] : end)
      translate([(from + to) / 2, 0, steps[i][1] - 4.6]) slit();
  }
  if (rail) for (i = [0 : len(steps) - 1]) let (from = steps[i][0], to = i + 1 < len(steps) ? steps[i + 1][0] : end, foot = steps[i][1] - WALK, posts = round((to - from) / 2.4))
    material("grey-paint") {
      for (z = [0.55, 1.1]) box([from, WALL + 0.28, foot + z - 0.025], [to, WALL + 0.33, foot + z + 0.025]);
      for (j = [0 : posts - 1]) let (x = from + (to - from) * j / posts) box([x, WALL + 0.28, foot - 0.05], [x + 0.05, WALL + 0.33, foot + 1.12]);
    }
}

// The curve of a tower's outside, anticlockwise, from one side of the wall round to the other
function bow(r, back, n = 20) = concat([[-back, -r]], [for (i = [0 : n]) r * [cos(-90 + i * 180 / n), sin(-90 + i * 180 / n)]], [[-back, r]]);

module turret(at, turn, r, low, high, top, thick = 1.3, closed = false) translate([at[0], at[1], 0]) rotate(turn) {
  walk = top - 1.4;
  back = 2.6;
  difference() {
    material(STONE) {
      translate([0, 0, low - 1]) linear_extrude(walk - low + 1) polygon(bow(r, back));
      hull() {
        translate([0, 0, low - 1]) linear_extrude(0.1) polygon(bow(r + 0.35, back));
        translate([0, 0, low + 2.5]) linear_extrude(0.1) polygon(bow(r, back));
      }
    }
    material(STONE) translate([0, 0, high]) linear_extrude(40) union() {
      circle(r = r - thick, $fn = 28);
      if (!closed) translate([-back - 1, thick - r]) square([back + 1, 2 * (r - thick)]);
    }
    for (a = [-50, 0, 50], z = [max(low + 2.5, high + 0.4), walk - 2.6]) rotate(a + 90) translate([0, -r, z]) slit(1.5, 0.14, 0.9);
  }
  material(STONE) battlements(bow(r, back), 0.5, walk - 0.05, walk + 0.7, top, 1.6, 0.7, cap = 0.15);
}

// Each length is walked with the outside on the left. A step in its top is [distance along, height of the battlements].
module walls() {
  length_([-185.3, 212.7], [-129.6, 230.6], [[3.6, 15.6], [12.7, 14.6], [21.9, 13.5], [31, 12.8], [40.2, 12], [49.3, 11.2]], 58.5, 1, rail = false) {
    way(12.6, 5.3, "segmental", 4.2, 3.4);
  }
  length_([-186.6, 212.7], [-151.2, 171.9], [[3.6, 14.8], [13, 13.4], [22.3, 12.9], [31.7, 12.6], [41, 12]], 50.4, 3.8, rail = false);
  length_([-151.7, 171.6], [-116.2, 131.8], [[3.6, 11], [12.8, 11.3], [22, 11.2], [31.2, 11.2], [40.4, 13.1]], 49.6, 3.8, rail = false);
  length_([-106.9, 122.7], [-72.5, 82.7], [[3.6, 16.4], [12.7, 12.3], [21.8, 10.3], [30.9, 10.5], [40, 10.4]], 49.1, 4.3, rail = false);
  length_([-72.5, 82.8], [-37, 41.9], [[3.6, 12.4], [13, 11.2], [22.4, 11.7], [31.8, 12.4], [41.2, 12.4]], 50.6, 4.3, rail = false);
  length_([-36.9, 42], [0.6, 0.5], [[3.6, 12.3], [13.1, 13.3], [22.7, 13.4], [32.2, 18.5], [41.8, 15.1]], 51.3, 4.4, rail = false);
  length_([0.7, 0.8], [32.5, -34.5], [[4.6, 15.2], [14.1, 14.5], [23.5, 16.4], [33, 12.4]], 42.5, 7, rail = false) {
    way(7.5, 9.2, "pointed", 1.6, 2.6);
    way(35.9, 10.8, "segmental", 2.6, 2.8);
  }
}

// The towers are open at the back, so that nobody who took one could hide in it. Each is its middle, the way it looks out,
// its radius, the ground outside and inside, and the top of its battlements.
module towers() {
  turret([-149.9, 173.1], 42, 3.9, 4.9, 7.8, 15.6);
  turret([-71.7, 83.5], 41, 3.9, 5.4, 13.6, 14.8);
  turret([-36.2, 42.6], 41, 3.9, 5.3, 13.8, 16);
  turret([0, 0], 45, 4.9, 7.5, 17.6, 19);
  turret([35.8, -30.6], 49, 4.9, 10.5, 16.5, 21.5);
}

translate([0, 0, -10]) {
  walls();
  towers();
}
