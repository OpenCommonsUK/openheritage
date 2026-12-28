"""Draws a whole place, or one building of it, as a single mesh."""

import numpy as np

from . import shapes, survey_shapes
from .geo import compass, to_grid
from .gltf import read_glb
from .mesh import Mesh


class Scene:
    def __init__(self, place):
        self.place = place
        self.materials = list(place.library.materials)
        self.origin = place.settings["origin"]
        self.mesh = Mesh(self.origin, self.materials)
        self.info = {}  # how each model was made, shown on the map
        self.names = {osm: b.id for b in place.buildings if b.on_top for osm in b.osm}  # surveyed shapes with a file of details

    def everything(self):
        for osm in self.place.surveyed:
            self.surveyed(osm)
        for building in self.place.buildings:
            self.building(building)
        self.barriers()
        self.furniture()
        return self

    def surveyed(self, osm):
        features = self.place.surveyed[osm]
        x, y, turn, parts = survey_shapes.building(features)
        name = self.names.get(osm, osm)
        self.mesh.feature(name)
        self.mesh.frame(x, y, 0, turn)
        self.mesh.door = any(f["properties"].get("door") == "yes" for f in features)
        shapes.draw_joined(self.mesh, parts, self.place.library.parts)
        self.mesh.door = False
        blocks = [f["properties"] for f in features if f["properties"]["building:part"] == "yes"]
        self.info[name] = {
            "how": "laser",
            "parts": [
                {
                    "eave": round(t["height"] - t.get("roof:height", 0), 1),
                    "ridge": round(t["height"], 1),
                    "assumed": t.get("source:height") == "assumed",
                }
                for t in blocks
            ],
        }

    def building(self, building):
        mesh, model = self.mesh, building.model
        mesh.feature(f"{building.id}/details" if building.on_top else building.id)
        mesh.frame(*to_grid(building.anchor), building.tags["ele"], model.get("turn", 0))
        if "file" in model:
            for face in read_glb(building.path.parent / model["file"], self.place.library.materials):
                mesh.face(*face)
        for section in model.get("sections", []):
            for copy in section.get("copies", [section]):
                with mesh.shifted(copy.get("at", (0, 0, 0)), copy.get("turn", 0)):
                    shapes.draw(mesh, section["parts"], self.place.library.parts)
        self.info[building.id] = {**self.info.get(building.id, {}), "how": "hand", "name": building.tags["name"]}
        self.info[building.id] |= {"note": building.tags["how"], **building.ids}

    def barriers(self):
        """Runs that share an OpenStreetMap id, or a name, become one feature."""
        runs = {}
        for feature in self.place.barriers:
            tags = feature["properties"]
            name = tags.get("osm") or tags["name"].lower().replace(" ", "-")
            runs.setdefault(name, []).append(feature)
        for name, found in runs.items():
            self.mesh.feature(name)
            if called := found[0]["properties"].get("name"):
                self.info[name] = {"name": called}
            self.mesh.frame(*self.origin, 0, 0)
            shapes.draw(self.mesh, [survey_shapes.barrier(f, self.origin) for f in found], {})

    def furniture(self):
        for feature in self.place.furniture:
            tags = feature["properties"]
            self.mesh.feature(tags["osm"])
            front = compass(tags["direction"])  # a part's front faces -y
            self.mesh.frame(*to_grid(feature["geometry"]["coordinates"]), tags["ele"], front + 90)
            shapes.draw(self.mesh, self.place.library.parts[survey_shapes.furniture_part(tags)], self.place.library.parts)

    def triangles(self, name):
        """How many triangles one feature takes."""
        _, _, _, features = self.mesh.arrays()
        return int(np.isin(features, [i for i, k in enumerate(self.mesh.ids) if k == name]).sum())
