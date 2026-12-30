use <openheritage-1.scad>

// In the frame of the ironworks (see balance-tower.scad), which is this file's own zero too. Heights are above 350 m.
FRONT = -11.6;
BACK = 11.6;
LEFT = -13.6;             // the foundry's outer wall
VALLEY = 0.8;             // where the two roofs meet
RIGHT = 14.6;             // the cast house's outer wall
F_RIDGE = [-6.4, 10.4];   // the foundry's ridge: u and height
C_RIDGE = [7.6, 9.4];     // the cast house's
F_EAVES = 6.2;
V_EAVES = 6.7;
C_EAVES = 6.1;
GROUND = -0.6;
WALL = "dark-rubble";
SIDE = "brown-rubble";
TRIM = "worn-grey-stone";
ROOF = "carriage-red";
WOOD = "larch-boards";
OLDWOOD = "grey-boards";
THICK = 0.7;

FOUNDRY = [[LEFT, F_EAVES], F_RIDGE, [VALLEY, V_EAVES]];
CAST = [[VALLEY, V_EAVES], C_RIDGE, [RIGHT, C_EAVES]];

module gable(top) polygon([[top[0][0], GROUND], [top[2][0], GROUND], top[2], top[1], top[0]]);
module end_wall(top, v) material(WALL) translate([0, v + THICK, 0]) rotate([90, 0, 0]) linear_extrude(THICK) gable(top);
module front(u, z) translate([u, FRONT, z]) children();

// A hole through the front wall, with a ring of dressed stone
module hole(u, z, kind, wide, high, rise) front(u, z) opening(kind, wide, high, depth = 1.2, sides = TRIM, rise = rise);
module ring(u, z, kind, wide, high, band, rise, proud = 0.07) front(u, z) material(TRIM) slab(0.3, proud) difference() {
  arch(kind, wide + band * 2, high + band, is_undef(rise) ? undef : rise + band * 0.8);
  arch(kind, wide, high, rise);
}
module leaf(u, z, kind, wide, high, wood) front(u, z) material(wood) translate([0, 0.45, 0]) slab(0.1) arch(kind, wide, high);
module eye(u, z, wood) {
  front(u, z) material("brick") slab(0.3, 0.05) difference() { circle(0.72, $fn = 20); circle(0.5, $fn = 20); }
  front(u, z) material(wood) translate([0, 0.4, 0]) slab(0.1) circle(0.55, $fn = 20);
}

module roof(top, over) material(ROOF) for (i = [0, 1]) let (a = top[i], b = top[i + 1])
  translate([0, BACK + 0.15, 0]) rotate([90, 0, 0]) linear_extrude(BACK - FRONT + 0.45)
    polygon([a + (i == 0 ? over[0] : [0, 0]), b + (i == 1 ? over[1] : [0, 0]),
      b + (i == 1 ? over[1] : [0, 0]) + [0, 0.12], a + (i == 0 ? over[0] : [0, 0]) + [0, 0.12]]);

// The sheets of iron, as fine ridges down the slope
module ribs(top) material(ROOF) for (i = [0, 1], v = [FRONT - 0.2 : 0.75 : BACK]) let (a = top[i], b = top[i + 1]) bar([a[0], v, a[1] + 0.13], [b[0], v, b[1] + 0.13], 0.07);
ribs(FOUNDRY);
ribs(CAST);

module side(u, eaves, out) material(SIDE) box([u - (out > 0 ? THICK : 0), FRONT, GROUND], [u + (out > 0 ? 0 : THICK), BACK, eaves]);

difference() {
  union() {
    end_wall(FOUNDRY, FRONT);
    end_wall(CAST, FRONT);
    end_wall(FOUNDRY, BACK - THICK);
    end_wall(CAST, BACK - THICK);
    side(LEFT, F_EAVES, -1);
    side(RIGHT, C_EAVES, 1);
    material(SIDE) box([VALLEY - 0.35, FRONT, GROUND], [VALLEY + 0.35, BACK, V_EAVES]);
  }
  material(TRIM) {
    // The foundry
    front(-12.2, GROUND) slab(3) translate([0, 0]) arch("round", 1.5, 3.7);
    front(-6.5, GROUND) slab(3) arch("segmental", 7.4, 5.3, 3.5);
    front(-0.6, GROUND) slab(3) arch("flat", 1.5, 3.1);
    front(-6.4, 7.35) slab(3) arch("round", 0.85, 1.7);
    for (u = [-9.8, -2.9]) front(u, 7.7) slab(3) circle(0.5, $fn = 20);
    // The cast house
    front(3.5, 0.2) slab(3) arch("round", 2.2, 2.9);
    front(7.6, 0) slab(3) arch("round", 3.5, 4.1);
    front(11.8, 0.2) slab(3) arch("round", 2.2, 2.9);
    front(7.6, 6.6) slab(3) arch("round", 0.95, 1.8);
    for (u = [5, 10.2]) front(u, 6.95) slab(3) circle(0.5, $fn = 20);
  }
  // The low arch, the doorway and the small windows in the cast house's long side, and the slits in the foundry's
  material(TRIM) stand([RIGHT, FRONT], [RIGHT, BACK]) {
    translate([7.4, 0, 0.6]) slab(1) arch("segmental", 3.4, 2.4, 1.5);
    translate([22, 0, 1]) slab(1) arch("round", 1.2, 2.1);
    for (x = [11.6, 15.6]) translate([x, 0, 4.3]) slab(1) arch("flat", 0.7, 0.9);
  }
  material(TRIM) stand([LEFT, BACK], [LEFT, FRONT]) for (x = [14.5, 17, 19.5]) translate([x, 0, 4.2]) slab(1) arch("pointed", 0.4, 0.9);
}

ring(-12.2, GROUND, "round", 1.5, 3.7, 0.4);
ring(-6.5, GROUND, "segmental", 7.4, 5.3, 0.55, 3.5);
ring(3.5, 0.2, "round", 2.2, 2.9, 0.4);
ring(7.6, 0, "round", 3.5, 4.1, 0.5);
ring(11.8, 0.2, "round", 2.2, 2.9, 0.4);
front(-10.4, GROUND) material(TRIM) slab(0.2, 0.06) difference() { arch("round", 2, 3.9); arch("round", 1.3, 3.5); } // a blocked arch
for (u = [LEFT + 0.35, RIGHT - 0.35]) front(u, GROUND) material(TRIM) slab(0.3, 0.05) arch("flat", 0.75, 6.4);        // corner stones
material("darkened-stone") box([LEFT - 0.05, FRONT - 0.14, 6.15], [RIGHT + 0.05, FRONT + 0.1, 6.45]);                   // the band across both

for (u = [3.5, 11.8]) leaf(u, 0.2, "round", 2.3, 2.95, WOOD);
leaf(7.6, 0, "round", 3.6, 4.15, "larch-boards");
front(7.6, 6.6) material(WOOD) translate([0, 0.4, 0]) slab(0.1) arch("round", 1, 1.85);
front(-6.4, 7.35) material("brick") slab(0.3, 0.05) difference() { arch("round", 1.3, 1.95); arch("round", 0.85, 1.7); }
front(7.6, 6.6) material("brick") slab(0.3, 0.05) difference() { arch("round", 1.4, 2.05); arch("round", 0.95, 1.8); }
eye(-9.8, 7.7, "shadow");
eye(-2.9, 7.7, "shadow");
eye(5, 6.95, WOOD);
eye(10.2, 6.95, WOOD);
for (u = [-7.7, -5.1]) material("black-iron") box([u - 0.12, FRONT - 0.3, 5.1], [u + 0.12, FRONT, 6.5]);               // iron brackets
material(TRIM) stand([RIGHT, FRONT], [RIGHT, BACK]) translate([7.4, 0, 0.6]) slab(0.3, 0.06)
  difference() { arch("segmental", 4.2, 2.85, 1.8); arch("segmental", 3.4, 2.4, 1.5); }
material(OLDWOOD) stand([RIGHT, FRONT], [RIGHT, BACK]) translate([7.4, 0.35, 0.6]) slab(0.1) arch("segmental", 3.5, 2.45, 1.5);

roof(FOUNDRY, [[-0.35, -0.25], [0, 0]]);
roof(CAST, [[0, 0], [0.35, -0.24]]);
material("gravel") box([LEFT + 0.3, FRONT + 0.3, GROUND - 0.2], [RIGHT - 0.3, BACK - 0.3, 0]);
// The dark inside, seen through the open arches
material("shadow") { box([LEFT + 0.8, FRONT + 3, 0], [VALLEY - 0.4, FRONT + 3.2, F_EAVES]); box([LEFT + 0.8, FRONT + 0.8, -0.1], [VALLEY - 0.4, FRONT + 3, 0.06]); }
