use <openheritage-1.scad>

// St Columba's Chapel: a plain old building of rough stone under slates, with a low part along its north side. x runs along
// it to the east, where the door is. Zero is inside, on the ground of the south side. Sizes are from the laser survey.

WALLS = "rubble";
WEST = -9.95;
EAST = 0.55;
SOUTH = -0.45;
NORTH = 5.4;
EAVES = 2.75;
RIDGE = 5.1;
BACK = 9.35;

module leaded(wide, high) opening("flat", wide, high, depth = 0.22, fill = "leaded-panes", sides = "timber", sill = "concrete", ring = undef);
openings() {
  union() {
    house([WEST, SOUTH], [EAST, NORTH], EAVES, RIDGE, WALLS, "slate", overhang = 0.08, base = -0.7);
    lean_to([-4.9, NORTH - 0.1], [EAST - 0.02, BACK], 2.35, 2.95, WALLS, "slate", up = "-y", base = -0.7);
    lean_to([-8.55, NORTH - 0.1], [-4.95, 8.75], 2.75, 2.85, WALLS, "lead", up = "-y", base = -0.7);
  }
  for (x = [-7.4, -4.9, -2.1]) stand([WEST, SOUTH], [EAST, SOUTH]) translate([x - WEST, 0, 0.85]) leaded(0.75, 1.5);
  stand([EAST, SOUTH], [EAST, NORTH]) translate([4.35, 0, 0.1]) opening("flat", 0.95, 2.0, depth = 0.25, fill = "maroon-paint", sides = WALLS);
  stand([EAST - 0.02, NORTH], [EAST - 0.02, BACK]) translate([0.75, 0, 1.05]) leaded(0.75, 1.0);
}
material("fresh-white-paint") translate([EAST, 2.48, 0]) {
  box([0, -0.06, 2.55], [0.08, 0.06, 4.0]);
  box([0, -0.36, 3.45], [0.08, 0.36, 3.57]);
}
material("maroon-paint") box([EAST, 0.35, 1.75], [EAST + 0.05, 1.7, 2.15]);
material("iron") for (y = [SOUTH - 0.14, NORTH]) if (y < 0) box([WEST, y - 0.06, EAVES - 0.12], [EAST, y + 0.06, EAVES - 0.02]);
