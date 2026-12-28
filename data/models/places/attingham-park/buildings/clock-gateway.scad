// The courtyard behind the mansion: its gateway with the clock, the walls beside it, and the two square pavilions at the
// corners. Lengths are in metres. x runs along the wall from the west to the east, and y runs to the north, away from the
// house. Zero is under the gateway, at the height of the courtyard, 48.6 m above the sea. The walls and roofs are where the
// laser survey found them, except for the top of the gateway, which no beam came back from.

use <openheritage-1.scad>

GATE = [[-5.6, -2.2], [5, 2.2]];
GATE_CORNICE = 7.5;
WALLS = [-39.3, 40];     // the outside of the courtyard, west and east
WALL_TOP = 4.9;
WALL_THICK = 0.5;
HOUSE_END = -36;         // where the side walls meet the wings of the house
PAVILIONS = [[[-40.2, -8.2], [-30.8, 0.6]], [[31.6, -8.4], [40.1, 0]]];
PAVILION_EAVES = 7.6;
PAVILION_TOP = 9.4;
STONE = "ashlar";

module wall(from, to) {
  material("brick") box([from[0], from[1], -0.8], [to[0], to[1], WALL_TOP - 0.15]);
  material(STONE) box([from[0] - 0.08, from[1] - 0.08, WALL_TOP - 0.16], [to[0] + 0.08, to[1] + 0.08, WALL_TOP]);
}

module gateway() {
  material(STONE) difference() {
    box([GATE[0][0], GATE[0][1], -0.5], [GATE[1][0], GATE[1][1], GATE_CORNICE]);
    translate([-0.35, GATE[0][1] - 1, 0]) slab(8) arch("round", 3, 4.4);
  }
  material(STONE) box([GATE[0][0] - 0.3, GATE[0][1] - 0.3, GATE_CORNICE - 0.3], [GATE[1][0] + 0.3, GATE[1][1] + 0.3, GATE_CORNICE]);
}
module pavilion(from, to) {
  material(STONE) box([from[0], from[1], -0.6], [to[0], to[1], PAVILION_EAVES - 0.2]);
  material(STONE) box([from[0] - 0.3, from[1] - 0.3, PAVILION_EAVES - 0.35], [to[0] + 0.3, to[1] + 0.3, PAVILION_EAVES]);
  material("slate") hull() {
    box([from[0] - 0.25, from[1] - 0.25, PAVILION_EAVES - 0.1], [to[0] + 0.25, to[1] + 0.25, PAVILION_EAVES]);
    translate([(from[0] + to[0]) / 2, (from[1] + to[1]) / 2, PAVILION_TOP - 0.1]) cylinder(r = 0.1, h = 0.1);
  }
}

gateway();
for (p = PAVILIONS) pavilion(p[0], p[1]);
wall([PAVILIONS[0][1][0] - 0.1, -0.25], [GATE[0][0] + 0.1, 0.25]);
wall([GATE[1][0] - 0.1, -0.25], [PAVILIONS[1][0][0] + 0.1, 0.25]);
wall([WALLS[0] - WALL_THICK, HOUSE_END], [WALLS[0], PAVILIONS[0][0][1] + 0.1]);
wall([WALLS[1] - 1, HOUSE_END], [WALLS[1] - 1 + WALL_THICK, PAVILIONS[1][0][1] + 0.1]);
