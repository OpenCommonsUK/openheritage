use <openheritage-1.scad>

// Each run rises from a to b. The ramp is uphill left as seen in commons-163495004.
width = 1.65;
module flight(a,b,count,rail) {
  d=b-a;
  run=norm([d.x,d.y]);
  step=run/count;
  translate(a+[0,0,0.16]) rotate(atan2(d.y,d.x)) {
    rise=d.z/count;
    // Split the paved width between the stair and the ramp, as in commons-163495004.
    tread=rail ? 1.24 : width;
    for (j=[0:count-1]) let(top=(j+1)*rise+0.19) {
      material("weathered-concrete")
        translate([j*step,-width/2,top-1.42]) cube([step,tread,1.35]);
      material(count==28 ? "worn-flagstone" : "concrete")
        translate([j*step-0.017,-width/2-0.014,top-0.075]) cube([step-0.009,tread+0.028,0.075]);
    }
    if (rail) {
      // Uphill side, slightly raised to keep the surface clear of the coarse hillside.
      material("concrete") multmatrix([[1,0,0,0],[0,1,0,0],[d.z/run,0,1,0],[0,0,0,1]])
        translate([-0.045,0.39,-0.73]) cube([run+0.09,0.58,1.25]);
      material("weathered-concrete") bar([0,0.95,0.53],[run,0.95,d.z+0.53],0.085);
      posts=ceil(run/1.85);
      material("dark-red-paint") bar([0,-0.75,0.73],[run,-0.75,d.z+0.73],0.046);
      material("iron") {
        bar([0,-0.75,1.28],[run,-0.75,d.z+1.28],0.066);
        for (j=[0:posts]) let(t=j/posts)
          bar([run*t,-0.75,d.z*t-0.45],[run*t,-0.75,d.z*t+1.28],0.06);
      }
      material("black-iron") for (j=[0:posts]) let(t=j/posts)
        translate([run*t,-0.75,d.z*t+1.24]) cylinder(h=0.075,r=0.055,$fn=8);
    }
  }
}

// OpenStreetMap way 35259499, 10 treads
flight([17.77, 36.94, 15.73], [26.57, 39.48, 17.37], 10, false);
// OpenStreetMap way 334724372, 28 treads
flight([36.31, -5.99, 8.55], [22.51, 27.39, 14.52], 28, false);
// OpenStreetMap way 334724367, 46 treads
flight([0.0, 0.0, 0.0], [3.29, -2.23, 0.61], 7, true);
flight([3.29, -2.23, 0.61], [11.72, -6.46, 1.81], 17, true);
flight([11.72, -6.46, 1.81], [15.89, -9.09, 1.9], 9, true);
flight([15.89, -9.09, 1.9], [21.52, -13.37, 2.29], 13, true);
// OpenStreetMap way 334724374, 39 treads
flight([-62.14, 22.61, -14.07], [-49.78, 21.83, -9.96], 15, true);
flight([-49.78, 21.83, -9.96], [-38.15, 19.89, -6.39], 15, true);
flight([-38.15, 19.89, -6.39], [-30.96, 18.09, -3.27], 9, true);

// Fractured uphill bank beside the lower flight. Relative sizes from commons-163495004.
module crag(x,y,base,h,w,turn) {
  // Angular, partly buried blocks with small fragments at their feet.
  translate([x,y+0.65,base+1.85]) rotate(turn) {
    material("bare-rock") rotate([17,turn*0.37,8])
      scale([0.83*w,0.7*w,0.46*h]) sphere(1,$fn=8);
    for (j=[0:3]) rotate(91*j+turn) translate([0.72*w,0,-0.55])
      rotate([13*j,23,17*j]) material(j==2 ? "dark-rock" : "bare-rock")
        scale([w*0.42,w*0.32,h*0.23]) sphere(1,$fn=7);
  }
}
crag(-60.97, 25.14, -13.78, 4.65, 2.59, 0.0);
crag(-59.25, 25.43, -13.07, 2.46, 2.36, 31.0);
crag(-54.21, 24.36, -11.89, 3.28, 1.78, 24.0);
crag(-52.52, 24.16, -11.11, 4.18, 2.24, 55.0);
crag(-50.8, 24.37, -10.33, 2.49, 2.57, 86.0);
crag(-48.79, 24.61, -9.54, 4.65, 2.47, 17.0);
crag(-47.09, 24.49, -9.14, 2.44, 2.03, 48.0);
crag(-42.21, 22.73, -8.4, 3.33, 2.1, 41.0);
crag(-40.5, 22.66, -7.46, 4.14, 2.51, 72.0);
crag(-38.75, 22.83, -6.46, 2.52, 2.54, 3.0);
crag(-36.79, 22.71, -5.46, 4.64, 2.17, 34.0);
crag(-35.18, 22.15, -4.96, 2.42, 1.73, 65.0);
crag(2.29, 1.59, -0.35, 4.65, 2.59, 0.0);
crag(3.92, 0.96, -0.39, 2.46, 2.36, 31.0);
crag(7.71, -1.94, -0.12, 3.28, 1.78, 24.0);
crag(9.19, -2.79, 0.49, 4.18, 2.24, 55.0);
crag(10.85, -3.26, 0.47, 2.49, 2.57, 86.0);
crag(12.57, -3.63, 1.06, 4.65, 2.47, 17.0);
crag(14.36, -4.5, 1.3, 2.44, 2.03, 48.0);
crag(18.27, -8.22, 1.07, 3.33, 2.1, 41.0);
crag(19.75, -9.07, 1.02, 4.14, 2.51, 72.0);
crag(21.38, -9.74, 1.6, 2.52, 2.54, 3.0);
