use <openheritage-1.scad>

// Lundy South Light. The Environment Agency's 2024 flight gives the gallery,
// lantern, room heights and offsets in metres relative to the tower.
// Glazing, railings and openings estimated from commons-170504870.
W = "white-render";
T = "fresh-white-paint";
GALLERY = 7.31;
LANTERN = 2.35;

module rim(r,z,h,thick = 0.07) {
  translate([0,0,z]) difference() {
    cylinder(h = h,r = r,$fn = 32);
    translate([0,0,-0.02]) cylinder(h = h+0.04,r = r-thick,$fn = 32);
  }
}
module rail(r,z) {
  material(T) {
    for (a = [0:18:359]) rotate(a) translate([r-0.025,0,z-0.06]) cylinder(h = 1.19,r = 0.045,$fn = 6);
    for (h = [0.32,0.68,1.04]) rim(r,z+h,0.052);
  }
}
module station(x0,y0,x1,y1,h,base = -1.4) {
  material(W) box([x0,y0,base],[x1,y1,h-0.05]);
  material(T) {
    box([x0-0.13,y0-0.13,h-0.28],[x1+0.13,y1+0.13,h-0.12]);
    difference() {
      box([x0,y0,h-0.13],[x1,y1,h+0.16]);
      box([x0+0.21,y0+0.21,h-0.16],[x1-0.21,y1-0.21,h+0.2]);
    }
  }
  material("weathered-lead") box([x0+0.18,y0+0.18,h-0.1],[x1-0.18,y1-0.18,h]);
}
module sash() sash_window(0.79,1.26,panes = [2,2],sides = W,sill = T);
openings() {
  material(W) turned([[3.34,-1.04],[3.34,0.57],[3.18,0.83],[2.84,GALLERY-1.24],
    [2.98,GALLERY-1.18],[2.98,GALLERY-1.02],[3.22,GALLERY-0.57],[3.58,GALLERY-0.29],[3.58,GALLERY]],40);
  for (a = [0,180]) rotate(a) translate([0,-3.01,GALLERY-3.72]) sash_window(0.53,0.89,panes = [2,1],sides = W,lintel = T,sill = T);
}
rail(3.43,GALLERY);
translate([0,0,GALLERY]) {
  material(T) turned([[LANTERN+0.17,-0.05],[LANTERN+0.17,1.12],[LANTERN+0.24,1.2],[LANTERN+0.24,1.33]],32);
  material("window-glass") translate([0,0,1.31]) cylinder(r = LANTERN,h = 3.45,$fn = 32);
  material(T) {
    // Two crossing sets of bars, each built of short chords.
    for (a = [0:36:359], s = [-1,1], i = [0:3]) hull()
      for (j = [i,i+1]) rotate(a+s*9*j) translate([LANTERN,0,1.29+0.87*j]) sphere(r = 0.045,$fn = 5);
    rim(LANTERN+0.24,4.68,0.16,0.35);
  }
  material(T) turned([[2.54,4.7],[2.54,4.97],[1.17,5.03],[1.17,6.66],[0.83,6.93],[0.31,7.01]],32);
  rail(2.13,4.94);
  material("gold-paint") {
    translate([0,0,6.89]) cylinder(h = 0.94,r = 0.045,$fn = 8);
    translate([0,0,7.7]) cube([1.3,0.08,0.14],center = true);
  }
}

// The engine house roof has two long skylights looking down on it from the east.
station(2.23,-4.34,9.36,3.99,3.71);
material("window-glass") for (y = [-1.96,1.68]) translate([5.7,y,3.74]) cube([1.57,2.74,0.22],center = true);
station(-10.67,-1.26,-2.36,1.24,3.78);
openings() {
  station(-18.31,-8.37,-10.36,7.31,5.19,0.26);
  for (y = [-5.6,-2.73,2.24]) translate([-10.36,y,2.69]) rotate(90) sash();
  translate([-10.36,5.41,1.51]) rotate(90) opening("flat",1,2.35,fill = "teal-paint",sides = T);
}
station(-20.32,-1.94,-18.21,0.53,4.48,0);
material("teal-paint") box([-10.37,-8.39,1.66],[-10.32,7.32,1.92]);
