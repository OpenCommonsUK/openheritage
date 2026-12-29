// The store on the platform at Glenfinnan station, with zero and the turn of the station building. The plan is from OpenStreetMap, and
// the rest from a photograph taken from the hillside across the tracks.

use <openheritage-1.scad>

module wall() material("warm-cream-paint") children();
module trim() material("station-green") children();

// The store along the platform, in rough cream plaster under a flat roof, and the lower shed of dark boards at its end
translate([0, -0.1, 0]) {
  wall() box([2.4, -17.8, -1.6], [5.95, -7.6, 3.05]);
  trim() box([2.36, -17.84, -1.6], [5.99, -7.56, 0.42]);
  material("lead") {
    box([1.9, -18.3, 3.05], [6.45, -7.1, 3.17]);
    box([1.75, -18.45, 3.17], [6.6, -6.95, 3.32]);
  }
  for (door = [[-10, 1.25, 2.25], [-13.4, 1.9, 2.45]]) {
    material("green-paint") box([5.95, door[0] - door[1] / 2, 0], [6.02, door[0] + door[1] / 2, door[2]]);
    material("shadow") for (y = [door[0] - door[1] / 2 - 0.05, door[0] + door[1] / 2]) box([5.95, y, 0], [6.01, y + 0.05, door[2] + 0.05]);
  }
  material("black-boards") box([3.75, -23.1, -1.6], [6, -17.8, 2.35]);
  material("lead") box([3.5, -23.4, 2.35], [6.4, -17.6, 2.5]);
}
