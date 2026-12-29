use <openheritage-1.scad>

// The one tower left of the five that stood in Henry VIII's tiltyard at Hampton Court Palace.
//
// Metres. x runs east and y north. The plan and heights are measured from the laser survey of 2017. The windows are estimates.

BRICK = "tudor-brick";
STONE = "ashlar";
TOWER = [[3.6, -14.6], [11.4, -7]];
STAIR = [7.6, -5.4, 2.1];    // the middle of the stair turret, and half its width
ROOF = 9.4;
PARAPET = 10.4;

material(BRICK) box([TOWER[0][0], TOWER[0][1], -0.5], [TOWER[1][0], TOWER[1][1], ROOF]);
material("lead") box([TOWER[0][0] + 0.3, TOWER[0][1] + 0.3, ROOF - 0.1], [TOWER[1][0] - 0.3, TOWER[1][1] - 0.3, ROOF + 0.06]);
corners = [TOWER[0], [TOWER[1][0], TOWER[0][1]], TOWER[1], [TOWER[0][0], TOWER[1][1]]];
for (i = [0 : 3]) battlements(corners[i], corners[(i + 1) % 4], ROOF - 0.1, PARAPET, merlon = 0.95, gap = 0.7, drop = 0.55);
translate([STAIR[0], STAIR[1], 0]) rotate(22.5) {
  material(BRICK) translate([0, 0, -0.5]) cylinder(r = STAIR[2] / cos(22.5), h = 11.1, $fn = 8);
  material(STONE) for (z = [ROOF - 0.1, 10.55]) translate([0, 0, z]) cylinder(r = STAIR[2] / cos(22.5) + 0.08, h = 0.15, $fn = 8);
}

// Windows on each floor, and a door
for (side = [["w", 3.6, -10.8], ["e", 11.4, -10.8], ["s", -14.6, 7.5]])
  windows(side[0], side[1], [[side[2], 1.1, 3, 2, 1.7, 1], [side[2], 4, 3, 2, 1.7, 1], [side[2], 6.9, 2, 1.4, 1.5, 1]]);
windows("n", -7, [[4.8, 1.2, 1, 0.8, 1.4, 1], [4.8, 4.2, 1, 0.8, 1.4, 1], [4.8, 7, 1, 0.8, 1.3, 1]]);
on_wall("n", STAIR[1] + STAIR[2], STAIR[0]) gate_arch(1, 2.1, 0.2, "dark-timber");
for (side = [["s", -14.6, 3.6, 11.4], ["w", 3.6, -14.6, -7], ["e", 11.4, -14.6, -7]]) courses(side[0], side[1], side[2], side[3], [3.3, 6.3]);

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

// Windows on one wall, each [middle, foot, lights, width, height, rows of lights], measured over the stone frame.
module windows(side, at, things, glass = "lattice-window") for (w = things)
  on_wall(side, at, w[0]) translate([0, 0, w[1]]) tudor_window(w[2], w[3], w[4], w[5], glass);

// A stone window with four-centred heads to its lights.
module tudor_window(lights, width, height, rows, glass) {
  jamb = 0.2;
  bar = 0.11;
  light = (width - 2 * jamb - (lights - 1) * bar) / lights;
  tall = (height - 2 * jamb - (rows - 1) * bar) / rows;
  material(glass) slab(0.05, 0.02) translate([-width / 2 + 0.1, 0.1]) square([width - 0.2, height - 0.2]);
  material(STONE) slab(0.05, 0.09) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : lights - 1], j = [0 : rows - 1])
      translate([-width / 2 + jamb + light / 2 + i * (light + bar), jamb + j * (tall + bar)]) four_centred(light, tall);
  }
}

// The outline of a Tudor arch, standing on 0
module four_centred(width, height, rise = 0.32) {
  a = width / 2;
  r = width * rise;
  polygon([[-a, 0], [a, 0], [a, height - r], [a * 0.86, height - r * 0.52], [a * 0.5, height - r * 0.18], [0, height],
    [-a * 0.5, height - r * 0.18], [-a * 0.86, height - r * 0.52], [-a, height - r]]);
}

// An archway or a door: a dark or wooden opening in a wide stone surround.
module gate_arch(width, height, ring = 0.45, fill = "shadow", proud = 0.14) {
  if (!is_undef(fill)) material(fill) slab(0.05, 0.03) four_centred(width, height);
  material(STONE) slab(0.05, proud) difference() {
    four_centred(width + 2 * ring, height + ring);
    translate([0, -0.01]) four_centred(width, height);
  }
}

// Thin stone courses along a wall
module courses(side, at, from, to, heights) material(STONE) for (z = heights)
  if (side == "w" || side == "e") box([at - 0.09, from, z], [at + 0.09, to, z + 0.17]);
  else box([from, at - 0.09, z], [to, at + 0.09, z + 0.17]);
