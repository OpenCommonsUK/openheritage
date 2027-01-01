// Brading visitor buildings. Preliminary elevation from Martyn Davies,
// Commons 12281441 (2006). Local X runs to the right in that view.
// All distances are estimates. No archaeological remains are reconstructed.
use <openheritage-1.scad>
boards = "larch-boards";
roof = "dark-slate";
base = "dark-red-brick";
glass = "dark-slate";

module box(x,y,z,l,w,h,m) {
  material(m) translate([x,y,z+h/2]) cube([l,w,h],center=true);
}

module wing(length,depth,start,end,bays) {
  box(length/2,depth/2,-1.7,length,depth,2.25,base);
  material(boards) translate([0,depth,0]) rotate([90,0,0]) linear_extrude(depth)
    polygon([[0,0.55],[length,0.55],[length,end],[0,start]]);
  angle=atan((end-start)/length);
  translate([length/2,depth/2,(start+end)/2]) rotate([0,-angle,0])
    box(0,0,0,length/cos(angle)+1.08,depth+1.12,0.22,roof);
  for(i=[0:bays]) {
    x=i*length/bays;
    box(x,-0.05,0.51,0.095,0.14,start+(end-start)*i/bays-0.51,"timber");
  }
  for(k=[1:4]) box(length/2,-0.04,0.54+k*0.52,length,0.052,0.045,"timber");
  for(side=[0,length]) box(side,-0.13,0.44,0.12,0.13,(side==0 ? start : end)-0.44,"grey-boards");
  box(length/2,-0.04,0.53,length,0.1,0.085,"carved-grey-stone");
}

module window(x) {
  box(x,-0.1,1.04,0.78,0.16,1.45,"dark-timber");
  box(x,-0.2,1.16,0.57,0.11,1.19,glass);
  box(x,-0.27,1.81,0.56,0.05,0.06,"grey-boards");
}

module drum() {
  material(base) translate([0,0,-1.8]) cylinder(r=3.12,h=2.41,$fn=48);
  material("brown-brick") translate([0,0,0.61]) cylinder(r=3.1,h=6.14,$fn=48);
  for(z=[0.6,5.83,6.65]) material("old-red-brick") translate([0,0,z]) cylinder(r=3.18,h=0.15,$fn=48);
  material("dark-slate") translate([0,0,6.78]) cylinder(r=3.32,h=0.16,$fn=48);
  for(a=[-60,-30,0,30,60]) rotate(a) translate([0,-3.02,0.2]) window(0);
}

rotate(90) {
  translate([-10,0,0]) wing(16,25,6.63,3.54,6);
  translate([6,0,0]) wing(16,25,3.54,6.63,6);
  translate([6,-0.46,0]) drum();
  translate([-31,-3.8,0]) {
    wing(11.9,14,3.29,4.92,5);
    for(x=[1.23,3.71,7.99,10.43]) window(x);
    box(13.45,7,0,3.1,14,4.23,glass);
    for(x=[12,13.4,14.9]) box(x,-0.19,0,0.26,0.31,4.56,"timber");
    translate([13.52,6,4.65]) rotate([0,13,0]) box(0,0,0,4.33,15.2,0.24,roof);
  }
  box(-13,3,0,6.15,5,2.87,"grey-boards");
  box(-13,0.34,0.08,6.1,0.18,2.47,glass);
  for(i=[0:6]) box(-16+i,0.19,0,0.11,0.15,2.78,"grey-boards");
  box(-13,3,2.86,6.56,6.27,0.19,roof);
}
