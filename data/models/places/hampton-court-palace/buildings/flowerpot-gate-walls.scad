use <openheritage-1.scad>

// The brick walls on both sides of the Flowerpot Gate at Hampton Court Palace.
//
// Metres. x runs along the gate from west to east and y runs north, to the road. Zero is the middle of the gate. Measured from the
// laser survey of 2017, with the brick and the coping from a photograph.

// The brick wall on both sides
material("old-brick") for (run = [[[-8.9, 0.35], [-3.4, 0]], [[3.4, 0.3], [18, 1.2], [36, 2.6]]]) for (i = [0 : len(run) - 2]) stand(run[i], run[i + 1])
  box([0, -0.2, -0.6], [norm(run[i + 1] - run[i]) + 0.05, 0.2, 2.95]);
material("ashlar") for (run = [[[-8.9, 0.35], [-3.4, 0]], [[3.4, 0.3], [18, 1.2], [36, 2.6]]]) for (i = [0 : len(run) - 2]) stand(run[i], run[i + 1])
  box([0, -0.26, 2.93], [norm(run[i + 1] - run[i]) + 0.05, 0.26, 3.05]);
