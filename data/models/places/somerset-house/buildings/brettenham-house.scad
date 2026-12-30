// Brettenham House, the tall offices of the 1930s between Waterloo Bridge and the river end of Savoy Street. Drawn plainly.
// x runs along the river towards the east and y away from it, as in the South Wing.
use <openheritage-1.scad>
MIDDLE = [-139, 32];  // where this file has its zero
WALL = "portland-stone";
// Metres above the sea, from the laser survey.
FOOT = 0;
STREET = 14.5;
WINGS = [
  // its outline, its top, and the sides with windows
  [[[-149.6, 44], [-147.3, 0], [-145.9, -23], [-126.8, -22.8], [-128, -4], [-132.7, 84.9], [-152.9, 83.6]], 15.2],
  [[[-149.4, 44], [-147.2, 0], [-146.8, -11], [-128.9, -11], [-132.7, 84.9], [-152.9, 83.6]], 33.5],
  [[[-151.6, 64], [-145.2, 62], [-144.6, 32], [-148.7, 31], [-147.4, 5], [-129.6, 5], [-132.7, 84.9], [-152.9, 83.6]], 45],
];
module storeys(path, from, to) for (i = [0 : len(path) - 1]) let (a = path[i], b = path[(i + 1) % len(path)], long = norm(b - a)) if (long > 6)
  stand(a, b) for (x = spread(0, long, round(long / 3.4)), z = [from : 3.45 : to]) translate([x, 0, z]) opening("flat", 1.7, 1.9, depth = 0.2, fill = "sash-window", sides = WALL);

translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  material(WALL) translate([0, 0, FOOT]) linear_extrude(WINGS[0][1] - FOOT) polygon(WINGS[0][0]);
  openings() {
    material(WALL) translate([0, 0, FOOT]) linear_extrude(WINGS[1][1] - FOOT) polygon(WINGS[1][0]);
    storeys(WINGS[1][0], 16, 31);
  }
  openings() {
    material(WALL) translate([0, 0, 33.4]) linear_extrude(11.6) polygon(WINGS[2][0]);
    storeys(WINGS[2][0], 34.6, 42.5);
  }
  cornice(WINGS[1][0], 33.7, out = 0.3, high = 0.5, stone = WALL, kind = "plain", closed = true);
  cornice(WINGS[2][0], 45.4, out = 0.3, high = 0.6, stone = WALL, kind = "plain", closed = true);
  material(WALL) translate([0, 0, 33]) linear_extrude(4.4) polygon([[-151.4, 64], [-145, 62], [-144.5, 32], [-148.6, 31]]);
  // The top storey stands back.
  material(WALL) box([-141.5, 22, 44.9], [-134.6, 68, 48.7]);
}

function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];
