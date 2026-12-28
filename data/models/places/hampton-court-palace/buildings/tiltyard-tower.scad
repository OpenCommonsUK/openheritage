use <openheritage-1.scad>

// The one tower left of the five that stood in Henry VIII's tiltyard at Hampton Court Palace.
//
// Metres. x runs east and y north. The plan and heights are measured from the laser survey of 2017. The windows are estimates.

BRICK = "brick";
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

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(BRICK) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(STONE) {
      for (i = [0 : n]) box([i * step - 0.04, -0.06, high - 0.02], [i * step + merlon + 0.04, thick + 0.06, high + 0.1]);
      box([0, -0.08, low - 0.02], [long, 0.02, low + 0.14]);
    }
  }
}
