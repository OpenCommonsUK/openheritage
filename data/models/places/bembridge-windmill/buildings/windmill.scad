// Bembridge. The 2021 survey gives 4.00 m at the foot, losing 0.157 m
// of radius per metre up. Cap ridge 48.38 m OD. The stocks in the survey
// face south-west. Sail frames and their angle follow commons-94463597.
use <openheritage-1.scad>

boards = "black-boards";
paint = "white-paint";
batter = 0.157;
function radius(z) = 4 - batter*z;
openings = [[202,0,1.14,2.1], [22,0,1.14,2.1], [263,6.53,0.65,0.8], [83,6.53,0.65,0.8]];

module on_wall(o) rotate(180-o[0]) translate([0,-radius(o[1]),o[1]])
  multmatrix([[1,0,0,0],[0,1,batter,0],[0,0,1,0]]) children();

module opening(o, depth) translate([0,depth,0]) rotate([90,0,0])
  linear_extrude(0.65) arch(o[1]==0 ? "segmental" : "flat",o[2],o[3],0.18);

module tower() {
  material("buff-ragstone") difference() {
    translate([0,0,-0.65]) cylinder(h=9.65,r1=radius(-0.65),r2=radius(9),$fn=64);
    for (o=openings) on_wall(o) opening(o,0.45);
  }
  // Cement render on the southern face (NHLE 1034383). The edge of the
  // coating is estimated. A narrow skirt keeps its surface clear of stone.
  material("cream-render") difference() {
    intersection() {
      translate([0,0,-0.5]) cylinder(h=9.45,r1=radius(-0.5)+0.025,r2=radius(8.95)+0.025,$fn=64);
      translate([-5,-5,-1]) cube([10,4.5,11]);
    }
    for (o=openings) on_wall(o) opening(o,0.45);
    translate([0,0,-0.6]) cylinder(h=9.7,r1=radius(-0.6)-0.02,r2=radius(9.1)-0.02,$fn=64);
  }
  for (o=openings) on_wall(o) {
    if (o[1]==0) {
      material("grey-boards") opening(o,0.85);
      material("silvered-timber") for (i=[-4:4])
        translate([i*0.114,0.19,0.95]) cube([0.102,0.03,1.9],center=true);
      material("black-iron") for (z=[0.35,1.67])
        translate([-0.27,0.15,z]) cube([0.51,0.05,0.055],center=true);
      material("carved-stone") translate([0,0.04,1.92]) rotate([90,0,0])
        linear_extrude(0.11) difference() {
          arch("segmental",1.42,0.34,0.19);
          arch("segmental",1.14,0.18,0.18);
        }
    } else translate([0,0.14,0]) casement_window(o[2],o[3],panes=[1,1]);
  }
}

// The cap has a broad tail overhanging the tower and a short flat ridge.
module cap() {
  material(boards) {
    translate([0,0,8.94]) cylinder(h=0.28,r=2.8,$fn=48);
    for (a=[0:10:350]) rotate(a) translate([0,2.67,8.88]) cube([0.17,0.29,0.26],center=true);
    hull() {
      translate([0,0,9.19]) cylinder(h=0.78,r=2.78,$fn=12);
      translate([0,3.55,9.59]) cube([3.5,0.84,0.8],center=true);
    }
    hull() {
      translate([0,0,9.96]) cylinder(h=0.08,r=2.87,$fn=12);
      translate([0,3.62,10]) cube([3.7,0.88,0.08],center=true);
      translate([0,0.21,11.76]) cube([0.43,4.7,0.12],center=true);
    }
    for (x=[-1.42,1.42]) bar([x,2.14,8.85],[x,3.84,9.28],0.13);
  }
  material("iron") {
    bar([0,2.12,11.72],[0,2.12,12.85],0.055);
    translate([0,2.12,12.56]) rotate([90,0,0]) linear_extrude(0.04)
      polygon([[0,0],[0.83,0.18],[0.61,0],[0.83,-0.18]]);
    for (y=[-2.69,3.99]) for (i=[0:4])
      translate([0,y,9.27+i*0.16]) cube([y<0?1.48:3.47,0.06,0.04],center=true);
  }
}

module sweep() {
  material(boards) translate([0,0,4.68]) cube([0.24,0.24,9.36],center=true);
  material(paint) {
    translate([-0.02,-0.14,5.04]) cube([0.21,0.07,8.64],center=true);
    for (i=[1:4]) translate([i*0.32,0,5.46]) cube([0.042,0.055,7.8],center=true);
    for (i=[0:20]) translate([0.62,0,1.56+i*0.39]) cube([1.49,0.072,0.052],center=true);
  }
}

tower();
rotate(-44) {
  cap();
  translate([0,-3.69,10.48]) rotate([-6,0,0]) {
    material("iron") rotate([-90,0,0]) translate([0,0,-0.34]) cylinder(h=3,r=0.275,$fn=20);
    for (a=[0:90:270]) rotate([0,a+34,0]) sweep();
  }
}
