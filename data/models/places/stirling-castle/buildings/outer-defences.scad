use <openheritage-1.scad>
// The defences of 1708 to 1714, in front of the gatehouse. x is east and y north, in metres from 279000, 694000 on the
// National Grid, and the marker is at 60, 0. Heights are metres above sea level, less 85, which is the floor of the ditch.
// Lines and heights are from the laser survey, and openings from commons-151330299, commons-73250822 and commons-47040472.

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

// Grass over a flat top, and over the slope of a parapet
module turf(top, points) material("short-grass") translate([0, 0, top - 0.02]) linear_extrude(0.12) offset(delta = -0.45) polygon(points);
module bank(out, thick, inner, outer) material("short-grass") for (i = [0 : len(out) - 2]) {
  long = norm(out[i + 1] - out[i]);
  stand(out[i], out[i + 1]) translate([-0.02, 0, 0]) rotate([90, 0, 90]) linear_extrude(long + 0.04)
    polygon([[0.55, outer + 0.55 * (inner - outer) / thick], [0.55, outer + 0.55 * (inner - outer) / thick + 0.12], [thick - 0.4, inner + 0.08], [thick - 0.4, inner - 0.1]]);
}

FRONT = [[70.9, -49.6], [72.2, -35], [73.4, -20], [75.2, -10]];
GATE_AT = 24;  // the way in, along the front from its south end
CASEMATES = [[66, -9], [64.5, 0], [66, 16.4], [79.3, 16.4], [77.6, 5], [75.3, -9.5]];
CROSS = [[46, 4], [60, 1], [66, 1], [75.3, 0], [75.3, -9.5], [60, -8.6], [50.5, -6.6], [40, -3]];
GARDEN = [[42.4, 4.2], [41.2, 2.6], [38.5, -0.5], [21, -25.6], [31.4, -34], [50.5, -6.6], [52, -2], [46.4, 3.4]];
LOW_END = [[21, -25.6], [31.4, -34], [20.6, -48.4], [16.4, -43.4], [24.5, -30.5]];
CORNER = [[60.5, 18], [66, 16.3], [79.4, 16.3], [80.6, 26.6], [73.5, 31.3], [62, 30.5]];
SPUR = [[80.4, 26.4], [90, 28], [93, 28], [101, 40], [92, 49.6], [80, 56], [73, 46], [70, 34]];
BATTERY = [[70, 46], [75, 45.6], [84, 50.3], [77.4, 61.4], [69.5, 61.6]];
// The far side of the ditch: where it runs, and the height of its top
DITCH = [[82, -48, 4.2], [82.6, -42, 4.6], [84, -32, 4.9], [84.7, -28, 5.2]];
DITCH_NORTH = [[85.2, -23.5, 5.2], [86.1, -16, 5.1], [87.6, -6, 5], [88.4, 0, 4.8], [90, 9, 4.7], [91, 14, 4.3], [93, 17, 4.1], [97, 20, 3.9]];
WAY = [[[41.2, 17], [46.2, 16.4], 11], [[41.7, 13.6], [47.4, 13], 11.05], [[42.9, 10.6], [47, 10.4], 11.35], [[44, 7.2], [47, 7], 12.05], [[42.8, 4.2], [46.2, 3.6], 13.1]];
module side(line) for (i = [0 : len(line) - 2]) wall([[line[i + 1][0], line[i + 1][1]], [line[i][0], line[i][1]]], [line[i + 1][2], line[i][2]], -0.6, 0.75);

translate([-60, 0, 0]) {
  material("whinstone") {
    // The front wall, straight up from the ditch.
    difference() {
      wall(FRONT, [10.6, 10.7, 10.8, 11.6], -1, 1.4);
      stand(FRONT[1], FRONT[2]) translate([GATE_AT - 14.7, 2, 4.5]) slab(3, 4) arch("round", 2.8, 3.4);
    }
    // The passage behind the gate
    difference() {
      box([66.8, -29.6, 3.5], [71.5, -20.4, 10]);
      stand(FRONT[1], FRONT[2]) translate([GATE_AT - 14.7, 0, 4.5]) slab(12, 4) arch("round", 2.8, 3.4);
    }
    // The Counterguard: the casemates behind the front, the arm that crosses to the gate, and the arm along the garden.
    fill(13.2, -1, CASEMATES);
    fill(13.3, 5, CROSS);
    difference() {
      fill(13.4, 4, GARDEN);
      stand(GARDEN[2], GARDEN[3]) for (x = [2.4, 6.2]) translate([x, 0, 7.6]) slab(x < 3 ? 6 : 0.6, 1) arch("round", x < 3 ? 3 : 1.8, x < 3 ? 3.2 : 3);
    }
    fill(11.2, 3.5, LOW_END);
    fill(9.6, -1, CORNER);
    // Parapets
    parapet([[75.3, -9.5], [77.6, 5], [79.7, 19], [80.6, 26.4]], 3.4, 9, 14.6, 13);
    parapet([[50.5, -6.6], [60, -8.6], [75.3, -9.7]], 3, 12, 14.6, 13.6);
    parapet([[31.4, -34], [50.5, -6.6]], 3, 12, 14.7, 13.6);
    parapet([[20.6, -48.4], [31.4, -34]], 2.2, 9, 11.8, 10.4);
    parapet([[16.4, -43.4], [20.6, -48.4]], 1, 9, 11.7, 11.5);
    // The south wall, along the edge of the rock.
    wall([[31.4, -34.6], [50, -42.7], [71.6, -52]], [10.6, 10.6, 10.6], -3);
    // Beyond the turret it is lower, with a terrace of grass behind it and steps up from the ditch
    wall([[71.6, -52], [82, -55.8], [94.5, -60.4]], [7.1, 6.7, 6.1], -4);
    wall([[73.6, -48.6], [84.2, -52.6]], [5.2, 5], -1, 0.6);
    wall([[84.2, -52.6], [93, -55.8]], [5, 4.7], 1, 0.6);
    wall([[71.4, -48.9], [81.6, -48.9]], [4.1, 4], -1, 0.6);
    // The French Spur, which covers the ditch from the north, with two guns below and two above
    difference() {
      union() {
        fill(6.5, -4, SPUR);
        wall([[80.2, 26.2], [90, 27.7], [93.2, 27.8], [101.8, 40], [92.3, 50.4], [78, 61.6]], [8.7, 8.7, 8.7, 8.4, 8, 8], -5);
      }
      stand([80.2, 26.2], [90, 27.7]) for (x = [3, 8]) {
        translate([x, 0, 3.4]) slab(0.8, 1) arch("round", 1.7, 1.5);
        translate([x, 0, 7.4]) slab(2, 1) polygon([[-0.3, 0], [0.3, 0], [0.45, 2], [-0.45, 2]]);
      }
      stand([93.2, 27.8], [101.8, 40]) for (x = [4, 10]) translate([x, 0, 7.4]) slab(2, 1) polygon([[-0.3, 0], [0.3, 0], [0.45, 2], [-0.45, 2]]);
    }
    // The three-gun battery, on the stump of the Elphinstone Tower.
    fill(12.2, 4, BATTERY);
    fill(4, -1, [[71.5, -48.9], [81, -48.9], [81, -52], [72.5, -51]]);
    fill(4.95, 0, [[73.4, -48.7], [72.2, -51.4], [82.3, -55], [93.4, -59.1], [93, -55.8], [84.2, -52.6]]);
    parapet([[74.6, 45.4], [84.1, 50.3], [77.4, 61.6], [69.6, 61.8]], 1.6, 6, 13.9, 13.5);
    // The sides of the ramp up to the gate.
    wall([[52.2, 23.4], [57.6, 10.4]], [12.9, 10.6], 7, 0.5);
    wall([[42.7, 4.4], [43.7, 7.2], [42.6, 10.6], [41.4, 13.6], [40.8, 17.2]], [13.4, 12.8, 12.35, 12.2, 12.3], 7, 0.45);
    wall([[46.3, 17.3], [46.4, 15], [47.6, 12.6], [47.2, 10], [47.2, 7], [46.2, 3.6]], [11.5, 11.5, 11.7, 11.8, 12.4, 13.4], 7, 0.4);
    side(DITCH);
    side(DITCH_NORTH);
    // The bridge to the gate
    difference() {
      box([72.6, -28.4, -0.5], [85.2, -23.2, 5.7]);
      box([70, -27.9, 4.6], [90, -23.7, 8]);
      translate([79.2, 0, -0.6]) stand([0, 0], [1, 0]) translate([0, 40, 0]) slab(1, 80) arch("round", 6.4, 4.4);
    }
    // The sentry's turret on the corner over the ditch
    translate([70.9, -50.2, 0]) turned([[0.2, 8.6], [0.5, 9.1], [0.55, 9.3], [0.95, 9.7], [0.95, 9.9]], 16);
  }
  // The way that slopes up from the gate to the Counterguard: [west side, east side, height]
  material("setts") for (i = [0 : len(WAY) - 2]) hull() for (w = [WAY[i], WAY[i + 1]]) for (p = [w[0], w[1]]) translate([p[0], p[1], w[2] - 1.5]) cylinder(r = 0.05, h = 1.5, $fn = 4);
  material("dark-stone") {
    // Steps to the terrace behind the soldier, and the copings of the walls there
    for (i = [0 : 7]) translate([80 + i * 0.42, -50.9 - i * 0.16, 0]) box([0, 0, 1.5], [4.6 - i * 0.42, 1.8, 3.3 + i * 0.23]);
    wall([[71.6, -52.05], [82, -55.85], [94.5, -60.45]], [7.25, 6.85, 6.25], 6, 1);
    wall([[71.4, -48.95], [80, -48.95]], [4.25, 4.15], 3.9, 0.7);
    translate([70.9, -50.2, 0]) turned([[0, 9.8], [0.85, 9.8], [0.85, 12], [1, 12.05], [1, 12.2], [0.85, 12.25], [0.7, 12.55], [0.4, 12.85], [0.15, 13], [0.1, 13.15], [0.2, 13.3], [0.2, 13.45], [0, 13.6]], 16);
    // Dressed stone round the gate and the lower guns
    stand(FRONT[1], FRONT[2]) translate([GATE_AT - 14.7, 0, 4.5]) slab(0.3, 0.12) difference() {
      arch("round", 3.8, 4);
      translate([0, -0.1]) arch("round", 2.8, 3.5);
    }
    stand([80.2, 26.2], [90, 27.7]) for (x = [3, 8]) translate([x, 0, 3.4]) slab(0.2, 0.04) difference() {
      translate([0, -0.2]) arch("round", 2.2, 1.95);
      arch("round", 1.7, 1.5);
    }
    stand(GARDEN[2], GARDEN[3]) for (x = [2.4, 6.2]) translate([x, 0, 7.6]) slab(0.2, 0.05) difference() {
      arch("round", x < 3 ? 3.6 : 2.4, x < 3 ? 3.5 : 3.3);
      translate([0, -0.1]) arch("round", x < 3 ? 3 : 1.8, x < 3 ? 3.3 : 3.1);
    }
  }
  material("shadow") {
    stand([80.2, 26.2], [90, 27.7]) for (x = [3, 8]) translate([x, 0.7, 3.4]) slab(0.1) arch("round", 1.7, 1.5);
    stand(GARDEN[2], GARDEN[3]) {
      translate([2.4, 5.9, 7.6]) slab(0.1) arch("round", 3, 3.2);
      translate([6.2, 0.5, 7.6]) slab(0.1) arch("round", 1.8, 3);
    }
  }
  // The other arch is glazed
  material("timber") stand(GARDEN[2], GARDEN[3]) translate([6.2, 0.4, 7.6]) slab(0.08) {
    difference() {
      arch("round", 1.8, 3);
      translate([0, -0.1]) arch("round", 1.6, 3);
    }
    for (x = [-0.35, 0.35]) translate([x - 0.035, 0]) square([0.07, 2.8]);
    for (y = [0, 0.75, 2]) translate([-0.85, y]) square([1.7, 0.08]);
  }
  material("black-iron") stand([80.2, 26.2], [90, 27.7]) for (x = [3, 8]) {
    for (i = [-3 : 3]) box([x + i * 0.22 - 0.02, 0.3, 3.4], [x + i * 0.22 + 0.02, 0.34, 4.7 - abs(i) * 0.05]);
    for (z = [3.8, 4.3]) box([x - 0.8, 0.3, z], [x + 0.8, 0.34, z + 0.04]);
  }
  for (f = [[13.2, CASEMATES], [13.3, CROSS], [13.4, GARDEN], [11.2, LOW_END], [9.6, CORNER], [6.5, SPUR]]) turf(f[0], f[1]);
  bank([[75.3, -9.5], [77.6, 5], [79.7, 19], [80.6, 26.4]], 3.4, 14.6, 13);
  bank([[50.5, -6.6], [60, -8.6], [75.3, -9.7]], 3, 14.6, 13.6);
  bank([[31.4, -34], [50.5, -6.6]], 3, 14.7, 13.6);
  bank([[20.6, -48.4], [31.4, -34]], 2.2, 11.8, 10.4);
  turf(4.02, [[71.5, -48.9], [80.4, -48.9], [80.4, -51.5], [73.6, -48.8]]);
  turf(5, [[73.4, -48.6], [72.2, -51.3], [82.3, -54.9], [93.6, -59], [93.2, -55.6], [84.2, -52.6]]);
}

// The long wall along the esplanade's north side. A point is [x, y, top of the wall, ground outside], from the National Grid.
module low_wall(line, thick) for (i = [0 : len(line) - 2]) {
  a = line[i];
  b = line[i + 1];
  long = norm([b[0] - a[0], b[1] - a[1]]);
  stand([a[0], a[1]], [b[0], b[1]]) slab(thick)
    polygon([[-0.05, a[3]], [long + 0.05, b[3]], [long + 0.05, b[2]], [-0.05, a[2]]]);
}
translate([-60, 0, 0]) material("whinstone") low_wall([[112.4, 3.4, 3.3, -3], [98.2, 20.3, 4.4, -3], [92, 26, 4.4, -4]], 0.7);
