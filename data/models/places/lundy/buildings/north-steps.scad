use <openheritage-1.scad>

// The run follows the Ordnance Survey grid projection of OSM way 34167684.
// The heights are sampled from the Environment Agency ground grid at two metre
// intervals. Width, tread spacing, rail posts and the side of the rail are estimates.
// The white tube follows the rise of each flight, not each tread.
// commons-128795411 shows the rounded elbows and collars at post heads.
// Radii and clearance are estimated. The top 12 m are almost straight.
POST = 0.03;
TUBE = 0.036;
function level(j,z) = j < 0 ? 2*z[0]-z[1] :
  j >= len(z) ? 2*z[len(z)-1]-z[len(z)-2] : z[j];
function hand(j,z) = 1.13+(level(j-1,z)+2*level(j,z)+level(j+1,z))/4;
function rail(run,z,j,t) = let(
  a = hand(j,z), b = hand(j+1,z),
  slope = (b-hand(j-1,z))/2, next = (hand(j+2,z)-a)/2)
  [run*(j+t),0.67,a+(b-a)*t*t*(3-2*t)+t*(1-t)*((1-t)*slope-t*next)];
module pipe(a,b,r = TUBE,paint = "white-paint") {
  material(paint) hull() for (p = [a,b]) translate(p) sphere(r = r,$fn = 9);
}
module stairs(origin,angle,run,levels) {
  translate(origin) rotate(angle) {
    for (j = [0:len(levels)-2]) {
      a = levels[j];
      b = levels[j+1];
      steps = max(1,round(run/0.38),round(abs(b-a)/0.21));
      material("granite") for (i = [0:steps-1]) {
        h = a+(b-a)*(i+0.5)/steps+0.14;
        translate([run*(j+i/steps),-0.69,h-1.07]) cube([run/steps+0.014,1.38,1.07]);
      }
    }
    for (j = [0:len(levels)-1]) {
      h = hand(j,levels);
      material("white-paint") translate([run*j,0.67,h-1.65]) cylinder(h = 1.65,r = POST,$fn = 10);
      if (j < len(levels)-1)
        for (k = [0:2]) pipe(rail(run,levels,j,k/3),rail(run,levels,j,(k+1)/3));
      if (j > 0 && j < len(levels)-1) {
        // Sleeves at the uprights, with traces of oxide on the upper run.
        a = rail(run,levels,j-1,0.958);
        b = rail(run,levels,j,0.042);
        pipe(a,b,0.048);
        if (angle > -45 && (j == 22 || j == 24))
          pipe(a,a*0.85+b*0.15,0.049,"rail");
      }
    }
  }
}
stairs([-16.28, 24.63,0],-56.533,1.968,
  [-8.35, -7.51, -7.19, -6.76, -6.28, -5.93, -5.44, -4.92, -4.32, -3.73, -3.24, -2.38, -1.75, -0.98, -0.46, -0.0]);
stairs([0.0, 0.0,0],-39.159,1.950,
  [-0.0, 0.1, 0.11, 0.48, 1.08, 1.55, 2.04, 2.57, 3.1, 3.7, 4.62, 5.19, 5.78, 6.56, 7.57, 9.02, 9.67, 10.17, 11.23, 12.45, 14.24, 15.56, 17.48, 19.0, 20.58, 22.02, 23.34]);

// Connect the two offset runs across the turn in the path.
pipe([0.559,0.371,1.13],[0.423,0.519,1.13]);
// At 44 to 49 m from the bend the 2024 flight sees granite about
// 3 m above the treads to the right on the descent (commons-128795411).
// Heights are relative to the bend. The breaks between rocks are estimates.
rotate(-39.159) {
  material("pale-granite") hull() {
    for (r = [[44.45,1.96,21.37],[45.38,2.02,22.68],[46.72,2.12,23.69],[48.21,2.37,24.32]])
      translate([r[0],r[1],r[2]-3.7]) rough_stone([1.86,2.52,3.7],floor(10*r[0]),taper = 0.12,slope = -0.25,sunk = 1.7);
  }
  material("pale-granite") {
    translate([43.12,2.41,15.9]) rough_stone([2.54,2.85,3.27],46,taper = 0.29,slope = -0.9);
    translate([47.36,3.82,17.85]) rough_stone([3.02,3.49,4.93],87,taper = 0.14,slope = -0.35);
  }
}

// Low stones along the path to the quarters in commons-126673232. The
// line is from way 34167680 and the ground grid, the spacing is approximate.
material("granite") for (p = [
  [-55.8, 65.91, -21.86],
  [-54.06, 64.72, -21.79],
  [-52.32, 63.52, -21.76],
  [-50.58, 62.32, -21.76],
  [-48.84, 61.13, -21.71],
  [-47.1, 59.93, -21.66],
  [-45.36, 58.74, -21.62],
  [-43.62, 57.54, -21.56],
  [-41.88, 56.34, -21.43],
  [-40.14, 55.15, -21.19],
  [-38.41, 53.95, -20.82],
  [-36.67, 52.76, -20.45],
  [-34.93, 51.56, -20.18],
  [-33.19, 50.36, -19.43],
  [-31.45, 49.17, -18.74],
  [-29.71, 47.97, -18.42],
  [-27.97, 46.78, -18.13],
  [-26.23, 45.58, -18.04],
  [-24.49, 44.38, -17.81],
  [-22.75, 43.19, -17.3],
  [-21.01, 41.99, -17.25],
  [-19.27, 40.8, -16.82]
]) translate(p) rotate(56) translate([0,0,-0.12]) cube([0.27,0.32,0.94],center = true);
