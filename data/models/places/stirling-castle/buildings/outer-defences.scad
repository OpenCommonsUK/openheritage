use <openheritage-1.scad>
// The defences of 1708 to 1714, in front of the gatehouse. x is east and y north, in metres from 279000, 694000 on the
// National Grid, and the marker is at 60, 0. Heights are metres above sea level, less 85, which is the floor of the ditch.

// A filled bastion: flat on top, with walls down to `base`.
module fill(top, base, points) translate([0, 0, base]) linear_extrude(top - base) polygon(points);

// A parapet that slopes outwards. `out` is its outer edge on the ground, walked with the outside on the right.
module parapet(out, thick, base, inner, outer) for (i = [0 : len(out) - 2]) {
  a = out[i];
  b = out[i + 1];
  long = norm(b - a);
  stand(a, b) translate([-0.02, 0, 0]) rotate([90, 0, 90]) linear_extrude(long + 0.04)
    polygon([[0, base], [0, outer], [thick, inner], [thick, base]]);
}
// A plain wall along a line, with the height of its top at each point.
module wall(line, tops, base, thick = 0.9) for (i = [0 : len(line) - 2]) {
  a = line[i];
  b = line[i + 1];
  long = norm(b - a);
  stand(a, b) slab(thick) polygon([[-0.05, base], [long + 0.05, base], [long + 0.05, tops[i + 1]], [-0.05, tops[i]]]);
}

FRONT = [[70.9, -49.6], [72.2, -35], [73.4, -20], [75.3, -9.5], [77.6, 5], [79.7, 19], [80.6, 26.6]];

translate([-60, 0, 0]) {
  material("weathered-stone") {
    // The front wall, straight up from the ditch.
    wall([FRONT[0], FRONT[1], FRONT[2], [75.2, -10]], [10.6, 10.7, 10.8, 11.6], -1, 1.4);
    // The Counterguard: the casemates behind the front, the arm that crosses to the gate, and the arm along the garden.
    fill(13.2, -1, [[64.5, 0], [66, 16.4], [79.3, 16.4], [77.6, 5], [75.3, -9.5], [71, -9.6]]);
    fill(13.3, 5, [[46, 4], [60, 1], [66, 1], [75.3, 0], [75.3, -9.5], [60, -8.6], [50.5, -6.6], [40, -3]]);
    fill(13.4, 4, [[45.8, 4], [38, 0], [21, -25.6], [31.4, -34], [50.5, -6.6], [52, -2]]);
    fill(11.2, 3.5, [[21, -25.6], [31.4, -34], [20.6, -48.4], [16.4, -43.4], [24.5, -30.5]]);
    fill(9.6, -1, [[60.5, 18], [66, 16.3], [79.4, 16.3], [80.6, 26.6], [73.5, 31.3], [62, 30.5]]);
    // Parapets
    parapet([[75.3, -9.5], [77.6, 5], [79.7, 19], [80.6, 26.4]], 3.4, 9, 14.6, 13);
    parapet([[50.5, -6.6], [60, -8.6], [75.3, -9.7]], 3, 12, 14.6, 13.6);
    parapet([[31.4, -34], [50.5, -6.6]], 3, 12, 14.7, 13.6);
    parapet([[20.6, -48.4], [31.4, -34]], 2.2, 9, 11.8, 10.4);
    parapet([[16.4, -43.4], [20.6, -48.4]], 1, 9, 11.7, 11.5);
    // The south wall, along the edge of the rock.
    wall([[31.4, -34.6], [50, -42.7], [69.4, -51.2], [82, -55.8], [94.5, -60.4]], [10.6, 10.6, 11, 7.2, 6.2], -3);
    // The French Spur, which covers the ditch from the north.
    fill(6.5, -4, [[80.4, 26.4], [90, 28], [93, 28], [101, 40], [92, 49.6], [80, 56], [73, 46], [70, 34]]);
    wall([[80.2, 26.2], [90, 27.7], [93.2, 27.8], [101.8, 40], [92.3, 50.4], [78, 61.6]], [8.7, 8.7, 8.7, 8.4, 8, 8], -5);
    // The three-gun battery, on the stump of the Elphinstone Tower.
    fill(12.2, 4, [[70, 46], [75, 45.6], [84, 50.3], [77.4, 61.4], [69.5, 61.6]]);
    parapet([[74.6, 45.4], [84.1, 50.3], [77.4, 61.6], [69.6, 61.8]], 1.6, 6, 13.9, 13.5);
    // The sides of the ramp up to the gate.
    wall([[52.2, 23.4], [57.6, 10.4]], [12.9, 10.6], 7, 0.5);
    wall([[44.6, 9], [41.2, 20.4]], [10.6, 12.6], 7, 0.5);
  }
}
