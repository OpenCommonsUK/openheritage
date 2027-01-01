// The wall between the court and the abbey's field, which is about four metres higher. y runs along it, nearly north, and it
// faces minus x, to the court. Zero is 50.5 m above the sea. The line, the tops and the piers are laser points of 2020.

use <openheritage-1.scad>

OLD = "stained-rubble";       // the golden stones below
NEW = "worn-grey-stone";      // the greyer courses above the ledge
LEDGE = 3.95;                 // 54.45 m above the sea
TOP = 5.1;                    // 55.6 m above the sea
SOUTH = -49;
JOG = 4.7;                    // where the high part ends
// The lower part beyond it, as far as the lodge: [y, the wall's middle, its top]
NORTH = [[JOG, 0.05, 4.35], [12, 0.12, 4.22], [20, -0.05, 4.1], [32, 0.12, 4.12], [45.8, 0.6, 4.22]];
// The field behind it: [y, height]
FIELD = [[-49, 4.6], [-40, 4.3], [-32, 3.98], [-20, 3.88], [-4, 3.95], [0, 3.0], [8, 2.9], [14, 3.6], [20, 4], [28, 3.55], [40, 3.3], [45.5, 3.25]];

part("wall") {
  material(OLD) box([-0.4, SOUTH, -1.2], [0.3, JOG, LEDGE]);
  material(NEW) {
    box([-0.5, SOUTH, LEDGE - 0.1], [0.3, JOG, LEDGE + 0.06]);
    box([-0.28, SOUTH + 1.5, LEDGE], [0.27, JOG, TOP - 0.1]);
    box([-0.34, SOUTH + 1.5, TOP - 0.12], [0.32, JOG, TOP]);
    box([-0.4, SOUTH, LEDGE], [0.4, SOUTH + 0.7, TOP + 0.35]);
    hull() { box([-0.4, SOUTH, TOP + 0.3], [0.4, SOUTH + 0.7, TOP + 0.35]); box([-0.02, SOUTH + 0.33, TOP + 0.75], [0.02, SOUTH + 0.37, TOP + 0.76]); }
    box([-0.42, JOG - 0.5, LEDGE], [0.35, JOG + 0.05, TOP + 0.12]);
    // two tall piers with caps, and a low broad one between them
    for (y = [-41.9, 0.3]) translate([-0.02, y, 0]) {
      box([-0.42, -0.4, LEDGE - 0.3], [0.42, 0.4, 5.95]);
      hull() { box([-0.44, -0.42, 5.85], [0.44, 0.42, 5.9]); box([-0.62, -0.6, 6.1], [0.62, 0.6, 6.25]); }
      hull() { box([-0.4, -0.38, 6.2], [0.4, 0.38, 6.3]); box([-0.15, -0.15, 6.6], [0.15, 0.15, 6.65]); }
    }
    translate([-0.02, -21, 0]) { box([-0.45, -0.6, LEDGE - 0.6], [0.4, 0.6, 5.35]); box([-0.58, -0.75, 5.3], [0.52, 0.75, 5.5]); }
  }
  for (i = [0 : len(NORTH) - 2]) {
    a = NORTH[i]; b = NORTH[i + 1];
    material(OLD) hull() for (k = [a, b]) translate([k[1] - 0.3, k[0], -1.2]) cube([0.6, 0.05, k[2] + 1.05]);
    material(NEW) hull() for (k = [a, b]) { translate([k[1] - 0.36, k[0], k[2] - 0.2]) cube([0.72, 0.05, 0.08]); translate([k[1] - 0.1, k[0], k[2] - 0.05]) cube([0.2, 0.05, 0.05]); }
  }
}

// The map's ground is a height every 2 metres, and would slope through the wall. So the edge of the field is drawn here
part("bank") material("short-grass") for (i = [0 : len(FIELD) - 2]) hull() for (k = [FIELD[i], FIELD[i + 1]])
  translate([k[0] > 21 ? 0.55 : 0.2, k[0], -1.2]) cube([2.3, 0.02, k[1] + 1.2]);
