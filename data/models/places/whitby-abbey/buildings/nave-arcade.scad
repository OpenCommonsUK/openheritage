// Three arches of the abbey's nave, built up again against the wall by Abbey Lane. x runs along them, nearly east, and the front
// faces minus y, towards the church. Zero is in the middle at the foot of the front, 57.25 m above the sea. The length, the
// thickness, the places of the piers and the tops are from the laser surveys of 2016 and 2020. The arches, the shafts and the
// broken outline are measured on photograph commons-56331602, whose scale comes from those heights.

use <openheritage-1.scad>

STONE = "tawny-stone";
PIERS = [-7.7, -2.65, 2.45, 7.4];
FRONT = -0.45;
BACK = 1.35;
TOP = 4.4;                 // the level top: 61.65 m above the sea
SPRING = 0.35;             // where the arches begin. They rise almost from the grass

// The arch in five layers from front to back, each stepped in from the last: [from, to, half its width, its height]
ORDERS = [[FRONT, -0.15, 2.3, 3.98], [-0.15, 0.1, 2.02, 3.72], [0.1, 0.36, 1.76, 3.48], [0.36, 0.62, 1.5, 3.25],
          [0.62, 0.95, 1.76, 3.48], [0.95, BACK, 2.1, 3.8]];

// What is left of the top, along the wall
BROKEN = [[-8.75, 4.4], [-8.7, 4.72], [-8.05, 4.72], [-8.05, 5], [-7.2, 5], [-7.2, 4.78], [-6.75, 4.78], [-6.75, TOP],
          [-3.6, TOP], [-3.35, 4.7], [-3.0, 4.75], [-3, 5.35], [-1.6, 5.35], [-1.6, 4.78], [-1.15, 4.78], [-1.15, TOP],
          [1.6, TOP], [1.6, 4.75], [1.9, 4.75], [1.9, 5.4], [2.1, 5.4], [2.1, 5.75], [3, 5.75], [3, 5.45], [3.55, 5.45], [3.55, 4.95], [3.85, 4.8], [3.85, TOP],
          [6.45, TOP], [6.45, 4.75], [6.85, 4.75], [6.85, 5.15], [7.15, 5.15], [7.15, 5.5], [7.7, 5.5], [7.75, 5.1], [8, 5.05], [8.05, 4.6], [8.3, 4.5]];

// The broken ends, where the next arches began to spring. Deeper layers reach further
function west(k) = [[-7.95 - k * 0.09, -0.6], [-8 - k * 0.1, 0.9], [-8.2 - k * 0.12, 2.2], [-8.45 - k * 0.12, 3.2], [-8.8, 3.9]];
function east(k) = [[8.45, 4.1], [8.35, 3.7], [8.5, 3.3], [8.1 + k * 0.24, 2.9], [7.95 + k * 0.25, 2.3], [7.8 + k * 0.24, 1.4], [7.7 + k * 0.23, 0.5], [7.68 + k * 0.23, -0.6]];

module bays() for (i = [0 : 2]) translate([(PIERS[i] + PIERS[i + 1]) / 2, 0]) children();

module hole(half, high) { arch("pointed", half * 2, high, high - SPRING); translate([-half, -1]) square([half * 2, 1.05 + SPRING]); }

part("arches") {
  material(STONE) for (n = [0 : len(ORDERS) - 1]) let (o = ORDERS[n], k = min(n, 3)) translate([0, o[1] + 0.005, 0]) rotate([90, 0, 0]) linear_extrude(o[1] - o[0] + 0.01) difference() {
    // the pieces above the level top are not as thick as the wall
    polygon(concat(west(k), n < 4 ? BROKEN : [[-8.75, TOP], [8.3, TOP]], east(k)));
    bays() hole(o[2], o[3]);
  }
  material(STONE) {
    // a roll along the edge of each step, and a moulding over the outer arch
    for (n = [0 : 3]) let (o = ORDERS[n]) translate([0, o[0] + 0.05, 0]) rotate([90, 0, 0]) linear_extrude(0.14) bays() difference() {
      hole(o[2] + (n == 0 ? 0.12 : 0.05), o[3] + (n == 0 ? 0.16 : 0.06));
      hole(o[2] - 0.06, o[3] - 0.09);
      translate([-3, -2]) square([6, 2 + (n == 0 ? 1.1 : 0.3)]);
    }
    // three thin shafts on each pier, on a little corbel
    for (i = [0 : 3]) translate([PIERS[i], FRONT, 0]) {
      for (x = [-0.11, 0, 0.11]) translate([x, x == 0 ? -0.07 : -0.01, 2.1]) cylinder(r = 0.06, h = [4.95, 5.3, 5.7, 5.45][i] - 2.1, $fn = 10);
      translate([0, 0, 1.75]) cylinder(r1 = 0.03, r2 = 0.17, h = 0.3, $fn = 12);
      translate([0, 0, 2.05]) cylinder(r = 0.18, h = 0.09, $fn = 12);
    }
    // the string course along the level top
    box([-8.7, FRONT - 0.05, TOP - 0.1], [8.1, FRONT + 0.05, TOP + 0.02]);
  }
}

// The wall by the lane, which bows out behind the arches: [x, y, its top]. Its ends meet the wall in abbey-lane-wall.scad
LANE = [[-9.8, 1.12, 1.55], [-8.6, 1.6, 1.68], [-5, 1.9, 1.98], [0, 1.95, 2.22], [5, 2, 2.5], [7.2, 1.8, 2.6], [8.22, 1.28, 2.65]];
part("lane-wall") material("stained-rubble") for (i = [0 : len(LANE) - 2]) hull() for (k = [LANE[i], LANE[i + 1]])
  translate([k.x - 0.03, k.y - 0.45, -1.5]) cube([0.06, 0.45, k.z + 1.5]);
