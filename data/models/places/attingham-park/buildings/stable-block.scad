// The stable block. Lengths are in metres. x runs along the south front, from the west to the east, and y runs back to the
// north. Zero is near the middle of the yard, at the height of the ground outside, 53.8 m above the sea. Every wall, ridge
// and chimney is where the laser survey found it, unless a line says something else.

use <openheritage-1.scad>

// The outside of the square of ranges, and its yard.
WEST = -24.4;
EAST = 22.9;
SOUTH = -33.8;
NORTH = 35.2;
YARD = [[-16.3, -26.3], [15.2, 28]];
EAVES = 5.2;
RIDGE = 7.1;
// The corner pavilions, each [from, to].
CORNERS = [[[-24.9, -34.1], [-17.3, -26]], [[15.2, -34.1], [22.9, -26]], [[-24.4, 27.6], [-16.8, 35.6]], [[15.9, 28.4], [23.4, 35.5]]];
CORNER_WALL = 7.3;
CORNER_TOP = 8.8;
// The pavilion in the middle of the south front.
GATE = [[-6.3, -34.3], [4.9, -25.4]];
GATE_WALL = 8;
GATE_ROOF = 6.6;
// The higher house in the middle of the east range, facing the drive.
HOUSE = [[15, -12.6], [23.5, 12.4]];
HOUSE_EAVES = 6.6;
HOUSE_RIDGE = 8.35;
HOUSE_PORCH = [[21, -5.2], [25.9, 5.2]];
HOUSE_PORCH_TOP = 7.1;
// The coach house, which stands out further.
COACH = [[22, 10.6], [27.2, 24.4]];
COACH_EAVES = 5;
COACH_RIDGE = 6.4;
COACH_MIDDLE = [[22, 13.9], [28.5, 20.5]];
COACH_MIDDLE_WALL = 8;
COACH_MIDDLE_ROOF = 6.8;
// The low modern room against the east side, and the glazed one in the yard.
LOW = [[22.4, -26.8], [34.2, -9]];
LOW_TOP = 3.5;
GLAZED = [[7.9, 3], [15.2, 14.2]];
GLAZED_LOW = 2.3;
GLAZED_TOP = 3;
STONE = "ashlar";

function middle(a, b) = (a + b) / 2;

// A hipped roof over a rectangle, with no walls.
module hipped(from, to, low, high, along = "x") material("slate") {
  short = min(to[0] - from[0], to[1] - from[1]) / 2;
  hull() {
    box([from[0], from[1], low - 0.15], [to[0], to[1], low]);
    if (along == "x") box([from[0] + short - 0.05, middle(from[1], to[1]) - 0.05, low], [to[0] - short + 0.05, middle(from[1], to[1]) + 0.05, high]);
    else box([middle(from[0], to[0]) - 0.05, from[1] + short - 0.05, low], [middle(from[0], to[0]) + 0.05, to[1] - short + 0.05, high]);
  }
}
// A wall that stands up round the edge of a flat roof.
module parapet(from, to, low, high, thick = 0.4) difference() {
  box([from[0], from[1], low], [to[0], to[1], high]);
  box([from[0] + thick, from[1] + thick, low - 1], [to[0] - thick, to[1] - thick, high + 1]);
}

module ranges() {
  house([WEST + 0.3, SOUTH], [EAST, YARD[0][1]], EAVES, RIDGE, "brick", "slate", along = "x", overhang = 0.12);
  house([WEST + 0.3, YARD[1][1]], [EAST, NORTH], EAVES, RIDGE - 0.1, "brick", "slate", along = "x", overhang = 0.12);
  house([WEST + 0.3, SOUTH + 3], [YARD[0][0], NORTH - 3], EAVES, RIDGE, "brick", "slate", along = "y", overhang = 0.12);
  house([YARD[1][0], SOUTH + 3], [EAST, NORTH - 3], EAVES, RIDGE, "brick", "slate", along = "y", overhang = 0.12);
  // The middle of the west side stands up in a parapet.
  material("brick") box([WEST - 0.1, -3.3, -0.5], [WEST + 1.2, 5, RIDGE + 0.05]);
  material("slate") box([WEST + 1, -3.1, EAVES], [WEST + 4.2, 4.8, RIDGE - 0.1]);
}
module corners() for (c = CORNERS) {
  material("brick") box([c[0][0], c[0][1], -0.5], [c[1][0], c[1][1], CORNER_WALL - 0.25]);
  material(STONE) box([c[0][0] - 0.2, c[0][1] - 0.2, CORNER_WALL - 0.3], [c[1][0] + 0.2, c[1][1] + 0.2, CORNER_WALL]);
  hipped(c[0], c[1], CORNER_WALL, CORNER_TOP);
}
module gate() {
  material("brick") box([GATE[0][0], GATE[0][1], -0.5], [GATE[1][0], GATE[1][1], GATE_ROOF]);
  material("lead") box([GATE[0][0] + 0.2, GATE[0][1] + 0.2, GATE_ROOF - 0.1], [GATE[1][0] - 0.2, GATE[1][1] - 0.2, GATE_ROOF + 0.02]);
  material(STONE) parapet(GATE[0], GATE[1], GATE_ROOF - 0.8, GATE_WALL);
}
module east_house() {
  material("brick") box([HOUSE[0][0], HOUSE[0][1], -0.5], [HOUSE[1][0], HOUSE[1][1], HOUSE_EAVES]);
  hipped([HOUSE[0][0] - 0.1, HOUSE[0][1] - 0.1], [HOUSE[1][0] + 0.1, HOUSE[1][1] + 0.1], HOUSE_EAVES, HOUSE_RIDGE, "y");
  material("brick") box([HOUSE_PORCH[0][0], HOUSE_PORCH[0][1], -0.5], [HOUSE_PORCH[1][0], HOUSE_PORCH[1][1], HOUSE_PORCH_TOP]);
  material("lead") box([HOUSE_PORCH[0][0], HOUSE_PORCH[0][1] + 0.2, HOUSE_PORCH_TOP - 0.1], [HOUSE_PORCH[1][0] - 0.2, HOUSE_PORCH[1][1] - 0.2, HOUSE_PORCH_TOP + 0.03]);
  for (c = [[19.2, -1.5], [19.2, 2.4], [19.2, -12.7], [19.2, 14.5]]) translate([c[0], c[1], HOUSE_EAVES]) chimney([1.7, 0.8], abs(c[1]) < 5 ? 3 : 2.4, pots = 2);
}
module coach_house() {
  house(COACH[0], COACH[1], COACH_EAVES, COACH_RIDGE, "brick", "slate", along = "y", overhang = 0.1);
  material("brick") box([COACH_MIDDLE[0][0], COACH_MIDDLE[0][1], -0.5], [COACH_MIDDLE[1][0], COACH_MIDDLE[1][1], COACH_MIDDLE_ROOF]);
  material("brick") for (y = [COACH_MIDDLE[0][1], COACH_MIDDLE[1][1] - 0.7])
    box([24, y, COACH_MIDDLE_ROOF - 0.2], [25.6, y + 0.7, COACH_MIDDLE_WALL]);
  material("lead") box([22.1, 14.1, COACH_MIDDLE_ROOF - 0.05], [28.3, 20.3, COACH_MIDDLE_ROOF + 0.03]);
}
module low_rooms() {
  material("brick") box([LOW[0][0], LOW[0][1], -0.5], [LOW[1][0], LOW[1][1], LOW_TOP - 0.1]);
  material("lead") box([LOW[0][0], LOW[0][1] - 0.1, LOW_TOP - 0.2], [LOW[1][0] + 0.1, LOW[1][1] + 0.1, LOW_TOP]);
  material("glass") hull() {
    box([GLAZED[0][0], GLAZED[0][1], -0.8], [GLAZED[1][0], GLAZED[1][1], GLAZED_LOW]);
    box([11.2, GLAZED[0][1], 0], [11.6, GLAZED[1][1], GLAZED_TOP]);
  }
}

ranges();
corners();
gate();
east_house();
coach_house();
low_rooms();
