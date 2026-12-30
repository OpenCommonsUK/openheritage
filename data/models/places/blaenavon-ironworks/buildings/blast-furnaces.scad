use <openheritage-1.scad>

// In the frame of the ironworks (see balance-tower.scad). Heights are above 350 m.
AT = [30, 16];
RUBBLE = "brown-rubble";
FACE = "darkened-stone";
WALL = "brown-rubble";
BACK = 25.2;              // the masonry runs into the terrace behind
TERRACE = 18.3;

// A core of rough stones, which narrows from one outline [u0, v0, u1, v1] to another in uneven courses
module core(low, high, z0, z1, seed, stone = RUBBLE, step = 0.38) {
  n = ceil((z1 - z0) / step);
  for (i = [0 : n - 1]) {
    t = i / n;
    r = rands(-0.32, 0.32, 48, seed * 100 + i);
    o = [for (k = [0 : 3]) low[k] + (high[k] - low[k]) * t];
    w = o[2] - o[0];
    d = o[3] - o[1];
    material(stone) translate([0, 0, z0 + i * step]) linear_extrude(step + 0.02) polygon([
      for (k = [0 : 11]) [o[0] + w * k / 12, o[1] + r[k]],
      for (k = [0 : 11]) [o[2] + r[12 + k], o[1] + d * k / 12],
      for (k = [0 : 11]) [o[2] - w * k / 12, o[3]],
      for (k = [0 : 11]) [o[0] + r[36 + k], o[3] - d * k / 12],
    ]);
  }
}

// A smooth faced block that leans back, from one outline to another
module faced(low, high, z0, z1, stone = FACE) material(stone) hull() {
  translate([low[0], low[1], z0]) cube([low[2] - low[0], low[3] - low[1], 0.02]);
  translate([high[0], high[1], z1]) cube([high[2] - high[0], high[3] - high[1], 0.02]);
}

module plate(size = 0.34) material("black-iron") rotate([90, 0, 0]) cylinder(r = size, h = 0.12, $fn = 12);

// The space of an arch that goes into the front, at v
module cave(u, v, z, kind, wide, high, deep, stone, rise) material(stone) translate([u, v, z]) slab(deep, 2) arch(kind, wide, high, rise);

module ragged(from, to, thick, tops, stone, base) material(stone) ruined_wall(from, to, thick, tops, base = base);

translate([-AT[0], -AT[1], 0]) {
  // The oldest furnace, behind its cast house: a tall block with its facing, and rubble on top
  part("furnace-2") {
    difference() {
      union() {
        faced([3, 11.5, 14.9, BACK], [4, 12.7, 13.6, BACK], -0.5, 12.6, "sooty-stone");
        faced([4, 12.7, 13.6, BACK], [4.4, 13, 13.2, BACK], 12.6, 14.4, RUBBLE);
        core([4.4, 13.4, 13.1, BACK], [5.2, 15, 12.6, BACK], 14.4, 15.4, 3);
        core([4.2, 18.6, 13.4, BACK], [4.6, 20.4, 12.8, BACK], 15, TERRACE, 4);
      }
      material("shadow") translate([13, 17, 1.2]) rotate([90, 0, 90]) linear_extrude(4) arch("pointed", 1.8, 2.6);
    }
    for (v = [14.6, 17.4, 20.2]) for (z = [9.6, 12]) translate([14.95 - z * 0.1 + 0.12, v, z]) rotate([0, 0, 90]) plate(0.26);
    for (u = [6, 9, 12]) translate([u, 12.6, 12]) plate(0.26);
  }

  // The wall that holds up the terrace from which the furnaces were filled
  part("charging-wall") {
    ragged([-9, 23.6], [4, 23.4], 2, [[0, 13.4], [1.5, 14.2], [3, 13], [5, 12.4], [6.4, 15], [7.2, 17.3], [9, 17.1], [10.5, 16.4], [13, 17.6]], WALL, 1.5);
    translate([0.8, 23.4, 12.6]) material("shadow") scale([1, 1, 0.75]) rotate([90, 0, 0]) cylinder(r = 0.6, h = 0.16, $fn = 16);
    ragged([-32.4, 22.4], [-32, 30], 1.5, [[0, 9.6], [1.5, 13.6], [3, 14.1], [4.2, 16.4], [6, 17.2], [7.6, 18]], WALL, 2);
    ragged([-32, 27.6], [-20, 29.4], 1.2, [[0, 15], [3, 13.8], [6, 13.4], [9, 12.4], [12.1, 12]], WALL, 5);
    ragged([14, 22.8], [31.5, 21.7], 3.4, [[0, 17.2], [2, 17], [5, 17.3], [9, 16.8], [13, 17.1], [17.5, 17.6]], WALL, 1);
    for (i = [0 : 5]) for (z = [11.6, 13.2, 14.8]) translate([21.6 + i * 1.5, 22.32 - i * 0.095, z]) plate();
    ragged([42, 23], [46, 23], 2.4, [[0, 17.6], [2, 16.6], [4, 18]], WALL, 2);
    ragged([56.6, 23.4], [71, 23.8], 1.8, [[0, 17.6], [2.5, 18.7], [4, 17.8], [7, 18.1], [10, 18.4], [12.4, 19.6], [14.4, 19.2]], WALL, 2);
    // Fallen masonry on the slope in the recess
    for (s = [[18, 19.6, 4.4, 2.4], [21, 18.4, 6.2, 2.1], [23, 19.4, 7, 2.6], [27.4, 17.4, 6.8, 1.8], [19.5, 16.2, 3.2, 1.6]])
      translate([s[0], s[1], s[2]]) rotate([0, 0, s[0] * 37]) material(RUBBLE) rough_stone([s[3], s[3] * 0.7, s[3] * 0.62], seed = s[0], sunk = 1.5);
  }

  // The furnace with the great arch: squared stone below, a rough core where the rest was taken, and the brick neck
  part("furnace-4") {
    difference() {
      union() {
        faced([30.6, 8.6, 43.2, 20], [31.3, 9.7, 42.5, 20], 1, 5.2);
        faced([31.6, 9.2, 40.8, 20], [32.2, 10.1, 40.2, 20], 5.2, 8);
        core([31.2, 10, 42.6, BACK], [34, 13.6, 40.6, BACK], 5.2, 12.8, 1);
        core([33, 18.4, 41.6, BACK], [34, 19.8, 41.2, BACK], 12.8, 17.2, 7);
      }
      cave(36.6, 9, 2, "round", 4.5, 5.2, 3.6, "brown-brick");
      cave(36.6, 12.4, 2, "segmental", 2.9, 3.1, 3.5, "shadow", 0.8);
    }
    translate([36.6, 9.15, 2]) material("brown-brick") slab(0.6, 0.05) difference() {
      arch("round", 5.7, 5.8);
      arch("round", 4.5, 5.2);
    }
    translate([36.6, 12.55, 2]) material("faded-brick") slab(0.3, 0.1) difference() {
      arch("segmental", 4, 3.7, 1.2);
      arch("segmental", 2.9, 3.1, 0.8);
    }
    material("rail") box([35.6, 13, 2], [37.6, 13.4, 3]);                                       // what is left of the hearth
    translate([37.2, 16.9, 0]) difference() {
      union() {
        material("faded-brick") turned([[3.5, 11.6], [3.15, 13.4], [3, 15.7]], 24);
        for (z = [13, 14.2, 15.1]) material("rail") translate([0, 0, z]) cylinder(r = 3.28 - (z - 13) * 0.08, h = 0.14, $fn = 24);
      }
      material("shadow") translate([0, 0, 14.6]) cylinder(r = 2.3, h = 3, $fn = 20);
    }
    material("black-iron") {
      for (h = [0.15, 1.1]) bar([34, 7.7, 2 + h], [39, 7.7, 2 + h], 0.06);
      for (u = [34 : 0.25 : 39]) bar([u, 7.7, 1.8], [u, 7.7, 3.15], 0.035);
    }
  }

  // The last furnace, which has lost nearly all its facing
  part("furnace-5") {
    difference() {
      union() {
        core([44.8, 8.8, 57.6, BACK], [48.2, 13.4, 55, BACK], 1.8, 16.2, 2);
        faced([45, 8.5, 57.4, 12], [45.2, 8.9, 57.2, 12], 1.5, 3.4);
      }
      cave(53.6, 9, 2.6, "flat", 2.9, 3.4, 4, "shadow");
    }
    material(RUBBLE) box([43.9, 13, 2], [46.6, BACK, 14.6]);
    material("cladding") {
      hull() { box([48.8, 12.6, 16], [53.4, 17, 17.4]); box([48.8, 16.6, 16], [53.4, 17, 17.7]); }
      hull() { box([53, 16.6, 15.3], [56.4, 20.2, 16.7]); box([53, 16.6, 15.3], [53.2, 20.2, 17.1]); }
    }
  }
}
