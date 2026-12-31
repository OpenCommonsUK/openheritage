use <openheritage-1.scad>

// Zero at the tower centre. The OpenStreetMap plan is squared to the long cottage range.
// Vertical proportions from commons-73270573 and commons-146992306, against the 19 m tower.
W = "white-render";
Y = "ochre-limewash";
B = "black-iron";
R = 2.25;
LIGHT = 16;
GALLERY = 12.2;
$fn = 40;

// Ochre long and short surrounds. Openings face south before turning.
module opening_at(x, y, angle, z = 1, door = false, w = 1.15, h = 1.8) {
  translate([x,y,z]) rotate(angle) {
    material(Y) for (side = [-1,1], i = [0:3])
      translate([side*(w/2+0.19),0,(i+0.4)*h/4]) cube([0.38,0.12,0.21], center=true);
    if (door) {
      material(Y) translate([-0.78,-0.05,0]) cube([1.56,0.1,2.65]);
      material("shadow") translate([-0.56,-0.09,0]) cube([1.12,0.08,2.4]);
    } else sash_window(w,h, panes=[2,2], ring=Y, ring_width=0.2, sill=Y);
  }
}

module ring_at(r,z,thick) {
  translate([0,0,z]) rotate_extrude() translate([r,0]) circle(r=thick,$fn=8);
}

module balcony(r,z,paint) {
  material(paint) {
    for (a=[0:10:350]) rotate(a) translate([r,0,z]) cylinder(r=0.036,h=1.02,$fn=6);
    for (h=[0.49,1]) ring_at(r,z+h,0.045);
  }
}

material(W) {
  translate([0,0,-0.8]) cylinder(r=R,h=GALLERY+0.8);
  translate([0,0,11.65]) cylinder(r1=R,r2=2.6,h=0.4);
  translate([0,0,-0.4]) cylinder(r=2.45,h=0.95);
}
for (z=[4.1,8.35]) opening_at(0,2.23,180,z,false,0.62,1.14);
material(Y) {
  translate([0,0,12]) cylinder(r=2.64,h=0.2);
  translate([0,0,GALLERY]) cylinder(r=1.94,h=2.38);
}
balcony(2.56,GALLERY,"white-paint");
material("white-paint") {
  translate([0,0,14.46]) cylinder(r=2.62,h=0.19);
  for (a=[0:20:340]) rotate(a) bar([1.88,0,13.85],[2.5,0,14.48],0.105);
}
balcony(2.54,14.65,B);
material("window-glass") translate([0,0,14.62]) cylinder(r=2,h=2.55,$fn=24);
material(B) {
  for (a=[0:30:330], s=[-1,1]) rotate(a)
    for (j=[0:1]) bar([2.03*cos(s*j*15),2.03*sin(s*j*15),14.65+j*1.25],
                      [2.03*cos(s*(j+1)*15),2.03*sin(s*(j+1)*15),15.9+j*1.25],0.065);
  for (z=[14.7,LIGHT,17.12]) ring_at(2.03,z,0.07);
  translate([0,0,17.1]) cylinder(r=2.15,h=0.16);
  translate([0,0,17.24]) dome(2.1,1.24,32,7);
  translate([0,0,18.42]) cylinder(r=0.31,h=0.58);
  translate([0,0,18.95]) cylinder(r=0.05,h=0.58);
  translate([-0.5,-0.04,19.27]) cube([1.05,0.08,0.15]);
}

// Flat roofs and raised parapets around the courtyard, commons-73271510.
module range_at(x,y,w,d,h) translate([x,y,0]) {
  material(W) translate([0,0,-0.65]) cube([w,d,h+0.65]);
  material(Y) {
    translate([-0.05,-0.05,-0.25]) cube([w+0.1,d+0.1,0.76]);
    translate([-0.1,-0.1,h-0.18]) cube([w+0.2,d+0.2,0.26]);
    for (a=[0,w-0.35], b=[0,d-0.35], z=[0.65:0.56:h-0.3])
      translate([a-0.035,b-0.035,z]) cube([0.42,0.42,0.25]);
  }
  material("weathered-lead") translate([0.25,0.25,h]) cube([w-0.5,d-0.5,0.1]);
}
range_at(3,-22,21,9.5,5.1);
range_at(24,-22,10,9.5,4.15);
// Lower returns at both ends of the six-window front.
range_at(0.1,-19.8,3,7.4,4.1);
for (x=[0.9,2.4]) opening_at(x,-19.8,0,1.8,false,0.65,1.0);
range_at(3,-12.5,5.2,4.6,3.55);
range_at(2.25,-7.95,6,21.8,4);
range_at(25.4,-2.8,9,11.4,4.1);
for (x=[5,7.9,11.1,15.5,18.6,21.8,25.9,29,32.1]) opening_at(x,-22,0,x<24?1.55:1);
for (y=[-19.8,-16.3]) opening_at(34,y,90,1,false,0.8,1.15);
for (x=[8.9,12,15,18,21.5,25.8,29,32]) opening_at(x,-12.5,180,x==12||x==29?0:1,x==12||x==29);
for (y=[-5.8,-2.5,1,4.4,8,11]) opening_at(8.25,y,90,y==1||y==8?0:1,y==1||y==8);
for (y=[-0.8,2.9,6.6]) opening_at(34.4,y,90);
for (x=[3.6,13.3,23.5,33.2]) translate([x,-17.5,x>30?4:5]) rotate(90) chimney([1.15,0.62],1.45,Y,3);

// Disused horn on its rounded white base, commons-153824662.
translate([-1.65,-27,0]) {
  material(W) {
    translate([0,0,-1]) cylinder(r=2.35,h=3.15);
    rotate(45) translate([-2.2,-0.8,-0.5]) cube([4.4,3.4,2.7]);
  }
  rotate(-46) material("dark-red-paint") {
    translate([0,1,2.08]) cylinder(r=0.36,h=1.1);
    translate([0,1,3.15]) sphere(0.37);
    translate([0,1,3.15]) rotate([90,0,0]) cylinder(r1=0.37,r2=0.77,h=3.7);
    translate([0,-2.7,3.15]) rotate([90,0,0]) cylinder(r=0.85,h=0.18);
  }
  rotate(-46) material("shadow") translate([0,-2.89,3.15]) rotate([90,0,0]) cylinder(r=0.72,h=0.03);
}

// Small flat-roofed hut beside the approach, four metres down on the lower shelf.
translate([0,0,-4]) {
  range_at(46.9,-8.4,5,3.8,3.05);
  for (x=[48.2,50.7]) opening_at(x,-4.6,180,1.08,false,1,1.28);
  material("weathered-stone") for (x=[47.1,49.5,51.7])
    translate([x,-4.45,1.4]) cube([0.11,0.12,2.95],center=true);
}
