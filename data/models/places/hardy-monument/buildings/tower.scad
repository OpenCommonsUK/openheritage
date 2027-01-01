// Black Down. Octagonal Portesham stone tower, local metres from the
// 2021 survey. The offset courses follow commons-157079209.
use <openheritage-1.scad>
wall = "weathered-stone";
band = "stained-grey-stone";

module course(z,h,b,t,finish=wall) {
  material(finish) translate([0,0,z]) rotate(22.5)
    cylinder(r1=b,r2=t,h=h,$fn=8);
}

module base() {
  course(-1.3,1.58,4.76,4.43,band);
  course(0.28,2.77,4.38,3.8);
  course(3.05,0.2,3.95,3.82,band);
  course(3.25,1.54,3.7,2.88);
  course(4.79,0.17,3.03,2.92,band);
  course(4.96,0.91,2.87,2.47);
  course(5.87,0.15,2.63,2.55,band);
  course(6.02,1.05,2.48,2.26);
}

module slit(z) {
  material("black-boards") translate([0,-(2.26-(z-7.07)*0.033)*cos(22.5),z])
    rotate([-1.9,0,0]) cube([0.17,0.066,0.68],center=true);
}

module crown() {
  course(19.43,0.22,1.94,2.03,band);
  course(19.65,0.59,2.02,2.72);
  course(20.24,0.14,2.76,2.76,band);
  // Recessed platform and coping round the open top.
  material(wall) translate([0,0,20.38]) rotate(22.5) difference() {
    cylinder(r=2.64,h=1.48,$fn=8);
    translate([0,0,0.06]) cylinder(r=2.24,h=1.6,$fn=8);
  }
  material(band) translate([0,0,21.86]) rotate(22.5) difference() {
    cylinder(r=2.71,h=0.16,$fn=8);
    translate([0,0,-0.05]) cylinder(r=2.21,h=0.26,$fn=8);
  }
  material("grey-boards") translate([-1.94,-1.58,20.42]) cube([2.16,3.08,1.05]);
}

base();
course(7.07,12.36,2.26,1.86);
for(i=[0:4]) rotate(90*i) slit(9.27+2.17*i);
rotate(180) translate([0,-4.04,0]) rotate([-10.1,0,0]) {
  material("carved-grey-stone") translate([-0.8,-0.09,-0.2]) cube([1.6,0.2,2.85]);
  material("dark-timber") translate([-0.54,-0.13,-0.1]) cube([1.08,0.06,2.39]);
  material(band) translate([-0.94,-0.26,2.62]) cube([1.88,0.38,0.18]);
}
crown();
