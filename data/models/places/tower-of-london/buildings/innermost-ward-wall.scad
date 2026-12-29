use <openheritage-1.scad>
// What is left of the walls round the innermost ward. x is east and y is north. Heights are from the laser survey, and the row of
// arches from photographs.
module ragged(line, thick, tops) for (i = [0 : len(line) - 2]) ruined_wall(line[i], line[i + 1], thick, spread(tops[i], norm(line[i + 1] - line[i])));
function spread(tops, long) = [for (i = [0 : len(tops) - 1]) [i * long / (len(tops) - 1), tops[i]]];
// Stones that stick out of a broken wall, so that no face of it is flat
module crag(from, to, thick, low, high, many, seed, stone) let (long = norm(to - from), k = rands(0, 1, many * 6, seed)) material(stone) stand(from, to) for (i = [0 : many - 1]) let (r = [for (j = [0 : 5]) k[i * 6 + j]], w = 0.25 + r[3] * 0.4)
  translate([r[0] * long, r[1] < 0.5 ? 0.02 : thick - 0.02, low + (high - low) * r[2]]) rotate([r[4] * 40 - 20, r[5] * 60 - 30, r[4] * 60 - 30]) cube([w, 0.2 + r[5] * 0.22, w * 0.6], center = true);
LINE = [[-1.9, -13.5], [0, 0.5], [1.9, 13.5]];

part("ward-wall") openings() {
  material("buff-ragstone") ragged(LINE, 1.3, [[3.2, 4.1, 3.9, 3.3, 3.7, 4.2, 3.6, 3.8, 3, 3.5, 4], [4, 3.6, 3.9, 3.1, 3.3, 3.8, 3.6, 2.9, 3.4, 2.6, 2.2]]);
  for (i = [0, 1], d = [2, 4.8, 7.6, 10.4]) stand(LINE[i], LINE[i + 1]) translate([d, 0, 0.7]) opening("round", 1.6, 1.9, depth = 0.6, fill = "buff-ragstone", sides = "stone");
}
part("ward-wall") for (i = [0, 1]) crag(LINE[i], LINE[i + 1], 1.3, 0, 3.4, 90, 7 + i, "buff-ragstone");
part("coldharbour-gate") {
  for (y = [0, 1], a = [0 : 60 : 300]) let (r = 2.9) crag(MIDDLES[y] + r * [cos(a), sin(a)], MIDDLES[y] + r * [cos(a + 60), sin(a + 60)], 1, 0.1, 0.9, 7, a + y, "buff-ragstone");
  for (y = [0, 1]) material("buff-ragstone") for (a = [0 : 30 : 330]) let (r = 2.9, tall = 0.75 + 0.5 * abs(sin(a * 2.3 + y * 70)))
    ruined_wall(MIDDLES[y] + r * [cos(a), sin(a)], MIDDLES[y] + r * [cos(a + 30), sin(a + 30)], 1, [[0, tall], [1.5, 0.9]]);
  material("buff-ragstone") ragged([[2.6, 22], [10.8, 21.7], [17.4, 21.1]], 1.4, [[0.5, 1, 0.8, 0.7], [0.7, 0.9, 1.4, 1.5]]);
}
MIDDLES = [[2.4, 30.3], [14.3, 29.1]];
