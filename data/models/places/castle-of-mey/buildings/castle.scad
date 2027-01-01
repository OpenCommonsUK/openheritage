// Castle of Mey. Metres east and north from 329000,973900 on the British grid.
// OSM r3958084 spans 36.5 by 35 m with a court about 12 m wide.
// South-east tower face estimated at 8.9 m from the south view, keeping its west corner by the porch.
// South photograph commons-66780103 spans about 16 pixels per metre
// across the castle at 660 px wide. Estimated ridge 15.1 m and tower 18.5 m.
// West steps down towards the court as in commons-107805916 and 135699645.
use <openheritage-1.scad>

wall = "dark-stone";
trim = "brown-sandstone";
gold = "buff-sandstone";
base = -2.2;
$fn = 24;

module keep(x,y,X,Y,h,stone=wall) {
    material(stone) {
        box([x,y,base],[X,Y,h-1]);
        box([x-.09,y-.09,h-1.2],[X+.09,Y+.09,h-1]);
        battlements([[x,y],[X,y],[X,Y],[x,Y]],.37,h-1,h-.56,h,1,.69,true,.075);
    }
}

module turret(x,y,z,h,r=.78,stone=wall) {
    translate([x,y,z]) material(stone) {
        cylinder(h=.52,r1=r*.48,r2=r);
        translate([0,0,.5]) cylinder(h=h-z-1.42,r=r);
        for (a=[.49,.72,h-z-1.14]) translate([0,0,a]) cylinder(h=.13,r=r+.07);
        battlements([for(a=[0:15:345]) [r*cos(a),r*sin(a)]],.25,h-z-1,h-z-.52,h-z,.62,.45,true,.06);
    }
}

module stack(x,y,w,d,h,n) {
    translate([x,y,h-4]) chimney_stack([w,d],4,wall,"slab",trim,pots=n,pot_height=.67);
}

// Hall and the two towers on opposite corners.
house([5,-4.5],[27.8,4.4],11.95,15.1,wall,"slate",overhang=.12,base=base);
keep(24,-10,32.9,-2.45,18.55,gold);
keep(20.3,-6.8,24.3,-4.1,16.9);
turret(24.6,-9.8,12.1,19.5,1.27,gold);
turret(32.45,-9.72,14.4,20,.85,gold);
turret(32.45,-2.85,14.4,19.9,.85,gold);
keep(4,4.3,11.7,10.4,14.1);
keep(3.1,10.3,9.6,15.8,10.5);
for(y=[4.7,10]) turret(4.22,y,10.1,15.5);
for(y=[10.9,15.4]) turret(3.3,y,6.6,11.6);
turret(5.2,-4.34,10.2,15,.88);
stack(5.55,0,1.18,2.88,16.85,3);
stack(18.75,0,.92,1.4,18.35,2);
stack(26,0,3.15,3.65,18.35,4);
stack(28.3,-4.1,2.25,1.14,18.95,3);

// Dining room and entrance hall.
keep(-2.85,-4.5,5,2.8,8.52);
for(y=[-4.22,2.5]) turret(-2.56,y,4.5,9.58,.68);
material(wall) {
    box([11.6,-7.55,base],[24,-4.4,8.42]);
    box([11.42,-7.73,7.88],[24.1,-4.45,8.14]);
}
porch = [[13.84,-7.5],[13.84,-9.34],[15.48,-11.05],[19.63,-11.05],[21.27,-9.34],[21.27,-7.5]];

// Court ranges.
house([3.45,15.8],[9.6,24],5.3,7.35,wall,"weathered-slate",along="y",base=base);
house([.05,15.8],[6.5,23.95],5.32,7.6,wall,"weathered-slate",base=base);
house([21.2,6.25],[26.65,24],5.45,7.7,wall,"weathered-slate",along="y",base=base);
house([18.7,4.3],[27.8,6.3],7,8,wall,"slate",base=base);
stack(4.6,23.5,1.92,.8,8.54,3);
stack(23.9,17,1.1,1.9,9.1,2);

// Sashes facing south unless turned outwards on a return.
module light(x,y,z,w=.94,h=1.65,a=0,round=false) {
    translate([x,y,z]) rotate([0,0,a])
        sash_window(w,h,panes=[w<.8 ? 2 : 3,h>2 ? 3 : 2],
            kind=round ? "round" : "flat",fan=round ? 4 : 0,
            ring=trim,ring_width=.095,sill="weathered-sandstone",lintel=round ? undef : trim);
}

for(x=[9,12.4,17.4]) {
    light(x,-4.5,7.99,.92,1.86);
    translate([x,-4.68,11.38]) dormer(1.32,1.58,.69,wall,"slate","hipped",.5)
        sash_window(.78,1.36,sides=trim,sill=trim);
}
light(9,-4.5,.58,.87,1.53);
light(9,-4.5,3.3,1,2.4);
for(z=[1.6,4.52,8.05,11.46,14.95]) light(28.5,-10,z,1.02,z==4.52 ? 2.12 : 1.65);
for(z=[2.5,10.64]) material("dark-timber") box([26.1,-10.045,z],[26.76,-9.98,z+.135]);
for(z=[9.58,13.55]) light(21.33,-6.8,z,.61,.94);
for(x=[.52,2.75]) light(x,-4.5,.6,.87,1.39);
for(x=[.53,1.63,2.73]) light(x,-4.5,3.38,.88,2.07);
material(trim) {
    box([-.18,-4.76,5.6],[3.46,-4.48,5.78]);
    for(x=[.77,1.63,2.49]) translate([x,-4.52,5.76]) slab(.04,.1) arch("round",.86,x==1.63 ? .83 : .55);
}
for(y=[-2.63,1.02]) light(-2.85,y,3.45,.9,2.54,-90,true);
for(z=[.62,3.49]) {
    light(11.6,-5.98,z,.8,z<1 ? 1.5 : 2.64,-90,z>1);
    light(22.62,-7.55,z,.8,z<1 ? 1.42 : 2.66,0,z>1);
}
for(x=[12.94]) light(x,-7.55,.65,.76,1.38);
for(i=[-2:2]) light(17.55+i*.78,-7.55,4.73,.63,1.55,0,true);
for(x=[11.78:.39:23.69]) material(trim) box([x,-7.77,7.67],[x+.19,-7.51,7.94]);

// Canted porch. The door is set behind the arch.
openings() {
    material(trim) translate([0,0,base]) linear_extrude(4.21-base) polygon(porch);
    translate([17.55,-11.05,-.16]) opening("round",2.26,3.9,.68,"dark-timber",trim,"weathered-sandstone",.22,.13);
}
for(i=[1,3]) stand(porch[i],porch[i+1]) light(1.17,0,.81,.65,2.31,0,true);
material(trim) translate([0,0,3.97]) linear_extrude(.51) offset(.16) polygon(porch);
material("weathered-sandstone") translate([0,0,4.47]) linear_extrude(.13) offset(.24) polygon(porch);
material("timber") for(x=[16.84,17.41,17.98]) for(z=[.42,1.5])
    box([x,-10.42,z],[x+.35,-10.35,z+.88]);
for(x=[15.92,19.18]) translate([x,-11.38,2.54]) {
    material("black-iron") {
        cylinder(h=.13,r=.18);
        translate([0,0,.59]) cylinder(h=.33,r1=.24,r2=.04);
        translate([-.04,0,0]) cube([.08,.38,.09]);
    }
    material("window-glass") translate([0,0,.12]) cylinder(h=.47,r1=.14,r2=.21,$fn=6);
}
material("worn-flagstone") box([15.12,-11.71,-.53],[19.95,-11,.11]);

// West stair towers, gable and court gateway.
for(z=[.64,3.86,7.1]) light(3.1,13,z,.91,1.57,-90);
for(z=[.47,3.81]) light(4,7.12,z,.88,1.36,-90);
for(z=[7.8,10.55]) light(4,7.12,z,.93,1.75,-90);
light(5,.13,11.86,.94,1.52,-90);
for(z=[.2,3.28]) light(.05,19.94,z,.94,1.58,-90);
for(z=[.55,3.65]) light(6.7,15.8,z,.91,1.53,180);
openings() {
    material(wall) box([9.6,23.6,base],[21.2,24,3.95]);
    translate([15.25,24,-1.7]) rotate([0,0,180]) opening("round",3.1,5.08,.63,sides=trim,ring=trim);
}
material(wall) battlements([[21.2,24],[9.6,24]],.4,3.94,4.21,4.66,.85,.66);
material("white-paint") translate([24.62,-9.74,18.4]) cylinder(h=5.28,r=.048);

// Rear of the hall as seen over the boundary wall in commons-35094413.
material(wall) box([24.62,-1.92,base],[27.83,6.27,17.92]);
material(trim) box([24.47,-2.05,17.91],[27.99,6.41,18.16]);
for(z=[7.75,11.38]) light(24.62,5.25,z,.67,1.34,-90);
for(x=[13.72,18.55]) {
    translate([x,4.59,11.38]) rotate([0,0,180])
        dormer(1.32,1.58,.69,wall,"slate","hipped",.5)
            sash_window(.78,1.36,sides=trim,sill=trim);
    light(x,4.4,8.05,.92,1.72,180);
}
for(x=[5.62,6.96]) light(x,15.8,6.64,.85,1.67,180);
for(p=[[24.6,-11.07,13.7],[32.45,-10.57,16.05],[5.2,-5.22,11.77]])
    translate(p) material("blackened-stone") box([-.092,-.03,0],[.092,.05,.79]);
