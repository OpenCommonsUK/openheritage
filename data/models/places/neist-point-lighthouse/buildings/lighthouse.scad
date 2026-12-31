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
      // Ochre boarded door and three-light fanlight, commons-130282954.
      material("shadow") translate([-0.56,-0.09,0]) cube([1.12,0.08,2.4]);
      material(Y) for (j=[0:5]) translate([-0.53+j*0.178,-0.15,0.12]) cube([0.171,0.06,1.86]);
      material("window-glass") for (j=[0:2]) translate([-0.52+j*0.36,-0.14,2.02]) cube([0.32,0.05,0.32]);
      material(B) {
        translate([-0.15,-0.2,0.94]) cube([0.3,0.064,0.047]);
        translate([-0.035,-0.2,0.8]) cube([0.07,0.05,0.14]);
      }
      material("weathered-stone") translate([-0.63,-0.34,0]) cube([1.26,0.34,0.12]);
    } else sash_window(w,h, panes=[2,2], ring=Y, ring_width=0.2, sill=Y);
  }
}

module ring_at(r,z,thick) {
  translate([0,0,z]) rotate_extrude() translate([r,0]) circle(r=thick,$fn=8);
}

module balcony(r,z,paint) {
  material(paint) {
    // Closely spaced pale uprights below, paired dark rails around the glass.
    spacing=paint==B ? 12 : 5;
    for (a=[0:spacing:359]) rotate(a) translate([r,0,z]) cylinder(r=0.022,h=1.02,$fn=6);
    for (a=[0:30:330]) rotate(a) translate([r,0,z]) {
      cylinder(r=0.043,h=1.05,$fn=8);
      cylinder(r=0.068,h=0.13,$fn=8);
    }
    for (h=[0.12,0.53,1.02]) ring_at(r,z+h,h==1.02 ? 0.041 : 0.025);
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
// Individual facets put a reflection on each pane. Diamond frame and ladder in commons-73270573.
pane=15;
material("window-glass") for (a=[0:pane:359])
  rotate(a+pane/2) translate([1.972,0,15.90]) cube([0.048,4*sin(pane/2),2.52],center=true);
material("white-paint") {
  ring_at(2.57,14.58,0.09);
  ring_at(2.58,12.12,0.083);
}
material("weathered-lead") {
  ring_at(2.11,17.22,0.062);
  ring_at(2.59,14.66,0.032);
}
material(B) rotate(63) {
  for (side=[-0.21,0.21]) bar([2.22,side,14.65],[2.22,side,17.51],0.045);
  for (i=[1:10]) bar([2.22,-0.22,14.65+i*0.27],[2.22,0.22,14.65+i*0.27],0.036);
}
material(B) {
  for (a=[0:30:330], s=[-1,1]) rotate(a)
    for (j=[0:1]) bar([2.03*cos(s*j*15),2.03*sin(s*j*15),14.65+j*1.25],
                      [2.03*cos(s*(j+1)*15),2.03*sin(s*(j+1)*15),15.9+j*1.25],0.065);
  for (z=[14.7,LIGHT-0.1,17.12]) ring_at(2.03,z,0.045);
  for (a=[0:15:345]) rotate(a) translate([2.03,0,15.9]) sphere(r=0.06,$fn=8);
  translate([0,0,17.1]) cylinder(r=2.15,h=0.16);
  translate([0,0,17.24]) dome(2.1,1.24,32,7);
  translate([0,0,18.42]) cylinder(r=0.31,h=0.58);
  translate([0,0,18.95]) cylinder(r=0.05,h=0.58);
  translate([-0.57,-0.04,19.27]) cube([1.14,0.08,0.066]);
  translate([0.2,-0.046,19.27]) cube([0.4,0.092,0.24]);
  translate([-0.54,0,19.30]) rotate([0,-90,0]) cylinder(h=0.22,r1=0.12,r2=0,$fn=4);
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
  // Recessed lead roof and jointed parapet coping.
  material("weathered-lead") translate([0.25,0.25,h+0.08]) cube([w-0.5,d-0.5,0.05]);
  material(Y) for (a=[-0.08,w-0.19]) translate([a,-0.08,h+0.08]) cube([0.27,d+0.16,0.18]);
  for (b=[-0.08,d-0.19],j=[0:ceil(w)-1])
    material(j%7==3 ? "weathered-sandstone" : Y)
      translate([j*w/ceil(w),b,h+0.08]) cube([w/ceil(w)-0.012,0.27,0.18]);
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
  rotate(-46) material(B) {
    for (y=[-2.67,-1.62,0.79]) translate([0,y,3.15]) rotate([90,0,0])
      cylinder(h=0.075,r=y<-2 ? 0.87 : y<-1 ? 0.74 : 0.45);
    for (a=[0:30:330]) translate([0.79*cos(a),-2.9,3.15+0.79*sin(a)]) rotate([90,0,0]) cylinder(h=0.043,r=0.036,$fn=6);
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

// Follow the mapped wall w241645049, whose stone core is already on the map.
// Weathered render and ochre caps at the approach in commons-73271509 and commons-105788866.
wall = [
  [53.19, 0.56, -4.0],
  [45.96, 3.19, -3.14],
  [43.11, 5.5, -2.91],
  [41.8, 7.36, -2.0],
  [40.48, 9.23, -1.25],
  [39.16, 11.09, -0.84],
  [37.85, 12.95, 0.0],
  [35.31, 14.6, 0.0],
  [3.7, 15.88, 0.0],
  [-1.06, 13.99, 0.0],
  [-1.25, 4.75, 0.0],
  [-3.47, 3.62, 0.0],
  [-4.16, 2.84, 0.0],
  [-4.77, 1.55, 0.0],
  [-5.05, 0.23, 0.0],
  [-4.89, -0.63, 0.0],
  [-4.29, -1.98, 0.0],
  [-4.24, -22.25, 0.0],
  [-2.49, -24.07, 0.0],
  [-3.39, -24.85, 0.0],
  [-4.27, -26.05, 0.0],
  [-4.5, -27.38, 0.0],
  [-4.1, -28.6, 0.0],
  [-3.35, -29.35, 0.0],
  [-2.4, -29.87, 0.0],
  [-1.16, -29.87, 0.0],
  [-0.07, -29.42, 0.0],
  [0.58, -28.81, 0.0],
  [1.0, -27.56, 0.0],
  [1.9, -26.45, 0.0],
  [-0.83, -23.56, 0.0],
  [-0.79, -22.41, 0.0],
  [35.24, -22.82, 0.0],
  [34.56, 8.89, 0.0]
];
module wall_course(a,b,z,w,h,paint) {
  v=b-a;
  run=norm([v.x,v.y]);
  translate(a) rotate(atan2(v.y,v.x))
    multmatrix([[1,0,0,0],[0,1,0,0],[v.z/run,0,1,0],[0,0,0,1]])
      material(paint) translate([-0.04,-w/2,z]) cube([run+0.08,w,h]);
}
for (i=[1:len(wall)-1]) {
  a=wall[i-1];
  b=wall[i];
  wall_course(a,b,1.36,0.54,0.14,"weathered-sandstone");
  wall_course(a,b,1.49,0.44,0.055,Y);
  if (i<=10) {
    wall_course(a,b,-0.5,0.44,1.87,W);
    wall_course(a,b,-0.24,0.46,0.48,"weathered-stone");
  }
}
// Picket gate across the footpath between the entrance hut and the wall.
translate([51.4,-3.43,-4]) rotate(-7) material("white-paint") {
  for (y=[0,3.8]) translate([-0.08,y,-0.45]) cube([0.16,0.16,1.7]);
  for (z=[0.25,0.84]) translate([-0.04,0,z]) cube([0.08,3.9,0.095]);
  for (i=[1:23]) translate([0.01,i*0.16,0.12]) cube([0.07,0.095,0.96]);
}
