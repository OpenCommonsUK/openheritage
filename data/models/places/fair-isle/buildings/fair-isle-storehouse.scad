use <openheritage-1.scad>

// The old storehouse at North Haven: flagstone rubble under a stone-slab roof, with a door in its east-facing side. Zero is
// the middle of the outline on OpenStreetMap, and x runs north-north-east. Its shape is from the official list's words,
// and its heights are a guess.

WALLS = "dark-rubble";

openings() {
  house([-12.0, -3.4], [12.0, 3.4], 2.6, 4.6, walls = WALLS, roof = "stone-slate", overhang = 0.1);
  stand([-12.0, -3.4], [12.0, -3.4]) translate([12.0, 0, 0]) opening("flat", 1.3, 2.1, depth = 0.25, fill = "door", sides = WALLS);
  for (x = [-7, 7]) stand([-12.0, -3.4], [12.0, -3.4]) translate([x + 12.0, 0, 0.9]) opening("flat", 0.8, 0.9, depth = 0.25, fill = "sash-window", sides = WALLS);
}
