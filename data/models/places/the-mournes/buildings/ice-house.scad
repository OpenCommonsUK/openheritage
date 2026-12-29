use <openheritage-1.scad>

// The ice house by the Glen River: a round drum of rough granite whose wall leans in, a low dome on top, and a small square
// room on its east side. The plan is from OpenStreetMap. Heights are judged from three photographs.

drum = 2.9;        // radius of the round part on OpenStreetMap
wall = 2.8;        // top of the drum's wall above the ground at its middle. The downhill side shows about 4.5 m
room = [3.8, 3.0]; // the square room on OpenStreetMap
roof = 2.4;        // the room's flat roof, a little lower than the drum

material("granite") {
  translate([-1.9, 0, 0]) {
    turned([[drum + 0.15, -2.5], [drum - 0.35, wall], [drum - 0.7, wall + 0.3], [drum - 1.1, wall + 0.45]], sides = 20);
    translate([0, 0, wall + 0.44]) dome(drum - 1.1, 0.7, sides = 20, rings = 4);
  }
}

openings() {
  material("granite") box([0.8, -room[1] / 2, -2.5], [0.8 + room[0], room[1] / 2, roof]);
  // the opening in its north wall, closed by a grille
  translate([0.8 + room[0] / 2, room[1] / 2, 0.9]) rotate(180) opening("flat", 0.6, 0.9, depth = 0.3, fill = "shadow", sides = "granite");
}
