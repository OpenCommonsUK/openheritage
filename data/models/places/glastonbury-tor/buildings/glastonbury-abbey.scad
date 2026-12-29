// The ruins of the great church of Glastonbury Abbey. Lengths are in metres. x runs along the church from west to east, and
// y runs to the north. Zero is in the crossing, where the central tower stood, 22.2 m above the sea. Each piece stands where
// the laser survey found it, as high as it is there. The arches and windows are from photographs.

use <openheritage-1.scad>

STONE = "weathered-stone";
TRIM = "stone";
CORE = "limestone-rubble";          // the rough middle of the walls, where the smooth stone has gone

// A pointed arch as a moulded frame, on a pair of shafts, standing against a wall.
module frame(width, height, ring = 0.3, proud = 0.14) material(TRIM) {
  slab(0.02, proud) difference() {
    intersection() {
      offset(delta = ring) arch("pointed", width, height);
      translate([-width, 0]) square([2 * width, height + 1]);
    }
    translate([0, -0.01]) arch("pointed", width, height);
  }
}
module shaft(high, r = 0.13) material(TRIM) {
  cylinder(r = r, h = high, $fn = 8);
  translate([0, 0, high - 0.05]) box([-r * 1.6, -r * 1.6, 0], [r * 1.6, r * 1.6, 0.3]);
  translate([0, 0, -0.5]) box([-r * 1.7, -r * 1.7, 0], [r * 1.7, r * 1.7, 0.75]);
}

// One side of the arch that held up the central tower, with a piece of the transept wall beside it. x is the distance away
// from the middle of the church, and minus y is the west side.
module pier(tops, end) {
  arch_at = 5.35;           // the way through to the aisle of the choir
  openings() {
    difference() {
      union() {
        material(STONE) ruined_wall([0, 0.9], [end, 0.9], 2, tops);
        material(STONE) intersection() {
          ruined_wall([0, 0], [4, 0], 3.7, tops);
          box([-1, 0, -2], [3.6, 3.7, 40]);
        }
      }
      // The clerestory passage, which is open where the wall has broken away.
      material(STONE) translate([3.4, 0.5, 15]) slab(5, 0) arch("pointed", 0.95, 2.4);
    }
    translate([arch_at, 0.9, -0.01]) opening("pointed", 2.7, 6.9, depth = 2.6, sides = TRIM, ring = TRIM, ring_width = 0.42, proud = 0.1);
    // The two small arches of the gallery.
    for (s = [-1, 1]) translate([5 + s * 0.48, 0.9, 9.1]) opening("pointed", 0.72, 1.75, depth = 0.7, fill = "dark-stone", sides = TRIM, ring = TRIM, ring_width = 0.1, proud = 0.05);
  }
  // Half of the great arch round the gallery, which broke with the wall.
  material(TRIM) translate([6.2, 0.9, 7.6]) slab(0.02, 0.16) intersection() {
    difference() {
      offset(delta = 0.45) arch("pointed", 4.6, 6.2);
      translate([0, -1]) arch("pointed", 4.6, 7.2);
    }
    translate([-3, 0]) square([2.3, 5.8]);
  }
  material(TRIM) {
    box([3.6, 0.72, 7.55], [end, 0.95, 7.75]);
    box([3.6, 0.72, 13.2], [5.3, 0.95, 13.4]);
  }
  // The shafts that ran up to the vault, on the pier's corners and its inner face.
  for (p = [[0, 0.5], [-0.1, 1.2], [-0.15, 1.85], [-0.1, 2.5], [0, 3.2], [3.65, 0.45], [0.6, -0.05], [3, -0.05], [0.6, 3.75], [3, 3.75], [3.65, 3.3]])
    translate([p[0], p[1], 0]) shaft(p[0] < 0.7 ? 15.2 : 14.4);
  for (x = [3.72, 6.95]) translate([x, 0.8, 0]) shaft(4.6, 0.1);
  // A stone bracket halfway up on the side of the choir.
  for (z = [9.2, 11.6]) material(TRIM) hull() {
    translate([1.8, 3.6, z]) cylinder(r = 0.35, h = 0.3, $fn = 10);
    translate([1.8, 3.6, z - 0.7]) cylinder(r = 0.1, h = 0.1, $fn = 10);
  }
}
// The north pier is at x = -5.3 to -1.6, and grows to the north. The south one is its mirror image, and stands higher.
translate([-5.3, 8.1, 0]) mirror([1, -1, 0]) pier(
  [[0, 16.6], [0.5, 17], [1.8, 18], [3, 18.9], [3.9, 19.5], [4.3, 19.1], [4.4, 17.2], [4.6, 14.8], [5.3, 14], [5.8, 13], [6.4, 11.6], [7, 11.3], [7.1, 9.6], [8.6, 9.5]], 8.6);
translate([-5.3, 0.1, 0]) rotate(-90) pier(
  [[0, 17], [0.6, 17.8], [1.4, 18.6], [2.6, 20], [3.6, 20.8], [4.4, 21.2], [4.45, 18], [4.7, 15.8], [5.4, 14.4], [5.8, 13], [6.1, 11.5], [6.3, 9.6], [8, 9.4]], 8);

// A bay of an aisle wall, seen from inside: a tall pointed arch standing on shafts, with a narrower window in it.
module bay(width, sill, top, blind = false) {
  frame(width, top + 0.7, ring = 0.25, proud = 0.2);
  for (s = [-1, 1]) translate([s * (width / 2 + 0.12), -0.12, 0]) shaft(top + 0.7 - width * 0.87, 0.1);
}

// The south wall of the choir's aisle. It is seen best from the north, so x is turned: the wall is built from east to west.
module choir_south() {
  WINDOWS = [-0.8, 4.4, 9.6, 14.2];
  openings() {
    union() {
      material(CORE) ruined_wall([-5, -9.9], [16.9, -9.9], 1.5, [[0, 9.4], [3, 9.6], [7, 9.9], [11, 9.3], [14, 9.7], [18, 9.5], [20.8, 9.2], [21.6, 7.5], [21.9, 5]]);
      material(STONE) ruined_wall([-5, -8.45], [16.6, -8.45], 0.75, [[0, 9.2], [6, 9.4], [12, 9], [18, 9.1], [20.6, 8.7], [21.3, 6]]);
    }
    for (x = WINDOWS) translate([x, -7.7, 3.7]) rotate(180) opening("pointed", x < 0 ? 1.9 : 1.3, 4, depth = 2.6, sides = STONE, ring = TRIM, ring_width = 0.2, proud = 0.06);
  }
  for (x = WINDOWS) translate([x, -7.7, 0]) rotate(180) bay(3.3, 3.7, 7.7);
  material(TRIM) {
    box([-3, -7.72, 3.35], [16.4, -7.52, 3.52]);
    box([-3, -7.72, -0.5], [16.6, -7.35, 0.4]);
  }
  // The rough stumps of buttresses on the outside.
  for (x = [-3.6, 1.8, 7, 12, 16]) translate([x, -9.85, 0]) material(CORE) buttress(1.3, [[1.1, 3.2], [0.6, 7.4]]);
  // Low wall in the gap, and one more bay beyond it.
  material(CORE) ruined_wall([16.5, -9.9], [26, -9.9], 1.6, [[0, 4], [0.8, 2.6], [3, 0.6], [7.6, 0.6], [8.6, 2.4], [9.5, 3.4]]);
  openings() {
    union() {
      material(CORE) ruined_wall([25.8, -9.9], [31.6, -9.9], 1.5, [[0, 6.6], [0.7, 8.8], [2, 9.6], [4, 9.9], [5.2, 9.6], [5.8, 6]]);
      material(STONE) ruined_wall([26.3, -8.45], [31.2, -8.45], 0.75, [[0, 6], [0.5, 8.6], [4.4, 9.2], [4.9, 6.2]]);
    }
    translate([28.8, -7.7, 3.7]) rotate(180) opening("pointed", 1.1, 4.1, depth = 0.5, fill = STONE, sides = STONE, ring = TRIM, ring_width = 0.2, proud = 0.06);
  }
  translate([28.8, -7.7, 0]) rotate(180) bay(3.1, 3.7, 7.6);
  material(CORE) {
    ruined_wall([31.4, -9.9], [40, -9.9], 1.4, [[0, 5.6], [0.7, 3.6], [1.6, 1], [5, 0.5], [6, 2.6], [7.4, 0.8], [8.6, 1.4]]);
    for (x = [26.4, 31]) translate([x, -9.85, 0]) buttress(1.2, [[1, 3], [0.5, 7]]);
  }
}
choir_south();

// The north wall of the choir's aisle, with the chapel of St Thomas behind it.
module choir_north() {
  openings() {
    union() {
      material(STONE) ruined_wall([-4.6, 14.9], [9.4, 14.9], 1.9, [[0, 9.4], [4, 9.5], [9, 9.6], [13, 9.6], [14, 7.8]]);
      material(CORE) ruined_wall([9.2, 15.1], [16.8, 15.1], 1.7, [[0, 9.2], [1.4, 7.6], [3, 7], [4.4, 7.2], [6.4, 6.6], [7.6, 3.2]]);
    }
    translate([0.6, 14.9, -0.01]) opening("pointed", 2.5, 7.4, depth = 2.6, sides = TRIM, ring = TRIM, ring_width = 0.42, proud = 0.12);
    translate([5.6, 14.9, 1.5]) opening("pointed", 1.7, 6.2, depth = 0.35, fill = STONE, sides = TRIM, ring = TRIM, ring_width = 0.25, proud = 0.1);
    translate([12.4, 15.1, 3.4]) opening("pointed", 1.3, 3.2, depth = 2.4, sides = TRIM, ring = TRIM, ring_width = 0.25, proud = 0.1);
  }
  for (x = [-0.95, 2.15, 3.6, 7.6]) translate([x, 14.75, 0]) shaft(5.8, 0.11);
  material(TRIM) for (x = [-0.8, 0]) box([2.3, 14.7, -0.5], [9.2, 14.95, 0.45]);
  // Rough stumps of the walls that ran out from it.
  material(CORE) {
    ruined_wall([9.1, 12.9], [10.6, 12.9], 2.2, [[0, 6.6], [0.9, 7.2], [1.5, 5.8]]);
    ruined_wall([13.6, 12.6], [16.4, 12.6], 2.6, [[0, 6.9], [1.4, 6.2], [2.2, 4.6], [2.8, 2.6]]);
  }
  // The chapel: two side walls and the end.
  openings() {
    union() {
      material(STONE) ruined_wall([4, 16.6], [4, 24], 1.5, [[0, 9.5], [4, 9.4], [7.4, 9.7]]);
      material(STONE) ruined_wall([8.6, 16.6], [8.6, 24], 1.5, [[0, 9.4], [3, 9.7], [7.4, 9.3]]);
      material(STONE) ruined_wall([3.9, 22.6], [7.2, 22.6], 1.4, [[0, 9.6], [1, 7.4], [2.4, 7.6], [3.3, 9.5]]);
    }
    translate([8.6, 20, 3.4]) rotate(90) opening("pointed", 1.7, 4.4, depth = 2, sides = TRIM, ring = TRIM, ring_width = 0.25);
    translate([5.5, 24, 3.2]) rotate(180) opening("pointed", 2.1, 4, depth = 2, sides = TRIM, ring = TRIM, ring_width = 0.25);
  }
}
choir_north();

// The south wall of the nave, with three windows high up because a cloister stood against the outside.
module nave_south() translate([0, 0, -1.6]) {
  WINDOWS = [-49.8, -43.6, -37.4];
  openings() {
    union() {
      material(CORE) ruined_wall([-55.6, -9.1], [-32.4, -9.1], 1.5, [[0, 11.6], [0.8, 12.3], [6, 12.5], [12, 12.3], [18, 12.4], [22, 12], [22.8, 10.6], [23.2, 8]], base = -1);
      material(STONE) ruined_wall([-55.3, -7.65], [-32.6, -7.65], 0.9, [[0, 11.4], [1, 12], [10, 12], [21, 11.8], [22.2, 10], [22.7, 7.6]], base = -1);
    }
    for (x = WINDOWS) translate([x, -6.75, 6.1]) rotate(180) opening("pointed", 1.75, 4.3, depth = 2.7, sides = STONE, ring = TRIM, ring_width = 0.3, proud = 0.08);
  }
  for (x = WINDOWS) translate([x, -6.75, 4.9]) rotate(180) bay(4, 0, 5.8);
  for (x = [-52.9, -46.7, -40.5, -34.4]) translate([x, -6.6, 0]) shaft(8.6, 0.13);
  material(TRIM) {
    box([-55.2, -6.77, 5], [-32.8, -6.55, 5.18]);
    box([-55.2, -6.77, -1], [-32.8, -6.4, 0.5]);
  }
  // The outside is plain, with a ledge where the cloister's roof met it.
  material(TRIM) box([-55.5, -9.2, 7], [-32.8, -9, 7.2]);
  material(CORE) ruined_wall([-32.6, -9.1], [-26.5, -9.1], 2, [[0, 6.6], [0.7, 4.2], [2, 3.2], [4, 3.4], [5.4, 2.4], [6.1, 1]], base = -1);
}
nave_south();

// The stumps of two piers near the east end.
module east_stumps() {
  material(CORE) {
    ruined_wall([44, -7], [44, -1.6], 2.1, [[0, 1.8], [0.6, 3], [1.5, 5], [2.2, 5.5], [2.8, 5.2], [3.6, 3.2], [4.6, 1.8], [5.4, 1.2]]);
    ruined_wall([41.4, -5.4], [45.2, -5.4], 1.7, [[0, 1.2], [0.9, 3], [1.9, 5.3], [2.7, 3.2], [3.8, 1.3]]);
    ruined_wall([44.2, 8], [44.2, 15], 1.4, [[0, 1.6], [0.6, 2.5], [1.6, 3], [2, 1.9], [4, 1.9], [4.8, 3.2], [6, 4], [7, 2.6]]);
    ruined_wall([41, 13.8], [44.3, 13.8], 1.3, [[0, 1], [1, 1.8], [2.4, 3.2], [3.3, 3.4]]);
    ruined_wall([42, 8], [44, 8], 1.4, [[0, 1.4], [1, 2.4], [2, 2]]);
  }
  material(STONE) {
    box([41.2, -7.3, -0.5], [44.7, -1.4, 0.55]);
    box([41.6, 7.7, -0.5], [44.6, 15.2, 0.55]);
  }
}
east_stumps();
