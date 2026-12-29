use <openheritage-1.scad>

// The doorway of the ice house, at the end of its cutting. The rooms are under the grassy mound behind it, which is part of
// the ground. The place and the heights are from the laser survey, and the arch and the curved walls beside it are
// drawn from the official list. Zero is the floor of the cutting, and minus y is the way out.
TOP = 3.2;
WIDE = 1.35;                  // half the width of the cutting
STONE = "weathered-sandstone";

openings() {
  material(STONE) box([-WIDE - 0.5, 0, -0.5], [WIDE + 0.5, 0.6, TOP]);
  opening("segmental", 1.2, 2.05, depth = 0.55, fill = "shadow", ring = STONE, ring_width = 0.28);
}
material(STONE) {
  box([-WIDE - 0.6, -0.1, TOP], [WIDE + 0.6, 0.7, TOP + 0.15]);
  // The curved walls at each side, lower as they go
  for (side = [0, 1]) mirror([side, 0, 0]) for (i = [0 : 5]) let (a = 12 * i, b = 12 * (i + 1), r = 3.4, h = [3.1, 3, 2.7, 2.3, 1.8, 1.3, 0.9]) hull() {
    translate([WIDE + r - r * cos(a), -r * sin(a), -0.5]) cylinder(d = 0.4, h = h[i] + 0.5, $fn = 6);
    translate([WIDE + r - r * cos(b), -r * sin(b), -0.5]) cylinder(d = 0.4, h = h[i + 1] + 0.5, $fn = 6);
  }
}
