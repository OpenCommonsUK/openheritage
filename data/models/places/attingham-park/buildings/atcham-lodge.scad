// The Atcham gateway: a great stone arch between two lodges. Lengths are in metres. x runs along the front, from the west to
// the east, and y runs back into the park. Zero is under the middle of the arch, at the height of the road, 47.5 m above the
// sea. The walls and roofs are where the laser survey found them.

use <openheritage-1.scad>

ARCH = [[-4.65, -0.4], [4.65, 2.9]];
ARCH_TOP = 9.7;
LODGES = [[-15.4, -6.3], [6.9, 16.2]];   // from the middle of the arch
LODGE_Y = [0.3, 5.6];
LODGE_TOP = 5.3;
ENDS = [[-19.4, -15.4], [16.2, 19.7]];
END_TOP = 3;
STONE = "ashlar";

module lodge(x) {
  material(STONE) box([x[0], LODGE_Y[0], -0.5], [x[1], LODGE_Y[1], LODGE_TOP - 0.1]);
  material(STONE) difference() {
    box([x[0] - 0.12, LODGE_Y[0] - 0.12, LODGE_TOP - 0.4], [x[1] + 0.12, LODGE_Y[1] + 0.12, LODGE_TOP]);
    box([x[0] + 0.3, LODGE_Y[0] + 0.3, LODGE_TOP - 0.1], [x[1] - 0.3, LODGE_Y[1] - 0.3, LODGE_TOP + 1]);
  }
}
module great_arch() material(STONE) {
  difference() {
    box([ARCH[0][0], ARCH[0][1], -0.5], [ARCH[1][0], ARCH[1][1], ARCH_TOP]);
    translate([0, -2, -0.6]) slab(8) arch("round", 4, 7.4);
  }
  box([ARCH[0][0] - 0.25, ARCH[0][1] - 0.25, ARCH_TOP - 1.3], [ARCH[1][0] + 0.25, ARCH[1][1] + 0.25, ARCH_TOP - 1]);
}

great_arch();
for (x = LODGES) lodge(x);
for (x = ENDS) material(STONE) box([x[0], LODGE_Y[0] + 0.4, -0.5], [x[1], LODGE_Y[1] - 0.4, END_TOP]);
material(STONE) box([LODGES[0][1] - 0.1, 0.8, -0.5], [ARCH[0][0] + 0.1, 1.4, 3.4]);
material(STONE) box([ARCH[1][0] - 0.1, 0.8, -0.5], [LODGES[1][0] + 0.1, 1.4, 3.4]);
