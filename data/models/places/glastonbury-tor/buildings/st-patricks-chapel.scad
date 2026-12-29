// St Patrick's Chapel, just inside the abbey's gate. Lengths are in metres. x runs to the east, and zero is the middle of the
// chapel, 19.9 m above the sea. The plan and roof are from the laser survey. The only photograph is of the inside, so the
// windows and door are a guess.

use <openheritage-1.scad>

STONE = "ragstone";
TRIM = "weathered-stone";
L = 4.6;
H = 3.2;
module window(width, height) opening("pointed", width, height, depth = 0.25, fill = "leaded-window", sides = TRIM, ring = TRIM, ring_width = 0.12);
module bars(width, height, lights) material(TRIM) for (i = [1 : lights - 1]) box([-width / 2 + i * width / lights - 0.05, 0.04, 0], [-width / 2 + i * width / lights + 0.05, 0.18, height - abs(i * 2 / lights - 1) * width * 0.7 - 0.15]);

openings() {
  house([-L, -H], [L, H], 3.7, 6.1, STONE, "clay-tile", overhang = 0.12);
  translate([L, 0, 1.6]) rotate(90) window(1.9, 2.8);
  for (x = [-1.8, 2]) translate([x, H, 1.3]) rotate(180) window(1, 1.7);
  translate([2, -H, 1.3]) window(1, 1.7);
  translate([-L, 0, 0]) rotate(-90) opening("pointed", 1.1, 2.3, depth = 0.4, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.18);
}
translate([L, 0, 1.6]) rotate(90) bars(1.9, 2.8, 4);
for (x = [-1.8, 2]) translate([x, H, 1.3]) rotate(180) bars(1, 1.7, 2);
translate([2, -H, 1.3]) bars(1, 1.7, 2);
material(TRIM) for (s = [-1, 1]) translate([s * (L + 0.02), 0, 0]) rotate(90 * s) slab(0.35, 0.06) polygon([[-H - 0.1, 3.4], [-H - 0.1, 3.85], [0, 6.5], [H + 0.1, 3.85], [H + 0.1, 3.4], [0, 6]]);
// The turret for one bell, over the west gable.
translate([-L + 0.15, 0, 6.2]) {
  material(TRIM) rotate(-90) slab(0.25, 0.2) difference() { polygon([[-0.6, 0], [0.6, 0], [0.6, 1.5], [0, 2.3], [-0.6, 1.5]]); translate([0, 0.35]) arch("pointed", 0.65, 1.2); }
  material("bronze") translate([0, 0, 0.75]) cylinder(r1 = 0.22, r2 = 0.12, h = 0.45, $fn = 12);
}
