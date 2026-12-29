use <openheritage-1.scad>

// Canna's school, on Sanday: a low house of squared basalt under slates, with a chimney at each end. x runs along it to the
// south-east, and the front faces +y, towards the road. Sizes are from the laser survey, and openings from photographs.

WALLS = "basalt-rubble";
TRIM = "worn-grey-stone";
module pair() for (s = [-0.45, 0.45]) translate([s, 0, 0]) opening("flat", 0.68, 1.5, depth = 0.15, fill = "sash-window", sides = "white-paint", sill = TRIM);
openings() {
  union() {
    house([-5.6, -4.1], [5.7, 4.0], 2.75, 6.5, WALLS, "slate", overhang = 0.12, base = -0.6);
    lean_to([-1.9, 3.8], [1.6, 4.75], 2.25, 3.05, WALLS, "slate", up = "-y", base = -0.6);
    material("fresh-white-paint") box([-1.0, -8.0, -0.6], [2.2, -4.0, 3.65]);
  }
  for (x = [2.05, 9.1]) stand([5.7, 4.0], [-5.6, 4.0]) translate([x, 0, 0.75]) pair();
  stand([1.6, 4.75], [-1.9, 4.75]) translate([1.75, 0, 0.05]) opening("flat", 0.95, 2.05, depth = 0.1, fill = "fresh-white-paint", sides = "fresh-white-paint");
  stand([-1.0, -8.0], [2.2, -8.0]) translate([1.6, 0, 0.9]) opening("flat", 1.0, 1.2, fill = "sash-window", sides = "fresh-white-paint");
}
for (x = [-5.15, 5.25]) translate([x, -0.05, 6.0]) rotate(90) { chimney([1.2, 0.7], 1.05, WALLS, 1); }
material("window-glass") translate([0.2, 2.0, 4.7]) rotate([-43, 0, 0]) box([-0.3, -0.35, 0.05], [0.3, 0.35, 0.16]);

// The gate in the wall round the school: rough pillars, white pickets and the sign for drivers. x is measured from the wall's gap
translate([-9.75, 28.1, -1.9]) {
  material("rubble") for (s = [-1, 1]) box([min(s * 1.2, s * 3.4), -0.25, -0.6], [max(s * 1.2, s * 3.4), 0.25, 0.85]);
  material("mixed-stone") { translate([-1.0, 0, -0.3]) rough_stone([0.95, 0.8, 1.5], 4, 0.15); translate([0.98, 0, -0.3]) rough_stone([0.8, 0.75, 1.4], 9, 0.15); }
  material("fresh-white-paint") {
    for (i = [0 : 6]) box([-0.55 + i * 0.17, 0.2, 0.05], [-0.46 + i * 0.17, 0.23, 1.2]);
    for (z = [0.25, 0.95]) box([-0.56, 0.16, z], [0.57, 0.2, z + 0.1]);
    bar([-0.5, 0.18, 0.3], [0.5, 0.18, 1.0], 0.08);
  }
  material("silvered-timber") box([1.35, 0.3, -0.3], [1.45, 0.4, 2.3]);
  material("fresh-white-paint") box([1.12, 0.4, 1.6], [1.68, 0.42, 2.3]);
  material("black-iron") {  // two children running, over the word
    box([1.17, 0.42, 1.68], [1.63, 0.425, 1.7]);
    for (c = [[1.3, 1], [1.5, 0.85]]) translate([c[0], 0.425, 1.86]) scale([c[1], 1, c[1]]) {
      translate([0, 0, 0.29]) rotate([90, 0, 0]) cylinder(r = 0.045, h = 0.01, center = true, $fn = 12);
      for (l = [[[0, 0.24], [0.02, 0.11]], [[0.02, 0.12], [0.09, 0.0]], [[0.02, 0.12], [-0.08, 0.02]], [[0, 0.21], [0.09, 0.17]], [[0, 0.21], [-0.08, 0.13]]]) bar([l[0][0], 0, l[0][1]], [l[1][0], 0, l[1][1]], 0.035);
    }
    // Each letter is lines between points, from 0 to 1
    S = [[1, 1], [0, 1], [0, 0.5], [1, 0.5], [1, 0], [0, 0]]; O = [[0, 0], [1, 0], [1, 1], [0, 1], [0, 0]];
    word = [[S], [[[1, 1], [0, 1], [0, 0], [1, 0]]], [[[0, 0], [0, 1]], [[1, 0], [1, 1]], [[0, 0.5], [1, 0.5]]], [O], [O], [[[0, 1], [0, 0], [1, 0]]]];
    for (k = [0 : 5]) for (line = word[k]) for (m = [0 : len(line) - 2])
      bar([1.59 - k * 0.072 - line[m][0] * 0.04, 0.424, 1.625 + line[m][1] * 0.04], [1.59 - k * 0.072 - line[m + 1][0] * 0.04, 0.424, 1.625 + line[m + 1][1] * 0.04], 0.01);
  }
}
