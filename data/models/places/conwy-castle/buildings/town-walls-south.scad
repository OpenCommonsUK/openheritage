use <openheritage-1.scad>
// The town walls of Conwy from the castle, past the Mill Gate and up the hill to the Upper Gate. x is east and y north, in metres from 278194.7, 377440.8 on the National Grid.
// Heights are metres above sea level, and the last line takes 16 from them. The lines are from OpenStreetMap, and the heights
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

// Twelve latrines in a row, held out from the wall on corbels. The photographs show how many there are and what they look like.
module latrines(a, b, high, low) translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) mirror([0, 1, 0])
  for (i = [0 : 11]) let (x = 4.6 + i * 3, top = high + (low - high) * i / 11) {
    material(STONE) difference() {
      box([x, -0.75, top - 2.5], [x + 1.4, 0.1, top + 0.15]);
      box([x + 0.35, -0.55, top - 3], [x + 1.05, 0, top - 1.9]);
    }
    material("shadow") box([x + 0.35, -0.55, top - 1.95], [x + 1.05, 0, top - 1.9]);
    material(DRESSED) for (s = [0, 1.1]) for (k = [0, 1]) box([x + s, -0.65 + k * 0.3, top - 2.75 - k * 0.25], [x + s + 0.3, 0.1, top - 2.5 - k * 0.25]);
  }

// Each length is walked with the outside on the left. A step in its top is [distance along, height of the battlements].
module walls() {
  length_([136.6, 3.5], [92.3, -13.6], [[4, 22.7], [14, 21.6], [23.9, 22.5], [33.9, 22.7]], 43.9, 8.2) {
    way(19.1, 9.5, "round", 6, 4.9);
  }
  length_([92.1, -11], [46.6, -5], [[3.6, 22.8], [13.3, 22.4], [23, 22.2], [32.7, 22]], 42.4, 12.2);
  length_([46.6, -4.6], [0.1, 0.7], [[3.6, 22.2], [13.5, 22], [23.4, 21.9], [33.3, 22.5]], 43.2, 11.3);
  length_([0.2, 1], [-42.4, 7.7], [[3.6, 21.7], [12.6, 21.3], [21.5, 21.3], [30.5, 21.3]], 39.5, 11.6);
  length_([-46.9, -1.3], [-92.6, -0.2], [[3.6, 22.5], [13.2, 20.3], [22.9, 20.3], [32.5, 21.2]], 42.1, 9.5);
  latrines([-46.9, -1.3], [-92.6, -0.2], 22.5, 21.2);
  length_([-92.6, -0.1], [-139.2, -0.3], [[3.6, 20.9], [13.5, 22.4], [23.3, 21.4], [33.2, 21]], 43, 9.8) {
    way(25.7, 10.9, "segmental", 12, 6.2);
  }
  length_([-139.2, -0.3], [-179.5, -15.9], [[3.6, 19.6], [12.4, 19.5], [21.3, 19.3], [30.1, 19.4]], 38.9, 6.7) {
    way(10.1, 10.9, "round", 3, 3.4);
  }
  length_([-180.4, -12.4], [-219.8, -24.8], [[4.2, 20.5], [12.6, 20], [20.9, 19.9], [29.3, 19.8]], 37.7, 7.2);
  length_([-218.8, -25.1], [-253.3, 3.1], [[3.6, 23.1], [12.9, 24.7], [22.3, 26.6], [31.6, 28.3]], 40.9, 10.5);
  length_([-253.1, 3.3], [-285.7, 29.7], [[3.6, 31.1], [12.3, 32.5], [21, 33.9], [29.7, 35.7]], 38.3, 20.5) {
    way(35.7, 26.9, "round", 1.8, 2.7);
  }
}

// The towers are open at the back, so that nobody who took one could hide in it. Each is its middle, the way it looks out,
// its radius, the ground outside and inside, and the top of its battlements.
module towers() {
  turret([91.9, -12.6], -84, 3.9, 12.3, 18.6, 28.3);
  turret([46.5, -5.5], -98, 3.9, 12.7, 17.9, 24.6);
  turret([0, 0], -100, 3.9, 11.5, 16.2, 24.2);
  turret([-92.6, -0.2], -90, 3.9, 10.8, 14.3, 23);
  turret([-139.2, -0.4], -80, 3.9, 10.9, 16.4, 21.6);
  turret([-179.6, -15.5], -72, 4.5, 6.9, 15.6, 23);
  turret([-219.5, -26], -102, 3.9, 9.7, 19.7, 26.5);
  turret([-253.9, 2.3], -130, 3.9, 20.4, 27.5, 34);
}

translate([0, 0, -16]) {
  walls();
  towers();
}
