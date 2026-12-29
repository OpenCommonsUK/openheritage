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
