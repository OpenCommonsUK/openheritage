"""Clocks whose hands the map turns: how their hands are drawn, and how the map sets them."""

import json
import os
import re
import subprocess

import numpy as np
import pytest

from pipeline import scad
from pipeline.build import write_map_model
from pipeline.gltf import write_glb
from pipeline.place import PLACES, ROOT, Library, Place
from pipeline.scene import Scene
from pipeline.shapes import Problem

HEAD = 'use <openheritage-1.scad>\nmaterial("stone") box([-3, 0, 0], [3, 6, 9]);\n'
HANDS = '{ material("gold-paint") clock_hand(0.5); material("black-iron") clock_hand(0.9, out = 0.05); }'
CLOCK = f"clock_hands([3, 0]) {HANDS}"
TOWER = f"translate([0, 3, 0]) for (a = [0 : 90 : 270]) rotate(a) translate([0, -3, 7]) {CLOCK}"


def draw(folder, text, **options):
    path = folder / "tower.scad"
    path.write_text(HEAD + text)
    return scad.draw(path, Library(), **options)


def reach(shapes, middle):
    """The corner of a hand that is furthest from the middle of its dial, which is at its tip."""
    corners = shapes.points.reshape(-1, 3) - middle
    return corners[np.linalg.norm(corners, axis=1).argmax()]


def test_hands_are_drawn_by_themselves(tmp_path):
    shapes = draw(tmp_path, TOWER)
    assert set(shapes.materials) == {"stone"}
    assert len(shapes.clocks) == 4
    for clock in shapes.clocks:
        assert clock.time == (3, 0)
        assert set(clock.hands["hour"].materials) == {"gold-paint"} and set(clock.hands["minute"].materials) == {"black-iron"}
        hour, minute = (reach(clock.hands[hand], clock.middle) for hand in ("hour", "minute"))
        assert hour @ clock.across == pytest.approx(0.5) and minute[2] == pytest.approx(0.9)  # three o'clock


def test_a_clock_can_be_left_as_it_was_drawn(tmp_path):
    whole = draw(tmp_path, TOWER, clocks=False)
    assert whole.materials.count("gold-paint") == 4 * 12 and not whole.clocks


def test_clocks_only_come_with_their_part(tmp_path):
    text = f'part("tower") translate([0, 0, 7]) {CLOCK}\npart("shed") material("brick") box([9, 0, 0], [12, 3, 3]);'
    (tmp_path / "x").mkdir()
    path = tmp_path / "x/tower.scad"
    path.write_text("use <openheritage-1.scad>\n" + text + '\npart("tower") material("stone") box([-3, 0, 0], [3, 6, 9]);')
    for part, count in (("tower", 1), ("shed", 0)):
        assert len(scad.draw(path, Library(), ["tower", "shed"], [part]).clocks) == count


@pytest.mark.parametrize(
    "text, words",
    [
        ('clock_hands() material("stone") clock_hand(1);', "needs two things in it"),
        (f'material("stone") {CLOCK}', "clock_hands() is inside material()"),
        (f"clock_hands([25, 0]) {HANDS}", "the time is [hour, minute]"),
        (f"rotate([90, 0, 0]) {CLOCK}", "isn't upright"),
        (f"mirror([1, 0, 0]) {CLOCK}", "back to front"),
        (f"{CLOCK} translate([3, 0, 0]) clock_hands([4, 0]) {HANDS}", "show different times"),
    ],
)
def test_mistakes_are_explained(tmp_path, text, words):
    with pytest.raises(Problem, match=re.escape(words)):
        draw(tmp_path, text)


@pytest.fixture(scope="module")
def built(tmp_path_factory):
    """A tower with four clocks, turned on its ground: its files for the map and its download."""
    folder = tmp_path_factory.mktemp("clocks")
    scene = Scene(Place(PLACES / "clumber-park"))
    mesh = scene.mesh
    mesh.turn = np.array([[0.8, -0.6, 0], [0.6, 0.8, 0], [0, 0, 1]])
    mesh.offset = np.array([40.0, 70.0, 12.0])
    mesh.feature("tower")
    shapes = draw(folder, TOWER)
    for face in shapes.faces(scene.place.library):
        mesh.face(*face)
    for number, clock in enumerate(shapes.clocks, 1):
        scene._clock("tower", number, clock)
    write_map_model(folder, scene)
    write_glb(folder / "tower.glb", scene, mesh.ids)
    return folder


def test_each_hand_of_the_download_can_be_turned(built):
    data = (built / "tower.glb").read_bytes()
    nodes = {n["name"]: n for n in json.loads(data[20 : 20 + int.from_bytes(data[12:16], "little")])["nodes"] if "name" in n}
    assert len(nodes) == 9
    clocks = json.loads((built / "map-model.json").read_text())["clocks"]
    for clock in clocks:
        x, y, z = clock["at"]
        for hand in ("hour", "minute"):
            node = nodes[clock[hand]]
            assert node["translation"] == pytest.approx([x, z, -y], abs=0.006)
            about = node["extras"]["clock"]
            assert about["hand"] == hand and about["shows"] == "03:00"
            # Up, turned a quarter of a circle clockwise about the axis that comes out of the dial, is three o'clock
            assert np.cross(about["axis"], [0, -1, 0]) == pytest.approx([clock["three"][0], 0, -clock["three"][1]])


# Sets each clock to three times, one after the other, and says which way each hand then points
SETS = """
import { readFileSync } from 'node:fs';
const [, js, folder] = process.argv;
const { setFrame } = await import(`${js}/flat.js`);
const { mesh } = await import(`${js}/mesh.js`);
const { clocksOf } = await import(`${js}/clocks.js`);
setFrame({ fu: [1, 0, 0, 0, 0], fv: [0, 1, 0, 0, 0] });
const J = JSON.parse(readFileSync(`${folder}/map-model.json`, 'utf8'));
const file = new Uint8Array(readFileSync(`${folder}/map-model.bin`)).buffer;
const { pos, feature } = mesh(J, file, J.mats.map(() => [1, 1]));
const position = { array: pos, addUpdateRange() {} };
const clocks = clocksOf(J, position, feature, []);
const still = () => [...pos].filter((_, i) => J.ids[feature[Math.floor(i / 3)]] === 'tower');
const before = JSON.stringify(still());
const tip = ({ at, three }, id) => {
  const f = J.ids.indexOf(id);
  let far = [0, 0, 0];
  feature.forEach((g, i) => {
    const d = [0, 1, 2].map((k) => pos[i * 3 + k] - at[k]);
    if (g === f && Math.hypot(d[0] * three[0] + d[1] * three[1], d[2]) > far[2])
      far = [d[0] * three[0] + d[1] * three[1], d[2], Math.hypot(d[0] * three[0] + d[1] * three[1], d[2])];
  });
  return far;
};
const found = [[9, 0], [18, 30], [3, 0]].map((time) => {
  clocks.forEach((clock) => clock(time));
  return J.clocks.map((clock) => [tip(clock, clock.hour), tip(clock, clock.minute)]);
});
console.log(JSON.stringify({ found, still: JSON.stringify(still()) === before }));
"""


def test_the_map_turns_the_hands_and_nothing_else(built):
    said = node(SETS, built)
    assert said["still"]
    for (hour, minute), dials in zip(((270, 0), (195, 180), (90, 0)), said["found"], strict=True):
        assert len(dials) == 4
        for dial in dials:
            for (x, z, long), degrees, length in zip(dial, (hour, minute), (0.5, 0.9), strict=True):
                assert long == pytest.approx(length, abs=0.02)
                # The furthest corner is at one side of the tip, a few degrees from its middle
                away = (np.degrees(np.arctan2(x, z)) - degrees + 180) % 360 - 180
                assert abs(away) < 4.5


def node(code, *given, zone="UTC"):
    command = ["node", "--input-type=module", "-e", code, (ROOT / "site/public/js").as_uri(), *map(str, given)]
    run = subprocess.run(command, capture_output=True, text=True, timeout=60, check=False, env={**os.environ, "TZ": zone})
    assert run.returncode == 0, run.stderr
    return json.loads(run.stdout)


@pytest.mark.parametrize("zone", ["Europe/London", "America/New_York", "Asia/Kolkata"])
def test_clocks_show_the_time_where_they_stand(zone):
    """Not where the visitor is, and an hour on from Greenwich in summer."""
    dates = {"2027-01-01T00:00:00Z": [0, 0], "2027-07-01T07:35:59Z": [8, 35], "2027-12-25T15:04:00Z": [15, 4]}
    code = "const { timeAt } = await import(`${process.argv[1]}/clocks.js`);"
    code += f"console.log(JSON.stringify({json.dumps(list(dates))}.map((d) => timeAt(new Date(d)))))"
    assert node(code, zone=zone) == list(dates.values())
