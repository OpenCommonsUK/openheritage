use <openheritage-1.scad>

// The Bothy, a long white building on the shore of the harbour, with Café Canna at one end and the shop and a store at the
// other. x runs along it to the north-east, and the front faces -y, to the sea. Sizes are from the laser survey, and openings
// from a photograph of the front.

WHITE = "fresh-white-paint";
WEST = -15.7;
EAST = 12.2;
FRONT = -1.05;
BACK = 4.7;
module door(fill) opening("flat", 0.95, 2.0, depth = 0.22, fill = fill, sides = WHITE);
module window(fill = "sash-window") opening("flat", 0.95, 1.3, depth = 0.18, fill = fill, sides = WHITE);

openings() {
  union() {
    house([WEST, FRONT], [EAST, BACK], 2.75, 5.45, "fresh-white-paint", "dark-slate", overhang = 0.05);
    house([EAST - 0.1, FRONT + 0.6], [15.0, BACK - 0.3], 2.2, 3.9, "fresh-white-paint", "cladding", overhang = 0.05);
  }
  for (x = [[3.1, "dark-timber"], [7.4, "maroon-paint"], [18.0, "green-paint"]]) stand([WEST, FRONT], [EAST, FRONT]) translate([x[0], 0, 0]) door(x[1]);
  stand([WEST, FRONT], [EAST, FRONT]) translate([12.3, 0, 0.6]) window("leaded-panes");
  for (x = [22.3, 25.3]) stand([WEST, FRONT], [EAST, FRONT]) translate([x, 0, 1.0]) window();
}
material("window-glass") for (x = [-11.8, -3.6, 1.9, 7.2]) translate([x, 0.35, 4.18]) rotate([43, 0, 0]) box([-0.35, -0.5, 0.1], [0.35, 0.5, 0.18]);
material("lead") stand([-0.2, 0], [-0.2, -1]) slab(0.3) for (s = [-1, 1]) polygon([[-1.825, 5.5], [-1.825, 5.72], [-1.825 + s * 2.95, 2.95], [-1.825 + s * 2.95, 2.75]]);
for (x = [WEST + 0.4, EAST - 0.45]) translate([x, 1.825, 5.0]) rotate(90) material("bare-rock") { box([-0.55, -0.35, 0], [0.55, 0.35, x < 0 ? 0.95 : 1.35]); box([-0.62, -0.42, x < 0 ? 0.95 : 1.35], [0.62, 0.42, x < 0 ? 1.05 : 1.47]); }
material("larch-boards") box([-6.9, FRONT - 0.06, 1.45], [-5.6, FRONT, 1.85]);
// Tables and chairs in front of the café
module table() { material("green-paint") { translate([0, 0, 0.7]) cylinder(r = 0.42, h = 0.04, $fn = 14); for (a = [0 : 90 : 270]) rotate(a) bar([0.3, 0, 0], [0.2, 0, 0.7], 0.04); } }
module chair() material("green-paint") { box([-0.22, -0.22, 0.4], [0.22, 0.22, 0.45]); box([-0.22, 0.18, 0.4], [0.22, 0.23, 0.9]); for (x = [-0.2, 0.16], y = [-0.2, 0.16]) box([x, y, 0], [x + 0.04, y + 0.04, 0.42]); }
for (x = [-14.2, -10.2, -5.0]) translate([x, FRONT - 0.95, 0]) { table(); translate([-0.75, 0, 0]) rotate(90) chair(); translate([0.75, 0, 0]) rotate(-90) chair(); }

// The sea wall below the grass in front of it, of rough stones, with its foot on the beach
material("brown-rubble") box([-19, -9.6, -4.0], [15.5, -7.4, -0.1]);
material("grass") box([-19, -7.4, -0.3], [15.5, -5.2, -0.24]);
