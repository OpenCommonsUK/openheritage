use <openheritage-1.scad>

// The outer walls run about 30 m along the slope. The laser survey
// gives two parallel ranges with a cross wall and gaps in the west side.
// Gable peaks and broken window heads are estimates from commons-117846718.
ROCK = "granite-rubble";
BASE = -2;
module stretch(a,b,profile) material(ROCK) ruined_wall(a,b,0.62,profile,base = BASE) children();
module gap(x,z = -0.21,w = 1.04) translate([x-w/2,z]) square([w,2.09-z]);
stretch([-7.2,-14.4],[-7.2,14.7],[[0,1.4],[1,2.15],[2,2.31],[3.7,2.16],[4.1,1.68],[6,2.03],[7.2,2.37],
  [9,2.32],[10,1.67],[10.7,1.25],[11.7,2.24],[12.23,2.2],[12.67,2.27],[12.68,2.43],[12.95,2.48],
  [13.06,2.58],[13.26,2.62],[13.28,2.26],[13.44,2.24],[13.46,-0.45],[15.36,-0.45],
  [15.38,2.21],[16.05,2.32],[16.24,2.21],[17.3,2.31],[18,2.25],[20,1.45],[22,1.81],[24,2.1],[26.2,2.47],
  [27,2.21],[29.1,1.46]]) {
  for (x = [3.3,10.1,24.8]) gap(x,-0.45);
  for (x = [6.14,20.2,27]) gap(x,0.81,0.82);
}
// Looking east through the west doorway in commons-117846688, the sea
// shows through a doorway flanked by two low sills. In the 2024 points the
// floor continues between the piers at y = -0.50 and y = 0.75.
stretch([6.9,-14.4],[6.9,14.7],[[0,1.65],[3,1.92],[5,1.66],[8,1.88],[9,1.05],[10.1,1.66],
  [10.47,2.16],[10.88,2.17],[10.93,2.32],[11.53,2.29],[12.32,2.29],[12.79,2.25],[12.81,2.09],
  [13.18,2.03],[13.2,1.92],[13.57,1.89],[13.86,1.71],[15,1.71],[15.25,1.8],[15.28,1.95],
  [15.49,1.95],[15.5,2.11],[15.92,2.18],[15.96,2.33],[16.27,2.36],[16.32,2.22],
  [17.97,2.24],[18.38,2.42],[18.76,2.33],[20,1.85],[23,1.56],[26,1.81],[29.1,1.72]]) {
  for (x = [2.8,7,22.2,26.7]) gap(x,-0.66,1.1);
  translate([13.86,-0.87]) square([1.16,3.64]);
  for (x = [11.22,16.48]) translate([x,0.12]) square([1.06,2.73]);
}
// End walls centred at -14.5 and +14.5. The 2024 points give peaks
// near x = 0.5, a notch in the north end and a second lower peak to the south.
for (y = [-14.98,14.02]) {
  crest = [[0,2.19],[0.39,2.64],[2.26,2.59],[2.89,2.38],[3.32,2.45],[3.55,2.64],[5.73,2.62],
    [6.41,2.96],[6.46,3.26],[7.16,3.39],[7.19,3.66],[7.59,3.71],[8.13,4.21],[8.47,4.08],[9.81,3.11]];
  broken = [[10.17,3.03],[10.22,2.54],[10.81,1.94],[11,0.93],[11.44,0.74],[12.59,0.76],[13.23,1.54],
    [13.38,2.86],[13.91,2.92],[14.6,1.97]];
  lower = [[10.21,2.98],[10.35,2.76],[11,2.61],[11.28,2.94],[12.45,3.58],[12.89,3.39],[13.02,2.53],
    [13.79,2.79],[14.6,2.62]];
  material(ROCK) ruined_wall([-7.7,y],[6.9,y],0.96,concat(crest,y < 0 ? lower : broken),base = BASE) {
    if (y < 0) {
      // The high narrow opening at the seaward corner has its lintel.
      translate([12.83,-0.22]) square([1.12,2.52]);
    } else {
      gap(3.75,0.64,0.9);
      gap(10.76,0.29,0.82);
    }
  }
}
stretch([-1.1,3.24],[-1.1,14.77],[[0,0.86],[1,2.38],[1.28,3.15],[1.72,3.27],[2.05,2.41],[4,2.29],[5,1.61],[8,2.03],[10,2.24],[11.53,2.97]]) gap(5.24);
stretch([-1.3,-14.54],[-1.3,-3.3],[[0,2.09],[1,1.56],[2,0.51],[4,0.33],[6,1.29],[7.8,1.72],[8.8,2.35],[10,2.5],[11.24,1.08]]);
for (y = [-4.5,4.72]) stretch([-7.36,y],[6.33,y],[[0,1.72],[2,1.2],[3,0.56],[5,1.24],[7,2.28],
  [7.53,1.38],[9,0.81],[12,0.97],[13.69,1.63]]) gap(4);

// In the open rooms the ground falls away towards the east. The grass and
// broken stones follow the photographs. Individual fallen stones are estimates.
function turf(x) = -0.014-0.038*x-0.009*max(0,x)*x;
material("rough-turf") for (i = [-7:6]) hull() {
  for (x = [i,i+1]) translate([x,0,turf(x)-0.57]) cube([0.035,28.8,1.16],center = true);
}
for (i = [0:134]) {
  x = 6.34*sin(i*117.37+18);
  y = 13.31*cos(i*71.64+62);
  length = 0.56+0.24*cos(i*17);
  if (x > -3 || abs(y) > 1.7)
  material(i%3 == 1 ? "lichened-stone" : "pale-granite")
    translate([x,y,turf(x)-0.035]) rotate(37*i) rough_stone([length,0.4+0.12*sin(16*i),0.14+0.09*cos(i*43)],i+719,sunk = 0.14);
}
for (s = [-1,1], i = [0:53]) material(i%2 == 0 ? ROCK : "lichened-stone") {
  y = i*0.51-13.62+0.16*cos(127*i);
  if (abs(y) > 1.67)
    translate([s*(6.43+0.27*sin(i*61)),y,turf(s*6.62)]) rough_stone([0.86,0.66,0.17+0.08*cos(121*i)],i+245,sunk = 0.13);
}

// The photograph through the west doorway shows scattered rubble across
// the floor near the opposite openings. The line of the threshold stays open.
for (i = [0:103]) {
  x = 1.83+3.92*sin(i*81.19+23*sin(i*47));
  y = 3.48*cos(i*134.73);
  material(i%4 ? "lichened-stone" : "pale-granite")
    translate([x,y,turf(x)-0.03]) rotate(137*i) rough_stone([0.5+0.2*sin(i*72.3),0.39,0.17+0.09*cos(i*29)],i+917,sunk = 0.12);
}

// Splayed jambs and a long granite lintel in commons-117846718.
material("speckled-granite") {
  box([4.86,-15.07,2.24],[6.54,-14.01,2.49]);
  box([5.08,-15.06,-0.36],[6.31,-14.01,-0.11]);
  for (j = [0:5], x = [5.04,6.34]) {
    a = (j%2)*0.056;
    translate([x,-14.91,0.066+j*0.397]) cube([0.24+a,0.32,0.38],center = true);
  }
}
// Broken cap stones interrupt the silhouette of the long western wall.
for (pt = [[2,2.32],[6.89,2.34],[8.21,2.35],[16.44,2.47],[22.23,1.89],[26.44,2.45]])
  material("granite-rubble") translate([-7.46,-14.4+pt[0],pt[1]-0.12])
    rough_stone([0.74,0.84,0.25],floor(pt[0]*89),sunk = 0.15);

// Large granite blocks laid across the jambs. Keep the irregular edges
// of the opening clear of the doorway, particularly at the threshold.
for (side = [-1,1], i = [0:9]) {
  t = i*83+side*24;
  width = 0.45+0.11*sin(t);
  x = -7.54+0.047*cos(t);
  y = side*(0.96+width/2)+0.03*cos(t);
  material(i%3 == 1 ? "lichened-stone" : "pale-granite")
    translate([x,y,0.08+i*0.213]) rotate(5*sin(t))
      rough_stone([0.77,width,0.217],i+side*11+40,taper = 0.08,slope = 0.038*sin(t),sunk = 0.032);
}
for (p = [[11.22,0.12],[16.48,0.12]]) {
  material("granite-courses") translate([6.58,p[0]-13.87,p[1]-0.072])
    cube([0.74,1.21,0.17],center = true);
}
// Fractured top of the nearer wall to the right of the opening.
for (r = [[-1.98,2.17,0.43],[-1.57,2.25,0.38],[-1.24,2.24,0.32],[-1.35,2.44,0.31]])
  material("pale-granite") translate([-7.55,r[0],r[1]])
    rough_stone([0.73,r[2],0.2],round(100*r[2]),taper = 0.09,slope = 0.034,sunk = 0.07);
