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
  for (a = [49,131,226,314]) rotate(a) translate([0,-3.01,GALLERY-3.72]) sash_window(0.53,0.89,panes = [2,1],sides = W,lintel = T,sill = T);
}
// Projecting white hoods, one to each side of the engine house.
for (a = [49,131]) rotate(a) translate([0,-2.99,GALLERY-3.72]) material(T) {
  translate([0,-0.13,0.98]) cube([1.14,0.49,0.13],center = true);
  translate([0,-0.12,-0.05]) cube([0.96,0.35,0.12],center = true);
  for (s = [-1,1]) translate([s*0.39,-0.14,0.42]) cube([0.14,0.28,0.99],center = true);
}
rail(3.43,GALLERY);
translate([0,0,GALLERY]) {
  material(T) turned([[LANTERN+0.17,-0.05],[LANTERN+0.17,1.12],[LANTERN+0.24,1.2],[LANTERN+0.24,1.33]],32);
  material("window-glass") translate([0,0,1.31]) cylinder(r = LANTERN,h = 3.45,$fn = 32);
  material(T) {
    // Two crossing sets of bars, each built of short chords.
    for (a = [0:22.5:359], s = [-1,1], i = [0:3]) hull()
      for (j = [i,i+1]) rotate(a+s*11.25*j) translate([LANTERN,0,1.29+0.87*j]) sphere(r = 0.031,$fn = 5);
    rim(LANTERN+0.24,4.68,0.16,0.35);
  }
  material(T) turned([[2.54,4.7],[2.54,4.97],[1.31,5.03],[1.31,7.24],[1.42,7.33],[1.42,7.48],[0.38,7.56]],32);
  rail(2.13,4.94);
  // The visible vertical bank of horns at one side of the white ventilator.
  material(T) for (side = [1]) {
    for (x = [-0.79,0.79]) translate([x,side*1.34,4.89]) cylinder(r = 0.076,h = 2.48,$fn = 8);
    for (z = [5.52,6.28,7.04]) {
      translate([0,side*1.34,z]) cube([1.83,0.12,0.11],center = true);
      translate([-0.24,side*1.34,z]) rotate([0,90,0]) cylinder(r1 = 0.14,r2 = 0.34,h = 1.29,$fn = 16);
    }
  }
  material("white-render") for (side = [1],z = [5.52,6.28,7.04])
    translate([1.05,side*1.34,z]) rotate([0,90,0]) cylinder(r = 0.23,h = 0.017,$fn = 16);
  material("gold-paint") {
    translate([0,0,7.48]) cylinder(h = 0.94,r = 0.045,$fn = 8);
    translate([0,0,8.29]) cube([1.3,0.08,0.14],center = true);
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

// The open rectangle in the survey has returns at about a metre round its edges.
material("granite-rubble") {
  box([-8.36,4.63,-1.18],[-1.29,5.08,0.96]);
  box([-8.36,11.67,-1.18],[-1.29,12.08,1.04]);
  box([-1.64,4.83,-1.18],[-1.23,11.73,1.01]);
  box([-8.43,4.49,-1.18],[-8.09,11.82,1.22]);
  box([-8.47,-25.71,-1.23],[-8.08,-1.26,1.26]);
  box([-8.47,1.25,-1.23],[-8.08,19.21,1.26]);
}
// On the higher terrace the panel slopes towards the south.
translate([-14.61,-19.67,2.62]) rotate(61) {
  material("aluminium") for (y = [-1.64,1.64]) translate([0,y,-1.46]) cylinder(h = 2.01,r = 0.076,$fn = 8);
  rotate([0,47,0]) {
    material("aluminium") cube([2.48,4.5,0.12],center = true);
    material("dark-blue-paint") for (x = [-0.6,0.6],i = [-1.5:1:1.5])
      translate([x,1.09*i,0.072]) cube([1.14,1.04,0.06],center = true);
  }
}
// Low flat roof on the higher side and a second open enclosure on the sea side.
station(19.79,-2.12,24.29,4.43,7.45,1.62);
material("granite-rubble") {
  for (x = [1.21,5.59]) box([x,13.96,-1],[x+0.42,18.31,3.97]);
  box([1.21,13.89,-1],[5.97,14.31,3.89]);
  box([1.21,17.99,-1],[5.98,18.38,2.14]);
}
material("shadow") for (y = [-3.34,-1.91,-0.48,0.95,2.38]) box([9.35,y,0.39],[9.39,y+0.77,0.96]);
