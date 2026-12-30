use <openheritage-1.scad>

// The two glasshouses against the north wall of the physic garden, with the sheds behind the bigger one. The plan and
// the heights are from the laser survey, and the rest is from two photographs. Zero and the turn are the orangery's.
GROUND = -3.3;
WALL_Y = 43.2;
BIG = [30.6, 39.6];           // from end to end
BIG_FRONT = [39.3, -2.15];    // the front of its roof, and the height there
BIG_TOP = -0.1;
SMALL = [15.6, 27];
SMALL_FRONT = [39.5, -2.45];
SMALL_TOP = -1.4;
SHED = [28.2, 40.2];          // behind the wall
SHED_BACK = [47.6, -2.4];
CHIMNEY = [29.2, 43];
CHIMNEY_TOP = 2;

module glasshouse(ends, front, top) {
  length = ends[1] - ends[0];
  deep = WALL_Y - front[0];
  // Low brick walls in front and brick gables
  material("brick") {
    box([ends[0], front[0], GROUND - 0.4], [ends[1], front[0] + 0.24, front[1] - 0.05]);
    for (x = [ends[0] - 0.12, ends[1] - 0.12]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.24)
      polygon([[front[0], GROUND - 0.4], [WALL_Y, GROUND - 0.4], [WALL_Y, top + 0.1], [front[0], front[1] + 0.1]]);
  }
  translate([ends[0], front[0] - 0.12, front[1]]) rotate([atan2(top - front[1], deep), 0, 0]) let (slope = norm([deep, top - front[1]])) {
    material("glass") translate([0.12, 0, 0]) cube([length - 0.24, slope, 0.05]);
    material("white-paint") {
      for (i = [0 : round(length / 0.5)]) translate([0.12 + (length - 0.3) * i / round(length / 0.5), 0, 0.04]) cube([0.05, slope, 0.05]);
      for (k = [0, 0.5, 1]) translate([0.12, (slope - 0.1) * k, 0.03]) cube([length - 0.24, 0.1, 0.07]);
    }
  }
}
glasshouse(BIG, BIG_FRONT, BIG_TOP);
glasshouse(SMALL, SMALL_FRONT, SMALL_TOP);
material("brick") box([SMALL[0] - 0.1, WALL_Y, GROUND - 0.4], [SHED[0], WALL_Y + 0.35, SMALL_TOP + 0.15]);
// The west end, in brick, with the chimney
lean_to([28.2, 40], [30.55, WALL_Y], -1.5, -0.3, walls = "brick", roof = "slate", up = "y", base = GROUND - 0.4);
material("brick") {
  box([CHIMNEY[0] - 0.42, CHIMNEY[1] - 0.3, GROUND], [CHIMNEY[0] + 0.42, CHIMNEY[1] + 0.35, CHIMNEY_TOP - 0.5]);
  box([CHIMNEY[0] - 0.33, CHIMNEY[1] - 0.24, CHIMNEY_TOP - 0.6], [CHIMNEY[0] + 0.33, CHIMNEY[1] + 0.29, CHIMNEY_TOP]);
}
material("stone") translate([CHIMNEY[0], CHIMNEY[1], CHIMNEY_TOP]) turned([[0.2, 0], [0.16, 0.1], [0.14, 0.55], [0.19, 0.62], [0.17, 0.7]], sides = 8);
openings() {
  lean_to([SHED[0], WALL_Y + 0.3], [SHED[1], SHED_BACK[0]], SHED_BACK[1], -0.1, walls = "brick", roof = "brown-clay-tile", up = "-y", base = GROUND - 1.3);
  stand([SHED[1], SHED_BACK[0]], [SHED[0], SHED_BACK[0]]) for (x = [2, 6, 10]) translate([x, 0, GROUND - 0.9]) opening("flat", 0.95, 1.5, fill = "door", sides = "brick");
}
