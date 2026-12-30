// The narrow buildings that stand against the North Wing on each side, along the Strand. Drawn plainly.
// x runs along the river towards the east and y away from it, as in the South Wing.
use <openheritage-1.scad>
MIDDLE = [0, 122];  // where this file has its zero
// Each one: west, south, east, north, its top and what it is faced with. The plan is OpenStreetMap's and the tops are the survey's.
HOUSES = [
  [-56, 109.5, -51, 129.2, 31.3, "portland-stone"], [-51, 114, -45, 129.2, 30.9, "stone"], [-45, 114, -39.4, 129.2, 31.6, "portland-stone"],
  [-39.4, 114, -33, 129, 31.4, "stone"], [-33, 114, -26, 128.6, 34, "portland-stone"], [-26, 114, -20.55, 129.6, 32.5, "stone"],
  [20.55, 116, 41, 129.4, 30.2, "brown-brick"], [41, 114, 52, 129.6, 30.8, "stone"],
];
STREET = 15.4;

translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  for (h = HOUSES) let (wide = h[2] - h[0], count = max(2, round(wide / 2.6))) {
    openings() {
      material(h[5]) box([h[0], h[1], 0], [h[2], h[3], h[4]]);
      stand([h[2], h[3]], [h[0], h[3]]) {
        for (x = spread(0, wide, count), z = [19.8, 23.2, 26.5]) translate([x, 0, z]) opening("flat", 1.2, 2, depth = 0.15, fill = "sash-window", sides = h[5]);
        translate([wide / 2, 0, STREET]) opening("flat", wide - 0.8, 3, depth = 0.25, fill = "window-glass", sides = h[5]);
      }
      stand([h[0], h[1]], [h[2], h[1]]) for (x = spread(0, wide, count), z = [19.8, 23.2, 26.5]) translate([x, 0, z]) opening("flat", 1.2, 1.9, depth = 0.15, fill = "sash-window", sides = h[5]);
    }
    material("lead") box([h[0] + 0.3, h[1] + 0.3, h[4] - 0.01], [h[2] - 0.3, h[3] - 0.3, h[4] + 0.06]);
    cornice([[h[2], h[3]], [h[0], h[3]]], h[4], out = 0.3, high = 0.4, stone = h[5], kind = "plain");
  }
}

function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];
