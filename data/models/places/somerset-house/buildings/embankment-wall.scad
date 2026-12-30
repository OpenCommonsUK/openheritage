// The wall of the Victoria Embankment, between the pavement and the Thames.
// x runs along the river towards the east and y away from it, as in the South Wing. 0, 0 is under the middle of its dome.
use <openheritage-1.scad>
MIDDLE = [0, -60];  // where this file has its zero
LINE = [[-186.5, -70.6], [-159.4, -68.9], [-124.2, -64.9], [-91.6, -62.8], [-37.2, -62], [-1.9, -58.6], [31.6, -60.8], [53.8, -63.1], [76.1, -65.8], [92.8, -68], [117.1, -71.6], [133.4, -74.5], [159.9, -79.8], [181.6, -84.3]];

translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  for (i = [0 : len(LINE) - 2]) let (a = LINE[i], b = LINE[i + 1], long = norm(b - a)) stand(a, b) {
    material("granite-courses") box([-0.05, -0.1, 0], [long + 0.05, 0.6, 5.3]);
    material("granite") box([-0.08, -0.2, 5.29], [long + 0.08, 0.7, 5.6]);
  }
}
