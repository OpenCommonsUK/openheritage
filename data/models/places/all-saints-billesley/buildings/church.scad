// Billesley, long axis east by north. 2020 laser grid and Commons 132722346.
use <openheritage-1.scad>
stone = "weathered-stone";
trim = "carved-stone";

module block_at(x,y,z,l,w,h,m) {
  material(m) translate([x,y,z+h/2]) cube([l,w,h],center=true);
}

module hall(l,w,e,r) {
  block_at(0,0,-0.65,l,w,e+0.65,stone);
  block_at(0,0,-0.1,l+0.2,w+0.2,0.42,"worn-grey-stone");
  material(stone) translate([-l/2,0,e]) rotate([90,0,90]) linear_extrude(l)
    polygon([[-w/2,0],[w/2,0],[0,r-e]]);
  for(side=[-1,1]) {
    block_at(0,side*w/2,e-0.18,l+0.22,0.26,0.18,trim);
    translate([0,side*w/4,(e+r)/2]) rotate([-side*atan((r-e)*2/w),0,0])
      block_at(0,0,-0.04,l+0.32,norm([w/2,r-e])+0.27,0.14,"mossy-clay-tile");
  }
  block_at(0,0,r,l+0.32,0.19,0.13,"old-clay-tile");
}

module light(w,h) {
  material(trim) linear_extrude(0.08) arch("round",w+0.26,h+0.14);
  material("dark-slate") translate([0,0,0.075]) linear_extrude(0.05) arch("round",w,h);
  material("grey-boards") translate([0,h*0.43,0.14]) cube([0.048,h*0.86,0.05],center=true);
  for(i=[1:4]) block_at(0,i*h/6,0.125,w,0.038,0.045,"black-iron");
  block_at(0,0,0,w+0.38,0.17,0.22,trim);
}

module belfry() {
  block_at(0,0,6.45,1.81,1.81,3.54,"dark-timber");
  for(a=[0:90:270]) rotate(a) {
    for(i=[0:8]) block_at(0,-0.92,8.05+0.21*i,1.68,0.08,0.11,"grey-boards");
    block_at(0.87,-0.88,7.88,0.14,0.15,2.1,"dark-timber");
  }
  block_at(0,0,9.96,2.16,2.16,0.18,"dark-slate");
  material("weathered-slate") translate([0,0,10.14]) rotate(45) cylinder(h=1.15,r1=1.53,r2=0.11,$fn=4);
  material("black-iron") bar([0,0,11.22],[0,0,11.94],0.06);
}

rotate(8.5) {
  hall(10.24,5.72,5.42,7.89);
  translate([-3.78,0,0]) belfry();
  translate([0.21,-4.66,0]) rotate(-90) hall(3.84,3.76,3.32,4.76);
  translate([0.21,-6.59,2.13]) rotate([90,0,0]) {
    material(trim) cylinder(r=0.71,h=0.11,$fn=32);
    material("dark-slate") cylinder(r=0.53,h=0.14,$fn=32);
    for(a=[0:45:135]) rotate(a) block_at(0,0,0.14,1.06,0.04,0.04,"black-iron");
  }
  for(i=[0:2]) block_at(0.21,-6.44,4.82+i*0.23,0.55-i*0.09,0.48,0.22,trim);
  material(trim) translate([0.21,-6.44,5.61]) sphere(r=0.22,$fn=12);
  for(x=[-3.23,3.36]) translate([x,-2.87,1.43]) rotate([90,0,0]) light(1.19,3.15);
  translate([-5.13,0,3.72]) rotate([90,0,-90]) light(1.29,2.21);
  translate([-6.51,0,0]) hall(2.84,3.21,2.42,3.59);
  translate([-7.94,0,0]) rotate([90,0,-90]) {
    material(trim) linear_extrude(0.1) arch("pointed",1.82,2.43);
    material("dark-timber") linear_extrude(0.14) arch("pointed",1.42,2.22);
  }
}
