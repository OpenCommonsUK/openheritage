use <openheritage-1.scad>
// Two blocks on the curtain wall east of the gatehouse. x runs along them, towards the east, and y inwards, towards the
// Outer Close, where the ground is at 0.4. Heights are above 97 m. Outside, the ground is at -4.5.

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module block(x, y, eaves, ridge) {
  middle = (y[0] + y[1]) / 2;
  material("stone") {
    along_x(x[0], x[1]) polygon([[y[0], -6], [y[1], -6], [y[1], eaves], [middle, ridge], [y[0], eaves]]);
    for (e = [x[0], x[1] - 0.5]) along_x(e, e + 0.5) polygon([[y[0], eaves - 0.1], [y[0], eaves + 0.4], [middle, ridge + 0.4],
      [y[1], eaves + 0.4], [y[1], eaves - 0.1]]);
  }
  material("slate") along_x(x[0] + 0.45, x[1] - 0.45) polygon([[y[0] - 0.2, eaves - 0.1], [middle, ridge], [y[1] + 0.2, eaves - 0.1],
    [y[1] + 0.2, eaves + 0.05], [middle, ridge + 0.15], [y[0] - 0.2, eaves + 0.05]]);
}
block([6.8, 18.6], [5.9, 14.2], 6.7, 9.3);
block([19.8, 36.4], [4.9, 14], 6.2, 9.6);
translate([7.4, 11, 7]) rotate(90) chimney([1.8, 0.9], 3.6, "stone", 3);
translate([18.2, 10.4, 6.8]) rotate(90) chimney([2.2, 0.9], 3.1, "stone", 3);
translate([23.4, 9.1, 8.5]) rotate(90) chimney([1.8, 0.9], 2.6, "stone", 3);
translate([32.8, 9.1, 8.5]) rotate(90) chimney([1.9, 1], 2.6, "stone", 4);
translate([28.4, 5.5, 5]) chimney([1.6, 0.8], 5.4, "stone", 2);
// The old curtain wall in front, up to the sills.
material("weathered-stone") {
  box([5, 4.6, -7], [20, 6.2, 3.7]);
  box([18.4, 4.4, -7], [36.6, 5.2, 5]);
}
