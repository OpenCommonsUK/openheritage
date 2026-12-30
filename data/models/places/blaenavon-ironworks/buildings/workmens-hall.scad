use <openheritage-1.scad>

// Walls and roofs are from the 2021 laser survey, windows and gables from photographs. The main front faces +x, and High
// Street runs along -y.
WALL = "whinstone";
SIDE = "whinstone";
STONE = "weathered-stone";
BRICK = "yellow-brick";
ROOF = "slate";
E = 16.6;
W = -19.6;
S = -16.8;
N = 3;
EAVES = 12.4;
MID = (S + N) / 2;

// A tall white window with a brick surround
module window(x, z, wide, high, kind = "flat", band = 0.25, surround = BRICK) translate([x, 0, z]) {
  material("window-glass") slab(0.05, 0.01) arch(kind, wide, high);
  material("white-paint") slab(0.05, 0.05) { difference() { arch(kind, wide, high); translate([0, 0.07]) arch(kind, wide - 0.14, high - 0.14); } translate([-wide / 2, high * 0.55]) square([wide, 0.06]); }
  material(surround) slab(0.05, 0.04) difference() { translate([0, -0.1]) arch(kind, wide + band * 2, high + band + 0.1); arch(kind, wide, high); }
}
module pair(x, z, wide, high, kind = "flat", surround = BRICK) for (s = [-0.5, 0.5]) window(x + s * (wide + 0.35), z, wide, high, kind, 0.18, surround);
// A small gable with a ball on top
module crest(x, z, wide) translate([x, 0, z]) {
  material(STONE) slab(0.7, 0.15) polygon([[-wide / 2, 0], [wide / 2, 0], [wide / 2 + 0.1, 0.25], [wide * 0.35, 0.4], [0, wide * 0.62], [-wide * 0.35, 0.4], [-wide / 2 - 0.1, 0.25]]);
  material(STONE) translate([0, 0.2, wide * 0.6]) { cylinder(r = 0.12, h = 0.5, $fn = 8); translate([0, 0, 0.6]) sphere(0.22, $fn = 10); }
}

house([W, -14.9], [E - 0.4, N], 11.2, 17.95, SIDE, ROOF, base = -1.5);
// The higher roof just behind the great gable
house([12, -12.8], [E - 0.4, -1.4], 14.4, 19.2, SIDE, ROOF);
// The flat roof along High Street, behind the gables
material(SIDE) box([W, S + 0.6, -1.5], [E - 0.4, -13, EAVES]);
material(ROOF) box([W, S + 0.6, EAVES], [E - 0.4, -13.2, EAVES + 0.2]);
for (x = [[W, W + 7.6], [9.6, E - 0.4]]) {
  material(SIDE) box([x[0], S + 0.6, EAVES - 1], [x[1], -13, 14.1]);
  material(ROOF) box([x[0], S + 0.6, 14.1], [x[1], -12.4, 14.3]);
}
// The wings behind
house([-18.4, -4], [-8.9, 5], 12, 14.8, SIDE, ROOF, along = "y", base = -1.5);
house([7.2, -4], [16.2, 5], 12.4, 15, SIDE, ROOF, along = "y", base = -1.5);
house([-19.4, 4.5], [-9, 15.4], 7.6, 11.4, SIDE, ROOF, along = "y");
house([7.2, 4.5], [16, 12.5], 6.4, 9.4, SIDE, ROOF, along = "y");

// The front, with its great shaped gable
stand([E, S], [E, N]) {
  L = N - S;
  material(WALL) slab(1) polygon([[0, -1.5], [L, -1.5], [L, 13.2], [L - 3, 13.2], [L - 3, 14.6], [L - 5, 15.2], [L - 6.4, 17], [L / 2 + 1.9, 17.2], [L / 2 + 1.7, 19.6], [L / 2, 21], [L / 2 - 1.7, 19.6],
    [L / 2 - 1.9, 17.2], [6.4, 17], [5, 15.2], [3, 14.6], [3, 13.2], [0, 13.2]]);
  material(STONE) {
    for (z = [0.4, 4.9, 9.4, 13.1]) translate([0, 0, z]) slab(0.1, 0.12) square([L, 0.28]);
    for (x = [3.1, 6.7, L - 6.7, L - 3.1]) translate([x, 0, 4.9]) slab(0.1, 0.16) translate([-0.2, 0]) square([0.4, 10.2]);
    for (x = [3.1, 6.7, L - 6.7, L - 3.1]) translate([x, 0.1, x < 5 || x > L - 5 ? 14.7 : 17]) { cylinder(r1 = 0.28, r2 = 0.1, h = 0.9, $fn = 8); translate([0, 0, 1]) sphere(0.2, $fn = 8); }
    translate([L / 2, 0, 5]) slab(0.1, 0.1) translate([-2.1, 0]) square([4.2, 8]);
  }
  crest(L / 2, 19.4, 3.6);
  material("window-glass") translate([L / 2, 0, 0]) for (x = [-1.35, -0.45, 0.45, 1.35]) translate([x, 0, 5.9]) slab(0.05, 0.12) arch("flat", 0.7, 2.8);
  pair(L / 2, 10.3, 0.75, 1.5, surround = STONE);
  pair(L / 2, 15.4, 0.7, 1.5, surround = STONE);
  for (x = [4.9, L - 4.9]) { window(x, 5.7, 1.5, 3, "segmental", 0.4); material(BRICK) translate([x, 0, 9.8]) slab(0.05, 0.08) translate([-0.17, 0]) square([0.34, 3.2]); }
  for (x = [1.55, L - 1.55]) {
    material(BRICK) translate([x, 0, 0.8]) slab(0.05, 0.03) translate([-1.15, 0]) square([2.3, 8.3]);
    pair(x, 1.4, 0.65, 2.2);
    pair(x, 5.8, 0.65, 2.5, "segmental");
    translate([x, 0, 10]) { material(STONE) slab(0.5, 0.5) translate([-1.2, 0]) square([2.4, 3.2]); translate([0, -0.5, 0]) pair(0, 0.7, 0.6, 1.5, surround = STONE); }
    translate([0, -0.35, 0]) crest(x, 13.2, 2.6);
  }
  for (x = [L / 2 - 2.8, L / 2, L / 2 + 2.8]) translate([x, 0, 0.6]) { material("shadow") slab(0.05, 0.1) arch("round", 1.7, 3.2); material(x == L / 2 ? STONE : BRICK) slab(0.05, 0.2) difference() { arch("round", 2.5, 3.6); arch("round", 1.7, 3.2); } }
  material(STONE) translate([L / 2, 0, -0.9]) for (i = [0 : 3]) box([-4.6, -2.4 + i * 0.5, -0.6], [4.6, 0, 0.1 + i * 0.35]);
}
// The long side on High Street
stand([W, S], [E, S]) {
  L = E - W;
  for (x = [0, L - 5.4]) {
    material(WALL) translate([x, 0, 0]) slab(3.4) polygon([[0, -1.5], [5.4, -1.5], [5.4, 13.6], [4.6, 13.9], [4.1, 15.6], [1.3, 15.6], [0.8, 13.9], [0, 13.6]]);
    crest(x + 2.7, 15.4, 2.8);
    pair(x + 2.7, 12.4, 0.65, 1.6, surround = STONE);
    window(x + 2.7, 6.2, 1.5, 3, "segmental", 0.35);
    pair(x + 2.7, 1.4, 0.7, 1.7);
  }
  material(SIDE) translate([5.3, 0.3, 0]) slab(1) square([L - 10.6, EAVES]);
  translate([0, 0.3, 0]) for (i = [0 : 3]) let (x = 8.6 + i * 6.2) {
    pair(x, 6.2, 0.95, 2.9, i == 1 || i == 2 ? "segmental" : "flat");
    pair(x, 1.6, 0.95, 2.2);
    if (i == 1 || i == 2) { material(WALL) translate([x, 0, EAVES - 1]) slab(0.6) arch("segmental", 3.4, 2.6, 1.2); crest(x, EAVES + 1.3, 1.9); }
  }
  material(STONE) for (z = [0.3, 4.9, 9.8]) translate([0, 0, z]) slab(0.5, 0.1) square([L, 0.25]);
}
// The end on the lane behind, with the caretaker's cottage
stand([W, N], [W, -14.9]) {
  L = N + 14.9;
  material(STONE) slab(0.4, 0.12) polygon([[0, 11.2], [L / 2, 18], [L, 11.2], [L, 11.6], [L / 2, 18.5], [0, 11.6]]);
  crest(L / 2, 18, 2.6);
  material(STONE) translate([0, 0, 9.4]) slab(0.1, 0.1) square([L, 0.25]);
  material(BRICK) translate([L / 2, 0, 10.6]) slab(0.05, 0.08) difference() { arch("round", 3.2, 4.8); arch("round", 2.5, 4.4); }
  for (x = [9, 11.5, 14, 16.2]) window(x, 1.4, 0.8, 1.9, surround = STONE);
}
stand([-19.4, 15.4], [-19.4, 4.5]) {
  for (x = [2, 9]) window(x, 5, 0.8, 1.9, surround = STONE);
  material("weathered-stone") translate([5.4, 0, 0]) { box([-1.9, -0.8, 4.2], [1.9, 0, 7.3]); }
  translate([5.4, -0.8, 0]) for (x = [-1.1, 0, 1.1]) window(x, 5, 0.7, 1.8, surround = STONE, band = 0.12);
  window(2.6, 0.6, 0.9, 2.2, surround = STONE);
  material(STONE) translate([0, 0, 4]) slab(0.1, 0.08) square([10.9, 0.2]);
}
stand([-9, 15.4], [-19.4, 15.4]) {
  for (x = [-1, 0, 1]) window(5.2 + x, 5, 0.6, 1.8, surround = STONE, band = 0.12);
  material("dark-timber") for (x = [-3, -1.5, 0, 1.5, 3]) translate([5.2 + x, 0, 7.6]) slab(0.05, 0.06) translate([-0.08, 0]) square([0.16, 3.6 - abs(x) * 0.8]);
}
