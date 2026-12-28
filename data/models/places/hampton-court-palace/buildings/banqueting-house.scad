use <openheritage-1.scad>

// William III's Banqueting House, beside the Thames at Hampton Court Palace.
//
// Metres. y runs away from the river, towards the Pond Garden, and x runs along the river, downstream. Zero is the terrace on the
// river side; the garden behind is almost two metres higher. The plan, parapet and roof are measured from the laser survey of
// 2017. The windows are estimates.

BRICK = "brick";
STONE = "ashlar";
WEST = -4.5; EAST = 6.8; RIVER = -5.6; GARDEN = 9.6;
ROOF = 7.6;
PARAPET = 8.5;

openings() {
  material(BRICK) box([WEST, RIVER, -0.5], [EAST, GARDEN, ROOF]);
  row([WEST, RIVER], [EAST, RIVER], 3, 0.8, 1.15, 2.1, margin = 0.6);
  row([WEST, RIVER], [EAST, RIVER], 3, 4, 1.15, 2.6, margin = 0.6);
  row([EAST, RIVER], [EAST, 4.4], 3, 4, 1.15, 2.6, margin = 0.6);
  row([WEST, GARDEN], [WEST, RIVER], 5, 4, 1.15, 2.6, margin = 0.6);
}
corners = [[WEST, RIVER], [EAST, RIVER], [EAST, GARDEN], [WEST, GARDEN]];
for (i = [0 : 3]) battlements(corners[i], corners[(i + 1) % 4], ROOF - 0.1, PARAPET, merlon = 1.1, gap = 0.8, drop = 0.5);
{
  house([WEST + 1.3, -4.4], [EAST - 1.2, 1], 7.6, 8.8, "lead", "lead", hip = 2.7);
  house([WEST + 1.3, 3.6], [EAST - 1.2, 8.6], 7.6, 8.8, "lead", "lead", hip = 2.5);
}
material(BRICK) box([2.4, 3, 7], [5, 7.6, 9.4]);             // a raised block on the roof
material("lead") box([2.3, 2.9, 9.35], [5.1, 7.7, 9.5]);
material(BRICK) {
  box([0.4, 1.4, 7], [1.5, 2.6, 9.7]);                       // chimney
  box([EAST - 0.2, 4.5, -0.5], [14.5, 9.3, 3.3]);            // the low wing downstream
  box([-10.4, -3.8, -0.5], [WEST + 0.2, -0.5, 2.7]);         // the low wing upstream
}
material("lead") {
  box([EAST, 4.4, 3.25], [14.6, 9.4, 3.45]);
  box([-10.5, -3.9, 2.65], [WEST, -0.4, 2.85]);
}

// A row of `n` openings along the wall from `from` to `to`. `at` is the height of the sill.
module row(from, to, n, at, wide, high, fill = "sash-window", margin = 0) stand(from, to) {
  step = (norm(to - from) - 2 * margin) / n;
  for (i = [0 : n - 1]) translate([margin + (i + 0.5) * step, 0, at]) opening("flat", wide, high, 0.12, fill, BRICK);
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
