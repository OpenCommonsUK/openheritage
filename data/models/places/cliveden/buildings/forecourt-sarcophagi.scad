use <openheritage-1.scad>

// Eight Roman stone coffins in a row at the end of the forecourt, four each side of the drive. Places are from OpenStreetMap.
// The shape is from a photograph of the western four: round-ended marble troughs on two brick piers, with box clipped low round them.
AT = [[-29.96, 9.02], [-21.16, 8.88], [-12.12, 9.18], [-3.15, 9.26], [43.24, 7.89], [52.1, 7.25], [60.88, 7.22], [69.5, 6.85]];
LONG = 2.1;
WIDE = 0.86;
LOW = 0.62;              // the underside
TOP = 1.32;

module plan(inset) hull() for (s = [-1, 1]) translate([s * (LONG / 2 - 0.34), 0]) scale([0.34 - inset * 0.8, WIDE / 2 - inset]) circle(r = 1, $fn = 20);
module trough(k) {
  material(k % 3 == 1 ? "weathered-concrete" : "marble") {
    difference() {
      union() { translate([0, 0, LOW]) linear_extrude(TOP - LOW) plan(0); translate([0, 0, TOP - 0.07]) linear_extrude(0.07) plan(-0.03); translate([0, 0, LOW]) linear_extrude(0.09) plan(-0.03); }
      translate([0, 0, LOW + 0.16]) linear_extrude(1) plan(0.1);
    }
    // Worn figures carved on the ends.
    for (s = [-1, 1], y = [-0.16, 0.16]) translate([s * (LONG / 2 - 0.05), y, 0]) { translate([0, 0, LOW + 0.3]) scale([0.06, 0.09, 0.22]) sphere(r = 1, $fn = 8); translate([0, 0, LOW + 0.56]) scale([0.05, 0.06, 0.06]) sphere(r = 1, $fn = 8); }
  }
  material("garden-brick") for (x = [-0.68, 0.68]) box([x - 0.17, -0.36, -0.3], [x + 0.17, 0.36, LOW]);
  material("paving") box([-1.15, -0.5, -0.3], [1.15, 0.5, 0.03]);
  material("hedge") for (s = [-1, 1]) { box([s * 1.45 - 0.3, -0.85, -0.2], [s * 1.45 + 0.3, 0.85, 0.52]); }
  material("hedge") box([-1.2, 0.5, -0.2], [1.2, 0.95, 0.5]);
}
for (k = [0 : 7]) translate(AT[k]) scale([1 + 0.09 * ((k * 5) % 3 - 1), 1, 1]) trough(k);
