"""The commands. Run `python3 -m pipeline` to see them."""

import argparse
import os
import sys
from pathlib import Path

from .place import PLACES, ROOT, Place, places

HELP = """commands:
  basic     make a place with everything that needs no drawing: its area, ground, trees and ordinary buildings
  start     begin a new building or a new place
  check     find mistakes and say how to fix them
  tidy      put files in the house style and rewrite the pages made from them
  upgrade   bring old files up to date after a format has changed
  preview   make a 3D page and a picture of a building
  build     build a place's downloads into build/
  compare   compare a place's drawn buildings with the laser survey, from above
  survey    print the laser survey over a building, in the axes of its shape, and say if the shape is in the wrong place
  water     begin a moat or a pond that isn't on OpenStreetMap, from where the laser survey is flat and low
  review    make a page that helps somebody review a change: survey, pictures beside photographs, and guesses
  beside    set what people come to see beside its photographs, as it is on the map
  views     take pictures of a building on the map from its four sides
  stood     work out where a photographer stood, from points in the photograph that you know
  cover     take the picture of a place that the front page shows, from the map
  screenshots  take the pictures that a pull request shows: the whole place, and each building
  photos    choose photographs of a place, ours first and then from Wikimedia Commons, and list them in its photos.csv
  areas     measure places in the list: the main building on OpenStreetMap, and the official boundary
  list-photos  leave the photographs of places with no model yet, which data/photos.csv lists, for publishing
  list-videos  leave the videos of places with no model yet, which data/videos.csv lists, for publishing, without sound
  for-agents   send photographs for whoever draws a place, or list those that a commit has the credits of
  landscape make a place's ground, trees and photographs into build/, from laser surveys and satellite pictures
  nation    paint the picture of the whole country that is under every place on the map
  map       show a place on the map, on this computer
  publish   send finished places to the public map. GitHub does this after each merge
  waiting   say which places are out of date on the public map
  making    label the issues about making a place, and close those with no news
  changed   say what a place is made from, or which places are different since a git revision
"""


def main():
    if len(sys.argv) == 1:
        sys.argv.append("--help")
    parser = argparse.ArgumentParser(
        prog="python3 -m pipeline", description=HELP, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    commands = parser.add_subparsers(dest="command", required=True, metavar="command")

    start = commands.add_parser("start", help="begin a new building or a new place")
    start.add_argument("place", help="a slug from data/places.geojson, such as clumber-park")
    start.add_argument("building", nargs="?", help="a plain name for its file, such as palm-house. Leave it out to begin a place")
    start.add_argument(
        "--osm", metavar="ID", help="the building's id in buildings.geojson, or on OpenStreetMap, such as w135476274"
    )
    start.add_argument(
        "--at", nargs=2, type=float, metavar=("LATITUDE", "LONGITUDE"), help="where it is, if it isn't on OpenStreetMap"
    )
    start.add_argument("--ele", type=float, help="height of the ground above sea level in metres, if it hasn't been measured")

    basic = commands.add_parser("basic", help="make a place with everything that needs no drawing")
    basic.add_argument("place", help="a slug from data/places.geojson, such as merkland-cross")
    basic.add_argument("--across", type=int, metavar="METRES", help="how wide its area is. 800 if left out")
    basic.add_argument(
        "--walls", choices=("brick", "stone", "granite", "plaster", "wood"), help="what most buildings there are made of"
    )
    basic.add_argument("--roof", choices=("slate", "roof_tiles", "thatch", "lead"), help="what most roofs there are made of")

    check = commands.add_parser("check", help="find mistakes and say how to fix them")
    check.add_argument("places", nargs="*", help="slugs, such as clumber-park. All of them if left out")
    check.add_argument("--shared", action="store_true", help="only the files that places share")
    check.add_argument("--online", action="store_true", help="also ask OpenStreetMap whether its ids still exist")

    check.add_argument(
        "--build",
        nargs="+",
        default=[],
        metavar="PLACE",
        help="also build these at the same time, which GitHub does to save time",
    )

    commands.add_parser("tidy", help="put files in the house style and rewrite the pages made from them")

    commands.add_parser("upgrade", help="bring old files up to date after a format has changed")

    preview = commands.add_parser("preview", help="make a 3D page and a picture of a building")
    preview.add_argument("place", nargs="?", help="a slug, such as clumber-park")
    preview.add_argument("buildings", nargs="*", help="names, such as chapel. All of them if left out")
    preview.add_argument(
        "--parts", nargs="+", metavar="PART", help="draw only these named parts, such as one inside or one that has gone"
    )
    preview.add_argument("--changed", metavar="REVISION", help="every building changed since a git revision, such as origin/main")

    compare = commands.add_parser("compare", help="compare a place's drawn buildings with the laser survey, from above")
    compare.add_argument("place", help="a slug, such as clumber-park")
    compare.add_argument("buildings", nargs="*", help="names, such as chapel. All of them if left out")

    survey = commands.add_parser("survey", help="print the laser survey over a building, in the axes of its shape")
    survey.add_argument("place", help="a slug, such as clumber-park")
    survey.add_argument("building", help="the building's name, such as chapel")

    water = commands.add_parser("water", help="begin a moat or a pond that isn't on OpenStreetMap, from the laser survey")
    water.add_argument("place", help="a slug, such as boarstall-tower")
    water.add_argument("name", help="a plain name for its file, such as moat")
    water.add_argument(
        "--at", type=float, nargs=2, metavar=("LATITUDE", "LONGITUDE"), required=True, help="a point near the middle of the water"
    )

    review = commands.add_parser("review", help="make a page that helps somebody review a change")
    review.add_argument(
        "--changed", metavar="REVISION", default="origin/main", help="what to compare with. origin/main if left out"
    )

    build = commands.add_parser("build", help="build a place's downloads into build/")
    build.add_argument("places", nargs="*", help="slugs. All of them if left out")

    landscape = commands.add_parser("landscape", help="make a place's ground, trees and photographs into build/")
    landscape.add_argument("place", help="a slug, such as clumber-park")
    landscape.add_argument(
        "steps", nargs="*", help="only these steps, such as trees. Everything that isn't up to date if left out"
    )
    landscape.add_argument("--no-photos", action="store_true", help="ask no other site for photographs, and use what is here")

    photos = commands.add_parser("photos", help="choose photographs of a place, ours first and then from Wikimedia Commons")
    photos.add_argument("place", help="a slug, such as clumber-park")
    photos.add_argument("--most", type=int, metavar="NUMBER", help="how many the place should have, this time")
    photos.add_argument(
        "--without", nargs="+", default=[], metavar="ID", help="take these out for good, and choose others instead"
    )

    commands.add_parser("areas", help="measure the main building and the official boundary of places in the list")

    given = commands.add_parser("list-photos", help="leave the pictures of data/photos.csv where publishing can get them")
    given.add_argument("folder", help="a folder that has <slug>/<id>.webp for each one")
    given.add_argument("places", nargs="*", help="slugs. All of them if left out")
    given.add_argument("--send", action="store_true", help="leave them on GitHub, which needs write access")

    given = commands.add_parser("list-videos", help="leave the videos of data/videos.csv where publishing can get them")
    given.add_argument("folder", help="a folder that has <slug>/<id>.webm for each one")
    given.add_argument("places", nargs="*", help="slugs. All of them if left out")
    given.add_argument("--send", action="store_true", help="leave them on GitHub, which needs write access")

    given = commands.add_parser("for-agents", help="photographs for whoever draws a place, which no page shows")
    what = given.add_mutually_exclusive_group(required=True)
    what.add_argument("--send", nargs=2, metavar=("FOLDER", "TABLE"), help="send <folder>/<id> for each line, which needs a key")
    what.add_argument("--publish", metavar="COMMIT", help="list the photographs in this commit. GitHub does this")
    what.add_argument("--aerial", metavar="FOLDER", help="send <folder>/<place>.tif for each line of data/aerial.csv, which needs a key")

    commands.add_parser("nation", help="paint the picture of the whole country that is under every place on the map")

    show = commands.add_parser("map", help="show a place on the map, on this computer")
    show.add_argument("place", help="a slug, such as clumber-park")
    show.add_argument(
        "--landscape", metavar="FILE", help="a .zip of its ground, trees and photographs, if they aren't in build/ already"
    )
    show.add_argument("--port", type=int, default=8000)

    beside = commands.add_parser("beside", help="set what people come to see beside its photographs, as it is on the map")
    beside.add_argument("place", help="a slug, such as clumber-park")
    beside.add_argument("things", nargs="*", help="names in its guide, such as chapel. All of them if left out")

    views = commands.add_parser("views", help="take pictures of a building on the map from its four sides")
    views.add_argument("place", help="a slug, such as clumber-park")
    views.add_argument("building", help="the building's name, such as chapel")

    stood = commands.add_parser("stood", help="work out where a photographer stood, from points in the photograph that you know")
    stood.add_argument("place", help="a slug, such as clumber-park")
    stood.add_argument("building", help="the building that the points are on, such as chapel")
    stood.add_argument("photo", help="the photograph's id in photos.csv")
    stood.add_argument("points", metavar="FILE", help="a .csv with a line for each point: x,y,z,across,down")
    stood.add_argument("--numbers", action="store_true", help="only say the numbers, which takes a second, without the picture")

    around = commands.add_parser("around", help="take pictures of a whole place from every side, to see that nothing is wrong")
    around.add_argument("place", help="a slug, such as clumber-park")
    around.add_argument("--live", action="store_true", help="of the map on openheritage.uk, as visitors see it now")

    cover = commands.add_parser("cover", help="take the picture of a place that the front page shows")
    cover.add_argument("place", help="a slug, such as clumber-park")
    cover.add_argument("thing", nargs="?", help="something in its guide to look at, such as chapel. The whole place if left out")

    screenshots = commands.add_parser(
        "screenshots", help="take the pictures that a pull request shows: the place, and each building"
    )
    screenshots.add_argument("place", help="a slug, such as clumber-park")
    screenshots.add_argument("buildings", nargs="*", help="names of its files, such as chapel. Every building if left out")
    screenshots.add_argument(
        "--send", action="store_true", help="put those that you took on GitHub, and write the lines that show them"
    )

    opens = commands.add_parser("opens", help="see that places on the public map still open and are drawn, with the code here")
    opens.add_argument("places", nargs="*", help="slugs. Every place if left out")
    opens.add_argument("--built", action="store_true", help="with the models in build/, not the ones on the public map")
    opens.add_argument(
        "--new", action="store_true", help="build them first, and leave out those whose models are on the public map already"
    )

    publish = commands.add_parser("publish", help="send finished places to the public map")
    publish.add_argument("places", nargs="*", help="slugs. The models of every place that is out of date if left out")
    publish.add_argument(
        "--landscape",
        metavar="FILE",
        nargs="?",
        const="",
        help="send one place's ground, trees and photographs with its models: a .zip of them, or what is in build/",
    )
    publish.add_argument(
        "--share", metavar="FILE", help="if there is a lot to build, send nothing and add `shares`, a list of lists, to this file"
    )
    publish.add_argument("--part", action="store_true", help="others are sent at the same time, so leave the lists of places alone")
    publish.add_argument("--late", action="store_true", help="of these places, only those whose models are still out of date")
    publish.add_argument("--lists", action="store_true", help="send only the lists of places")

    late = commands.add_parser("waiting", help="say which places are out of date on the public map")
    late.add_argument("places", nargs="*", help="slugs. All of them if left out")
    late.add_argument(
        "--again", metavar="PLACES", default="", help="landscapes to make whatever happens: slugs, or `old` for all by older code"
    )
    late.add_argument("--outputs", metavar="FILE", help="add `landscapes` and `kinds`, as JSON, to this file for GitHub")

    held = commands.add_parser("making", help="say which issues about making a place need a label, or have had no news")
    held.add_argument("--send", action="store_true", help="label and close them on GitHub")

    differs = commands.add_parser("changed", help="say what places are made from, or which are different since a git revision")
    differs.add_argument("revision", nargs="?", help="such as origin/main. If left out, prints every fingerprint as JSON")
    differs.add_argument("--outputs", metavar="FILE", help="add `shares` and `landscape`, as JSON, to this file for GitHub")

    options = parser.parse_args()
    commands = {
        "basic": run_basic,
        "start": run_start,
        "check": run_check,
        "tidy": run_tidy,
        "upgrade": run_upgrade,
        "preview": run_preview,
        "build": run_build,
        "landscape": run_landscape,
        "compare": run_compare,
        "survey": run_survey,
        "water": run_water,
        "review": run_review,
        "photos": run_photos,
        "areas": run_areas,
        "list-photos": run_list_photos,
        "list-videos": run_list_videos,
        "for-agents": run_for_agents,
        "nation": run_nation,
        "map": run_map,
        "beside": run_beside,
        "views": run_views,
        "stood": run_stood,
        "around": run_around,
        "cover": run_cover,
        "screenshots": run_screenshots,
        "opens": run_opens,
        "publish": run_publish,
        "waiting": run_waiting,
        "making": run_making,
        "changed": run_changed,
    }
    return commands[options.command](options)


def run_start(options):
    from .shapes import Problem
    from .start import start_building, start_place

    try:
        if options.building:
            place = Place(PLACES / options.place)
            print(f"Started {start_building(place, options.building, options.osm, options.at, options.ele)}")
        else:
            print(f"Started {start_place(options.place)}")
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    return 0


def run_basic(options):
    from .basic import basic
    from .check import check
    from .shapes import Problem
    from .tidy import tidy

    if options.across is not None and options.across < 200:
        print("A place has to be at least 200 metres across")
        return 2
    materials = {kind: value for kind, value in (("walls", options.walls), ("roof", options.roof)) if value}
    try:
        said = basic(options.place, options.across, materials)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    tidy()
    for line in said:
        print(line)
    for line in (problems := check([options.place]).problems):
        print(f"✗ {line}")
    print(f"Next: python3 -m pipeline landscape {options.place}, then python3 -m pipeline map {options.place}")
    return 1 if problems else 0


def run_check(options):
    from .build import build
    from .check import check, check_alone
    from .side_by_side import side_by_side

    unknown = [slug for slug in [*options.places, *options.build] if slug not in places()]
    if unknown:
        print(f"There is no folder for {', '.join(unknown)} in data/models/places")
        return 2
    slugs = [] if options.shared else options.places or places()
    report = check([])
    if not report.problems:  # a place can't be drawn while a shared file is broken
        found, failed = {}, None
        try:
            for slug, each in side_by_side(check_alone, slugs, build, options.build):
                found[slug] = each
        except Exception as error:
            failed = error
        for each in (found[slug] for slug in slugs if slug in found):
            report.problems += [line for line in each.problems if line not in report.problems]
            report.notes += [line for line in each.notes if line not in report.notes]
        if failed and not report.problems:  # the check explains most of what stops a build
            raise failed
    if options.online and not report.problems:
        from .osm import check_ids

        for slug in slugs:
            check_ids(Place(PLACES / slug), report)
    for line in report.problems:
        print(f"✗ {line}")
    for line in report.notes:
        print(f"• {line}")
    count = len(report.problems)
    print(f"\n{count} {'problem' if count == 1 else 'problems'} to fix" if count else "Everything is fine")
    return 1 if count else 0


def run_tidy(options):
    from .tidy import tidy

    changed = tidy()
    for path in changed:
        print(f"tidied {path}")
    print(f"{len(changed)} changed" if changed else "Everything was tidy already")
    return 0


def run_upgrade(options):
    from .upgrade import upgrade

    changed = upgrade()
    for path in changed:
        print(f"upgraded {path}")
    print(f"{len(changed)} changed. Now run: python3 -m pipeline check" if changed else "Every file is up to date already")
    return 0


def run_compare(options):
    from .landscape import Job, compare
    from .shapes import Problem

    if options.place not in places():
        print(f"There is no {options.place}. Places: {', '.join(places())}")
        return 2
    names = {b.id for b in Place(PLACES / options.place).buildings}
    if missing := [name for name in options.buildings if name not in names]:
        print(f"There is no {missing[0]} in {options.place}. Its README.md lists the names")
        return 2
    try:
        found = compare.run(Job(options.place), options.buildings)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    if found is None:
        print("The survey here has only the ground, so there is nothing to compare with. Use photographs")
        return 0
    print(*found, sep="\n")
    if any(each.told and not each.good for each in found):
        print("Fix each ✗, or say in the pull request why the survey is wrong")
    return 0


def run_survey(options):
    from .landscape import Job, survey
    from .shapes import Problem

    if options.place not in places():
        print(f"There is no {options.place}. Places: {', '.join(places())}")
        return 2
    try:
        print(survey.survey(Job(options.place), options.building))
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    return 0


def run_water(options):
    from .landscape import Job, survey
    from .shapes import Problem

    if options.place not in places():
        print(f"There is no {options.place}. Places: {', '.join(places())}")
        return 2
    try:
        path, area = survey.water(Job(options.place), options.name, options.at)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    print(f"Started {path}, with {area:.0f} m² of water. See that it fits, with: python3 -m pipeline map {options.place}")
    return 0


def run_review(options):
    from .review import review

    page, summary = review(options.changed)
    print(f"{page} ({page.stat().st_size / 1e6:.1f} MB)\n\n{summary}")
    return 0


def run_preview(options):
    from .preview import changed_buildings, find_browser, picture, preview
    from .shapes import Problem

    if options.changed:
        wanted = changed_buildings(options.changed)
    elif options.place in places():
        wanted = [
            (options.place, name)
            for name in options.buildings or [b.id for b in Place(PLACES / options.place).buildings if b.model]
        ]
    else:
        print(f"Say which place: {', '.join(places())}")
        return 2
    browser = find_browser()
    failed = 0
    loaded = {}
    for slug, name in wanted:
        place = loaded.setdefault(slug, Place(PLACES / slug))
        building = next((b for b in place.buildings if name in (b.id, b.slug)), None)
        if building is None:
            print(f"✗ There is no {name} in {slug}. Its README.md lists the names")
            failed += 1
            continue
        if not building.model:
            print(f"✗ {name} has no shape to draw")
            failed += 1
            continue
        if missing := [part for part in options.parts or [] if part not in building.parts]:
            print(f"✗ {name} has no part called {missing[0]}. It has: {', '.join(building.parts) or 'none'}")
            failed += 1
            continue
        try:
            page = preview(place, building, options.parts)
        except Problem as problem:
            print(f"✗ {building.shape or building.path}: {problem}")
            failed += 1
            continue
        print(f"{building.tags['name']}: {page}")
        if browser:
            print(f"  picture: {picture(page, browser)}")
    if not browser and wanted:
        print("No pictures, because Chrome wasn't found. Set CHROME to its path, or open the pages yourself")
    if not wanted:
        print("No buildings have changed")
    return 1 if failed else 0


def run_build(options):
    from .build import build
    from .side_by_side import side_by_side

    for _, written in side_by_side(build, options.places or places()):
        for path in written:
            print(f"{path} ({path.stat().st_size / 1e6:.1f} MB)", flush=True)
    return 0


def run_landscape(options):
    from .landscape import steps
    from .shapes import Problem

    if options.place not in places():
        print(f"There is no folder for {options.place} in data/models/places")
        return 2
    if unknown := [name for name in options.steps if name not in steps.STEPS]:
        print(f"There is no step called {', '.join(unknown)}. There are: {', '.join(steps.STEPS)}")
        return 2
    try:
        steps.run(options.place, options.steps, photos=not options.no_photos)
    except Problem as problem:
        return _say(f"{options.place}: {problem}")
    print(f"Done. To see it, run: python3 -m pipeline map {options.place}")
    return 0


def run_photos(options):
    from .list_videos import stills
    from .photos import choose
    from .shapes import Problem

    try:
        added, count, most = choose(Place(PLACES / options.place), options.without, options.most)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    for row in added:
        print(f"{row['id']}  {row['title']}, by {row['creator']}\n  {row['source']}")
    if added:
        print(f"\nAdded {len(added)}, so the place has {count}")
    else:
        print(f"The place has {count} photographs already" if count else "Found none")
    if several := stills(options.place):
        print(f"There is a video of it too. {len(several)} stills from it are for you to draw from, and not for photos.csv:")
        print("\n".join(f"  {address}" for address in several))
    if count < most:
        print(f"It could have {most}, but no others have an open licence and say that they are of this place")
    if added:
        print(f"Now look at each one, because titles are often wrong: python3 -m pipeline landscape {options.place} photos")
        print(
            f"They are put in build/{options.place}/photos. Take out any that don't show the place with --without and their ids"
        )
    return 0


def run_areas(options):
    from .areas import measure
    from .shapes import Problem

    try:
        count = measure()
        print(f"Measured {count['building']} main buildings and {count['site']} official boundaries")
    except Problem as problem:
        print(problem)
        return 1


def run_for_agents(options):
    from . import for_agents
    from .publish import BRIEFLY, HOUR, Bucket
    from .shapes import Problem

    try:
        if options.aerial:
            print(f"{for_agents.send_aerial(Path(options.aerial))} photographs from straight above are at the public address")
        elif options.publish:
            print(f"{for_agents.publish(Bucket(), options.publish, HOUR, BRIEFLY)} photographs are listed at the public address")
        else:
            folder, table = map(Path, options.send)
            print(for_agents.send(for_agents.pack(folder, table)))
    except Problem as problem:
        return _say(problem)
    return 0


def run_list_photos(options):
    from .list_photos import pack, send
    from .shapes import Problem

    try:
        packed = pack(Path(options.folder), options.places)
        if options.send:
            send(packed)
    except Problem as problem:
        return _say(problem)
    print(f"{'Sent' if options.send else 'Packed'} {len(packed) // 2} photographs, with a small copy of each")
    return 0


def run_list_videos(options):
    from .list_videos import pack, send
    from .shapes import Problem

    try:
        packed = pack(Path(options.folder), options.places)
        if options.send:
            send(packed)
    except Problem as problem:
        return _say(problem)
    print(f"{'Sent' if options.send else 'Packed'} {len(packed)} files in build/list-videos: videos in pieces, and stills")
    return 0


def run_beside(options):
    from .beside import beside
    from .shapes import Problem

    try:
        pages, missing = beside(options.place, options.things)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    for page in pages:
        print(page.relative_to(ROOT))
    for line in missing:
        print(f"✗ {line}")
    return 1 if missing else 0


def run_views(options):
    from .shapes import Problem
    from .views import views

    if options.place not in places():
        print(f"There is no {options.place}. Places: {', '.join(places())}")
        return 2
    try:
        file, words = views(options.place, options.building)
    except (Problem, OSError) as problem:
        print(f"✗ {problem}")
        return 1
    print(f"{file.relative_to(ROOT)}, from left to right and then down:\n  " + "\n  ".join(words))
    return 0


def run_stood(options):
    from .shapes import Problem
    from .stood import from_there, stood

    try:
        found = stood(options.place, options.building, options.photo, options.points)
        print(f"longitude {found['longitude']}, latitude {found['latitude']}, give or take {found['doubt']} m")
        print(f"{found['up']} m above the ground at the building")
        print(
            f"looking towards {found['bearing']}°, tilted up by {found['tilt']}°, through a lens that sees {found['wide']}° across"
        )
        for x, y, z, miss, far in found["misses"]:
            print(f"{'✗' if far else '✓'} {x:g}, {y:g}, {z:g} is off by {miss} px", flush=True)
        if not options.numbers:
            print(from_there(options.place, options.photo, found["shot"]).relative_to(ROOT))
    except (Problem, OSError) as problem:
        print(f"✗ {problem}")
        return 1
    return 0


def run_around(options):
    from .around import around
    from .shapes import Problem

    try:
        sheets, wrong = around(options.place, options.live)
    except (Problem, OSError) as problem:
        print(f"✗ {problem}")
        return 1
    for path, words in sheets:
        print(f"{path}\n  " + "\n  ".join(words))
    for each in wrong:
        print(f"✗ {each}")
    print("\nNow look at every one, and give them to somebody who hasn't seen the place. docs/recipe.md says what to ask")
    return 1 if wrong else 0


def run_screenshots(options):
    from .screenshots import screenshots, send
    from .shapes import Problem

    try:
        if options.send:
            page = send(options.place)
            print(f'Now put what is in {page.relative_to(ROOT)} under "What it looks like" in the pull request')
            return 0
        page, taken = screenshots(options.place, options.buildings)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    for path in taken:
        print(path.relative_to(ROOT))
    print("\nLook at every one. Then put them on GitHub, and get the lines that show them in the pull request, with:")
    print(f"python3 -m pipeline screenshots {options.place} --send")
    return 0


def run_cover(options):
    from .cover import cover
    from .shapes import Problem

    try:
        path = cover(options.place, options.thing)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    print(f"{path.relative_to(ROOT)} is ready. Look at it before you commit it")
    return 0


def run_opens(options):
    from .build import build
    from .opens import NotOnline, opens
    from .publish import same_models
    from .shapes import Problem

    if missing := [slug for slug in options.places if slug not in places()]:
        print(f"There is no {missing[0]}. Places: {', '.join(places())}")
        return 2
    failed = 0
    for slug in options.places or places():
        try:
            if options.new:
                if same_models(slug):
                    print(f"• {slug} has the same models here as on the public map, so there is nothing new to open")
                    continue
                build(slug)
            wrong, pictures = opens(slug, options.built or options.new)
        except NotOnline as problem:
            print(f"• {problem}, so there is nothing to open")
            continue
        except Problem as problem:
            wrong, pictures = [str(problem)], []
        for words in wrong:
            _say(f"{slug}: {words}")
        failed += bool(wrong)
        if not wrong:
            print(f"✓ {slug} opens, and its buildings are drawn")
        for path in pictures:
            print(f"  {path.relative_to(ROOT)}")
    return 1 if failed else 0


def run_nation(options):
    from .nation import PICTURES, draw

    print(f"Painted the country in {draw()} files, in {PICTURES}. Look at them on the map before you commit them")
    return 0


def run_map(options):
    from .serve import server
    from .shapes import Problem

    if options.place not in places():
        print(f"There is no folder for {options.place} in data/models/places")
        return 2
    try:
        serving = server(options.place, options.port, options.landscape)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    print(f"Open http://localhost:{options.port}/place/{options.place} and press Ctrl and C here to stop")
    try:
        serving.serve_forever()
    except KeyboardInterrupt:
        serving.server_close()
    return 0


def run_publish(options):
    from .changed import seconds, shares
    from .publish import Bucket, left_to, publish, publish_slow, send_list, send_schemas, waiting
    from .serve import unpack
    from .shapes import Problem

    if unknown := [slug for slug in options.places if slug not in places()]:
        return _say(f"There is no folder for {', '.join(unknown)} in data/models/places", 2)
    if options.landscape is not None and len(options.places) != 1:
        return _say("Say which place the landscape is for", 2)
    try:
        bucket = Bucket()
        if options.lists:
            send_list(bucket)
            return 0
        if options.landscape is not None:
            if options.landscape:
                unpack(options.places[0], options.landscape)
            if publish_slow(bucket, options.places[0]) is None:
                _annotate("warning", f"{options.places[0]} has changed since this was made, so the run for that change sends it")
            if not options.part:
                send_list(bucket)
            return 0
        slugs = waiting(bucket, options.places)["models"] if options.late else options.places or waiting(bucket)["models"]
        if options.late or (options.share and not options.places):
            # A `lists` job sends only the models of its own places, so it can only take over when there are none to send
            if other := left_to({"models / send"} if slugs or options.share else {"models / send", "lists"}):
                print(f"Another run is waiting to send, and it will send everything that is out of date: {other}")
                return 0
        if options.share and len(groups := shares(slugs)) > 1:
            send_schemas(bucket)  # first, so that nothing links to one that isn't there
            _output(options.share, shares=groups)
            print(f"{len(slugs)} places would take {sum(map(seconds, slugs)) / 60:.0f} minutes or so, so they are shared out")
            return 0
        if not slugs:
            print("Every model on the public map is up to date")
        try:
            publish(bucket, slugs)
        finally:  # for the places that did go
            if not options.part:
                send_list(bucket)
    except Problem as problem:
        return _say(problem)
    return 0


def run_making(options):
    from . import making
    from .shapes import Problem

    try:
        making.tidy(send=options.send)
    except Problem as problem:
        return _say(problem)
    return 0


def run_waiting(options):
    from .publish import MOST_PLACES, Public, waiting
    from .shapes import Problem

    again = options.again.replace(",", " ").split()
    if unknown := [slug for slug in [*options.places, *again] if slug != "old" and slug not in places()]:
        return _say(f"There is no folder for {', '.join(unknown)} in data/models/places", 2)
    try:
        found = waiting(Public(), options.places or None)
    except (Problem, OSError) as problem:
        return _say(f"Can't tell what is out of date: {problem}")
    asked = {*again, *(found["old"] if "old" in again else [])} - {"old"}
    landscapes = {**found["landscapes"], **{slug: ["landscape", "photo"] for slug in asked}}
    for slug, kinds in landscapes.items():
        print(f"- {slug}: {' and '.join(kinds)} to make{', as asked' if slug in asked else ''}")
    for slug in found["models"]:
        print(f"- {slug}: models to build")
    if not landscapes and not found["models"]:
        print("Everything on the public map is up to date")
    if old := [slug for slug in found["old"] if slug not in landscapes]:
        print(f"\nMade by code that has changed since: {', '.join(old)}")
        print("They stay as they are until somebody runs Publish with their names, or with `old` for all of them")
        _annotate("notice", f"{len(old)} landscapes were made by code that has changed since. The summary says which")
    if left := sorted(landscapes)[MOST_PLACES:]:
        _annotate("warning", f"{len(left)} more landscapes than one run can make. The next run makes them")
    if options.outputs:
        jobs = [{"place": slug, "again": slug in asked} for slug in sorted(landscapes)[:MOST_PLACES]]
        kinds = [kind for each in landscapes.values() for kind in each]
        _output(options.outputs, landscapes=jobs, kinds=sorted(set(kinds)))
    return 0


def run_changed(options):
    import json

    from . import changed

    if not options.revision:
        print(json.dumps(changed.fingerprints(), indent=1))
        return 0
    found = changed.since(options.revision)
    print(f"Its own files: {', '.join(found['own']) or 'none'}")
    print(f"Something that it shares: {', '.join(found['others']) or 'none'}")
    smallest = changed.smallest() if found["tools"] else ""
    if smallest:
        print(f"The code that makes the {' and '.join(found['tools'])}: tried on {smallest}")
    print(f"Models that come out different: {', '.join(found['models']) or 'none'}")
    print(f"To open on the map: {', '.join(found['maps']) or 'none'}")
    if options.outputs:
        build = set(found["models"]) - set(found["maps"])  # those are built where they are opened
        groups = [
            {"places": " ".join(group), "online": kind == "own", "build": " ".join(slug for slug in group if slug in build)}
            for kind in ("own", "others")
            for group in changed.shares(found[kind])
        ]
        _output(
            options.outputs,
            shares=groups,
            landscape=smallest,
            steps={"landscape": "--no-photos", "photo": "photos"}[found["tools"][0]] if len(found["tools"]) == 1 else "",
            site="yes" if found["site"] else "",
            maps=[" ".join(group) for group in changed.in_turn(found["maps"])],
        )
    return 0


def _say(words, code=1):
    """Say what is wrong, also at the top of the run's page on GitHub."""
    print(f"✗ {words}")
    _annotate("error", words)
    return code


def _annotate(kind, words):
    if os.environ.get("GITHUB_ACTIONS"):
        print(f"::{kind}::" + str(words).replace("%", "%25").replace("\r", "").replace("\n", "%0A"))


def _output(file, **values):
    """Add values to the file that GitHub reads a step's outputs from. Everything but words is written as JSON."""
    import json

    with open(file, "a", encoding="utf-8") as out:
        for name, value in values.items():
            out.write(f"{name}={value if isinstance(value, str) else json.dumps(value)}\n")


if __name__ == "__main__":
    sys.exit(main())
