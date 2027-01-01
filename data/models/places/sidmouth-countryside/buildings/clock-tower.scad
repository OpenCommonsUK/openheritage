use <openheritage-1.scad>

// The clock tower at Connaught Gardens, Sidmouth, with the garden wall and the walls that hold up the cliff.
//
// Metres. x runs along the tower (east is +x), y runs across it (north is +y) and z is up.
// Zero is the path at the top of Jacob's Ladder. Walls and roofs are from the laser survey of 2022, every metre.
// Everything finer is from photographs, taken from every side but the south.

TOWER = [[1.7, -4.3], [11.6, 2.3], 8.5, 9.4];   // [corner, corner, roof, top of the battlements]
PLAN = [[1.7, -4.3], [9.9, -4.3], [11.6, -2.6], [11.6, 0.3], [9.4, 2.3], [1.7, 2.3]];   // its east corners are cut off
TEA_ROOM = [[2.05, 2.2], [10.2, 4.4], 5.2, 5.75];   // [corner, corner, roof, top of its wall]
BASTION = [11.6, 4.1, 2.35];                    // the round end of the tea room: [x, y, radius]
CONSERVATORY = [[3, 4.4], [9.5, 7.7], 4.5, 5.55];   // [corner, corner, eaves, ridge]
FLOOR = 2.45;                                   // the ground beside it
LEAN_TO = [[-0.5, -3.6], [1.8, 1.4], 1.7, 2.5];
WALL_TOP = 6.8;
WALL_ENDS = [[1.6, 2.2], [1.6, 17], [-3.6, 28]];
TEA_WALL = [[11.5, 0.4], [25.2, -2.9]];
RAILING = [[-4, 3.5, 0.1], [-4, 9, 0.8], [-3.9, 14, 1.9], [-4, 20, 2], [-5, 25, 2.1], [-7, 29, 2], [-10, 32, 1.3]];   // [x, y, ground]
TERRACE = [[-1.2, -9.3], [5.5, -4.2], 1.2];     // held up by a wall as high as the cliff
KIOSK = [[0.2, -13.2], [4.4, -9.2], -5.2];      // the roof of the refreshment kiosk below
TURRET = [[3.3, 0.1], [5.7, 2.0], 10.8];        // the white box with the clock
SHORE = -12.5;

FLINT = "flint";

module window(kind, w, h) opening(kind, w, h, depth = 0.2, fill = "sash-window", ring = "brick", ring_width = 0.16);

// The tower: rendered below, bare flint at the top
openings() {
  union() {
    material("concrete") translate([0, 0, -1]) linear_extrude(8.4) intersection() { polygon(PLAN); square([5.4, 20], center = true); }
    material(FLINT) difference() {
      translate([0, 0, -1]) linear_extrude(TOWER[2] + 1) polygon(PLAN);
      box([0, -9, -2], [2.7, 9, 7.4]);
    }
  }
  stand([TOWER[0].x, TOWER[1].y], TOWER[0]) {
    for (along = [1.9, 4.6]) translate([along, 0, 5.7]) window("pointed", 0.6, 1.15);
    translate([3.2, 0, 3.2]) opening("flat", 1.1, 1.15, fill = "sash-window", sides = "concrete", sill = "concrete");
  }
  stand([TOWER[1].x, -2.6], [TOWER[1].x, 0.3]) {
    translate([1.3, 0, 5.4]) window("pointed", 0.65, 1.25);
    translate([1.75, 0, 3]) opening("flat", 1.25, 2.1, depth = 0.04, fill = "red-brown-clay-tile", sides = "brick");   // an old opening, bricked up
  }
  stand(TOWER[0], [TOWER[1].x, TOWER[0].y]) for (along = [2.2, 6]) {
    translate([along, 0, 6.2]) window("pointed", 0.6, 0.95);
    translate([along + 0.2, 0, 3.4]) window("pointed", 0.8, 1.4);
  }
}
material(FLINT) battlements(PLAN, 0.35, TOWER[2] - 0.3, TOWER[3] - 0.45, TOWER[3], merlon = 1.1, gap = 0.6, closed = true, cap = 0);
material("lead") translate([0, 0, TOWER[2] - 0.1]) linear_extrude(0.14) offset(delta = -0.3) polygon(PLAN);
material(FLINT) translate([TOWER[0].x + 0.3, TOWER[1].y - 0.3, TOWER[2] - 1]) cylinder(r = 0.4, h = 2.1, $fn = 10);
material(FLINT) box([TOWER[0].x, TOWER[0].y, TOWER[3] - 0.1], [TOWER[0].x + 0.5, TOWER[0].y + 0.5, TOWER[3] + 0.6]);

// The clock turret, with a bell under its own little roof
material("white-paint") {
  box([TURRET[0].x, TURRET[0].y, TOWER[2] - 0.1], [TURRET[1].x, TURRET[1].y, TURRET[2]]);
  for (x = [3.95, 5.05], y = [0.55, 1.55]) box([x - 0.07, y - 0.07, TURRET[2]], [x + 0.07, y + 0.07, TURRET[2] + 0.9]);
}
material("dark-timber") box([TURRET[0].x - 0.05, TURRET[0].y - 0.05, TURRET[2]], [TURRET[1].x + 0.05, TURRET[1].y + 0.05, TURRET[2] + 0.08]);
translate([0, 0, TURRET[2] + 0.9]) house([3.8, 0.4], [5.2, 1.7], 0.05, 0.85, walls = "white-paint", roof = "white-paint", along = "y", base = 0, overhang = 0.12);
material("iron") {
  translate([4.5, 1.05, TURRET[2] + 0.3]) turned([[0.24, 0], [0.16, 0.2], [0.1, 0.42]], 12);
  translate([4.5, TURRET[1].y + 0.02, 9.95]) rotate([-90, 0, 0]) cylinder(r = 0.62, h = 0.06, $fn = 20);
}
material("cream-paint") translate([4.5, TURRET[1].y + 0.07, 9.95]) {   // gilt numerals on a black dial
  for (k = [0 : 11]) rotate([0, k * 30, 0]) box([-0.035, 0, 0.4], [0.035, 0.03, 0.54]);
}
translate([4.5, TURRET[1].y + 0.07, 9.95]) rotate(180) clock_hands() { material("cream-paint") clock_hand(0.3, 0.07, 0.05, out = 0.035); material("cream-paint") clock_hand(0.42, 0.06, 0.05, out = 0.06); }
material("white-paint") for (side = [-1, 1])   // the little hood over it
  translate([4.5, TURRET[1].y, 10.75]) rotate([0, side * 27, 0]) box([min(0, side * 0.85), 0, -0.04], [max(0, side * 0.85), 0.3, 0.04]);

// Wind vane
material("white-paint") translate([TOWER[0].x + 0.3, TOWER[1].y - 0.3, 9.4]) cylinder(r = 0.06, h = 5.2, $fn = 6);
material("iron") {
  translate([TOWER[0].x + 0.3, TOWER[1].y - 0.3, 0]) {
    for (a = [0, 90]) rotate(a - 13.7) box([-0.5, -0.02, 14.6], [0.5, 0.02, 14.65]);
    box([-0.02, -0.02, 14.5], [0.02, 0.02, 15.4]);
    rotate(35) box([-0.6, -0.02, 15.1], [0.6, 0.02, 15.25]);
  }
}

// The tea room, and the garden wall with its archway
material(FLINT) box([TEA_ROOM[0].x, TEA_ROOM[0].y, 1], [TEA_ROOM[1].x, TEA_ROOM[1].y, TEA_ROOM[2]]);
material("lead") box([TEA_ROOM[0].x, TEA_ROOM[0].y, TEA_ROOM[2] - 0.05], [TEA_ROOM[1].x, TEA_ROOM[1].y - 0.3, TEA_ROOM[2] + 0.05]);
material(FLINT) battlements([[10.2, TEA_ROOM[1].y], [TEA_ROOM[0].x, TEA_ROOM[1].y]], 0.35, TEA_ROOM[2] - 0.05, TEA_ROOM[2] + 0.2, TEA_ROOM[3], merlon = 0.9, gap = 0.6, cap = 0);

// Its round end, with two narrow windows. Flowers trail over its battlements
ROUND = [for (i = [0 : 23]) [BASTION.x + BASTION[2] * cos(15 * i), BASTION.y + BASTION[2] * sin(15 * i)]];
openings() {
  material(FLINT) translate([0, 0, 1]) linear_extrude(TEA_ROOM[2] - 1) polygon(ROUND);
  for (a = [45, 90]) translate([BASTION.x, BASTION.y, 0]) rotate(a + 90) translate([0, -BASTION[2] - 0.0, FLOOR + 1.05]) window("pointed", 0.32, 0.9);
}
material(FLINT) battlements(ROUND, 0.35, TEA_ROOM[2] - 0.05, TEA_ROOM[2] + 0.2, TEA_ROOM[3], merlon = 0.95, gap = 0.6, closed = true, cap = 0);
for (i = [0 : 21]) let (a = -40 + i * 9, d = rands(0, 1, 2, i)) translate([BASTION.x + 2.45 * cos(a), BASTION.y + 2.45 * sin(a), TEA_ROOM[2] + 0.1 + 0.3 * d[0]]) {
  material("climbing-leaves") sphere(r = 0.2 + 0.08 * d[1], $fn = 6);
  material(i % 2 == 0 ? "red-paint" : "white-paint") translate([0.1 * cos(a), 0.1 * sin(a), 0.14]) sphere(r = 0.09, $fn = 5);
}

// The white conservatory in front of it, with a hipped glass roof
module glazed(from, to, count) stand(from, to) {
  long = norm(to - from);
  material("white-paint") {
    box([0, 0, FLOOR - 0.7], [long, 0.1, FLOOR + 0.35]);
    box([0, 0, CONSERVATORY[2] - 0.22], [long, 0.12, CONSERVATORY[2]]);
    for (i = [0 : count]) box([max(0, i * long / count - 0.05), -0.02, FLOOR], [min(long, i * long / count + 0.05), 0.12, CONSERVATORY[2]]);
  }
  material("glass") box([0.02, 0.04, FLOOR + 0.3], [long - 0.02, 0.06, CONSERVATORY[2] - 0.2]);
}
glazed([CONSERVATORY[1].x, CONSERVATORY[0].y], CONSERVATORY[1], 4);
glazed(CONSERVATORY[1], [CONSERVATORY[0].x, CONSERVATORY[1].y], 8);
glazed([CONSERVATORY[0].x, CONSERVATORY[1].y], CONSERVATORY[0], 4);
material("glass") hull() {
  box([CONSERVATORY[0].x - 0.2, CONSERVATORY[0].y, CONSERVATORY[2]], [CONSERVATORY[1].x + 0.2, CONSERVATORY[1].y + 0.2, CONSERVATORY[2] + 0.03]);
  box([CONSERVATORY[0].x + 1.4, 5.9, CONSERVATORY[3]], [CONSERVATORY[1].x - 1.4, 5.95, CONSERVATORY[3] + 0.02]);
}
material("fresh-white-paint") {
  bar([CONSERVATORY[0].x + 1.4, 5.93, CONSERVATORY[3] + 0.03], [CONSERVATORY[1].x - 1.4, 5.93, CONSERVATORY[3] + 0.03], 0.1);
  for (s = [0, 1]) let (x = s == 0 ? CONSERVATORY[0].x - 0.2 : CONSERVATORY[1].x + 0.2, k = s == 0 ? CONSERVATORY[0].x + 1.4 : CONSERVATORY[1].x - 1.4) {
    bar([x, CONSERVATORY[1].y + 0.2, CONSERVATORY[2] + 0.05], [k, 5.93, CONSERVATORY[3] + 0.04], 0.09);
    bar([x, CONSERVATORY[0].y, CONSERVATORY[2] + 0.05], [k, 5.93, CONSERVATORY[3] + 0.04], 0.09);
  }
  for (i = [0 : 6]) let (x = CONSERVATORY[0].x + 1.4 + i * (6.5 - 2.8) / 6) bar([x, CONSERVATORY[1].y + 0.2, CONSERVATORY[2] + 0.04], [x, 5.93, CONSERVATORY[3] + 0.03], 0.05);
}
material("york-stone") for (i = [0, 1]) box([CONSERVATORY[1].x + 0.05, 4.6, 1.5], [CONSERVATORY[1].x + 0.9 - 0.35 * i, 7.4, FLOOR - 0.14 + 0.14 * i]);
openings() {
  material(FLINT) for (i = [0, 1]) stand(WALL_ENDS[i + 1], WALL_ENDS[i])
    box([-0.2, 0, -1], [norm(WALL_ENDS[i + 1] - WALL_ENDS[i]), 0.5, WALL_TOP]);
  stand(WALL_ENDS[1], WALL_ENDS[0]) {
    translate([12.7, 0, 2.9]) opening("pointed", 1.25, 1.55, depth = 0.2, fill = "sash-window", ring = "brick", ring_width = 0.16, rise = 0.5);
    translate([3.9, 0, 1.6]) opening("pointed", 2.2, 2.5, depth = 1.2, sides = "stone", ring = "stone", ring_width = 0.3, rise = 1);
  }
}

// Past its high part the wall goes on lower, along the path. How far is a guess from a photograph taken on the beach
LOW_WALL = [[-3.6, 28], [-7, 34], [-12, 42], [-16, 46]];
for (i = [0 : 2]) stand(LOW_WALL[i + 1], LOW_WALL[i]) {
  material(FLINT) box([-0.2, 0, 1.5], [norm(LOW_WALL[i + 1] - LOW_WALL[i]), 0.45, 4.6]);
  material(FLINT) for (k = [0.1 : 0.42 : norm(LOW_WALL[i + 1] - LOW_WALL[i]) - 0.2]) translate([k, 0.22, 4.6]) scale([1, 1.3, 1.1]) sphere(r = 0.17, $fn = 6);
}
// The end of the high part slopes down to it
material(FLINT) stand(WALL_ENDS[2], WALL_ENDS[1]) translate([-1.9, 0, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(0.5) polygon([[0, 1.5], [2, 1.5], [2, WALL_TOP], [0, 4.6]]);

// Iron gates stand open inside the archway
material("black-iron") for (s = [-1, 1]) let (y = 13.1 + s * 1.1) {
  for (i = [0 : 7]) box([2.2 + 0.15 * i, y - 0.02, 1.75], [2.23 + 0.15 * i, y + 0.02, 3.3 + 0.07 * (7 - i)]);
  for (z = [1.85, 2.5, 3.2]) box([2.2, y - 0.02, z], [3.3, y + 0.02, z + 0.05]);
}

// A row of cobbles stands on top of the garden wall
material(FLINT) for (i = [0, 1]) stand(WALL_ENDS[i + 1], WALL_ENDS[i])
  for (k = [0.1 : 0.42 : norm(WALL_ENDS[i + 1] - WALL_ENDS[i]) - 0.3])
    translate([k + 0.15, 0.25, WALL_TOP]) scale([1, 1.3, 1.1]) sphere(r = 0.17, $fn = 6);

// The wall beside the tea garden, with battlements
openings() {
  material(FLINT) stand(TEA_WALL[0], TEA_WALL[1]) difference() {
    box([0, 0, 1.5], [norm(TEA_WALL[1] - TEA_WALL[0]), 0.45, 6.3]);
    for (k = [0.9 : 1.7 : 14]) box([k, -1, 5.8], [k + 1, 1, 7]);
  }
  stand(TEA_WALL[0], TEA_WALL[1]) translate([3.6, 0, 3]) opening("pointed", 0.95, 2.05, depth = 1, sides = "brick", ring = "brick", ring_width = 0.2, rise = 0.5);
}

// The wooden railing on the edge of the path up from the beach. It follows the ground in the survey
material("dark-timber") for (i = [0 : len(RAILING) - 2]) {
  from = RAILING[i]; to = RAILING[i + 1]; posts = round(norm(to - from) / 1.8);
  for (k = [0 : posts]) translate(from + (to - from) * k / posts) box([-0.06, -0.06, -0.6], [0.06, 0.06, 1.15]);
  for (up = [0.35, 0.7, 1.05]) bar(from + [0, 0, up], to + [0, 0, up], 0.09);
}

// The lean-to beside the top of the stair
openings() {
  lean_to(LEAN_TO[0], LEAN_TO[1], LEAN_TO[2], LEAN_TO[3], walls = FLINT, roof = "slate", up = "x", base = -1.5);
  stand([LEAN_TO[1].x, LEAN_TO[1].y], [LEAN_TO[0].x, LEAN_TO[1].y]) translate([1.3, 0, -0.4]) opening("round", 0.95, 2.1, fill = "door", sides = "brick");
}

// The walls that hold up the cliff
openings() {
  material(FLINT) difference() {
    box([TERRACE[0].x, TERRACE[0].y, SHORE], [TERRACE[1].x, TERRACE[1].y, TERRACE[2]]);
    box([TERRACE[0].x + 0.4, TERRACE[0].y + 0.4, 0.3], [TERRACE[1].x + 1, TERRACE[1].y + 1, 3]);
  }
  stand(TERRACE[0], [TERRACE[1].x, TERRACE[0].y]) translate([3.2, 0, -3.6]) opening("pointed", 1, 2.1, depth = 0.2, fill = "sash-window", sides = "stone", sill = "stone");
}

// The refreshment kiosk, on a deck beside the stair to the beach
material(FLINT) box([KIOSK[0].x + 0.4, KIOSK[0].y, SHORE], [KIOSK[1].x, KIOSK[1].y, -8.2]);
material("dark-timber") {
  box([KIOSK[0].x, KIOSK[0].y, -8.2], [KIOSK[1].x, KIOSK[1].y, -8]);
  box([KIOSK[0].x + 1.6, KIOSK[0].y + 0.3, -8], [KIOSK[1].x, KIOSK[1].y, KIOSK[2]]);
  box([KIOSK[0].x - 0.3, KIOSK[0].y - 0.3, KIOSK[2]], [KIOSK[1].x + 0.2, KIOSK[1].y, KIOSK[2] + 0.18]);
  for (y = [KIOSK[0].y + 0.1, KIOSK[1].y - 0.2]) box([KIOSK[0].x, y, -8], [KIOSK[0].x + 0.12, y + 0.12, KIOSK[2]]);
  for (h = [-7.5, -7]) bar([KIOSK[0].x + 0.05, KIOSK[0].y, h], [KIOSK[0].x + 0.05, KIOSK[1].y, h], 0.08);
  for (i = [0 : 17]) box([-2.4, KIOSK[1].y + 0.32 * i, -8.2 - 0.22 * i], [-1.25, KIOSK[1].y + 0.32 * i + 0.34, -8.12 - 0.22 * i]);
  for (x = [-2.4, -1.3]) for (h = [0, 0.95]) bar([x, KIOSK[1].y, -8.2 + h], [x, KIOSK[1].y + 5.7, -12.1 + h], 0.1);
  box([-2.4, KIOSK[1].y - 1.3, -8.2], [KIOSK[0].x + 0.2, KIOSK[1].y, -8]);
}
