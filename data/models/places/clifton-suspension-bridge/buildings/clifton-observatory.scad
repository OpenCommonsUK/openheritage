use <openheritage-1.scad>
// Clifton Observatory: the round tower of an old windmill and the low building round its foot
// x is east and y is north. Zero is the ground at the middle of the tower. Heights and walls are from the laser survey, and the round end of the low building is from OpenStreetMap.
STONE = "rubble";
TRIM = "weathered-stone";
WHITE = "cream-paint";
HIGH = 14.7;       // the top of the battlements
BAND = 11.5;       // where the painted top begins
WING = 4.35;       // the low building's flat roof
RIM = 5.25;        // the top of the wall round it
SIDES = [-100, -10, 80, 170];  // which way the windows face

function half(h) = 3.75 - 0.4 * h / BAND;     // the tower leans in a little
module tube(low, high, r, thick) translate([0, 0, low]) difference() { cylinder(r = r, h = high - low, $fn = 32); translate([0, 0, -1]) cylinder(r = r - thick, h = high - low + 2, $fn = 32); }

difference() {
  material(STONE) translate([0, 0, -0.8]) cylinder(r1 = half(-0.8), r2 = half(BAND), h = BAND + 0.8, $fn = 32);
  material(TRIM) for (a = SIDES) rotate(a) { translate([half(8) - 0.3, -0.55, 6.6]) cube([1, 1.1, 2.1]); translate([half(10) - 0.3, -0.35, 9.7]) cube([1, 0.7, 1.2]); }
  material(TRIM) for (a = [-45, 135]) rotate(a) translate([half(2) - 0.4, -0.55, a > 0 ? 0 : WING]) cube([1, 1.1, 2.2]);
}
material("casement-window") for (a = SIDES) rotate(a) { translate([half(8) - 0.38, -0.56, 6.58]) cube([0.08, 1.12, 2.14]); translate([half(10) - 0.38, -0.36, 9.68]) cube([0.08, 0.72, 1.24]); }
material("dark-timber") for (a = [-45, 135]) rotate(a) translate([half(2) - 0.46, -0.56, a > 0 ? 0 : WING]) cube([0.08, 1.12, 2.22]);
// The painted top on its small brackets, with windows between the battlements
R = half(BAND) + 0.32;
difference() {
  material(WHITE) tube(BAND, HIGH, R, 0.35);
  material(WHITE) for (i = [0 : 7]) rotate(i * 22.5) translate([-6, -0.4, HIGH - 1.35]) cube([12, 0.8, 3]);
}
material(WHITE) for (i = [0 : 31]) rotate(i * 11.25) translate([R - 0.4, -0.12, BAND - 0.42]) cube([0.36, 0.24, 0.45]);
material("sash-window") for (i = [0 : 15]) rotate(i * 22.5) translate([R - 0.42, -0.45, HIGH - 1.4]) cube([0.06, 0.9, 1.15]);
// A low lead roof, and the lantern of the camera obscura
material("lead") {
  translate([0, 0, HIGH - 0.35]) cylinder(r1 = R - 0.3, r2 = 0.9, h = 0.95, $fn = 32);
  translate([0, 0, HIGH - 0.6]) cylinder(r = R - 0.3, h = 0.26, $fn = 32);
  translate([0, 0, HIGH + 1.75]) cylinder(r1 = 0.85, r2 = 0.25, h = 0.45, $fn = 8);
  translate([0, 0, HIGH + 2.2]) cylinder(r = 0.25, h = 0.6, $fn = 8);
}
material("grey-paint") translate([0, 0, HIGH + 0.4]) cylinder(r = 0.72, h = 1.4, $fn = 8);

// The low building, whose far end is round, with a roof that people can sit on
OUTLINE = [[16.2, -7.4], [17.9, -9.6], [18.4, -11.8], [18.1, -13.9], [17.2, -15.2], [15.8, -16.4], [14, -16.7], [12.3, -16.4], [10.9, -15.6], [9.5, -14.4], [8.5, -12.9], [7.7, -11.7], [0.6, -4.8], [-1.6, -3.5], [-2, 3], [3.4, 3.4], [15, -7]];
module doorway(at, turn, wide, tall) translate(at) rotate(turn) { children(); }
DOORS = [[[18.25, -12.3], -5], [[6.3, 0.72], 138], [[13, -5.2], 138], [[4.2, -8.3], 226]];  // where, and which way they face
module door_shape(more) slab_arch(1.1 + more, 2.1 + more / 2);
module slab_arch(wide, tall) { translate([-wide / 2, 0]) square([wide, tall - wide / 2]); translate([0, tall - wide / 2]) circle(d = wide, $fn = 16); }
difference() {
  material(STONE) translate([0, 0, -1]) linear_extrude(RIM + 0.8) polygon(OUTLINE);
  material("lead") translate([0, 0, WING]) linear_extrude(3) offset(delta = -0.4) polygon(OUTLINE);
  material(TRIM) for (d = DOORS) translate(d[0]) rotate(d[1] == 138 ? 48 : d[1]) translate([-0.4, 0, -0.2]) rotate([90, 0, 90]) linear_extrude(3) slab_arch(1.1, 2.3);
}
material("dark-timber") for (d = DOORS) translate(d[0]) rotate(d[1] == 138 ? 48 : d[1]) translate([-0.45, 0, -0.2]) rotate([90, 0, 90]) linear_extrude(0.08) slab_arch(1.12, 2.31);
material(TRIM) translate([0, 0, WING + 0.05]) linear_extrude(0.2) difference() { offset(delta = 0.12) polygon(OUTLINE); offset(delta = -0.2) polygon(OUTLINE); }
material("lead") translate([0, 0, RIM - 0.2]) linear_extrude(0.12) difference() { offset(delta = 0.08) polygon(OUTLINE); offset(delta = -0.42) polygon(OUTLINE); }

// The glass porch of the cafe
translate([3.4, 3.4]) rotate(-42) {
  material("glass-wall") box([0.3, -0.5, 0], [6.6, 2.6, 2.45]);
  material("portland-stone") for (x = [0.2, 6.4]) box([x, 2.35, -0.6], [x + 0.35, 2.7, 2.45]);
  material("grey-paint") box([0, -0.5, 2.45], [6.95, 2.95, 2.7]);
}
