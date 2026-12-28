use <openheritage-1.scad>

// The tower on the top of Slieve Donard: granite walls that lean in a little, a flat stone slab that sticks out over them,
// and a short tapering stone pillar in the middle of the slab. Every height is judged from photographs against the Mourne
// Wall beside it, taken to be 1.5 m high.

foot = [3.04, 2.66];  // the outline on OpenStreetMap, taken to be the foot of the walls
lean = 0.3;           // how far each wall leans in by its top
walls = 3.3;
slab = 0.45;
pillar = 0.85;

material("stone") {
  hull() {
    box([-foot[0] / 2, -foot[1] / 2, -0.5], [foot[0] / 2, foot[1] / 2, 0.01]);
    box([-foot[0] / 2 + lean, -foot[1] / 2 + lean, walls - 0.01], [foot[0] / 2 - lean, foot[1] / 2 - lean, walls]);
  }
  box([-foot[0] / 2 + lean - 0.15, -foot[1] / 2 + lean - 0.15, walls - 0.01],
    [foot[0] / 2 - lean + 0.15, foot[1] / 2 - lean + 0.15, walls + slab]);
  translate([0, 0, walls + slab - 0.01]) rotate(45) cylinder(d1 = 0.68, d2 = 0.42, h = pillar, $fn = 4);
}
