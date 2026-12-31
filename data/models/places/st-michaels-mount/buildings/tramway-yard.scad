// The yard where the tramway up to the castle begins, and the white house beside it. y runs towards the harbour; heights are metres above
// the sea. The plan, the roofs and the walls are from the laser survey, and the rails, truck and pipe from photographs.
use <openheritage-1.scad>
W = "white-render"; G = 3.85;
module win(x, z, w = 0.9, h = 1.3) translate([x, 0, z]) sash_window(w, h, panes = [2, 2], frame = "dark-green-paint", sides = W, sill = "granite");
translate([0, 0, -3.8]) {
  translate([8.2, -2.7, 0]) rotate(-3.5) {      // the house stands a little askew
    openings() {
      union() {
        house([-6, -6.4], [5.2, 1.4], 8.5, 10.9, walls = W, roof = "slate", overhang = 0.12, base = 2.8);
        house([-5.2, 1], [3.9, 5.7], 8.4, 10.8, walls = W, roof = "slate", along = "y", overhang = 0.12, base = 2.8);
        house([-2.9, 5.5], [3.1, 14.2], 6.7, 8.1, walls = W, roof = "slate", along = "y", overhang = 0.12, base = 2.8);
      }
      stand([-5.2, 5.7], [-5.2, 1.4]) { win(2.1, 6.3); win(2.1, 4.4, 0.8, 1.1); }
      stand([-6, 1.4], [-6, -6.4]) { win(2, 6.3); win(5, 6.3); }
      stand([-2.9, 14.2], [-2.9, 5.7]) { win(2, 4.7, 0.9, 1.1); win(6.5, 4.7, 0.9, 1.1); }
      stand([5.2, -6.4], [5.2, 1.4]) win(4, 7);
      stand([-6, -6.4], [5.2, -6.4]) for (x = [2.5, 6, 9]) win(x, 7);
    }
    translate([-0.4, 1.2, 10.4]) chimney([1.2, 0.8], 1.7, stone = W, pots = 2);
  }
  // the rails, and the mouth of the tunnel at the end of them
  translate([0.75, 0, 0]) rotate(1) {
    material("concrete") box([-1.5, -6, 3], [2, 12, G]);
    material("dark-timber") for (x = [-0.38, 0.38]) box([x - 0.035, -6, G], [x + 0.035, 11, G + 0.1]);
    material("dark-timber") for (y = [-5.5 : 0.9 : 10.8]) box([-0.6, y, G - 0.02], [0.6, y + 0.18, G + 0.05]);
    // the truck: a long black box on a low frame
    translate([0, 6.5, G]) {
      material("dark-timber") { box([-0.5, -1.5, 0.22], [0.5, 1.5, 0.36]); for (y = [-1, 1], x = [-0.42, 0.36]) translate([x, y, 0.17]) rotate([0, 90, 0]) cylinder(r = 0.17, h = 0.06, $fn = 12); }
      material("black-iron") { box([-0.5, -1.3, 0.36], [0.5, 1.3, 1.05]); box([-0.54, -1.34, 1.05], [0.54, 1.34, 1.1]); }
    }
  }
  openings() {
    material("granite-rubble") box([-0.9, -7.6, 2.8], [2.2, -6, 7.5]);
    stand([2.2, -6], [-0.9, -6]) translate([1.45, 0, G]) opening("flat", 1.7, 2.1, depth = 1.45, fill = "shadow", sides = "sooty-stone");
  }
  // the stone over the tunnel's mouth, and its green gate standing open against the house (commons-59479380)
  material("granite") box([-0.4, -6.08, G + 2.08], [1.95, -5.9, G + 2.42]);
  translate([1.62, -5.95, G]) rotate(78) material("dark-green-paint") { for (i = [0 : 9]) box([i * 0.16, 0, 0.06], [i * 0.16 + 0.11, 0.03, 1.95]); for (z = [0.3, 1.6]) box([0, 0.03, z], [1.56, 0.08, z + 0.1]); }
  // the black pipe along the wall on the west side
  for (i = [0 : 4]) let (a = [[-0.55, -6], [-1.5, -1], [-2.4, 3], [-3.1, 7], [-4.6, 13]], z = 5.4 - i * 0.12) if (i < 4) material("black-iron") bar([a[i][0] + 0.3, a[i][1], z], [a[i + 1][0] + 0.3, a[i + 1][1], z - 0.12], 0.3);
}
