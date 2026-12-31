use <openheritage-1.scad>

// OpenStreetMap pole positions relative to the eighth pole. Heights follow the model ground.
// Estimate from the poles by the courtyard in commons-105788866. Wires thickened for visibility.
poles = [
  [157.45, 357.08, 70.6],
  [112.13, 328.09, 64.65],
  [70.24, 263.46, 19.47],
  [33.23, 204.59, 5.05],
  [24.47, 151.94, -1.98],
  [17.09, 111.48, -8.61],
  [6.86, 48.96, -10.16],
  [0.0, 0.0, 0.0],
  [-7.96, -76.22, 6.43],
  [-13.91, -142.27, 17.34],
  [-57.92, -170.3, 8.91],
  [-122.54, -213.34, -8.3],
  [-185.44, -254.88, -11.33],
  [-248.97, -296.06, -6.83],
  [-299.51, -327.33, -15.0],
  [-347.11, -358.18, -9.89]
];
top = 8.5;
last = len(poles)-1;
function side(i) = let(d=poles[min(last,i+1)]-poles[max(0,i-1)]) [-d.y,d.x,0]/norm([d.x,d.y]);
function tip(i,s) = poles[i]+[0,0,top]+s*0.68*side(i);
function line(i,s,t) = let(a=tip(i,s), b=tip(i+1,s))
  a+t*(b-a)-[0,0,4*t*(1-t)*min(1.25,norm(b-a)*0.015)];
for (i=[0:last]) {
  material("dark-timber") translate(poles[i]-[0,0,1]) cylinder(h=top+0.93,r1=0.16,r2=0.105,$fn=10);
  material("iron") translate([0,0,-0.23]) bar(tip(i,-1.23),tip(i,1.23),0.115);
  for (s=[-1,1]) {
    material("grey-paint") translate(tip(i,s)-[0,0,0.22]) cylinder(h=0.24,r=0.09,$fn=8);
    if (i<last) material("black-iron") for (j=[0:9]) bar(line(i,s,j/10),line(i,s,(j+1)/10),0.054);
  }
}
translate(poles[last]) {
  material("iron") bar([0,0,5.75],[0.68,0,5.75],0.13);
  material("grey-paint") translate([0.42,0,5.8]) cylinder(r=0.33,h=0.85,$fn=12);
}
