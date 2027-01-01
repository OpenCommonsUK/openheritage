use <openheritage-1.scad>

// Eastings of abutments and pier centres relative to grid 530461.
// Deck level above the water, from the laser survey at 20 m intervals.
X = [-126,-91,-55.7,-17.6,22.05,60.3,95.2,128];
IRON = "blue-green-paint";
function level(x) = 7.35-0.000106*x*x;

module span(w,h) {
  material("tarmac") translate([0,-12.5,-0.52]) cube([w,25,0.52]);
  for (side=[-1,1]) scale([1,side,1]) {
    material("pale-tarmac") translate([0,8.5,0]) cube([w,4,0.16]);
    material(IRON) {
      translate([0,12.1,0]) cube([w,0.32,0.4]);
      translate([0,12.1,1.14]) cube([w,0.32,0.17]);
      for (i=[0:43]) translate([i*w/44,12.14,0.39]) cube([0.11,0.22,0.76]);
      for (y=[1.8,6.8,12.55]) translate([0,y-0.58,0])
        slab(0.58) polygon(concat([[0,-0.42],[w,-0.42]],
          [for (i=[16:-1:0]) [i*w/16,-1.1-(h-2.2)*(i/8-1)*(i/8-1)]]));
    }
  }
}

for (i=[0:6]) {
  x=X[i];
  w=X[i+1]-x;
  translate([x,0,level(x)]) rotate([0,-atan((level(x+w)-level(x))/w),0])
    span(w,level(x+w/2));
}
for (i=[1:6]) translate([X[i],0,0]) {
  h=level(X[i]);
  material("worn-grey-stone") {
    translate([-1.9,-13.6,-4]) cube([3.8,27.2,h+3.6]);
    for (s=[-1,1]) translate([0,s*13.6,-4]) cylinder(r=1.9,h=h+3.6,$fn=12);
  }
  for (s=[-1,1]) translate([0,s*12.9,h-0.5]) {
    material("stone") cylinder(r=1.2,h=1.7,$fn=8);
    material(IRON) cylinder(r1=0.25,r2=0.12,h=5.1,$fn=8);
    material(IRON) translate([-0.8,-0.08,4.35]) cube([1.6,0.16,0.15]);
    for (u=[-0.74,0,0.74]) material("white-paint")
      translate([u,0,u==0?5.2:4.7]) sphere(r=0.31,$fn=8);
  }
}
