use <openheritage-1.scad>

// The run follows the Ordnance Survey grid projection of OSM way 34167684.
// The heights are sampled from the Environment Agency ground grid at two metre
// intervals. Width, tread spacing, rail posts and the side of the rail are estimates.
module stairs(origin,angle,run,levels) {
  translate(origin) rotate(angle) {
    for (j = [0:len(levels)-2]) {
      a = levels[j];
      b = levels[j+1];
      steps = max(1,round(run/0.38),round(abs(b-a)/0.21));
      material("granite") for (i = [0:steps-1]) {
        h = a+(b-a)*(i+0.5)/steps+0.08;
        translate([run*(j+i/steps),-0.69,h-1.07]) cube([run/steps+0.014,1.38,1.07]);
      }
      material("white-paint") {
        translate([run*j,0.67,a-0.55]) cylinder(h = 1.61,r = 0.057,$fn = 7);
        hull() for (k = [j,j+1]) translate([run*k,0.67,levels[k]+1.03]) sphere(r = 0.065,$fn = 8);
      }
    }
  }
}
stairs([-16.28, 24.63,0],-56.533,1.968,
  [-8.35, -7.51, -7.19, -6.76, -6.28, -5.93, -5.44, -4.92, -4.32, -3.73, -3.24, -2.38, -1.75, -0.98, -0.46, -0.0]);
stairs([0.0, 0.0,0],-39.159,1.950,
  [-0.0, 0.1, 0.11, 0.48, 1.08, 1.55, 2.04, 2.57, 3.1, 3.7, 4.62, 5.19, 5.78, 6.56, 7.57, 9.02, 9.67, 10.17, 11.23, 12.45, 14.24, 15.56, 17.48, 19.0, 20.58, 22.02, 23.34]);
