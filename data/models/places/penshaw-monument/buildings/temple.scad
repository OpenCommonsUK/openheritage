// Penshaw, local X along the long axis. 2021 survey, metres above 137.20 m.
// The central floor is open to the sky. Commons 18177066 shows the walkway.
use <openheritage-1.scad>

shaft = "dark-sandstone";
trim = "sooty-stone";
rotate(-4.61) assembly();
module assembly() {
span = 28.5;
width = 13.65;

module slab_piece(l,w,b,h,finish) {
  material(finish) translate([0,0,b+h/2]) cube([l,w,h],center=true);
}

module column() {
  // Plain drums with narrow joints. Shaft and capital from commons-72222639.
  for (i=[0:10]) let(r=1.025-i*0.016)
    material(i%4==2 ? "darkened-stone" : shaft)
      translate([0,0,i*0.95]) cylinder(h=0.95,r1=r,r2=r-0.016,$fn=32);
  material(trim) {
    for(i=[0:2]) translate([0,0,10.43+i*0.085]) cylinder(h=0.07,r=0.89+i*0.036,$fn=32);
    translate([0,0,10.66]) cylinder(h=0.46,r1=0.95,r2=1.25,$fn=32);
  }
  slab_piece(2.55,2.55,11.12,0.42,trim);
}

module surround(z,h,w,finish) {
  for (side=[-1,1]) {
    translate([0,side*width/2,0]) slab_piece(span+w,w,z,h,finish);
    translate([side*span/2,0,0]) slab_piece(w,width-w,z,h,finish);
  }
}

module end_wall() {
  material(shaft) translate([-1.52,0,14.68]) rotate([90,0,90])
    linear_extrude(3.04) polygon([[-8.23,0],[8.23,0],[0,2.38]]);
  for(side=[-1,1]) translate([0,side*4.12,15.92]) rotate([-side*16.1,0,0])
    slab_piece(3.4,8.69,-0.05,0.29,trim);
}

slab_piece(34.15,19.3,-4.25,3.54,"weathered-stone");
slab_piece(33.25,18.4,-0.71,0.35,"worn-grey-stone");
slab_piece(32.35,17.5,-0.36,0.36,"worn-grey-stone");
for(i=[-3:3],j=[-1.5:1.5]) if(abs(i)==3 || abs(j)==1.5)
  translate([span*i/6,width*j/3,0]) column();

surround(11.54,1.29,2.52,shaft);
surround(12.83,0.16,2.73,trim);
surround(12.99,1.12,2.56,"darkened-stone");
surround(14.11,0.24,2.94,trim);
surround(14.35,0.33,3.36,shaft);
for(side=[-1,1]) {
  translate([side*span/2,0,0]) end_wall();
  for(i=[-6:6]) translate([span*i/12,side*(width/2+1.29),0])
    slab_piece(0.78,0.15,12.99,1.12,trim);
  for(j=[-2.5:2.5]) translate([side*(span/2+1.29),width*j/6,0])
    slab_piece(0.15,0.78,12.99,1.12,trim);
}
}
