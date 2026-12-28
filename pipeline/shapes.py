"""Draws the shapes that survey_shapes.py makes from a laser survey. Buildings drawn by hand are in OpenSCAD instead."""


class Problem(ValueError):
    """Something a contributor can fix, in words they can act on."""


def blocks(parts):
    """Ground plan and wall height of each block of a joined building, for `Mesh.hidden`."""
    found = []
    for p in parts:
        if p["shape"] in ("house", "shed", "box"):
            z = p["z"][1] if p["shape"] == "house" else min(p["z"][1:]) if p["shape"] == "shed" else p["to"][2]
            found.append((*p["from"][:2], *p["to"][:2], z))
    return found


def draw_joined(mesh, parts):
    """Draw blocks that touch each other, leaving out the walls hidden between them."""
    mesh.blocks, mesh.block = blocks(parts), -1
    mesh.building = mesh.turn.copy(), mesh.offset.copy()
    for part in parts:
        if part["shape"] in ("house", "shed", "box"):
            mesh.block += 1
        draw(mesh, part)
    mesh.blocks = None


def draw(mesh, p):
    """Draw one shape in the mesh's current frame."""
    shape = p["shape"]
    windows = p.get("windows")
    if shape == "box":
        (x0, y0, z0), (x1, y1, z1) = p["from"], p["to"]
        mesh.box(x0, y0, x1, y1, z0, z1, p["material"], p["top"], windows)
    elif shape == "prism":
        mesh.prism(p["outline"], *p["z"], p["material"], p["top"], windows)
    elif shape == "house":
        mesh.house(*p["from"], *p["to"], *p["z"], p["walls"], p["roof"], windows, p["ridge"], hip=p.get("hip", 0))
    elif shape == "shed":
        mesh.shed(*p["from"], *p["to"], *p["z"], p["walls"], p["roof"], windows, p["slope"])
    elif shape == "chimney":
        mesh.chimney(*p["at"], *p["z"])
    elif shape == "hedge":
        mesh.hedge(p["pieces"])
    elif shape == "boundary":
        coping = {k: p[k] for k in ("coping", "coping_height") if k in p}
        mesh.boundary(p["pieces"], p["thickness"], p["material"], footing=p["footing"], **coping)
