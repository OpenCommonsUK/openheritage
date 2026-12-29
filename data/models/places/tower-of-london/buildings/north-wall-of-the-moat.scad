use <openheritage-1.scad>
// The low stone wall round the outside of the moat, with the black railings on top. x is east and y is north. The line and heights are
// from the laser survey, and the look from a photograph.

LINE = [[-160.7, -121.96], [-133.47, -48.86], [-126.09, -26.88], [-122.81, -23.15], [-118.22, -20.61], [0, 0], [5.71, 2.23], [11.63, 3.22], [17.34, 2.22], [67.41, -18.03], [112.15, -35.4]];
module run(a, b) let (long = norm(b - a), many = floor(long / 0.55)) stand(a, b) {
  material("buff-ragstone") box([-0.25, 0, -1], [long + 0.25, 0.9, 3.75]);
  material("ashlar") box([-0.25, -0.1, 3.7], [long + 0.25, 1, 3.95]);
  material("black-iron") translate([0, 0.45, 3.95]) {
    for (z = [0.12, 1.15]) box([0, -0.02, z], [long, 0.02, z + 0.06]);
    for (i = [0 : many]) translate([i * long / many - 0.02, -0.02, 0]) cube([0.04, 0.04, i % 5 == 0 ? 1.6 : 1.45]);
  }
}
for (i = [0 : len(LINE) - 2]) run(LINE[i], LINE[i + 1]);
