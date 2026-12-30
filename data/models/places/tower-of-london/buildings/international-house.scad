use <openheritage-1.scad>
// International House, an office block like a brick warehouse. x is east and y is north, and zero is the street.
// The outline is from OpenStreetMap, the heights from the laser survey, and the arches and windows from photographs.
LINE = [[7.22, -73.34], [-20.5, -70.54], [-17.78, -43.66], [-17.12, -37.13], [-14.39, -37.41], [-12.23, -16.16], [-15.02, -15.88], [-13.27, 1.4], [-11.61, 17.71], [-8.62, 17.41], [-6.51, 38.18], [-9.53, 38.48], [-6.07, 72.68], [22.08, 69.84], [21.39, 63.14], [19.55, 63.33], [18.5, 52.93], [20.51, 52.73], [18.8, 35.83], [16.8, 36.04], [15.8, 26.12], [17.53, 25.94], [15.22, 3.16], [13.58, 3.31], [13.05, -1.99], [12.55, -6.88], [14.02, -7.02], [11.67, -30.15], [10.14, -29.99], [9.16, -39.69], [10.78, -39.85], [9.04, -56.98], [6.99, -56.78], [5.97, -66.9], [7.85, -67.1]];
EAVES = 25.4;      // the top of the brick
GLASS = 28.6;      // the top of the glass storey, set back behind it
ROOF = 32.4;
ROWS = [9.9, 13.6, 17.3, 21];   // the sills of the upper windows
BAY = 5.5;

module side(a, b) let (long = norm(b - a), many = floor(long / BAY)) stand(a, b) openings() {
  union() { material("dark-red-brick") box([0, 0, -1], [long, 0.8, EAVES]); material("concrete") { box([0, -0.12, 8.6], [long, 0.05, 9.1]); box([0, -0.1, EAVES], [long, 0.9, EAVES + 0.25]); } }
  union() if (many > 0) for (k = [0 : many - 1]) translate([(k + 0.5) * long / many, 0, 0]) {
    translate([0, 0, -0.4]) opening("round", 4.1, 8.4, 1, sides = "dark-red-brick");
    for (z = ROWS) translate([0, 0, z]) opening(z == ROWS[3] ? "round" : "segmental", 2.7, z == ROWS[3] ? 2.9 : 2.6, 0.35, fill = "glass", sides = "dark-red-brick", sill = "concrete");
  }
}

for (i = [0 : len(LINE) - 1]) let (a = LINE[(i + 1) % len(LINE)], b = LINE[i]) side(a, b);
// Behind the walls, and the storeys in the roof
material("shadow") { translate([0, 0, 8.5]) linear_extrude(EAVES - 8.7) offset(delta = -0.75) polygon(LINE); translate([0, 0, 4]) linear_extrude(5) offset(delta = -3.6) polygon(LINE); }
// The walk behind the arches, and the dark behind it
material("paving") translate([0, 0, -1]) linear_extrude(1.05) offset(delta = -0.1) polygon(LINE);
material("shadow") linear_extrude(4) offset(delta = -3.5) polygon(LINE);
material("lead") {
  translate([0, 0, EAVES - 0.2]) linear_extrude(0.3) offset(delta = -0.6) polygon(LINE);
  translate([0, 0, GLASS]) linear_extrude(0.5) offset(delta = -2) polygon(LINE);
}
material("glass") translate([0, 0, EAVES]) linear_extrude(GLASS - EAVES) offset(delta = -2.6) polygon(LINE);
material("slate") {
  for (k = [0 : 3]) translate([0, 0, GLASS + 0.5 + k * (ROOF - GLASS - 0.5) / 4]) linear_extrude((ROOF - GLASS - 0.5) / 4) offset(delta = -5.6 - k * 0.5) polygon(LINE);
  rotate(-5.7) box([-4, 6, ROOF], [6, 17, ROOF + 2.6]);
}
