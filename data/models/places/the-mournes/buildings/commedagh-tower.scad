use <openheritage-1.scad>

// The tower on the shoulder of Slieve Commedagh: granite walls that lean in, a slab that sticks out over them, and a stone
// roof in two steps that comes to a point. Heights are judged from two photographs against the Mourne Wall beside it.

foot = 3.3;     // OpenStreetMap gives 3.6 m, which looks like the slab. The photograph shows the walls a little narrower
lean = 0.25;    // how far each wall leans in by its top
walls = 3.5;
slab = 0.5;
steps = [1.2, 0.5];  // the roof: a steep lower step, and a small pyramid on it
door = [0.75, 1.85];

function leant(height) = lean * height / walls;

// A square with sloping sides, standing on 0.
module tapered(low, high, height) rotate(45) cylinder(d1 = low * sqrt(2), d2 = high * sqrt(2), h = height, $fn = 4);

openings() {
  material("granite") translate([0, 0, -0.8]) tapered(foot + 2 * leant(0.8), foot - 2 * lean, walls + 0.8);
  // the doorway, up two steps, in the wall that the Mourne Wall runs away from
  translate([0, -foot / 2 + leant(door[1] + 0.3), 0.3]) opening("flat", door[0], door[1], depth = 0.5, fill = "shadow", sides = "granite");
  // a small slot above it
  translate([0.2, -foot / 2 + leant(3.2), 2.9]) opening("flat", 0.5, 0.3, depth = 0.4, fill = "shadow", sides = "granite");
}

material("granite") {
  top = foot - 2 * lean + 0.5;
  box([-top / 2, -top / 2, walls - 0.01], [top / 2, top / 2, walls + slab]);
  translate([0, 0, walls + slab - 0.01]) tapered(top - 0.1, top * 0.42, steps[0]);
  translate([0, 0, walls + slab + steps[0] - 0.02]) tapered(top * 0.42, 0.02, steps[1]);
  // the steps up to the door
  box([-0.9, -foot / 2 - 0.7, -0.8], [0.9, -foot / 2 + 0.1, 0.15]);
  box([-0.7, -foot / 2 - 0.35, -0.8], [0.7, -foot / 2 + 0.1, 0.3]);
}
