// Two long granite stores in an L at the south-west of the harbour. y runs towards the harbour; heights are metres above the sea.
use <openheritage-1.scad>
W = "granite-rubble"; D = "granite";
module win(x, z, w = 0.95, h = 1.1) translate([x, 0, z]) opening("flat", w, h, depth = 0.15, fill = "window-glass", sides = D, sill = D, ring = D, ring_width = 0.1);
module door(x, z, w = 1.3, h = 2.2) translate([x, 0, z]) opening("flat", w, h, depth = 0.2, fill = "dark-blue-paint", sides = D, ring = D, ring_width = 0.12);
translate([0, 0, -3.8]) {
  openings() {
    union() {
      house([-2.4, -12], [5.4, 14], 9.2, 11.4, walls = W, roof = "slate", along = "y", overhang = 0.15, base = 2.8);
      house([-12, -18.2], [5.4, -11.2], 9.3, 11.45, walls = W, roof = "slate", hip = 2, overhang = 0.15, base = 2.8);
      house([5.3, -17.9], [17, -12], 8.3, 9.7, walls = W, roof = "slate", overhang = 0.15, base = 2.8);
    }
    // the end towards the harbour
    stand([5.4, 14], [-2.4, 14]) { door(3.9, 3.7, 1.8, 2.5); win(3.9, 7.3); }
    stand([5.4, -11], [5.4, 14]) { for (y = [3, 9, 15, 21]) win(y, 7.4); for (y = [6, 18]) door(y, 3.9); for (y = [3, 12, 21]) win(y, 5); }
    stand([-2.4, 14], [-2.4, -11]) { for (y = [4, 10, 16, 21]) win(y, 7.4); for (y = [7, 18]) door(y, 4); }
    stand([17, -12], [6, -12]) { for (x = [2, 8]) win(x, 6.8); door(5, 5.8, 1.2, 2); }
    stand([-12, -18.2], [5, -18.2]) for (x = [3, 8, 13]) win(x, 7.6);
  }
}
