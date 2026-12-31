// The long granite range by the east shore. x runs along it, y towards the shore; heights are metres above the sea.
// The plan and the roofs are from the laser survey; the side towards the wood is from a photograph.
use <openheritage-1.scad>
W = "granite-rubble"; D = "pale-granite";
module sash(w = 0.95, h = 1.5, arched = false) sash_window(w, h, panes = [3, 2], kind = arched ? "segmental" : "flat", sides = D, sill = D, ring = arched ? D : undef, ring_width = 0.16);
module stack(x, y, top = 17.9) { translate([x, y, 14.5]) chimney([0.75, 1.1], top - 14.5, stone = "granite-courses", pots = 2); }
translate([0, 0, -5.8]) {
  openings() {
    union() {
      house([-13.4, -3.8], [14, 5.4], 11.7, 15.2, walls = W, roof = "slate", overhang = 0.15, base = 4.8);
      house([1, -10.2], [9, 0], 11.7, 15.2, walls = W, roof = "slate", along = "y", overhang = 0.15, base = 4.8);
    }
    stand([-13.4, -3.8], [1, -3.8]) for (x = [2, 6.8, 11.8]) translate([x, 0, 6.9]) sash(arched = true);
    stand([1, -10.2], [9, -10.2]) { translate([4, 0, 10.6]) sash(1, 1.5); translate([4, 0, 6.9]) sash(1.6, 1.6); }
    stand([9, -10.2], [9, -3.8]) for (z = [7, 10], x = [2, 4]) translate([x, 0, z]) sash(0.8, 1.4);
    stand([9, -3.8], [14, -3.8]) { translate([2.7, 0, 6.9]) sash(1.2, 1.5, true); translate([1, 0, 9.8]) sash(0.8, 1.3); }
    stand([14, -3.8], [14, 5.4]) for (x = [2.8, 6.4], z = [7, 10.3]) translate([x, 0, z]) sash(0.95, 1.5);
    stand([-13.4, 5.4], [-13.4, -3.8]) for (x = [2.8, 6.4]) translate([x, 0, 7]) sash(0.95, 1.5);
    stand([14, 5.4], [-13.4, 5.4]) for (x = [3 : 3.6 : 25]) translate([x, 0, 7]) sash(1, 1.5);
  }
  material(D) stand([-13.4, -3.8], [1, -3.8]) box([0, -0.05, 9.4], [14.4, 0.02, 9.6]);
  // small gables in the eaves
  for (x = [-11.2, -6, -1.2]) translate([x, -3.75, 11.3]) dormer(1.5, 1.7, 0.76, walls = W, rise = 0.9) translate([0, 0, 0.15]) sash(0.9, 1.45);
  for (x = [-10.6, -7, -3.4, 0.2, 2.6, 5.6, 9.2]) translate([x, 5.35, 11.3]) rotate(180) dormer(1.7, 1.5, 0.76, walls = W, rise = 0.9) translate([0, 0, 0.1]) sash(0.95, 1.35);
  for (x = [-12.6, -4.5, 8, 13.2]) stack(x, 0.8);
  stack(5, -8.6, 17.4);
}
