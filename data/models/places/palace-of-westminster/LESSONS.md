# Lessons for this place

- **The statues in Parliament Square were made by a program, not in OpenSCAD.** Each figure is a solid built from simple volumes, and then turned into a surface on a fine grid. Cloth thinner than the grid came out full of holes, so keep robes and coat tails at least twice as thick as it.
- **The fine laser survey is from 2012**, before the Weston Tower was built in 2018. `compare` fails the tower for that reason.
- **The survey sees through the glass roof over Portcullis House's courtyard**, so `compare` says that the middle is too high.
- **The Elizabeth Tower is just under the limit of 100,000 triangles.** To add a detail, take another away. Overlap pieces of different materials: a small gap between them adds the faces that they would otherwise hide.
