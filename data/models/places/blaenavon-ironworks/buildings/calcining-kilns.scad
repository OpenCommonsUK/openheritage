use <openheritage-1.scad>

// In the frame of the ironworks (see balance-tower.scad). Heights are above 350 m.
UP = 17.5;                 // how far this ground is above the yard, where heights are counted from
AT = [47, 37];
WALL = "dark-rubble";
BRICK = "brown-brick";
FROM = [41.6, 35.5];      // the front of the pair of kilns that stands
TO = [53, 37.7];
LONG = norm(TO - FROM);

module kiln(x, wide, high) stand(FROM, TO) translate([x, 0, 18.3]) {
  material(BRICK) slab(0.4, 0.05) difference() { arch("round", wide + 0.7, high + 0.35); arch("round", wide, high); }
}

translate([-AT[0], -AT[1], -UP]) {
  part("pair") {
    difference() {
      material(WALL) ruined_wall(FROM, TO, 3.4, [[0, 21.2], [1.2, 21.8], [3, 22.1], [5, 22.2], [8, 22], [9.4, 21.4], [10.3, 20.6], [LONG, 19.6]], base = 17.5);
      stand(FROM, TO) for (x = [2.9, 6.9]) material(BRICK) translate([x, 0, 18.2]) slab(2.6, 1) arch("round", 2.2, 2.6);
    }
    for (x = [2.9, 6.9]) kiln(x, 2.2, 2.7);
    material("rough-turf") hull() {
      translate([FROM[0], FROM[1] + 1.4, 21.4]) cube([0.5, 3.4, 0.3]);
      translate([TO[0] - 3, TO[1] + 0.6, 21.6]) cube([0.5, 3, 0.3]);
    }
  }
  // Along the bank to the west, the broken fronts of more kilns, held by netting
  part("ruins") {
    difference() {
      union() {
        material(WALL) ruined_wall([25.8, 33.6], [33.4, 33.4], 3, [[0, 19.6], [1.4, 20.6], [4, 20.9], [6, 20.4], [7.6, 20.8]], base = 17.5);
        material(WALL) ruined_wall([36.6, 34.2], [39.4, 34.2], 3, [[0, 20.6], [0.8, 21.5], [2, 21.6], [2.8, 20.4]], base = 17.5);
      }
      for (u = [27.6, 31.4]) material(BRICK) translate([u, 33.6, 18]) slab(2, 1.5) arch("round", 1.5, 1.8);
    }
    for (z = [19.4, 21]) translate([38, 34.15, z]) material("rail") rotate([90, 0, 0]) cylinder(r = 0.4, h = 0.1, $fn = 12);
  }
  part("posts") {
  // Posts and wires along the edge of the terrace
  material("black-boards") for (u = [22 : 2 : 56]) box([u - 0.09, 29.9, 17.8], [u + 0.09, 30.1, 19.6]);
  material("aluminium") for (z = [18.9, 19.3]) bar([22, 30, z], [56, 30, z], 0.02);
  }
}
