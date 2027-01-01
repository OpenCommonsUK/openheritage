use <openheritage-1.scad>

// Main square and corner shafts from OSM, parapet from the survey.
// Height and mast from Victoria Tower (Wikipedia). Openings from
// Commons 72310352 and 173044049, each centred on one of three axes.
SIDE = 20;
// The western wall lies behind the projecting shafts at the Royal Entrance.
SETBACK = 0.85;
ROOF = 74.6;
TOP = 98.5;
MAST = 22.3;
STONE = "pale-golden-stone";
TRIM = "smooth-buff-stone";

module band(w,z,h,m) {
  material(m) translate([-w/2,-w/2,z]) cube([w,w,h]);
}

module crown(w,z,h) {
  material(TRIM) translate([0,0,z]) cylinder(r1=w,r2=0.16,h=h,$fn=8);
  material("gold-leaf") translate([0,0,z+h]) cylinder(r=0.11,h=1.6,$fn=6);
}

module panel(w,h,m) {
  material(TRIM) slab(0.1,0.27) arch("pointed",w+0.52,h+0.55,w*0.68);
  material(m) slab(0.1,0.31) arch("pointed",w,h,w*0.68);
}

material(STONE) translate([-SIDE/2+SETBACK,-SIDE/2,-0.8])
  cube([SIDE-SETBACK,SIDE,ROOF+0.8]);
band(18,ROOF,0.3,"lead");
for (z=[1,21,24,36,39,53,56,70,72,74])
  material(TRIM) translate([-10.4+SETBACK,-10.4,z]) cube([20.8-SETBACK,20.8,0.55]);
for (a=[0:90:270]) rotate(a) {
  translate([0,-10+(a==270?SETBACK:0),0]) {
    if (a==270) {
      translate([0,0,-0.3]) panel(11,17,"dark-stone");
      translate([0,-0.35,-0.3]) panel(9.3,15.9,"door");
    } else for (x=[-4,0,4]) translate([x,0,4]) panel(2.4,13,"tracery-window");
    for (x=[-4,0,4],z=[25,40,57])
      translate([x,0,z]) {
        panel(2.9,11.8,"tracery-window");
        for (u=[-0.5,0.5]) material(TRIM) translate([u-0.09,-0.44,0]) cube([0.18,0.23,10]);
      }
    for (x=[-6:4:6]) material(TRIM) translate([x-0.26,-0.64,21]) cube([0.52,0.9,53.8]);
    for (i=[-5:5]) translate([i*1.25,0,0]) {
      for (z=[21.6,36.6,53.6,72.6]) translate([0,0,z])
        material("golden-stone") slab(0.08,0.13) arch("pointed",0.67,z==77 ? 4.7 : 1.9,0.6);
      material(TRIM) translate([-0.27,-0.32,74.4]) cube([0.54,0.68,2.4]);
    }
    for (x=[-5,0,5]) translate([x,0,0]) crown(0.85,74.6,6.1);
  }
  translate([9.4,-9.4,0]) {
    material(TRIM) translate([0,0,-0.8]) cylinder(r=2.55,h=90,$fn=8);
    for (z=[1,21,36,53,70,82,89]) material(STONE) translate([0,0,z]) cylinder(r=2.83,h=0.71,$fn=8);
    for (b=[0:45:315]) rotate(b) {
      material(STONE) translate([-0.23,-2.81,0]) cube([0.46,0.6,90]);
      translate([0,-2.52,0]) crown(0.45,89,2.6);
      material("dark-stone") translate([0.86,-2.37,83]) rotate(22.5)
        slab(0.45,0.1) arch("pointed",0.91,5,0.84);
    }
    crown(2.35,89,7.9);
  }
}
material("lead") translate([0.1,-0.15,74.4]) linear_extrude(height=8.95,scale=0.67) square(16,center=true);
band(5.5,83.3,1.7,"lead");
band(5.3,85,1.9,"black-iron");
crown(1.65,86.9,10);
material("white-paint") translate([0,0,TOP-2]) cylinder(r1=0.29,r2=0.14,h=MAST+2,$fn=10);
material("gold-leaf") translate([0,0,TOP+MAST]) sphere(r=0.4,$fn=8);
