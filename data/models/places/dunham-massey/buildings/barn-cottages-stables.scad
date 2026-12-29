// A low brick range of stables, on the yard beside Barn Cottages.
// Lengths are in metres. x runs along the ridge. Heights are from the laser survey, and the front is measured from a photograph.

use <openheritage-1.scad>

FROM = [-6.7, -0.8];
TO = [6.3, 4.9];
EAVES = 4.3;
RIDGE = 5.8;
MID = (FROM[1] + TO[1]) / 2;
LOW_WINDOWS = [1.2, 4.5, 7.1, 10.8];

openings() {
  house(FROM, TO, EAVES, RIDGE - 0.2, walls = "brown-brick", roof = "stone-slate", overhang = 0.02, base = -0.3);
  stand(FROM, [TO[0], FROM[1]]) {
    translate([2.8, 0, 0.05]) opening("segmental", 0.95, 2, depth = 0.2, fill = "silvered-timber", ring = "grey-sandstone", ring_width = 0.38, rise = 0.25);
    translate([8.85, 0, 0.05]) opening("round", 1.15, 2.15, depth = 0.2, fill = "silvered-timber", ring = "grey-sandstone", ring_width = 0.45);
    for (x = LOW_WINDOWS) translate([x, 0, 0.95]) opening("flat", 1.35, 1, depth = 0.15, fill = "shadow", ring = "ashlar", ring_width = 0.07, sill = "darkened-stone");
    for (x = [1.2, 4.05, 6.75, 8.85, 11.05]) translate([x, 0, 3.22]) opening("flat", 0.5, 0.55, depth = 0.12, fill = "shadow", ring = "darkened-stone", ring_width = 0.17);
  }
  stand([TO[0], FROM[1]], TO) {
    translate([2.6, 0, 0.05]) opening("flat", 0.95, 2.05, depth = 0.15, fill = "timber", ring = "darkened-stone", ring_width = 0.2);
    translate([2.6, 0, 3.1]) opening("flat", 0.7, 1.1, depth = 0.12, fill = "timber", ring = "darkened-stone", ring_width = 0.15);
  }
}
material("white-paint") stand(FROM, [TO[0], FROM[1]]) for (x = LOW_WINDOWS, i = [-1 : 1]) translate([x + 0.34 * i, 0.08, 0.95]) cylinder(r = 0.02, h = 1, $fn = 5);
material("darkened-stone") for (x = [FROM[0] - 0.1, TO[0] - 0.2]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.3)
  polygon([[FROM[1] - 0.18, EAVES - 0.1], [MID, RIDGE + 0.02], [TO[1] + 0.18, EAVES - 0.1], [TO[1] + 0.18, EAVES + 0.1], [MID, RIDGE + 0.22], [FROM[1] - 0.18, EAVES + 0.1]]);
// The old stone roof, which has sagged between its timbers. How far is judged from the photograph
WAVE = [0.34, 0.24, 0.08, 0.16, 0.02, -0.06, -0.12, -0.02, 0.1, 0.03, 0.18, 0.28, 0.34];
EDGE = [0.04, 0.02, 0.05, 0, 0.04, 0.06, 0.02, 0.05, 0, 0.03, 0.05, 0.02, 0.04];
material("stone-slate") for (k = [0 : 11], side = [-1, 1]) let (step = (TO[0] - FROM[0]) / 12, foot = side < 0 ? FROM[1] - 0.16 : TO[1] + 0.16)
  hull() for (j = [k, k + 1]) translate([FROM[0] + step * j, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.01)
    polygon([[foot, EAVES - 0.12 + EDGE[j]], [foot, EAVES + EDGE[j] + 0.02], [(MID + foot) / 2, (EAVES + RIDGE) / 2 + 0.06 + 0.5 * WAVE[12 - j]], [MID, RIDGE + WAVE[j]], [MID, RIDGE - 0.1]]);
