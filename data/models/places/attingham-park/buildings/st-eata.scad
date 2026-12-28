// St Eata's church, Atcham. Lengths are in metres. x runs along the church, from the tower in the west to the chancel in the
// east, and y runs to the north. Zero is in the nave, at the height of the churchyard, 48 m above the sea. The walls and the
// roof are where the laser survey found them.

use <openheritage-1.scad>

TOWER = [[-16.6, -1.5], [-8.6, 7.3]];
TOWER_TOP = 19.3;        // top of the parapet
TOWER_CAP = 21;          // top of the low pointed roof
NAVE = [[-8.8, -2], [20.1, 7.7]];
EAVES = 6;
RIDGE = 11.4;
PORCH = [[-6.9, -5.2], [-3, -1.8]];
PORCH_EAVES = 2.8;
PORCH_RIDGE = 4.6;
STONE = "red-sandstone";

module tower() {
  material(STONE) box([TOWER[0][0], TOWER[0][1], -0.5], [TOWER[1][0], TOWER[1][1], TOWER_TOP - 1]);
  material(STONE) difference() {
    box([TOWER[0][0] - 0.1, TOWER[0][1] - 0.1, TOWER_TOP - 1.3], [TOWER[1][0] + 0.1, TOWER[1][1] + 0.1, TOWER_TOP]);
    box([TOWER[0][0] + 0.4, TOWER[0][1] + 0.4, TOWER_TOP - 2], [TOWER[1][0] - 0.4, TOWER[1][1] - 0.4, TOWER_TOP + 1]);
  }
  material("lead") hull() {
    box([TOWER[0][0] + 0.5, TOWER[0][1] + 0.5, TOWER_TOP - 1.1], [TOWER[1][0] - 0.5, TOWER[1][1] - 0.5, TOWER_TOP - 0.9]);
    translate([-12.6, 2.9, TOWER_CAP - 0.1]) cylinder(r = 0.05, h = 0.1);
  }
}

tower();
house(NAVE[0], NAVE[1], EAVES, RIDGE, STONE, "brown-clay-tile", along = "x", overhang = 0.2);
house(PORCH[0], PORCH[1], PORCH_EAVES, PORCH_RIDGE, "timber", "brown-clay-tile", along = "y", overhang = 0.2);
