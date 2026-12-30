use <openheritage-1.scad>

// The old hall, now the George Waterston Memorial Centre and Museum: one storey of flagstone rubble with a stone-slab roof,
// three bays and a chimney on its west gable. Zero is the middle of the outline on OpenStreetMap, and x runs towards the
// east-south-east. Heights are judged from the official list's description.

WALLS = "lichened-stone";

openings() {
  house([-5.45, -2.9], [5.45, 2.9], 2.6, 4.7, walls = WALLS, roof = "stone-slate", overhang = 0.12);
  for (x = [-3.4, 3.4]) stand([-5.45, -2.9], [5.45, -2.9]) translate([x + 5.45, 0, 0.8]) opening("flat", 0.9, 1.3, depth = 0.2, fill = "sash-window", sides = WALLS);
  stand([-5.45, -2.9], [5.45, -2.9]) translate([5.45, 0, 0]) opening("flat", 1.0, 2.1, depth = 0.2, fill = "white-door", sides = WALLS);
}
translate([-5.1, 0, 4.0]) chimney([0.5, 0.9], 1.4, stone = WALLS, pots = 1);
