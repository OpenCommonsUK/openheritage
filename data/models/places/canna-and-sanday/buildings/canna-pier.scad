use <openheritage-1.scad>

// The buildings and the quay of Canna's ferry pier. x runs along them to the south-south-east, and the harbour is on the side
// of minus y. Sizes are from the laser survey, and openings and colours from photographs.

WHITE = "fresh-white-paint";
OLIVE = "dark-olive-paint";
// The waiting room, with a wide window at its north end and another towards the harbour
openings() {
  house([-4.1, -3.05], [2.45, 1.7], 2.55, 4.4, WHITE, "slate", overhang = 0.08, base = -0.4);
  stand([-4.1, 1.7], [-4.1, -3.05]) translate([1.7, 0, 0.95]) opening("flat", 1.9, 1.25, depth = 0.12, fill = "window-glass", sides = "green-paint", ring = "green-paint", ring_width = 0.08, proud = 0.02);
  stand([-4.1, 1.7], [-4.1, -3.05]) translate([3.7, 0, 0]) opening("flat", 0.95, 2.05, depth = 0.12, fill = "green-paint", sides = WHITE);
  stand([-4.1, -3.05], [2.45, -3.05]) translate([3.2, 0, 0.95]) opening("flat", 2.1, 1.25, depth = 0.12, fill = "window-glass", sides = "green-paint", ring = "green-paint", ring_width = 0.08, proud = 0.02);
}
// The large green shed with three doors
openings() {
  house([3.1, -4.0], [17.8, 3.4], 4.0, 5.6, OLIVE, "dark-slate", overhang = 0.1, base = -0.4);
  for (x = [2.6, 7.3, 12.0]) stand([3.1, -4.0], [17.8, -4.0]) translate([x, 0, 0]) opening("flat", 4.0, 3.3, depth = 0.1, fill = OLIVE, sides = "iron");
}
material(WHITE) for (y = [-4.03, 3.38]) if (y > 0) box([3.1, y, -0.4], [17.8, y + 0.05, 1.2]);
material(WHITE) box([3.06, -3.95, -0.4], [3.12, 3.4, 1.2]);
material(OLIVE) for (x = [3.7 : 0.35 : 17.5]) box([x, -4.04, 3.4], [x + 0.08, -3.98, 3.95]);
// The harbour office
openings() {
  house([18.4, -1.75], [23.2, 2.15], 2.4, 3.55, WHITE, "slate", overhang = 0.12, base = -0.4);
  stand([18.4, -1.75], [23.2, -1.75]) translate([1.75, 0, 1.0]) opening("flat", 0.95, 1.2, depth = 0.12, fill = "leaded-panes", sides = "pale-sage-paint", ring = "pale-sage-paint", ring_width = 0.06, proud = 0.02, sill = WHITE);
  stand([18.4, -1.75], [23.2, -1.75]) translate([3.95, 0, 0.05]) opening("flat", 0.9, 2.05, depth = 0.08, fill = "pale-sage-paint", sides = WHITE);
}
material("deep-blue-paint") translate([18.4 + 2.85, -1.75, 1.65]) rotate([90, 0, 0]) linear_extrude(0.04) { circle(0.24, $fn = 16); translate([-0.34, -0.3]) square([0.68, 0.18]); }
material("fresh-white-paint") for (x = [0.75, 2.85]) box([18.4 + x - 0.28, -1.79, 0.75], [18.4 + x + 0.28, -1.75, 1.35]);
material("dark-timber") translate([20.3, -3.1, 0]) { box([-1.0, -0.36, 0.7], [1.0, 0.36, 0.75]); for (y = [-0.72, 0.5]) box([-1.0, y, 0.42], [1.0, y + 0.22, 0.46]); for (x = [-0.75, 0.7]) { bar([x, -0.65, 0], [x, 0.2, 0.72], 0.06); bar([x, 0.65, 0], [x, -0.2, 0.72], 0.06); } }

// The rock behind, where the crews of visiting boats paint their names. For every 2 metres along it from x = -34, this is how
// far back the survey has it at each of the levels. The faces and cracks are made up, and so are the names, which can't be read.
levels = [0, 1.5, 3, 4.5, 6, 7.5, 9, 10.5];
crag = [[-1.0, 1.5, 2.2, 3.2, 4.2, 5.2, 7.0, 10.2], [-1.0, 1.2, 1.8, 2.5, 3.2, 4.5, 6.8, 9.8], [-1.0, 1.0, 1.8, 2.2, 3.2, 4.5, 6.8, 9.5], [-1.0, 0.8, 1.8, 2.5, 3.2, 4.5, 6.8, 9.5], [-1.0, 0.2, 1.8, 2.5, 3.2, 4.5, 7.0, 10.2], [-1.0, 0.0, 1.8, 3.0, 3.5, 4.8, 7.0, 11.0], [-1.0, -0.2, 1.8, 2.8, 3.8, 4.8, 7.2, 13.2], [-1.0, -0.2, 1.5, 3.0, 4.0, 5.2, 8.0, 14.2], [-1.0, -0.8, 1.0, 3.0, 4.5, 6.2, 8.8, 14.5], [-1.0, -0.8, 0.8, 3.0, 5.2, 7.2, 9.2, 14.8], [-1.0, -1.0, 1.0, 3.8, 5.8, 6.8, 8.8, 14.8], [-1.0, -1.0, 1.5, 4.5, 5.8, 6.5, 8.8, 14.5], [-1.0, -0.8, 1.8, 4.5, 5.8, 6.8, 8.5, 14.2], [-1.0, -0.2, 2.2, 4.8, 6.2, 7.0, 8.5, 14.2], [-1.0, 1.2, 3.2, 4.8, 6.5, 7.2, 8.5, 13.8], [1.8, 3.2, 4.2, 5.5, 6.5, 7.2, 8.8, 13.2], [2.5, 3.8, 4.8, 5.8, 6.8, 7.8, 10.0, 12.8], [3.0, 4.5, 5.5, 6.2, 7.2, 8.8, 12.0, 13.5], [3.5, 5.0, 6.2, 7.0, 8.0, 9.8, 12.8, 14.8], [4.0, 5.2, 6.5, 7.5, 8.5, 10.5, 12.8, 14.8], [4.0, 5.5, 6.8, 7.8, 9.0, 10.8, 12.8, 14.2], [4.2, 5.8, 6.8, 8.0, 8.8, 10.2, 12.2, 13.5], [4.5, 5.8, 7.0, 8.0, 8.8, 10.5, 12.0, 13.2], [4.5, 6.0, 7.2, 8.2, 9.2, 10.5, 11.8, 13.2], [4.5, 6.2, 7.5, 8.5, 9.2, 10.2, 11.8, 13.2], [4.8, 6.2, 7.2, 8.2, 9.0, 10.5, 11.8, 13.0], [4.2, 5.8, 6.8, 8.2, 9.5, 11.0, 12.0, 13.0], [3.5, 5.2, 7.0, 8.8, 9.8, 10.8, 12.2, 13.8], [2.8, 5.5, 7.5, 9.0, 10.2, 11.5, 13.0, 15.0], [1.2, 6.5, 8.2, 9.8, 11.0, 12.5, 14.0, 16.0], [2.2, 7.5, 9.2, 10.2, 11.8, 13.2, 14.8, 16.8], [3.0, 9.0, 10.2, 11.2, 13.0, 14.2, 16.0, 18.5]];
m = len(crag);
k = len(levels);
function out(i, j) = let (r = rands(0, 1, 3, i * 31 + j * 7)) [-34 + i * 2 + (r[0] - 0.5) * 1.1, crag[i][j] - 1.0 - r[1] * 1.6, levels[j] + (j == 0 ? -1 : (r[2] - 0.5) * 0.7)];
material("wet-rock") polyhedron(
  points = concat([for (i = [0 : m - 1], j = [0 : k - 1]) out(i, j)], [for (i = [0 : m - 1], j = [0 : k - 1]) out(i, j) + [0, 3, -0.6]]),
  faces = concat(
    [for (i = [0 : m - 2], j = [0 : k - 2]) let (a = i * k + j, b = a + k) each (rands(0, 1, 1, i * 13 + j)[0] < 0.5 ? [[a, a + 1, b], [b, a + 1, b + 1]] : [[a, a + 1, b + 1], [a, b + 1, b]])],
    [for (i = [0 : m - 2], j = [0 : k - 2]) let (a = m * k + i * k + j, b = a + k) each [[a, b, a + 1], [b, b + 1, a + 1]]],
    [for (i = [0 : m - 2]) let (a = i * k, b = a + k, n = m * k) each [[a, b, a + n], [b, b + n, a + n], [a + k - 1, a + n + k - 1, b + k - 1], [b + k - 1, a + n + k - 1, b + n + k - 1]]],
    [for (j = [0 : k - 2]) let (n = m * k, e = (m - 1) * k) each [[j, j + n, j + 1], [j + 1, j + n, j + n + 1], [e + j, e + j + 1, e + j + n], [e + j + 1, e + j + n + 1, e + j + n]]]));
material("fresh-white-paint") for (n = [0 : 110]) let (r = rands(0, 1, 6, 4000 + n), i = 5 + floor((r[0] + r[5]) * 11), j = 1 + floor(pow(r[1], 1.7) * 3.9), p = out(i, j), q = out(i, j + 1), high = 0.15 + pow(r[2], 2) * 0.45, letters = 3 + floor(r[3] * 5))
  translate(p + (q - p) * r[4] + [0, -0.12, 0]) rotate([-atan2(q[1] - p[1], q[2] - p[2]), 0, 0]) for (l = [0 : letters - 1]) let (c = rands(0, 1, 3, 5000 + n * 9 + l)) translate([l * high * 0.75, 0, 0]) {
    box([0, 0, 0], [0.05, 0.1, high]);
    if (c[0] < 0.7) box([0, 0, high - 0.05], [high * 0.5, 0.1, high]);
    if (c[1] < 0.5) box([high * 0.5 - 0.05, 0, 0], [high * 0.5, 0.1, high]);
    if (c[2] < 0.6) box([0, 0, high * 0.45], [high * 0.5, 0.1, high * 0.45 + 0.05]);
  }
