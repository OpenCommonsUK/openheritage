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
  difference() {
    union() {
      cylinder(r = r, h = 14, center = true, $fn = 40);
      translate([0, 0, 5.5]) cylinder(r = r + 0.12, h = 0.2, $fn = 40);
      translate([0, 0, -7]) cylinder(r1 = r + 0.5, r2 = r, h = 6.4, $fn = 40);
    }
    translate([0, 0, 6.3]) cylinder(r = r - 0.5, h = 3, $fn = 40);
    // the slits towards the approach
    for (a = [-125, -80, -35]) for (z = [0.9, 3.9]) rotate(a) box([r - 0.35, -0.08, z], [r + 1, 0.08, z + 1.2]);
    for (a = [-125, -80, -35]) for (z = [1.35, 4.35]) rotate(a) box([r - 0.35, -0.24, z], [r + 1, 0.24, z + 0.16]);
  }
  difference() {
    cylinder(r = r, h = 7.7, $fn = 40);
    translate([0, 0, -1]) cylinder(r = r - 0.5, h = 10, $fn = 40);
    for (a = [0 : 36 : 359]) rotate(a) box([0, -0.33, 7], [r + 1, 0.33, 9]);
  }
  for (a = [0 : 36 : 359]) rotate(a + 18) box([r - 0.55, -0.56, 7.62], [r + 0.07, 0.56, 7.76]);
}
// A bar that runs along the front, with its ends turned down
module hood(x0, x1, z, thick, out) {
  box([x0, 0.1 - out, z - thick], [x1, 0.15, z]);
  for (x = [x0, x1 - thick]) box([x, 0.1 - out, z - thick * 2.2], [x + thick, 0.15, z]);
}

// The gate is measured on commons-151330311, by the heights that the laser gives for the ground and the parapet.
TOWERS = [[-6.9, -1.1], [6.6, -1.7]];
GATE = 0.3;
FLOOR = -0.9;
SIDES = [-3.1, 3.55];
material("dark-stone") {
  // The gatehouse: a block between two drum towers, with the way through under it.
  difference() {
    union() {
      box([-5.6, 0.1, -3], [6.5, 7.6, 6.3]);
      for (t = TOWERS) round_tower(t, 2.8);
    }
    stand([0, 0], [1, 0]) translate([0, 8, 0]) slab(1, 9) translate([GATE, FLOOR]) arch("round", 2.8, 3.9);
    for (x = SIDES) stand([0, 0], [1, 0]) slab(x > 0 ? 9 : 1, 1) translate([x, FLOOR]) arch("round", 0.95, 2.45);
    for (x = SIDES) box([x - 0.2, -1, 3.5], [x + 0.2, 0.7, 4.35]);
  }
  // Mouldings round the gate
  stand([0, 0.1], [1, 0.1]) slab(0.2, 0.14) difference() {
    translate([GATE, FLOOR]) arch("round", 3.5, 4.25);
    translate([GATE, FLOOR - 1]) arch("round", 2.8, 4.9);
  }
  hood(-1.9, 2.4, 4.15, 0.18, 0.3);
  box([-1.7, 0, 3.75], [2.2, 0.2, 3.97]);
  for (x = SIDES) hood(x - 0.75, x + 0.75, 2.2, 0.14, 0.2);
  box([-4.5, 0.02, 5.55], [4.2, 0.2, 5.72]);
  box([-4.5, -0.04, 6.3], [4.2, 0.2, 6.45]);
  stand([-4.4, 0.1], [4, 0.1]) slab(0.5) {
    translate([0, 6.3]) square([8.4, 0.75]);
    for (i = [0 : 4]) translate([i * 1.8, 7]) square([1.2, 0.7]);
  }
  for (i = [0 : 4]) box([-4.45 + i * 1.8, 0.03, 7.62], [-3.15 + i * 1.8, 0.65, 7.76]);
  battlement([6.7, 7.8], [-5.8, 7.8], 0.4, 5.6, 7, 7.7);
}
// The curtain wall between the gatehouse and the Prince's Tower, which has a walk along its western half. Its lower part is paler.
material("steetley-stone") stand([-39.4, 8.9], [-18.5, 7.9]) slab(3.6) translate([0, -4.5]) square([21, 9.6]);
material("dark-stone") {
  stand([-39.4, 8.9], [-18.5, 7.9]) slab(3.6) translate([0, 5.05]) square([21, 1.15]);
  battlement([-39.4, 8.9], [-18.5, 7.9], 0.6, 5, 7.25, 7.75, 2.7, 2.5);
  // Its string of corbels, from commons-55042508
  stand([-39.4, 8.9], [-18.5, 7.9]) {
    box([0, -0.25, 5.65], [20.9, 0.1, 5.8]);
    for (i = [0 : 34]) box([i * 0.6, -0.2, 5.35], [i * 0.6 + 0.32, 0.1, 5.7]);
    for (i = [0 : 34]) box([i * 0.6 + 0.3, -0.12, 5.1], [i * 0.6 + 0.62, 0.1, 5.4]);
  }
}
material("whinstone") {
  battlement([-18.5, 7.9], [-5.4, 7.2], 1, -4, 6, 6.7, 1.3, 0.7);
  // What is left of the round tower between them
  translate([-15.6, 8, -4]) cylinder(r = 4.2, h = 4.4, $fn = 32);
}
material("shadow") {
  for (t = TOWERS) for (a = [-125, -80, -35]) for (z = [0.9, 3.9]) translate([t[0], t[1], 0]) rotate(a) {
    box([2.42, -0.12, z - 0.05], [2.55, 0.12, z + 1.25]);
    box([2.42, -0.27, z + 0.4], [2.55, 0.27, z + 0.65]);
  }
  for (x = SIDES) box([x - 0.2, 0.55, 3.5], [x + 0.2, 0.65, 4.35]);
  box([SIDES[0] - 0.5, 0.9, FLOOR], [SIDES[0] + 0.5, 1, 1.6]);
}
// The grilles, the open leaves of the gate and the flagpole
material("black-iron") {
  for (x = SIDES) {
    for (i = [-2 : 2]) box([x + i * 0.18 - 0.015, 0.3, FLOOR], [x + i * 0.18 + 0.015, 0.33, 1.4]);
    for (z = [-0.5 : 0.35 : 1.3]) box([x - 0.48, 0.3, z], [x + 0.48, 0.33, z + 0.03]);
  }
  for (x = [GATE - 2.45, GATE + 1.45]) box([x, -0.12, FLOOR + 0.05], [x + 1, 0, 1.7]);
}
material("white-paint") translate([0.9, 4, 6.2]) cylinder(r1 = 0.09, r2 = 0.05, h = 11, $fn = 8);
