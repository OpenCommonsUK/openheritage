use <openheritage-1.scad>
// x runs along the row, towards the south-east, and y up the slope. Heights are above 84 m.

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module magazine(x, y, eaves, ridge, base) {
  middle = (y[0] + y[1]) / 2;
  material("whinstone") along_x(x[0], x[1])
    polygon([[y[0], base], [y[1], base], [y[1], eaves], [middle, ridge], [y[0], eaves]]);
  for (e = [x[0], x[1] - 0.5]) material("sooty-stone") along_x(e, e + 0.5) polygon([[y[0] - 0.1, eaves - 0.2], [y[0] - 0.1, eaves + 0.4],
    [middle, ridge + 0.45], [y[1] + 0.1, eaves + 0.4], [y[1] + 0.1, eaves - 0.2]]);
  material("dark-slate") along_x(x[0] + 0.45, x[1] - 0.45) polygon([[y[0] - 0.2, eaves - 0.15], [middle, ridge], [y[1] + 0.2, eaves - 0.15],
    [y[1] + 0.2, eaves], [middle, ridge + 0.15], [y[0] - 0.2, eaves]]);
}
// The wall round a magazine, to hold an explosion in.
module blast_wall(from, to, top, base) material("whinstone") difference() {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] + 0.6, from[1] + 0.6, base - 1], [to[0] - 0.6, to[1] - 0.6, top + 1]);
}
magazine([-25.7, 29.3], [-3.7, 4.7], 5.1, 9, 0.5);
blast_wall([-28.4, -6.4], [33.6, 7.2], 4.8, 0);
magazine([-39.3, -31.8], [-2.4, 4.8], 5.3, 8, -0.5);
blast_wall([-44.6, -6.6], [-27.6, 6.6], 3.9, -0.5);
magazine([-61.6, -45.2], [-3.8, 4.4], 4, 8, -0.5);

// Stone ridges across the long roof, where the magazines and the stores between them meet, and small windows on the lower side.
// How they are spaced is a guess from commons-151330349.
RIDGES = [-21.7, -14.7, 2.3, 9.3];
material("sooty-stone") for (x = RIDGES) along_x(x - 0.2, x + 0.2) polygon([[-3.9, 4.9], [-3.9, 5.5], [0.5, 9.45], [4.9, 5.5], [4.9, 4.9]]);
for (x = [-24, -18.5, -11, -7, -3, 0.5, 5.8, 13, 17, 21, 25]) stand([x, -3.7], [x + 1, -3.7]) translate([0, 0, 3.1]) {
  material("sash-window") slab(0.1, 0.02) arch("flat", 0.7, 1.1);
  material("darkened-stone") slab(0.05, 0.06) difference() {
    translate([0, -0.2]) arch("flat", 1.1, 1.5);
    arch("flat", 0.7, 1.1);
  }
}
