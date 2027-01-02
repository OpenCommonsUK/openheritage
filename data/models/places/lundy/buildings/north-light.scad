use <openheritage-1.scad>

// Lundy North Light. The Environment Agency's 2024 flight gives the gallery,
// lantern, room heights and offsets in metres relative to the tower.
// Glazing, railings and openings estimated from commons-141638611.
W = "white-render";
T = "fresh-white-paint";
GALLERY = 8.82;
LANTERN = 2.23;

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
  for (a = [-90,90]) rotate(a) translate([0,-3.01,GALLERY-3.72]) sash_window(0.53,0.89,panes = [2,1],sides = W,lintel = T,sill = T);
}
rail(3.43,GALLERY);
translate([0,0,GALLERY]) {
  material(T) turned([[LANTERN+0.17,-0.05],[LANTERN+0.17,1.12],[LANTERN+0.24,1.2],[LANTERN+0.24,1.33]],32);
  // Light passes through the lantern on the sea view.
  material("glass") rim(LANTERN,1.31,3.45,0.035);
  material("white-paint") translate([0,0,1.2]) cylinder(r = 0.28,h = 1.89,$fn = 16);
  material("gold-paint") translate([0,0,2.9]) cylinder(r = 0.41,h = 0.64,$fn = 16);
  material(T) {
    // Two crossing sets of bars, each built of short chords.
    for (a = [0:22.5:359], s = [-1,1], i = [0:3]) hull()
      for (j = [i,i+1]) rotate(a+s*11.25*j) translate([LANTERN,0,1.29+0.87*j]) sphere(r = 0.042,$fn = 6);
    rim(LANTERN+0.24,4.68,0.16,0.35);
  }
  material(T) translate([0,0,4.74]) dome(2.45,2.12,32,9);
  material("iron") turned([[0.42,6.68],[0.42,7.11],[0.26,7.23],[0.06,7.35],[0.06,7.67]],12);
  rail(2.31,4.8);
}

// Rectangular quarters on the uphill side and the stepped connecting passage.
openings() {
  station(-4.25,-24.28,5.71,-10.55,6.76,1.25);
  for (s = [-1,1],y = [-12.46,-16.02,-20.87]) translate([s > 0 ? 5.71 : -4.25,y,4.1]) rotate(90*s) sash();
}
station(-0.44,-26.11,1.93,-24.13,6.07,1.96);
openings() {
  union() {
    material(W) hull() {
      box([-1.03,-11.06,-0.74],[1.19,-10.98,6.37]);
      box([-1.03,-2.61,-0.74],[1.19,-2.53,4.33]);
    }
    material(T) translate([-1.16,-11,6.24]) rotate([-13.5,0,0]) cube([2.48,8.79,0.21]);
  }
  for (y = [-9.65,-7.41,-5.15]) translate([1.19,y,2.39-y*0.23]) rotate(90)
    sash_window(0.72,1.06,panes = [2,2],sides = W,sill = T);
}
station(-1.07,2.7,1.11,6.8,4.11);
openings() {
  station(-5.97,6.35,5.54,14.61,4.07);
  for (s = [-1,1],y = [8.23,11.68]) translate([s > 0 ? 5.54 : -5.97,y,1.17]) rotate(90*s) sash();
  translate([3.33,6.35,0.2]) opening("flat",1.88,2.32,fill = "teal-paint",sides = T);
}
material(W) translate([-1.21,14.48,-2.6]) cylinder(h = 6.7,r = 2.37,$fn = 20);
station(-3.46,14.06,1.47,21.04,5.44,-3.16);
material("window-glass") box([-3.25,21.03,0.34],[1.26,21.08,5.25]);
material(T) {
  for (i = [0:6]) translate([-3.24+i*0.745,21.09,0.28]) cube([0.07,0.06,5.03]);
  for (z = [0.5:0.8:5.31]) translate([-3.31,21.09,z]) cube([4.66,0.06,0.08]);
  for (x = [-3.3,1.29]) {
    for (y = [16:1.12:20.9]) translate([x,y,5.39]) cylinder(h = 1.35,r = 0.045,$fn = 8);
    for (z = [6.14,6.68]) translate([x,18.24,z]) cube([0.065,4.62,0.065],center = true);
  }
  for (x = [-3.3:1.13:1.3]) translate([x,20.74,5.39]) cylinder(h = 1.35,r = 0.045,$fn = 8);
  for (z = [6.14,6.68]) translate([-1,20.74,z]) cube([4.66,0.08,0.07],center = true);
  for (x = [-4.75,3.87]) translate([x,9,3.99]) cylinder(h = 0.62,r = 0.35,$fn = 12);
}

// The seaward photograph shows a tilted array and a short mast inside the roof rail.
material("iron") {
  for (x = [-2.25,0.24]) translate([x,19.07,5.35]) cylinder(h = 1.83,r = 0.076,$fn = 8);
  translate([-1.55,20,5.33]) cylinder(h = 3.24,r = 0.078,$fn = 8);
  for (z = [7.08,7.59]) translate([-1.55,20,z]) cube([0.95,0.11,0.08],center = true);
}
translate([-1,18.39,6.55]) rotate([36,0,0]) {
  material("aluminium") cube([3.43,2.51,0.15],center = true);
  material("dark-blue-paint") for (i = [-1:1],j = [-1,1])
    translate([1.12*i,0.61*j,0.08]) cube([1.07,1.16,0.08],center = true);
}
material("teal-paint") {
  box([5.5,6.33,-0.52],[5.58,14.64,0.46]);
  box([-5.99,6.36,-0.52],[-5.91,14.64,0.46]);
}

// The green doors and rough retaining wall are seen on the approach in
// commons-170505508 and commons-170505608. The door widths are estimates.
material("teal-paint") {
  box([0.04,-26.18,2.82],[1.4,-26.09,5.63]);
  box([-0.51,-26.44,5.6],[2,-24.62,5.79]);
  box([3.01,-24.34,2.78],[4.15,-24.26,5.55]);
  box([2.87,-24.59,5.5],[4.32,-24.2,5.64]);
  box([5.69,-24.29,2.69],[5.75,-10.56,3.22]);
  box([1.7,6.31,-0.1],[5.55,6.38,0.34]);
}
material("granite-rubble") {
  box([6.89,-21.93,1.21],[7.34,-10.1,3.69]);
  box([3.5,-10.56,0.87],[7.33,-10.1,3.69]);
}

// The flat roof at the edge of the promontory is 3.3 m below the tower
// datum. The chimney reaches -2.23 m. The sea view shows a dark opening.
translate([-9.18,36.7,0]) rotate(27) {
  openings() {
    material("granite") box([-1.71,-1.63,-8.28],[1.71,2.26,-3.5]);
    translate([1.71,0.49,-6.58]) rotate(90) opening("flat",0.99,2.17,fill = "shadow",sides = "granite");
    translate([-0.26,2.26,-5.59]) rotate(180) opening("flat",0.75,1.14,fill = "window-glass",sides = "granite");
  }
  material("lead") box([-1.93,-1.83,-3.55],[1.93,2.49,-3.33]);
  material("granite") box([-0.67,-1.06,-3.49],[-0.04,-0.44,-2.24]);
  material("pale-granite") box([-0.78,-1.16,-2.36],[0.05,-0.33,-2.21]);
}
// Fractured ledge between the engine house and the hut. The plateau
// drops about six metres between y = 28 and y = 34. Individual joints
// and the division into blocks follow the profile in commons-141638611.
// Each row gives x, y, top, width, depth and direction. Heights are
// from groups of points across the shelf at y = 24, 27, 30 and 33.
ledge = [
  [-7.4,28.1,-1.68,2.62,3.12,-19], [-5.28,28.81,-0.98,2.87,4.09,11],
  [-3.65,29.14,-0.77,2.02,5.13,-21], [-1.67,28.75,-0.64,2.97,4.27,17],
  [0.43,28.93,-0.75,1.95,4.18,-8], [1.96,28.05,-1.04,2.36,3.4,21],
  [3.76,26.94,-1.61,2.15,3.59,36], [6.04,25.11,-1.71,3.61,3.19,17],
  [7.48,23.04,-1.64,2.32,3.81,11], [8.95,21.64,-1.93,2.27,3.6,38],
  [8.83,18.97,-1.67,3.71,3.49,13], [8.08,16.83,-1.21,2.72,3.62,-15],
  [-4.79,31.61,-3.89,3.73,3.71,8], [-2.24,31.67,-3.93,3.46,3.43,19],
  [0.59,31.44,-3.61,3.7,3.33,11], [2.75,30.49,-3.39,2.06,3.05,21],
  [5.6,28.72,-4.08,3.61,3.77,26], [7.91,26.21,-3.68,4.05,3.06,1]
];
for (i = [0:len(ledge)-1]) {
  r = ledge[i];
  material(i%4 ? "bare-rock" : "dark-rock") translate([r[0],r[1],r[2]-4.72]) rotate(r[5])
    rough_stone([r[3],r[4],4.72],347+i,taper = 0.16+0.08*cos(i*85),slope = 0.36*sin(i*57),sunk = 2.9);
}
// The curved ladder runs over the gallery and up to the cap.
material("iron") rotate(38) {
  for (s = [-1,1]) {
    translate([0.32*s,2.83,GALLERY+0.12]) cylinder(r = 0.044,h = 4.97,$fn = 7);
    for (a = [0:12:72]) hull() for (v = [a,a+12])
      translate([s*0.32,2.83*cos(v),GALLERY+5.09+2.18*sin(v)]) sphere(r = 0.044,$fn = 7);
  }
  for (z = [0.39:0.34:5.04]) translate([0,2.83,GALLERY+z]) cube([0.68,0.06,0.06],center = true);
  for (a = [0:9:81]) translate([0,2.83*cos(a),GALLERY+5.09+2.18*sin(a)]) cube([0.68,0.06,0.06],center = true);
}
