use <openheritage-1.scad>

// Henry VIII's Great Hall at Hampton Court Palace, with the Great Watching Chamber beyond its east end.
//
// Metres. x runs east along the hall and y runs north. Zero is the paving of Clock Court, below the middle of the hall.
// Plans, heights, buttresses and turrets are measured from the laser survey of 2017. The windows, the gables and the
// beasts on the buttresses are placed from photographs of the west end and the north side.

BRICK = "brick";                      // brighter than the brick of the courts
STONE = "ashlar";
TILE = "brown-clay-tile";
LEAD = "lead";
CX = 13;
CY = 28.7;

HALL = [[-4.1, 21.5], [29.9, 35.8]];  // two opposite corners
PARAPET = 16.4;
BREAK = 22.0;                         // where the slope of the roof gives way to its flatter top
RIDGE = 22.75;
BAYS = [1.0, 5.9, 10.4, 14.9, 19.5];  // the buttresses

translate([-CX, -CY, 0]) {
  hall();
  watching_chamber();
}

module hall() {
  w = HALL[0][0]; s = HALL[0][1]; e = HALL[1][0]; n = HALL[1][1];
  mid = (s + n) / 2;
  half = (n - s) / 2;
  material(BRICK) box([w, s, -0.5], [e, n, PARAPET - 1.2]);
  battlements([w, s], [e, s], PARAPET - 1.9, PARAPET);
  battlements([e, n], [w, n], PARAPET - 1.9, PARAPET);
  roof = [[-half + 0.5, PARAPET - 1.4], [half - 0.5, PARAPET - 1.4], [half - 0.5, PARAPET - 0.4], [2.6, BREAK], [0, RIDGE], [-2.6, BREAK], [-half + 0.5, PARAPET - 0.4]];
  material(LEAD) {
    translate([w + 0.3, mid, 0]) stand([0, 0], [0, -1]) slab(e - w - 0.6) polygon(roof);
    // The rolls where its sheets meet
    slope = [half - 3.1, BREAK - PARAPET + 0.4];
    for (x = [w + 1.4 : 1.3 : e - 1], t = [0, 180]) translate([x, mid, 0]) rotate(t)
      bar([0, half - 0.5, PARAPET - 0.38], [0, 2.6, BREAK + 0.03], 0.1);
  }
  for (x = [w, e - 0.7]) translate([x, mid, 0]) stand([0, 0], [0, -1]) {
    material(BRICK) slab(0.7) polygon(GABLE);
    material(STONE) {
      translate([0, 0.1, 0]) slab(0.9, 0.12) difference() {
        polygon(GABLE);
        polygon([for (p = GABLE) [p[0] * 0.94, p[1] - 0.38]]);
        translate([-10, 0]) square([20, 17]);
      }
      // Crockets climb the coping
      for (side = [-1, 1], t = [0.15 : 0.17 : 0.95]) let (p = GABLE[3] + (GABLE[2] - GABLE[3]) * t) translate([side * p[0], 0.35, p[1]]) rotate(45) cylinder(r1 = 0.24, r2 = 0.12, h = 0.42, $fn = 4);
    }
    gable_top();
  }
  // The end windows, of seven lights below a wide arch, with two small ones over each
  for (side = ["w", "e"]) on_wall(side, side == "w" ? w : e, mid) {
    translate([0, 0, side == "w" ? 8.6 : 13.2]) great_window(7, 5.9, side == "w" ? 10.1 : 5.5, 2);
    for (x = [-1.05, 1.05]) translate([x, 0, 19.3]) small_window();
  }
  for (t = [[-4.4, 35.5], [-4.2, 21.5], [29.2, 36.2]]) turret(t, 1.35, 21.3, [6.6, 12.4, 16.2]);
  for (x = BAYS) hall_buttress("s", s, x, 6.6);
  for (x = concat(BAYS, [24.3])) hall_buttress("n", n, x, 6.6);
  for (x = [-1.7, 3.45, 8.15, 12.65, 17.2, 21.6]) on_wall("s", s, x) {
    translate([0, 0, 7.5]) great_window(4, 2.9, 6.3, 2);
    translate([0, 0, 1.2]) tudor_window(2, 1.5, 1.7, 1, "lattice-window");
  }
  for (x = [-1.7, 3.45, 8.15, 12.65, 17.2, 21.9, 26.8]) on_wall("n", n, x) translate([0, 0, 7.5]) great_window(4, 2.9, 6.3, 2);
  courses("s", s, w, e, [6.6]);
  // The bay window that lights the high table
  block([23.6, 19.8], [29.7, 21.8], 17.2, 15.6, "swe");
  on_wall("s", 19.8, 26.65) translate([0, 0, 1.5]) material(STONE) slab(0.05, 0.1) translate([-2.5, 0]) square([5, 13]);
  on_wall("s", 19.8, 26.65) translate([0, -0.1, 0]) for (z = [1.8, 5, 8.2, 11.4]) translate([0, 0, z]) tudor_window(6, 4.6, 3, 1, "lattice-window");
}

// The outline of the end walls, from the middle of the hall
GABLE = [[-7.15, 15.1], [7.15, 15.1], [6.6, 17.3], [2.75, 22.5], [-2.75, 22.5], [-6.6, 17.3]];

// Pierced stone along the flat top of a gable, and the pinnacle and vane over it
module gable_top() {
  material(STONE) {
    slab(0.3, 0.1) difference() {
      polygon([[-2.95, 22.4], [2.95, 22.4], [2.85, 23.6], [0, 24.7], [-2.85, 23.6]]);
      for (side = [-1, 1], i = [0 : 2]) translate([side * (0.62 + i * 0.85), 23.4 - i * 0.24]) circle(0.3, $fn = 8);
    }
    translate([0, 0.1, 22.4]) {
      rotate(45) cylinder(r = 0.42, h = 3.4, $fn = 4);
      translate([0, 0, 3.4]) turned([[0.5, 0], [0.5, 0.25], [0.28, 0.4], [0.24, 0.9], [0.32, 1.2], [0.14, 1.7], [0.05, 1.9]], 6);
    }
  }
  material("gold-paint") translate([0, 0.1, 24.2]) {
    cylinder(r = 0.04, h = 5.2, $fn = 5);
    translate([0, -0.02, 4.4]) cube([0.75, 0.05, 0.5]);
  }
}

// A stepped stone and brick buttress that ends in a tall shaft with a beast and its gilded vane
module hall_buttress(side, at, x, foot) on_wall(side, at, x) {
  material(BRICK) buttress(0.85, [[1.35, 6.6], [1.0, 11.5], [0.6, 14.6]]);
  material(STONE) {
    for (z = [[1.0, 6.7], [0.6, 11.6]]) box([-0.48, -z[0] - 0.4, z[1] - 0.1], [0.48, 0, z[1] + 0.15]);
    translate([0, -0.35, 13.2]) rotate(45) cylinder(r = 0.4, h = 5.3, $fn = 4);
    translate([0, -0.35, 18.4]) turned([[0.42, 0], [0.42, 0.15], [0.2, 0.25], [0.28, 0.6], [0.18, 0.95], [0.2, 1.15], [0.04, 1.4]], 6);
  }
  material("gold-paint") translate([0, -0.35, 19.3]) {
    cylinder(r = 0.03, h = 1.5, $fn = 4);
    translate([0, -0.02, 1.0]) cube([0.4, 0.04, 0.3]);
  }
}

// A wide window below a four-centred arch, with its lights running up into the head
module great_window(lights, width, height, rows) {
  light = (width - 0.6) / lights;
  rise = 0.3;
  spring = height - width * rise;
  material("lattice-window") slab(0.05, 0.02) four_centred(width - 0.3, height - 0.15, rise);
  material(STONE) {
    slab(0.05, 0.14) difference() {
      four_centred(width + 0.3, height + 0.2, rise);
      translate([0, 0.3]) four_centred(width - 0.5, height - 0.55, rise);
    }
    slab(0.05, 0.1) intersection() {
      four_centred(width, height, rise);
      union() {
        for (i = [1 : lights - 1]) translate([-width / 2 + 0.3 + i * light - 0.07, 0]) square([0.14, height]);
        translate([-width / 2, spring * 0.52]) square([width, 0.16]);
        // Tracery: a small arch over each light, and half lights above
        for (i = [0 : lights - 1], z = [spring * 0.52 - 0.5, spring - 0.1]) translate([-width / 2 + 0.3 + (i + 0.5) * light, z]) difference() {
          translate([-light / 2, 0]) square([light, 0.52]);
          translate([0, -1]) four_centred(light - 0.14, 1.46, 0.5);
        }
        for (i = [0 : lights - 1]) translate([-width / 2 + 0.3 + (i + 0.5) * light - 0.05, spring + 0.4]) square([0.1, height]);
      }
    }
  }
}

module small_window() {
  material("lattice-window") slab(0.05, 0.02) arch("round", 1.2, 2.0);
  material(STONE) slab(0.05, 0.1) difference() {
    arch("round", 1.65, 2.3);
    for (x = [-0.32, 0.32]) translate([x, 0.2]) four_centred(0.5, 1.65, 0.5);
  }
}

module watching_chamber() {
  wing([29.0, 23.9], [40.3, 47.4], 13.3, 13.6, "y", "ewn", LEAD);
  for (t = [[29.2, 47.1], [40.1, 47.1]]) turret(t, 0.95, 15.5, [6.6, 11]);
  windows("w", 29.0, [[42, 7.6, 3, 2.2, 3.4, 2]]);
  windows("e", 40.3, [for (y = [33.5, 38, 42.6]) each [[y, 7.4, 3, 2.2, 3.4, 2], [y, 1.4, 2, 1.6, 1.8, 1]]]);
  for (i = [0 : 4]) translate([40.3, 29, 7.6]) rotate(-60 + i * 30 + 90) translate([0, -2.1, 0]) tudor_window(1, 1.0, 4, 2, "lattice-window");
  material(BRICK) translate([40.3, 29, -0.5]) cylinder(r = 2.1, h = 13, $fn = 16);
  material(STONE) translate([40.3, 29, 12.4]) cylinder(r = 2.25, h = 0.35, $fn = 16);
}

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6, brick = BRICK) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(brick) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(STONE) {
      for (i = [0 : n]) box([i * step - 0.04, -0.06, high - 0.02], [i * step + merlon + 0.04, thick + 0.06, high + 0.1]);
      box([0, -0.08, low - 0.02], [long, 0.02, low + 0.14]);
    }
  }
}

// A brick range with battlements in front of a pitched roof. `sides` says which sides have them: "s", "e", "n", "w".
// `sill` is the height of the parapet, `eaves` where the roof meets it, and `gables` the ends carried up as gables.
module wing(from, to, parapet, ridge, along = "x", sides = "ns", roof = TILE, base = -0.5, sill = 1.35, gables = "", eaves = undef) {
  foot = parapet - sill;
  edge = is_undef(eaves) ? foot + 0.1 : eaves;
  material(BRICK) box([from[0], from[1], base], [to[0], to[1], foot]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], foot, parapet);
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  long = along == "x" ? to[0] - from[0] : to[1] - from[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) {
    material(roof) stand([-long / 2, 0], [-long / 2, -1]) translate([0, 0.1, 0]) slab(long - 0.2)
      polygon([[-half + 0.3, foot - 0.1], [half - 0.3, foot - 0.1], [half - 0.3, edge], [0, ridge], [-half + 0.3, edge]]);
    for (end = [-1, 1]) if (len(search(end < 0 ? "a" : "b", gables)) > 0) material(BRICK)
      stand([end * long / 2 - 0.25, 0], [end * long / 2 - 0.25, -1]) slab(0.5)
        polygon([[-half, foot], [half, foot], [half, foot + 0.6], [0, ridge + 0.55], [-half, foot + 0.6]]);
  }
}

// A flat-topped brick block with battlements.
module block(from, to, parapet, roof, sides = "senw", base = -0.5, brick = BRICK) {
  material(brick) box([from[0], from[1], base], [to[0], to[1], roof - 0.05]);
  material("lead") box([from[0] + 0.2, from[1] + 0.2, roof - 0.1], [to[0] - 0.2, to[1] - 0.2, roof]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], roof - 0.1, parapet, brick = brick);
}

// An eight-sided turret with stone bands and battlements.
module turret(at, r, top, bands = [], base = -0.5, brick = BRICK, crown = true) translate(at) rotate(22.5) {
  R = r / cos(22.5);
  material(brick) difference() {
    translate([0, 0, base]) cylinder(r = R, h = top - base, $fn = 8);
    if (crown) translate([0, 0, top - 0.75]) cylinder(r = R - 0.32, h = 1, $fn = 8);
    if (crown) for (i = [0 : 7]) rotate(22.5 + i * 45) translate([r, 0, top]) cube([1.2, r * 0.36, 1], center = true);
  }
  material(STONE) for (z = concat(bands, crown ? [top - 1.05] : [])) translate([0, 0, z]) cylinder(r = R + 0.08, h = 0.16, $fn = 8);
}

// What is on one wall. `side` is the way the wall faces and `at` where it stands. Each thing in `things` begins with its
// middle along x or y and the height of its foot.
module on_wall(side, at, p) {
  if (side == "w") stand([at, p], [at, p - 1]) children();
  if (side == "e") stand([at, p], [at, p + 1]) children();
  if (side == "s") stand([p, at], [p + 1, at]) children();
  if (side == "n") stand([p, at], [p - 1, at]) children();
}

// Windows on one wall, each [middle, foot, lights, width, height, rows of lights], measured over the stone frame.
module windows(side, at, things, glass = "lattice-window") for (w = things)
  on_wall(side, at, w[0]) translate([0, 0, w[1]]) tudor_window(w[2], w[3], w[4], w[5], glass);

// A stone window with four-centred heads to its lights.
module tudor_window(lights, width, height, rows, glass) {
  jamb = 0.2;
  bar = 0.11;
  light = (width - 2 * jamb - (lights - 1) * bar) / lights;
  tall = (height - 2 * jamb - (rows - 1) * bar) / rows;
  material(glass) slab(0.05, 0.02) translate([-width / 2 + 0.1, 0.1]) square([width - 0.2, height - 0.2]);
  material(STONE) slab(0.05, 0.09) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : lights - 1], j = [0 : rows - 1])
      translate([-width / 2 + jamb + light / 2 + i * (light + bar), jamb + j * (tall + bar)]) four_centred(light, tall);
  }
}

// The outline of a Tudor arch, standing on 0
module four_centred(width, height, rise = 0.32) {
  a = width / 2;
  r = width * rise;
  polygon([[-a, 0], [a, 0], [a, height - r], [a * 0.86, height - r * 0.52], [a * 0.5, height - r * 0.18], [0, height],
    [-a * 0.5, height - r * 0.18], [-a * 0.86, height - r * 0.52], [-a, height - r]]);
}

// Thin stone courses along a wall
module courses(side, at, from, to, heights) material(STONE) for (z = heights)
  if (side == "w" || side == "e") box([at - 0.09, from, z], [at + 0.09, to, z + 0.17]);
  else box([from, at - 0.09, z], [to, at + 0.09, z + 0.17]);
