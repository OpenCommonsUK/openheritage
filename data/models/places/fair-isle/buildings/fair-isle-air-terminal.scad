use <openheritage-1.scad>

// The airstrip's terminal: a small white harled hut under grey corrugated sheeting, with green doors and boards under its
// eaves. Zero is the middle of the outline on OpenStreetMap, and y runs west. Heights are judged from a photograph.

WALLS = "white-render";

openings() {
  house([-4.1, -3.8], [4.1, 3.8], 2.7, 3.9, walls = WALLS, roof = "lead", overhang = 0.25);
  stand([4.1, 3.8], [-4.1, 3.8]) translate([2.2, 0, 0]) opening("flat", 0.95, 2.1, depth = 0.12, fill = "green-paint", sides = WALLS);
  stand([4.1, 3.8], [-4.1, 3.8]) translate([4.1, 0, 1.0]) opening("flat", 1.3, 0.75, depth = 0.12, fill = "sash-window", sides = WALLS);
  stand([4.1, 3.8], [-4.1, 3.8]) translate([6.4, 0, 0]) opening("flat", 0.8, 2.0, depth = 0.12, fill = "green-paint", sides = WALLS);
}
material("green-paint") for (y = [-3.83, 3.77]) box([-4.14, y, 2.45], [4.14, y + 0.06, 2.68]);

// The white rail beside the yard
material("white-paint") { for (x = [-8 : 1.6 : 1]) box([x, 9.0, -0.6], [x + 0.12, 9.12, 1.0]); for (z = [0.55, 0.9]) box([-8, 9.02, z], [1.1, 9.1, z + 0.1]); }
