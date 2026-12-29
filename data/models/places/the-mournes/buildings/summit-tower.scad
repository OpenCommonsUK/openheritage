use <openheritage-1.scad>

// The tower on the top of Slieve Donard: granite walls that lean in a little, a flat stone slab that sticks out over them,
// and a short tapering stone pillar in the middle of the slab. Every height is judged from photographs against the Mourne
// Wall beside it, taken to be 1.5 m high.

foot = [3.04, 2.66];  // the outline on OpenStreetMap, taken to be the foot of the walls
lean = 0.3;           // how far each wall leans in by its top
walls = 3.3;
slab = 0.45;
pillar = 0.85;
door = [0.7, 1.7];    // seen in one photograph, half hidden by the Mourne Wall, so its size is a guess
slot = [0.35, 0.3];   // a small window high in the east wall

// How far a wall has leant in at a height.
function leant(height) = lean * height / walls;

module body() material("granite") hull() {
  box([-foot[0] / 2, -foot[1] / 2, -0.5], [foot[0] / 2, foot[1] / 2, 0.01]);
  box([-foot[0] / 2 + lean, -foot[1] / 2 + lean, walls - 0.01], [foot[0] / 2 - lean, foot[1] / 2 - lean, walls]);
}

openings() {
  body();
  // the doorway, in the south wall, west of where the Mourne Wall meets it
  translate([-0.65, -foot[1] / 2 + leant(door[1]), 0]) opening("flat", door[0], door[1], depth = 0.5, fill = "shadow", sides = "granite");
  // the window slot, towards the south end of the east wall
  translate([foot[0] / 2 - leant(2.5 + slot[1]), -0.45, 2.5]) rotate(90)
    opening("flat", slot[0], slot[1], depth = 0.4, fill = "shadow", sides = "granite");
}

material("granite") {
  box([-foot[0] / 2 + lean - 0.15, -foot[1] / 2 + lean - 0.15, walls - 0.01],
    [foot[0] / 2 - lean + 0.15, foot[1] / 2 - lean + 0.15, walls + slab]);
  translate([0, 0, walls + slab - 0.01]) rotate(45) cylinder(d1 = 0.68, d2 = 0.42, h = pillar, $fn = 4);
}
