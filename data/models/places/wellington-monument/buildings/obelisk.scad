// Wellington. The March 2020 data show a temporary envelope. The 2015
// returns place the cornice 7.6 m above ground and fix the triangular plan.
// Height follows NHLE 1060281. North is +Y.
use <openheritage-1.scad>
stone = "weathered-stone";
edge = "worn-grey-stone";

module triangle(z,h,r1,r2,finish) {
  material(finish) translate([0,0,z]) rotate(-90)
    cylinder(h=h,r1=r1,r2=r2,$fn=3);
}

module plinth() {
  // Blunt ends on the three projecting piers.
  for (angle=[0:120:240]) rotate(angle) {
    material(stone) hull() {
      translate([-1.55,-6.8,-1.3]) cube([3.1,2.95,0.1]);
      translate([-1.18,-6.14,6.45]) cube([2.36,2.72,0.1]);
    }
    material(edge) translate([-1.36,-6.36,6.5]) cube([2.72,3.04,0.94]);
    material("carved-grey-stone") translate([-1.5,-6.49,7.42]) cube([3,3.23,0.2]);
  }
  triangle(-1.3,7.85,8.75,7.56,stone);
  triangle(6.53,0.25,7.68,8.12,edge);
  triangle(6.78,0.66,8.12,8.12,"stained-grey-stone");
  triangle(7.43,0.19,8.48,8.48,edge);
  for(a=[0:120:240]) rotate(a)
    for(i=[-10:10]) material(edge) translate([i*0.46,4.07,7.25]) cube([0.24,0.2,0.32],center=true);
}

module entrance() {
  // SW elevation, after the 2017 photograph commons-137349068.
  rotate(120) rotate([4.3,0,0]) {
    material("carved-grey-stone") {
      translate([-1.55,4.26,-0.25]) cube([3.1,0.26,5.75]);
      translate([-1.76,4.27,5.45]) cube([3.52,0.43,0.23]);
    }
    material("black-boards") translate([-0.78,4.51,0]) cube([1.56,0.08,4.35]);
    material("grey-boards") {
      for(x=[-0.64:0.21:0.65]) translate([x,4.59,3.48]) cube([0.045,0.04,0.86]);
      translate([-0.8,4.59,3.43]) cube([1.6,0.07,0.08]);
    }
    material("dark-stone") for(side=[-1,1]) translate([0,4.55,4.98])
      rotate([0,side*10,0]) cube([2.52,0.11,0.14],center=true);
  }
}

plinth();
entrance();
triangle(7.59,40.5,3.5,2.51,stone);
triangle(48.09,5.25,2.51,0.025,edge);
for(a=[0:120:240]) rotate(a)
  material("black-boards") translate([0,1.22,46.3]) rotate([-90,0,0]) cylinder(r=0.28,h=0.09,$fn=20);
