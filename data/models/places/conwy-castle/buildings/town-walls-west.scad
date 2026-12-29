use <openheritage-1.scad>
// The town walls of Conwy from the Upper Gate over the top of the hill and down to the shore. x is east and y north, in metres from 277998.9, 377632.1 on the National Grid.
// Heights are metres above sea level, and the last line takes 25 from them. The lines are from OpenStreetMap, and the heights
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

// The tower at the top of the hill is a whole circle
module round_one(at, turn, r, low, high, top, thick = 1.5) translate([at[0], at[1], 0]) rotate(turn) {
  walk = top - 1.4;
  line = [for (i = [0 : 35]) r * [cos(i * 10), sin(i * 10)]];
  difference() {
    material(STONE) {
      translate([0, 0, low - 1]) linear_extrude(walk - low + 1) polygon(line);
      battlements(line, 0.5, walk - 0.05, walk + 0.7, top, 1.6, 0.7, closed = true, cap = 0.15);
    }
    material(STONE) translate([0, 0, high]) cylinder(r = r - thick, h = 40, $fn = 28);
    for (a = [-60 : 40 : 60], z = [high + 1, walk - 3]) rotate(a + 90) translate([0, -r, z]) slit(1.5, 0.14, 0.9);
    rotate(-90) translate([0, -r, high]) material(DRESSED) slab(3, 0.5) arch("pointed", 1.2, 2.2);
  }
}

// Each length is walked with the outside on the left. A step in its top is [distance along, height of the battlements].
module walls() {
  length_([-98.4, -155.4], [-136.8, -137], [[3.6, 42.6], [12.2, 43.8], [20.8, 45.9], [29.4, 47.9]], 38, 31.3);
  length_([-134.5, -140.4], [-99, -105.9], [[4.6, 46.4], [12.8, 47.8], [21.1, 45.7], [29.3, 40.5], [37.5, 38.1]], 45.8, 29);
  length_([-99.5, -105.3], [-66.1, -70.4], [[3.6, 36.4], [11.8, 34.7], [20, 33.5], [28.2, 32.6], [36.5, 31.9]], 44.7, 22.3);
  length_([-66.1, -70.5], [-32.9, -35.5], [[3.6, 31.7], [11.8, 31.6], [20, 31.9], [28.2, 32.1], [36.4, 31.6]], 44.6, 21.2) {
    way(22, 22.9, "round", 2, 2.8);
  }
  length_([-33, -35.5], [0.5, -0.5], [[3.6, 31], [11.8, 31], [20.1, 31], [28.3, 31.2], [36.6, 31.5]], 44.8, 21.2) {
    way(3.4, 22.2, "round", 1.8, 2.7);
  }
  length_([0.5, -0.5], [32.1, 32.3], [[3.6, 31.5], [13.2, 31.8], [22.7, 32.2], [32.3, 33.2]], 41.9, 21.8);
  length_([32.4, 32], [63.8, 64.6], [[3.6, 33.1], [13.1, 32.4], [22.6, 32], [32.1, 31.8]], 41.7, 21.5);
  length_([63.8, 64.6], [95.4, 98.5], [[3.6, 31.5], [13.4, 30.2], [23.2, 28.9], [33, 27.9]], 42.7, 16.6);
  length_([94.8, 98.4], [146.1, 115.3], [[3.6, 26], [13, 23.6], [22.3, 21.5], [31.7, 19.7], [41.1, 17.1]], 50.4, 6.3) {
    way(22.9, 12, "pointed", 5, 5.4);
    way(29.1, 12.2, "pointed", 1.8, 2.9);
  }
}

// The towers are open at the back, so that nobody who took one could hide in it. Each is its middle, the way it looks out,
// its radius, the ground outside and inside, and the top of its battlements.
module towers() {
  round_one([-137, -137.4], -173, 4.9, 36.4, 46.9, 53);
  turret([-99.3, -105.5], 134, 3.9, 30.3, 30.6, 41);
  turret([-66.6, -70], 137, 3.9, 24.9, 23.3, 35.8);
  turret([0, 0], 136, 3.9, 22.7, 25.2, 36.2);
  turret([31.4, 32.9], 136, 3.9, 22.7, 24.6, 37.3);
  turret([62.9, 65.4], 136, 3.9, 21.1, 25.2, 37);
  turret([94.5, 99.3], 122, 3.9, 15.4, 19.2, 33);
  turret([146, 115.7], 117, 3.9, 6.7, 9, 22);
}

// The way out to Bangor, which Thomas Telford cut through one of the towers in 1827 and gave a front like a toy castle
module bangor_road_gate() translate([-34.4, -34.6, 0]) rotate(225) {
  difference() {
    material(STONE) {
      box([-4.2, -3.6, 21.5], [4.2, 3.6, 35.2]);
      battlements([[-4.2, 3.6], [-4.2, -3.6], [4.2, -3.6], [4.2, 3.6]], 0.5, 35.15, 35.5, 36.1, 1.5, 0.7, cap = 0.15);
      for (x = [-4.9, 4.9]) {
        box([x - 0.95, -5.4, 21.5], [x + 0.95, -3.4, 30]);
        translate([x, -4.4, 0]) battlements([[-0.95, 1], [-0.95, -1], [0.95, -1], [0.95, 1]], 0.4, 29.9, 30.3, 30.9, 0.7, 0.5, closed = true, cap = 0.1);
      }
      box([-4.2, -4.6, 21.5], [4.2, -3.5, 29.6]);
      battlements([[-4.1, -4.6], [4.1, -4.6]], 0.4, 29.5, 30, 30.7, 1, 0.55, cap = 0.1);
    }
    translate([0, -4.6, 22.4]) material(DRESSED) slab(12, 1.5) arch("round", 5, 5);
    material(STONE) box([-1.6, 0, 27.4], [1.6, 4, 40]);  // the old tower is still open behind
    for (x = [-4.9, 4.9]) translate([x, -5.4, 25.5]) slit(1.3);
  }
}

translate([0, 0, -25]) {
  walls();
  towers();
  bangor_road_gate();
}
