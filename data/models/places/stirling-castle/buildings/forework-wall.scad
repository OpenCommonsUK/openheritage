use <openheritage-1.scad>
// x runs along the front of the gatehouse, towards the east, and y inwards, from the same point as in forework.scad. Heights are
// above 97 m.

// A parapet between two points, with its outside on the right: solid up to `low`, then merlons up to `top`.
module battlement(from, to, thick, base, low, top, merlon = 1.0, gap = 0.6) {
  long = norm(to - from);
  count = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / count;
  stand(from, to) slab(thick) {
    translate([0, base]) square([long, low - base]);
    for (i = [0 : count]) translate([i * step, low - 0.01]) square([merlon, top - low]);
  }
}

// The curtain wall between the gatehouse and the Prince's Tower, which has a walk along its western half. Its lower part is paler.
material("tawny-stone") stand([-39.4, 8.9], [-18.5, 7.9]) slab(3.6) translate([0, -4.5]) square([21, 9.6]);
material("dark-stone") {
  stand([-39.4, 8.9], [-18.5, 7.9]) slab(3.6) translate([0, 5.05]) square([21, 1.15]);
  battlement([-39.4, 8.9], [-18.5, 7.9], 0.6, 5, 7.25, 7.75, 2.7, 2.5);
  // Its string of corbels, from commons-55042508
  stand([-39.4, 8.9], [-18.5, 7.9]) {
    box([0, -0.25, 5.65], [20.9, 0.1, 5.8]);
    for (i = [0 : 34]) box([i * 0.6, -0.2, 5.35], [i * 0.6 + 0.32, 0.1, 5.7]);
    for (i = [0 : 34]) box([i * 0.6 + 0.3, -0.12, 5.1], [i * 0.6 + 0.62, 0.1, 5.4]);
  }
}
material("whinstone") {
  battlement([-18.5, 7.9], [-5.4, 7.2], 1, -4, 6, 6.7, 1.3, 0.7);
  // What is left of the round tower between them
  translate([-15.6, 8, -4]) cylinder(r = 4.2, h = 4.4, $fn = 32);
}
