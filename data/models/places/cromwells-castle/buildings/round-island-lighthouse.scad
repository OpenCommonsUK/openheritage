use <openheritage-1.scad>

// Round Island lighthouse: a tapering white tower with a big lantern. Zero is the middle of it, at the ground of its yard.
// Heights and widths are from the laser survey of 2020.

GALLERY = 13.9;  // the gallery that people can walk round
DRUM = 17.75;    // the top of the lantern's solid part, with a narrow ledge outside it
GLASS = 20.1;    // the edge of the lantern's roof
VENT = 21.7;     // where the roof meets the vent on top
TOP = 22.8;

module rail(r, z, posts) {
  for (a = [0 : 360 / posts : 359]) rotate(a) translate([r, 0, z]) box([-0.03, -0.03, 0], [0.03, 0.03, 1.1]);
  for (h = [0.55, 1.07]) translate([0, 0, z + h]) difference() {
    cylinder(r = r + 0.03, h = 0.05, $fn = 24);
    translate([0, 0, -1]) cylinder(r = r - 0.03, h = 3, $fn = 24);
  }
}

material("white-paint") {
  turned([[3.6, -1], [3.5, 0], [3.0, GALLERY - 1.2], [3.55, GALLERY - 0.45], [3.55, GALLERY], [0, GALLERY], [0, -1]], 32);
  turned([[2.3, GALLERY - 0.1], [2.3, DRUM - 0.35], [2.7, DRUM - 0.15], [2.7, DRUM], [0, DRUM], [0, GALLERY - 0.1]], 24);
  turned([[2.45, GLASS - 0.12], [2.45, GLASS + 0.05], [2.05, GLASS + 0.85], [1.4, VENT - 0.1], [0.95, VENT], [0.95, TOP - 0.35],
    [1.35, TOP - 0.25], [0.5, TOP], [0, TOP], [0, GLASS - 0.12]], 24);
  rail(3.45, GALLERY, 20);
  for (a = [0 : 30 : 330]) rotate(a) translate([2.2, 0, DRUM - 0.05]) box([-0.05, -0.05, 0], [0.05, 0.05, GLASS - DRUM]);
}
material("glass") translate([0, 0, DRUM - 0.05]) cylinder(r = 2.15, h = GLASS - DRUM, $fn = 24);
