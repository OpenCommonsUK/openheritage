use <openheritage-1.scad>
// x runs across the hall, towards the east side, and y along it, towards the north. Heights are above 98 m.
// Walls, roof and chimneys are fitted to the laser survey. Windows, corbels and battlements on the east and south sides
// are measured on commons-54664260, and on the west side on commons-153602178, from where their cameras must have stood. The
// survey shows scaffolding round the north end, so that gable is drawn like the other one, as the photographs show it.

WALLS = "golden-limewash";
STRING = 2.5;  // the white string course
CORBELS = 12.1;
WALK = 13;
LOW = 14.1;
TOP = 14.75;

// A wall head between two points, with its outside on the right: two rows of corbels, spouts and battlements.
module head(from, to, merlon = 1.75, gap = 0.85) {
  long = norm(to - from);
  many = max(1, round(long / 0.62));
  count = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / count;
  stand(from, to) {
    material(WALLS) {
      for (i = [0 : many - 1]) {
        translate([(i + 0.25) * long / many, 0, 0]) box([0, -0.16, CORBELS], [0.3, 0.1, CORBELS + 0.35]);
        translate([(i + 0.55) * long / many, 0, 0]) box([0, -0.32, CORBELS + 0.42], [0.3, 0.1, CORBELS + 0.8]);
      }
      box([0, -0.16, CORBELS + 0.33], [long, 0.1, CORBELS + 0.45]);
      box([0, -0.36, CORBELS + 0.78], [long, 0.15, WALK + 0.05]);
      translate([0, -0.34, 0]) slab(0.4) {
        translate([0, WALK]) square([long, LOW - WALK]);
        for (i = [0 : count]) translate([i * step, LOW - 0.01]) square([merlon, TOP - LOW]);
      }
      for (i = [0 : count]) translate([i * step, 0, 0]) box([-0.05, -0.4, TOP - 0.06], [merlon + 0.05, 0.12, TOP + 0.06]);
    }
    material("basalt") for (i = [0 : floor(long / 1.05) - 1]) translate([(i + 0.5) * long / floor(long / 1.05), 0, 0])
      box([-0.09, -0.85, WALK + 0.12], [0.09, -0.3, WALK + 0.32]);
  }
}
// The round corner of the battlements, on corbels
module corner(at, r = 0.85) material(WALLS) translate([at[0], at[1], 0]) {
  turned([[0.35, CORBELS - 0.55], [0.5, CORBELS - 0.3], [0.5, CORBELS - 0.15], [r - 0.2, CORBELS + 0.1], [r - 0.2, CORBELS + 0.4], [r, CORBELS + 0.6],
    [r, TOP + 0.1], [0, TOP + 0.1]], 16);
}

// A stack on a wall head, broad below and with a cap
module stack(from, to, top, foot = 0.25) material(WALLS) {
  box([from[0], from[1], 12], [to[0], to[1], top]);
  box([from[0] - foot, from[1] - foot, 12], [to[0] + foot, to[1] + foot, 16.6]);
  box([from[0] - 0.12, from[1] - 0.12, top - 3], [to[0] + 0.12, to[1] + 0.12, top - 2.85]);
  box([from[0] - 0.18, from[1] - 0.18, top - 0.4], [to[0] + 0.18, to[1] + 0.18, top - 0.1]);
}

W = -3.9;
E = 11.4;
E2 = 12.4;  // the east wall stands further out beyond the stair
S = -24.9;
N = 18.9;
FACES = [[[E, S], [E, 1.6]], [[E2, 1.6], [E2, N]], [[W, S], [E, S]], [[W, N], [W, S]]];  // east, east beyond the stair, south, west
// The deep windows of the hall: [face, distance along, width]
DEEP = [[0, 15.2, 2.7], [0, 19.9, 2.3], [0, 22.7, 2.3], [1, 3.8, 2.1], [1, 6.2, 2.1], [1, 11.3, 2.3], [1, 14.1, 2.3],
  [2, 4, 1.7], [2, 5.9, 1.7], [2, 9.2, 1.7], [2, 11.1, 1.7],
  [3, 4.5, 2.2], [3, 7, 2.2], [3, 10.9, 2.2], [3, 13.4, 2.2], [3, 18.8, 2.2], [3, 21.4, 2.2], [3, 25.3, 2.2], [3, 27.9, 2.2]];
// The small windows of the basement: [face, distance along, height of the sill]
SMALL = [[0, 2.2, -0.1], [0, 18.5, -0.7], [0, 24.1, -0.6], [1, 5.9, -0.2]];
// The doors of the basement: [face, distance along, height of the step]
DOORS = [[0, 14.7, -2.3], [1, 7.9, -1.9]];

module on(face) stand(FACES[face][0], FACES[face][1]) children();

material(WALLS) difference() {
  union() {
    box([W, S, -4], [E, N, WALK]);
    box([E - 1, 1.6, -4], [E2, N, WALK]);
  }
  // Deep recesses, which narrow towards the window at the back, over a long sloping sill
  for (d = DEEP) on(d[0]) translate([d[1], 0, 0]) hull() {
    translate([0, 0, 6.6]) slab(0.01, 0.1) arch("segmental", d[2], 4.4, 0.4);
    translate([0, 1.5, 7.55]) slab(0.01) arch("segmental", d[2] - 0.7, 3.1, 0.3);
  }
  for (d = SMALL) on(d[0]) translate([d[1], 0, d[2]]) slab(0.35, 0.1) arch("flat", 0.75, 1.15);
  for (d = DOORS) on(d[0]) translate([d[1], 0, d[2]]) slab(0.5, 0.1) arch("flat", 1.15, 2.2);
}
for (d = DEEP) on(d[0]) translate([d[1], 0, 0]) {
  material("shadow") translate([0, 1.42, 7.6]) slab(0.2) arch("flat", d[2] - 0.95, 2.75);
  material("lead") for (z = [0.45 : 0.45 : 2.5]) box([0.47 - d[2] / 2, 1.38, 7.6 + z], [d[2] / 2 - 0.47, 1.43, 7.63 + z]);
  material(WALLS) {
    translate([0, 1.4, 7.6]) box([-0.08, -0.1, 0], [0.08, 0.1, 2.75]);
    translate([0, 0, 6.42]) box([-d[2] / 2 - 0.15, -0.12, 0], [d[2] / 2 + 0.15, 0.1, 0.18]);
    difference() {  // the hood
      translate([0, 0, 6.6]) slab(0.1, 0.1) arch("segmental", d[2] + 0.35, 4.58, 0.42);
      translate([0, 0, 6]) slab(0.3, 0.3) arch("segmental", d[2] + 0.05, 5, 0.4);
      box([-3, -0.5, 6], [3, 0.5, 10.3]);
    }
  }
}
for (d = SMALL) on(d[0]) translate([d[1], 0, d[2]]) {
  material("shadow") translate([0, 0.28, 0]) slab(0.15) arch("flat", 0.75, 1.15);
  material(WALLS) box([-0.75, -0.14, 1.45], [0.75, 0.1, 1.62]);
  material(WALLS) for (s = [-1, 1]) box([s * 0.65 - 0.1, -0.14, 1.2], [s * 0.65 + 0.1, 0.1, 1.5]);
}
for (d = DOORS) on(d[0]) translate([d[1], 0.4, d[2]]) material("dark-timber") slab(0.2) arch("flat", 1.15, 2.2);
material("ashlar") {
  on(0) translate([0, 0, STRING]) box([0, -0.1, 0], [26.5, 0.1, 0.14]);
  on(1) translate([0, 0, STRING]) box([0, -0.1, 0], [N - 1.6, 0.1, 0.14]);
  on(2) translate([0, 0, STRING]) box([0, -0.1, 0], [E - W, 0.1, 0.14]);
}

// Rainwater pipes, from commons-54664260
material("lead") {
  on(0) for (x = [3.7, 11.4, 25]) translate([x, -0.12, -3]) cylinder(r = 0.09, h = CORBELS + 3.3, $fn = 8);
  on(1) translate([9.4, -0.12, -3]) cylinder(r = 0.09, h = CORBELS + 3.3, $fn = 8);
}

// The two bay windows beside the high table. The east one has transoms like linked rings.
module bay(rings) {
  long = 7.3;
  deep = 2;
  material(WALLS) difference() {
    box([0, -deep, -4], [long, 0.2, WALK]);
    for (x = [1.85, 5.45]) translate([x, -deep, 3.6]) slab(0.45, 0.1) arch("flat", 2.45, 5.9);
    translate([3.75, -deep, 0.35]) slab(0.35, 0.1) arch("flat", 0.95, 1.15);
  }
  material("shadow") {
    for (x = [1.85, 5.45]) translate([x, -deep + 0.35, 3.6]) slab(0.2) arch("flat", 2.45, 5.9);
    translate([3.75, -deep + 0.28, 0.35]) slab(0.2) arch("flat", 0.95, 1.15);
  }
  material("lead") for (x = [1.85, 5.45]) for (z = [4.1 : 0.55 : 9.3]) box([x - 1.2, -deep + 0.31, z], [x + 1.2, -deep + 0.36, z + 0.035]);
  material("ashlar") {
    translate([0, -deep, 0]) {
      for (x = [1.85, 5.45]) {
        box([x - 1.35, -0.12, 3.4], [x + 1.35, 0.3, 3.6]);
        box([x - 0.14, 0.05, 3.6], [x + 0.14, 0.4, 9.5]);
      }
      box([-0.12, -0.12, STRING], [long + 0.12, 0.1, STRING + 0.15]);
    }
  }
  material(WALLS) translate([0, -deep, 0]) {
    for (x = [1.85, 5.45]) {
      for (s = [-1, 1]) box([x + s * 1.33 - 0.1, -0.1, 3.6], [x + s * 1.33 + 0.1, 0.1, 9.65]);
      box([x - 1.43, -0.12, 9.5], [x + 1.43, 0.1, 9.72]);
      if (rings) for (s = [-1, 1]) translate([x + s * 0.62, 0.1, 6.55]) rotate([90, 0, 0]) difference() {
        scale([1, 0.5]) cylinder(r = 0.66, h = 0.2, $fn = 20, center = true);
        scale([1, 0.5]) cylinder(r = 0.46, h = 0.4, $fn = 20, center = true);
      } else box([x - 1.2, 0.05, 6.45], [x + 1.2, 0.35, 6.65]);
    }
    box([-0.12, -0.12, 10.2], [long + 0.12, 0.1, 10.36]);
    // Slim pinnacled buttresses between and beside the windows
    for (x = [0.25, 3.65, 7.05]) {
      box([x - 0.18, -0.28, 2.6], [x + 0.18, 0.1, 6.2]);
      box([x - 0.12, -0.2, 6.2], [x + 0.12, 0.1, 7.6]);
    }
    box([2.9, -0.14, 1.95], [4.6, 0.1, 2.1]);
    for (x = [2.95, 4.45]) box([x, -0.14, 1.5], [x + 0.1, 0.1, 2]);
    translate([0, 0, -4]) box([-0.15, -0.15, 0], [long + 0.15, 0.1, 3.4]);
    box([-0.08, -0.08, -0.7], [long + 0.08, 0.1, -0.1]);
  }
  head([0.3, -deep], [long - 0.3, -deep], 1.35, 0.75);
  head([long, -deep], [long, 0], 1.2, 0.5);
  head([0, 0], [0, -deep], 1.2, 0.5);
  corner([0.1, -deep + 0.1]);
  corner([long - 0.1, -deep + 0.1]);
}
stand([E, -21], [E, -13.7]) bay(true);
stand([W, -13.7], [W, -21]) bay(false);

head([E, S], [E, -21]);
head([E, -13.7], [E, 0]);
head([E2, 3], [E2, N]);
head([E2, N], [W, N]);
head([W, N], [W, -13.7]);
head([W, -21], [W, S]);
head([W, S], [E, S]);
for (c = [[E - 0.1, S + 0.1], [W + 0.1, S + 0.1], [E2 - 0.1, N - 0.1], [W + 0.1, N - 0.1]]) corner(c, 1);

// The stair turret on the east side
translate([E2, 1.6, 0]) {
  material(WALLS) {
    cylinder(r = 1.75, h = 12.6 + 4, $fn = 28);
    translate([0, 0, -4]) cylinder(r = 1.75, h = 5, $fn = 28);
    turned([[1.75, CORBELS - 0.1], [1.95, CORBELS + 0.3], [2.1, CORBELS + 0.8], [2.1, 14.9], [0, 14.9]], 28);
    for (z = [2, 6.9]) translate([0, 0, z]) cylinder(r = 1.86, h = 0.13, $fn = 28);
  }
  material("dark-slate") translate([-0.2, 0, 15.9]) cylinder(r1 = 1.75, r2 = 0.05, h = 2.8, $fn = 24);
  material(WALLS) translate([-0.2, 0, 14]) cylinder(r = 1.5, h = 2, $fn = 24);
  material("lead") translate([-0.2, 0, 18.5]) turned([[0.1, 0], [0.1, 0.3], [0.2, 0.45], [0.1, 0.6], [0.02, 0.9]], 8);
  material("shadow") for (w = [[-50, 1.3], [-20, 4.2], [-60, 8.2], [-10, 5.9], [-55, 11.5]]) rotate(w[0]) box([1.6, -0.2, w[1]], [1.78, 0.2, w[1] + 0.65]);
}

// The gables, with steps above the slates
module gable(y, thick) material(WALLS) stand([W, y], [E, y]) slab(thick)
  polygon(concat([[1, 12.9]], [for (i = [0 : 7]) each [[1.1 + i * 0.83, 14.4 + i], [1.1 + (i + 1) * 0.83, 14.4 + i]]],
    [for (i = [7 : -1 : 0]) each [[14.2 - (i + 1) * 0.83, 14.4 + i], [14.2 - i * 0.83, 14.4 + i]]], [[14.3, 12.9]]));
gable(S + 0.9, 1);
gable(N - 1.9, 1);
material("dark-slate") translate([0, N - 1.8, 0]) rotate([90, 0, 0]) linear_extrude(N - S - 3.6)
  polygon([[W + 1.1, 12.9], [W + 1.1, 13.3], [3.75, 20.5], [E - 1.1, 13.3], [E - 1.1, 12.9]]);
// Beasts and knobs along the ridge
material("bare-rock") {
  translate([3.65, S + 1.9, 20.4]) box([0, 0, 0], [0.2, N - S - 3.8, 0.18]);
  for (y = [15.6, 12.6, 6.7, 3.6, -2.2, -5.2, -10.6, -13.4, -19.3, -21.6]) translate([3.75, y, 20.5])
    turned([[0.1, 0], [0.08, 0.2], [0.2, 0.35], [0.2, 0.5], [0.08, 0.62], [0.1, 0.72], [0, 0.8]], 8);
  for (y = [9.8, 0.6, -7.9, -16.3]) translate([3.75, y, 20.5]) {
    // A beast sits up on a round stand, and looks to the west
    turned([[0.2, 0], [0.16, 0.15], [0.45, 0.4], [0.45, 0.55], [0, 0.55]], 12);
    hull() {
      translate([0.1, 0, 0.75]) sphere(r = 0.26, $fn = 10);
      translate([-0.08, 0, 1.35]) sphere(r = 0.2, $fn = 10);
    }
    hull() {
      translate([-0.1, 0, 1.65]) sphere(r = 0.19, $fn = 10);
      translate([-0.3, 0, 1.58]) sphere(r = 0.1, $fn = 8);
    }
    hull() {
      translate([-0.2, 0, 1.25]) sphere(r = 0.1, $fn = 8);
      translate([-0.32, 0, 0.6]) sphere(r = 0.09, $fn = 8);
    }
  }
}

stack([2.4, S + 0.6], [5.1, S + 2.2], 21.9, 0);
stack([W + 0.3, 1.5], [W + 1.6, 4.1], 21.9);
stack([W + 0.3, -11.2], [W + 1.6, -9.2], 21.9);
stack([9.2, -8.7], [10.7, -6.7], 21.9);
stack([8.8, 6.2], [11.2, 8.6], 21.9);
stack([2.4, N - 2.2], [5.1, N - 0.6], 21.9, 0);
// The round turret at the north-west corner
translate([-2.3, 16.5, 0]) {
  material("white-paint") translate([0, 0, 12.9]) cylinder(r = 1.45, h = 2.7, $fn = 24);
  material("dark-slate") translate([0, 0, 15.5]) cylinder(r1 = 1.65, r2 = 0.05, h = 2.9, $fn = 24);
  material("lead") translate([0, 0, 18.2]) turned([[0.1, 0], [0.1, 0.25], [0.18, 0.4], [0.05, 0.6], [0.02, 0.9]], 8);
}
// The open shelter along the west side, whose ground is at 3
SHELTER = -8.2;
material("dark-slate") translate([0, 18.6, 0]) rotate([90, 0, 0]) linear_extrude(32.2) polygon([[W, 6.7], [SHELTER, 5.3], [SHELTER, 5.42], [W, 6.85]]);
material("weathered-stone") for (y = [15, 11.6, 8.2, 4.8, 1.4, -2, -5.4, -8.8, -12.2]) translate([SHELTER + 0.35, y, 2.6]) box([-0.2, -0.2, 0], [0.2, 0.2, 0.75]);
material("iron") {
  box([SHELTER + 0.2, -13.6, 5.05], [SHELTER + 0.45, 18.6, 5.3]);
  for (y = [15, 11.6, 8.2, 4.8, 1.4, -2, -5.4, -8.8, -12.2]) translate([SHELTER + 0.35, y, 0]) {
    box([-0.1, -0.1, 2.7], [0.1, 0.1, 5.1]);
    for (s = [-1, 1]) hull() {
      translate([0, s * 0.05, 4.2]) cube([0.1, 0.1, 0.1], center = true);
      translate([0, s * 0.8, 5]) cube([0.1, 0.1, 0.1], center = true);
    }
  }
}
material("shadow") on(3) for (x = [5.4, 14, 30.5]) translate([x, -0.03, 3]) slab(0.05) arch("flat", 1.3, 2.3);
// The wooden stair and landing at the south end, from the laser survey and commons-54664260
material("timber") {
  box([-3.4, -28.1, 3.05], [1.2, -25.6, 3.2]);
  STEPS = 16;
  for (i = [0 : STEPS - 1]) box([1.2 + i * 0.33, -27.6, 3 - i * 0.18], [1.55 + i * 0.33, -26.3, 3.06 - i * 0.18]);
  for (y = [-27.65, -26.3]) {
    bar([1.2, y, 2.9], [6.5, y, 0.1], 0.2);
    bar([1.2, y, 4.15], [6.5, y, 1.25], 0.08);
    for (i = [0 : 13]) bar([1.4 + i * 0.38, y, 2.85 - i * 0.207], [1.4 + i * 0.38, y, 4.05 - i * 0.207], i % 5 == 0 ? 0.12 : 0.04);
  }
  for (x = [-3.3, -1.1, 1.1]) for (y = [-28, -25.8]) box([x - 0.09, y - 0.09, -0.3], [x + 0.09, y + 0.09, y < -27 ? 4.35 : 3.1]);
  box([-3.4, -28.05, 4.1], [1.2, -27.95, 4.2]);
  for (i = [0 : 22]) box([-3.3 + i * 0.2, -28.02, 3.2], [-3.26 + i * 0.2, -27.98, 4.1]);
}
// The bridge across the lane to the palace, from the laser survey and the edge of commons-153602178
LINK = [[-9, -25.3], [-3.6, -21.7]];
material("sooty-stone") {
  difference() {
    box([LINK[0][0], LINK[0][1], 0], [LINK[1][0], LINK[1][1], 7.6]);
    stand([-9, LINK[1][1]], [-8, LINK[1][1]]) translate([2.6, 10, 0]) slab(1, 30) arch("segmental", 3.6, 2.9, 1.2);
  }
  for (f = [[[LINK[1][0], LINK[1][1]], [LINK[0][0], LINK[1][1]]], [[LINK[0][0], LINK[0][1]], [LINK[1][0], LINK[0][1]]]]) stand(f[0], f[1]) {
    box([0, -0.15, 7.15], [5.4, 0.3, 7.35]);
    box([0, 0, 7.5], [5.4, 0.3, 7.95]);
    for (i = [0 : 4]) box([i * 1.15, -0.03, 7.9], [i * 1.15 + 0.7, 0.33, 8.5]);
    for (x = [1.7, 3.4]) slab(0.05, 0.12) translate([x, 4]) difference() {
      arch("pointed", 1.3, 2.6);
      translate([0, -0.1]) arch("pointed", 1.05, 2.5);
    }
    box([0, -0.12, 3.75], [5.4, 0.05, 3.9]);
  }
}
material("sash-window") for (y = [LINK[1][1], LINK[0][1]]) stand([y > -23 ? LINK[1][0] : LINK[0][0], y], [y > -23 ? LINK[0][0] : LINK[1][0], y])
  for (x = [1.7, 3.4]) translate([x, 0, 4.1]) slab(0.1, 0.03) arch("pointed", 0.75, 2);
