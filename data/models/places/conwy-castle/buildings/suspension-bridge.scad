use <openheritage-1.scad>
// Thomas Telford's suspension bridge of 1826. x is along the bridge towards the east bank and y to the north side, in metres
// from the middle of the deck. Heights are metres above sea level, and the last line takes 8.9 from them. The towers, the
// deck and the curve of the chains are measured from the laser survey of 2021.

LIME = "granite-courses";
ROCKFACED = "rock-faced-stone";
CHAIN = "white-paint";
TOWER = 50.1;  // from the middle of the bridge to the middle of each tower
APART = 3.4;   // from the middle of the deck to each row of chains, and to the middle of each turret
DECK = 8.9;

function ring(r, n = 24) = [for (i = [0 : n - 1]) r * [cos(i * 360 / n), sin(i * 360 / n)]];
// The height of the highest chain, so far from the middle of the bridge
function sag(x) = 12.9 + 6.9 * (x / TOWER) ^ 2;

module turret() {
  material(ROCKFACED) translate([0, 0, -4]) cylinder(r = 2.25, h = DECK + 3.8, $fn = 24);
  material(LIME) {
    translate([0, 0, DECK - 0.3]) cylinder(r = 2.3, h = 0.4, $fn = 24);
    translate([0, 0, DECK]) cylinder(r = 1.95, h = 12, $fn = 24);
    translate([0, 0, 20]) cylinder(r1 = 1.95, r2 = 2.15, h = 0.4, $fn = 24);
    battlements(ring(2.15), 0.4, 20.4, 20.9, 22.2, 0.8, 0.95, closed = true, cap = 0.12);
  }
}

// Two turrets with an arch between them, seen the same from both sides
module tower() {
  for (s = [-1, 1]) translate([0, s * APART, 0]) difference() {
    turret();
    for (a = [0, 180], z = [11.5, 16]) rotate(a) translate([1.95, 0, z]) rotate(90) material("shadow") slab(0.25, 0.3) {
      translate([-0.07, 0]) square([0.14, 1.6]);
      translate([-0.4, 0.8]) square([0.8, 0.14]);
    }
  }
  difference() {
    material(LIME) {
      box([-1.5, -2.6, DECK - 1], [1.5, 2.6, 17.4]);
      for (s = [-1, 1]) scale([s, 1, 1]) {
        for (y = [-1.4 : 0.7 : 1.4]) box([1.4, y - 0.15, 16.4], [1.85, y + 0.15, 17]);
        box([1.4, -2.4, 17], [1.85, 2.4, 17.4]);
        battlements([[1.85, -2.2], [1.85, 2.2]], 0.35, 17.35, 17.7, 18.4, 0.8, 0.45, cap = 0.1);
      }
    }
    translate([1.5, 0, DECK]) rotate(90) material(LIME) slab(4, 1) arch("segmental", 3, 5.4, 0.9);
  }
}

module chains() material(CHAIN) for (y = [-APART, APART]) {
  n = 14;
  for (i = [0 : 2 * n - 1], tier = [0 : 4]) {
    a = -TOWER + i * TOWER / n;
    b = a + TOWER / n;
    bar([a, y, sag(a) - tier * 0.42], [b, y, sag(b) - tier * 0.42], tier == 0 ? 0.1 : 0.13);
  }
  // From the tops of the towers down to the rock
  for (tier = [0 : 4]) {
    bar([TOWER, y, sag(TOWER) - tier * 0.42], [TOWER + 32, y, 9.6 - tier * 0.42], 0.13);
    bar([-TOWER, y, sag(TOWER) - tier * 0.42], [-TOWER - 14, y, 14.6 - tier * 0.42], 0.13);
  }
  for (x = [-46.5 : 1.5 : 46.5]) bar([x, y, DECK - 0.3], [x, y, sag(x) - 1.6], 0.05);
}

module deck() {
  material(CHAIN) for (s = [-1, 1]) {
    box([-48.6, s * APART - 0.12, DECK - 0.5], [48.6, s * APART + 0.12, DECK + 0.05]);
    bar([-48.5, s * 3.15, DECK + 1.15], [48.5, s * 3.15, DECK + 1.15], 0.07);
    bar([-48.5, s * 3.15, DECK + 0.12], [48.5, s * 3.15, DECK + 0.12], 0.06);
    // The railings are a lattice of diamonds
    for (x = [-48.4 : 1.1 : 47.2]) {
      bar([x, s * 3.15, DECK + 0.12], [x + 1.1, s * 3.15, DECK + 1.15], 0.035);
      bar([x, s * 3.15, DECK + 1.15], [x + 1.1, s * 3.15, DECK + 0.12], 0.035);
    }
  }
  material("tarmac") box([-48.6, -3.3, DECK - 0.35], [48.6, 3.3, DECK]);
}

module abutments() {
  material(ROCKFACED) {
    box([-58, -5, -4], [-48.6, 5, DECK - 0.05]);
    box([-58, -11.5, -4], [-50, -4, 9.6]);
    box([48.6, -5, -4], [58, 5, DECK - 0.05]);
    box([46.5, -14.5, -4], [54, -4, 9.6]);
  }
  material(LIME) for (s = [-1, 1]) {
    battlements([[-58, -11.5], [-50, -11.5], [-50, -5.4]], 0.4, 9.5, 10.6, 10.75, 99, 0.1, cap = 0);
    battlements([[46.5, -5.4], [46.5, -14.5], [54, -14.5]], 0.4, 9.5, 10.6, 10.75, 99, 0.1, cap = 0);
    box([-70, s * 5 - 0.25, 7], [-52.2, s * 5 + 0.25, 10.2]);
    box([52.2, s * 5 - 0.25, 7], [70, s * 5 + 0.25, 10.2]);
  }
}

translate([0, 0, -DECK]) {
  for (s = [-1, 1]) translate([s * TOWER, 0, 0]) tower();
  chains();
  deck();
  abutments();
}
