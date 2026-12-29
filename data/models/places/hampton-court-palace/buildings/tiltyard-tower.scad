use <openheritage-1.scad>

// The one tower left of the five that stood in Henry VIII's tiltyard at Hampton Court Palace.
//
// Metres. x runs east and y north. The plan and heights are measured from the laser survey of 2017. The windows, the stone string
// and the battlements follow a photograph of the north side. Nothing shows the south and west, so their windows are estimates.

BRICK = "garden-brick";
STONE = "ashlar";
ARCH = "brick";
TOWER = [[3.6, -14.4], [11.4, -7]];
STAIR = [[5.3, -7.1], [8.9, -3.3]];    // the square turret on the north side
ROOF = 9.45;
STRING = 8.75;

module square_tower(at, roof, string, top) {
  corners = [at[0], [at[1][0], at[0][1]], at[1], [at[0][0], at[1][1]]];
  material(BRICK) box([at[0][0], at[0][1], -0.5], [at[1][0], at[1][1], roof]);
  material("lead") box([at[0][0] + 0.3, at[0][1] + 0.3, roof - 0.1], [at[1][0] - 0.3, at[1][1] - 0.3, roof + 0.06]);
  for (i = [0 : 3]) battlements(corners[i], corners[(i + 1) % 4], string, top, merlon = 1.05, gap = 0.75, drop = 0.6);
}
square_tower(TOWER, ROOF, STRING, 10.4);
square_tower(STAIR, 10.2, 8.95, 10.85);

// The café round its foot: low brick ranges with flat roofs behind a coping, a tiled lean-to in front and a glass lantern
module low_range(from, to, high) {
  material(BRICK) box([from[0], from[1], -0.5], [to[0], to[1], high]);
  material(STONE) for (i = [0 : 3]) let (c = [from, [to[0], from[1]], to, [from[0], to[1]]]) stand(c[i], c[(i + 1) % 4]) box([-0.06, -0.06, high], [norm(c[(i + 1) % 4] - c[i]) + 0.06, 0.3, high + 0.14]);
  material("lead") box([from[0] + 0.25, from[1] + 0.25, high - 0.1], [to[0] - 0.25, to[1] - 0.25, high + 0.03]);
}
low_range([-9, -25.5], [10.4, -14.4], 3.25);
low_range([-8.8, -14.4], [3.6, 2], 3.2);
low_range([-8.9, -17.8], [3.6, -14.6], 4);
low_range([-8.8, -1.6], [5.3, 1.4], 4);
low_range([-6.6, 1.4], [5.7, 12.2], 3.1);
low_range([5.6, -6.4], [13.4, 4.4], 3.2);
lean_to([5.7, 4.4], [13.4, 7.3], 2.05, 2.9, BRICK, "clay-tile", up = "s");
for (g = [[[-3.4, -12.2], [1.6, -9.6]], [[-3.4, -6.4], [2.2, -3.6]], [[7.2, -2.6], [11.2, 1.6]]]) {
  a = g[0]; b = g[1]; c = (a + b) / 2;
  material("lead") box([a[0], a[1], 3], [b[0], b[1], 3.7]);
  material("slate") hull() {
    box([a[0] - 0.1, a[1] - 0.1, 3.7], [b[0] + 0.1, b[1] + 0.1, 3.72]);
    box([c[0] - 0.9, c[1] - 0.12, 4.5], [c[0] + 0.9, c[1] + 0.12, 4.62]);
  }
}
for (y = [-23.5 : 3 : -1]) on_wall("w", y < -14.4 ? -9 : -8.8, y) arched_sash(0.9, 1.1, 1.7);
for (x = [-7 : 3.2 : 8.5]) on_wall("s", -25.5, x) arched_sash(0.9, 1.1, 1.7);
// A lead-covered hatch in the middle of the roof
material("lead") hull() {
  box([6.4, -12.6, ROOF], [8.6, -9.8, ROOF + 0.4]);
  box([7.2, -11.9, ROOF], [7.6, -10.6, 11.35]);
}

// Sash windows under red brick arches. Two floors show in the photograph.
for (z = [[3.7, 1.55], [6.35, 1.85]]) {
  on_wall("n", TOWER[1][1], 10.15) arched_sash(z[0], 1.15, z[1]);
  for (y = [-12.7, -10.7, -8.7]) on_wall("e", TOWER[1][0], y) arched_sash(z[0], 1.05, z[1]);
  for (y = [-12.7, -8.9]) on_wall("w", TOWER[0][0], y) arched_sash(z[0], 1.05, z[1]);
  for (x = [5.2, 7.5, 9.8]) on_wall("s", TOWER[0][1], x) arched_sash(z[0], 1.05, z[1]);
}
// A rainwater pipe in the corner by the turret
material("lead") translate([STAIR[1][0] + 0.12, TOWER[1][1] + 0.1, 0]) cylinder(r = 0.06, h = 10.2, $fn = 6);

module arched_sash(at, wide, high) {
  sash(0, at, wide, high);
  material(ARCH) slab(0.02, 0.05) translate([0, at + high]) difference() {
    polygon([[-wide / 2 - 0.05, 0], [wide / 2 + 0.05, 0], [wide / 2 + 0.13, 0.24], [wide / 4, 0.34], [0, 0.37], [-wide / 4, 0.34], [-wide / 2 - 0.13, 0.24]]);
    polygon([[-wide / 2 + 0.05, -0.1], [wide / 2 - 0.05, -0.1], [wide / 2 - 0.05, 0], [0, 0.09], [-wide / 2 + 0.05, 0]]);
  }
}

// A sash window with a sill, `at` its foot. `lintel` is the material of a flat arch over it.
module sash(x, at, wide, high, lintel = undef, sill = true) translate([x, 0, at]) {
  material("sash-window") slab(0.02, 0.03) translate([-wide / 2, 0]) square([wide, high]);
  material("white-paint") {
    slab(0.02, 0.06) difference() {
      translate([-wide / 2, 0]) square([wide, high]);
      translate([-wide / 2 + 0.07, 0.07]) square([wide - 0.14, high - 0.14]);
    }
    if (sill) box([-wide / 2 - 0.1, -0.14, -0.12], [wide / 2 + 0.1, 0.02, 0]);
  }
  if (lintel != undef) material(lintel) slab(0.02, 0.025)
    polygon([[-wide / 2, high], [wide / 2, high], [wide / 2 + 0.14, high + 0.28], [-wide / 2 - 0.14, high + 0.28]]);
}

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6, brick = BRICK) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(brick) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(STONE) {
      for (i = [0 : n]) box([i * step - 0.04, -0.06, high - 0.02], [i * step + merlon + 0.04, thick + 0.06, high + 0.1]);
      box([0, -0.08, low - 0.02], [long, 0.02, low + 0.14]);
    }
  }
}

// What is on one wall. `side` is the way the wall faces and `at` where it stands. Each thing in `things` begins with its
// middle along x or y and the height of its foot.
module on_wall(side, at, p) {
  if (side == "w") stand([at, p], [at, p - 1]) children();
  if (side == "e") stand([at, p], [at, p + 1]) children();
  if (side == "s") stand([p, at], [p + 1, at]) children();
  if (side == "n") stand([p, at], [p - 1, at]) children();
}
