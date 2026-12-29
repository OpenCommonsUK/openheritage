// Deer barn: a brick barn with a hay loft, and a low lean-to on three sides with arches for the deer to walk in.
// Lengths are in metres. x runs along the ridge, and the lean-to goes round the end at plus x. From the laser survey.

use <openheritage-1.scad>

BARN = [[-7, -2.95], [3.9, 3.35]];
OUT = [6.6, 6.1];         // how far the lean-to reaches, along and across
EAVES = 5.6;
RIDGE = 7.55;
LOW = 2.15;               // eaves of the lean-to
HIGH = 3.9;               // where it meets the barn
MID = (BARN[0][1] + BARN[1][1]) / 2;

module side_arch() opening("segmental", 1.35, 1.75, depth = 0.3, fill = "shadow", sides = "shadow", ring = "limewashed-brick", ring_width = 0.22, rise = 0.5);
module arch_way() opening("segmental", 2.05, 1.6, depth = 0.3, fill = "shadow", sides = "limewashed-brick", ring = "limewashed-brick", ring_width = 0.22, rise = 0.55);
module lean_ring() {
  material("limewashed-brick") difference() {
    box([BARN[0][0], MID - OUT[1], -0.5], [OUT[0], MID + OUT[1], LOW]);
  }
  material("stone-slate") hull() {
    box([BARN[0][0], MID - OUT[1] - 0.2, LOW - 0.02], [OUT[0] + 0.2, MID + OUT[1] + 0.2, LOW + 0.08]);
    box([BARN[0][0], BARN[0][1], HIGH - 0.1], [BARN[1][0], BARN[1][1], HIGH]);
  }
}
openings() {
  union() {
    house(BARN[0], BARN[1], EAVES, RIDGE, walls = "garden-brick", roof = "stone-slate", overhang = 0.12);
    lean_ring();
  }
  stand([-7, MID - OUT[1]], [OUT[0], MID - OUT[1]]) for (x = [2.8, 9]) translate([x, 0, 0]) side_arch();
  stand([OUT[0], MID - OUT[1]], [OUT[0], MID + OUT[1]]) for (x = [2.4, 6.1, 9.8]) translate([x, 0, 0]) arch_way();
  stand([OUT[0], MID + OUT[1]], [-7, MID + OUT[1]]) for (x = [4.6, 10.8]) translate([x, 0, 0]) side_arch();
  stand([-7, BARN[1][1]], [-7, BARN[0][1]]) translate([3.15, 0, 3]) opening("flat", 1.2, 1.9, depth = 0.12, fill = "timber", sides = "old-brick");
}
// The round window in the gable, with a brick ring
stand([BARN[1][0], BARN[0][1]], [BARN[1][0], BARN[1][1]]) translate([3.15, 0, 5.35]) {
  material("darkened-stone") slab(0.05, 0.06) circle(0.6, $fn = 28);
  material("shadow") slab(0.05, 0.08) circle(0.44, $fn = 28);
}
// Slits that let air into the hay loft
material("shadow") for (side = [[BARN[0], [BARN[1][0], BARN[0][1]]], [BARN[1], [BARN[0][0], BARN[1][1]]]])
  stand(side[0], side[1]) for (i = [0 : 8]) translate([0.9 + 1.14 * i, 0, 0]) slab(0.05, 0.02) translate([-0.05, 4.6]) square([0.1, 0.55]);
// Stone along the hips of the lean-to, and copings on the gables
material("darkened-stone") {
  for (side = [[BARN[0][1], MID - OUT[1] - 0.2], [BARN[1][1], MID + OUT[1] + 0.2]]) bar([BARN[1][0], side[0], HIGH], [OUT[0] + 0.2, side[1], LOW + 0.1], 0.2);
  for (x = [BARN[0][0] - 0.1, BARN[1][0] - 0.15]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.25)
    polygon([[BARN[0][1] - 0.18, EAVES - 0.05], [MID, RIDGE + 0.02], [BARN[1][1] + 0.18, EAVES - 0.05], [BARN[1][1] + 0.18, EAVES + 0.08], [MID, RIDGE + 0.15], [BARN[0][1] - 0.18, EAVES + 0.08]]);
}
