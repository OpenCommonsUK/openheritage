# Show a scan that somebody else made

Some buildings have been scanned already, from photographs or by laser, by people who share the scan with an open licence. The map can show such a scan as it is, which is quicker than drawing the building again and shows every stone.

## See whether you can use it

- **The licence** has to be CC0, CC BY 4.0, CC BY-SA 4.0 or the Open Government Licence. Anything with "NC" or "ND" can't be used.
- **The maker** has to say that the photographs were their own. Many models of famous buildings are captures of Google Earth, or made from somebody else's video. If it doesn't say where it came from, leave it.
- **It needs a real size and place.** Compare it with the laser survey and the outlines on OpenStreetMap. If its ground is within about 20 cm of the survey's, it is right.
- **Look for people** in it, and leave them out.

## Cut it up

A scan is usually one big skin over the ground and everything on it. The map wants them apart:

1. **One `.glb` for each building**, in metres from its zero point, with one JPEG or PNG inside it wrapped round it. Leave out the ground. Carry the walls on for about 70 cm below the ground, so that no gap shows. Between 5,000 and 30,000 triangles is enough for a ruin seen from a drone, and the picture needn't be sharper than the scan's own.
2. **`ground.webp`**, a picture of the ground from straight above on the national grid, see-through where there is none. 10 cm to a pixel is plenty. Stop at a fence or a path if you can, because the edge of a scan shows. The shape of the ground still comes from the laser survey.

Python's `fast-simplification` makes a mesh smaller and `xatlas` lays its new picture out flat. Then take the colour of each pixel from the nearest point of the scan.

## Say whose it is

A scan keeps its own licence, so it stays apart from our data. In `datapackage.json`, give it a source with a `title`, `path`, `license` and `credit`, and say in the credit that it was cut up and made smaller. Then name that source in each building file:

```json
"model": {"file": "round-tower.glb", "scan": "devenish-scan"}
```

And in `place.json`, if there is a picture of the ground:

```json
"ground_photo": {"box": [622225, 846835, 622455, 847010], "source": "devenish-scan"}
```

The scans are published in a file of their own, `scans.glb`, with the credit on each one. The outline of the building in our data is the one from OpenStreetMap, and not the scan's.

## The light

The sunlight and the shadows of one day are in the pictures already, so the map adds none to a scan or to `ground.webp`. Set `sun` in `place.json` to where it stood that day, which the shadow of a tower tells you, so that the trees and other buildings match.
