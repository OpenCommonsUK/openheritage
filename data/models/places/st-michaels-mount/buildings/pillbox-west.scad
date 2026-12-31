// A pillbox of 1940 or 1941. Zero is grid 151327 29853.7, at 14.6 m above the sea.
// Its outline and height are read from the laser survey, which put it about three metres west of where OpenStreetMap has it. The entrance and the gun slit follow the only close photograph of
// one, commons-144311962. Which walls of this one have slits is a guess.
use <openheritage-1.scad>
C = "concrete";
OUTLINE = [[-5, -1.4], [-1.5, -1.4], [-0.8, 0.2], [-1, 1.8], [-4.8, 1.9]];
TOP = 2.5;
DOOR = [-1.15, -0.6, 336];     // the middle of the entrance, and which way it faces
SLITS = [[-5, 0.2, 180], [-3.2, -1.4, 270]];   // the middle of each, and which way it faces

module facing(p) translate([p[0], p[1], 0]) rotate(p[2] + 90) children();   // -y points out of the wall
difference() {
  material(C) translate([0, 0, -1]) linear_extrude(TOP + 1) polygon(OUTLINE);  // a metre into the slope
  for (s = SLITS) facing(s) material("shadow") hull() { translate([-0.42, -0.3, TOP - 0.85]) cube([0.84, 0.31, 0.42]); translate([-0.25, 0.3, TOP - 0.74]) cube([0.5, 0.05, 0.2]); }
  facing(DOOR) material("shadow") translate([-0.42, -1, TOP - 1.95]) cube([0.84, 1.5, 1.75]);
}
// the two thin walls each side of the entrance, and its door of bars
facing(DOOR) {
  material(C) for (x = [-0.72, 0.42]) translate([x, -1.1, -0.6]) cube([0.3, 1.4, TOP + 0.6]);
  material("worn-grey-stone") translate([-1.1, -1.7, TOP - 2.05]) cube([2.2, 0.75, 0.12]);
  material("black-iron") for (x = [-0.38 : 0.13 : 0.4]) translate([x, -0.35, TOP - 1.95]) cube([0.03, 0.03, 1.75]);
}
// marks of the boards that the concrete was cast in, and the turf on top
material("weathered-concrete") for (z = [0.35 : 0.42 : TOP - 0.1]) translate([0, 0, z]) linear_extrude(0.025) difference() { offset(delta = 0.012) polygon(OUTLINE); offset(delta = -0.05) polygon(OUTLINE); }
material("rough-turf") {
  translate([0, 0, TOP - 0.1]) linear_extrude(0.17) offset(delta = -0.12) polygon(OUTLINE);
  translate([0, 0, TOP]) linear_extrude(0.2) offset(delta = -0.7) polygon(OUTLINE);
}
