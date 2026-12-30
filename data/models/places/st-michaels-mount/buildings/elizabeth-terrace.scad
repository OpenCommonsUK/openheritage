// Elizabeth Terrace, eight cottages. Zero is grid 151500 30041, 5.5 m above the sea; x runs along the row, y to the north.
use <openheritage-1.scad>

L = 21.5;                       // half the length, from the laser survey
S = -8; N = -1;                 // south and north walls
EAVES = 6;                      // 11.5 m above the sea
RIDGE = 8.8;                    // 14.3 m
GABLES = [-19, -1.5, 19];       // cross gables on the south front
GW = 5;
WINGS = [-18.5, -10, 0, 10, 19]; // rear wings
WING_W = 4.6; WING_END = 7; WING_EAVES = 2.9; WING_RIDGE = 4.6;
CHIMNEYS = [-21, -16.5, -11.5, -1.5, 9.5, 15, 21];   // where the survey rises above the ridge
MID = (S + N) / 2;

module window(w = 1.05, h = 1.5) {
  sash_window(w, h, panes = [2, 2], sill = "granite", lintel = "granite", sides = "granite");
}
module door() { opening("flat", 1.1, 2.2, depth = 0.2, fill = "white-door", sides = "granite", ring = "granite", ring_width = 0.15); }

union() {
  openings() {
    house([-L, S], [L, N], EAVES, RIDGE, walls = "granite-courses", roof = "slate", overhang = 0.12);
    // south front, between the gables
    for (x = [-15, -12.2, -9.4, -6.2, 2.6, 5.5, 8.4, 11.3, 14.4]) translate([x, S, 3.5]) window();
    for (x = [-15, -9.4, 2.6, 8.4, 14.4]) translate([x, S, 0.9]) window();
    for (x = [-12.2, -6.2, 5.5, 11.3]) translate([x, S, 0]) door();
    // the ends
    for (y = [MID - 1.6, MID + 1.6], z = [0.9, 3.5]) {
      stand([L, S], [L, N]) translate([y - S, 0, z]) window(0.9, 1.4);
      stand([-L, N], [-L, S]) translate([N - y, 0, z]) window(0.9, 1.4);
    }
    // back, between the wings
    for (x = [-14.2, -5, 5, 14.5]) stand([L, N], [-L, N]) translate([L - x, 0, 3.5]) window(1, 1.3);
  }
  for (x = GABLES) {
    openings() {
      material("granite-courses") union() {
        translate([x - GW / 2, S - 0.6, -0.5]) cube([GW, 1.4, EAVES + 0.5]);
      }
      for (z = [0.9, 3.5]) translate([x, S - 0.6, z]) window(1.5, 1.6);
    }
    // the roof of the cross gable and its stone face with a coping
    translate([x, 0, 0]) {
      material("slate") rotate([90, 0, 0]) translate([0, 0, -MID]) linear_extrude(MID - S + 0.3)
        polygon([[-GW / 2 - 0.05, EAVES - 0.05], [0, RIDGE - 0.35], [GW / 2 + 0.05, EAVES - 0.05]]);
      stand([-1, S - 0.6], [1, S - 0.6]) translate([1, 0, 0])
        gable(GW, EAVES, RIDGE - 0.35, "granite-courses", up = 0.2, thick = 0.35, finial = true);
    }
  }
  // the rear wings, gabled, with a window upstairs and down
  for (x = WINGS) openings() {
    house([x - WING_W / 2, N - 0.2], [x + WING_W / 2, WING_END], WING_EAVES, WING_RIDGE, walls = "granite-courses",
          roof = "slate", along = "y", overhang = 0.12);
    for (z = [0.8, 2.3]) translate([x + 0.4, WING_END, z]) rotate(180) window(0.9, z > 1 ? 0.9 : 1.2);
  }
  // little gabled dormers on the back roof
  for (x = [-14.2, -5, 5, 14.5]) translate([x, N - 0.9, EAVES + 0.7]) rotate(180)
    dormer(1.3, 0.85, (RIDGE - EAVES) / (N - MID), walls = "slate") casement_window(0.9, 0.7, panes = [1, 2], sides = "slate");
  // granite chimneys along the ridge
  for (x = CHIMNEYS) translate([x, MID, RIDGE - 0.8])
    chimney_stack([1.3, 0.7], 2.3, stone = "granite", cap = "moulded", trim = "granite", pots = 2, pot_height = 0.45);
}
