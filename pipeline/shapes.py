"""How each shape in schemas/model.schema.json is drawn. The schema says what every field means."""

import numpy as np

from .mesh import arch


class Problem(ValueError):
    """Something a contributor can fix, in words they can act on."""


def draw(mesh, parts, shared):
    """Draw a list of parts in the mesh's current frame. `shared` maps a shared part's name to its parts."""
    for part in parts:
        for offset in part.get("places", [None]):
            if offset is None:
                _draw(mesh, part, shared)
            else:
                with mesh.shifted(offset):
                    _draw(mesh, part, shared)


def blocks(parts):
    """Ground plan and wall height of each block of a joined building, for `Mesh.hidden`."""
    found = []
    for p in parts:
        if p["shape"] in ("house", "shed", "box"):
            z = p["z"][1] if p["shape"] == "house" else min(p["z"][1:]) if p["shape"] == "shed" else p["to"][2]
            found.append((*p["from"][:2], *p["to"][:2], z))
    return found


def draw_joined(mesh, parts, shared):
    """Draw blocks that touch each other, leaving out the walls hidden between them."""
    mesh.blocks, mesh.block = blocks(parts), -1
    mesh.building = mesh.turn.copy(), mesh.offset.copy()
    for part in parts:
        if part["shape"] in ("house", "shed", "box"):
            mesh.block += 1
        draw(mesh, [part], shared)
    mesh.blocks = None


def _opening(o):
    o = dict(o)
    if "arch" in o:
        a = o.pop("arch")
        o["outline"] = arch(a["centre"], a["width"], a["sill"], a["spring"], a["kind"], a.get("steps", 8))
    return o


def _draw(mesh, p, shared):
    shape = p["shape"]
    storeys = {k: p[k] for k in ("windows", "bay", "storey") if k in p}
    turn = np.radians(p.get("turn", 0.0))
    if shape == "box":
        (x0, y0, z0), (x1, y1, z1) = p["from"], p["to"]
        mesh.box(x0, y0, x1, y1, z0, z1, p["material"], p.get("top"), **storeys)
    elif shape == "prism":
        mesh.prism(p["outline"], *p["z"], p["material"], p.get("top", p["material"]), **storeys)
    elif shape == "house":
        extra = {k: p[k] for k in ("overhang", "hip") if k in p}
        mesh.house(*p["from"], *p["to"], *p["z"], p["walls"], p["roof"], along=p.get("ridge", "x"), **extra, **storeys)
    elif shape == "shed":
        mesh.shed(*p["from"], *p["to"], *p["z"], p["walls"], p["roof"], p.get("windows"), p.get("slope", "x"))
    elif shape == "wall":
        if "outline" in p or "openings" in p or "stand_off" in p:
            openings = [_opening(o) for o in p.get("openings", [])]
            mesh.panel(p["from"], p["to"], p.get("outline") or p["z"], p["material"], openings, p.get("stand_off", 0.0))
        else:
            mesh.wall(p["from"], p["to"], *p["z"], p["material"], **storeys)
    elif shape == "gable-end":
        mesh.gable_end(p["from"], p["to"], p["outline"], p["material"])
    elif shape == "cone":
        mesh.cone(*p["at"], *p["radius"], *p["z"], p["sides"], p["material"], turn, p.get("cap"))
    elif shape == "turned":
        mesh.turned(*p["at"], p["profile"], p["sides"], p["material"], turn, p.get("cap"))
    elif shape == "dome":
        x, y, z = p["at"]
        mesh.dome(x, y, p["radius"], z, p["height"], p["sides"], p["material"], p.get("rings", 5))
    elif shape == "chimney":
        half = [v / 2 for v in p.get("size", (0.9, 0.7))]
        mesh.chimney(*p["at"], *p["z"], *half, p.get("material", "brick"), int(p.get("pots", 2)))
    elif shape == "band":
        mesh.band(p["from"], p["to"], *p["z"], p["proud"], p["material"])
    elif shape == "buttress":
        mesh.buttress(*p["at"], p["facing"], p["height"], p["width"] / 2, p["depth"], p["material"])
    elif shape == "pinnacle":
        mesh.pinnacle(*p["at"], p["width"] / 2, p["height"], p["material"])
    elif shape == "bar":
        mesh.bar(p["from"], p["to"], p["width"] / 2, p["material"])
    elif shape == "moulding":
        mesh.moulding(p["from"], p["to"], p["centre"], p["spring"], p["inner"], p["outer"], p["proud"], p["material"])
    elif shape == "hedge":
        mesh.hedge(p["pieces"], p.get("material", "hedge"))
    elif shape == "boundary":
        extra = {k: p[k] for k in ("coping", "coping_height", "footing") if k in p}
        mesh.boundary(p["pieces"], p["thickness"], p["material"], **extra)
    elif shape == "mesh":
        for i, face in enumerate(p["faces"]):
            mesh.face([p["points"][k] for k in face], p["material"], p["uv"][i] if "uv" in p else None)
    elif shape == "shared":
        with mesh.shifted(p["at"], p.get("turn", 0.0), p.get("scale", 1.0)):
            draw(mesh, shared[p["part"]], shared)
