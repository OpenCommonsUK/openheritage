"""The commands. Run `python3 -m pipeline` to see them."""

import argparse
import sys

from .place import PLACES, Place, places

HELP = """commands:
  basic     make a place with everything that needs no drawing: its area, ground, trees and ordinary buildings
  start     begin a new building or a new place
  check     find mistakes and say how to fix them
  tidy      put files in the house style and rewrite the pages made from them
  upgrade   bring old files up to date after a format has changed
  preview   make a 3D page and a picture of a building
  build     build a place's downloads into build/
  compare   compare a place's drawn buildings with the laser survey, from above
  review    make a page that helps somebody review a change: survey, pictures beside photographs, and guesses
  photos    choose photographs of a place from Wikimedia Commons, and list them in its photos.csv
  landscape make a place's ground, trees and photographs into build/, from laser surveys and satellite pictures
  map       show a place on the map, on this computer
  publish   send finished places to the public map. GitHub does this after each merge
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
    start.add_argument("--osm", metavar="ID", help="the building's OpenStreetMap id, such as w135476274")
    start.add_argument(
        "--at", nargs=2, type=float, metavar=("LATITUDE", "LONGITUDE"), help="where it is, if it isn't on OpenStreetMap"
    )
    start.add_argument("--ele", type=float, help="height of the ground above sea level in metres, if it hasn't been measured")

    basic = commands.add_parser("basic", help="make a place with everything that needs no drawing")
    basic.add_argument("place", help="a slug from data/places.geojson, such as merkland-cross")
    basic.add_argument("--across", type=int, metavar="METRES", help="how wide its area is. 3000 if left out")
    basic.add_argument("--walls", choices=("brick", "stone", "plaster", "wood"), help="what most buildings there are made of")
    basic.add_argument("--roof", choices=("slate", "roof_tiles", "thatch", "lead"), help="what most roofs there are made of")

    check = commands.add_parser("check", help="find mistakes and say how to fix them")
    check.add_argument("places", nargs="*", help="slugs, such as clumber-park. All of them if left out")
    check.add_argument("--online", action="store_true", help="also ask OpenStreetMap whether its ids still exist")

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

    review = commands.add_parser("review", help="make a page that helps somebody review a change")
    review.add_argument("--changed", metavar="REVISION", default="origin/main", help="what to compare with. origin/main if left out")

    build = commands.add_parser("build", help="build a place's downloads into build/")
    build.add_argument("places", nargs="*", help="slugs. All of them if left out")

    landscape = commands.add_parser("landscape", help="make a place's ground, trees and photographs into build/")
    landscape.add_argument("place", help="a slug, such as clumber-park")
    landscape.add_argument(
        "steps", nargs="*", help="only these steps, such as trees. Everything that isn't up to date if left out"
    )

    photos = commands.add_parser("photos", help="choose photographs of a place from Wikimedia Commons")
    photos.add_argument("place", help="a slug, such as clumber-park")
    photos.add_argument("--most", type=int, metavar="NUMBER", help="how many the place should have, this time")
    photos.add_argument(
        "--without", nargs="+", default=[], metavar="ID", help="take these out for good, and choose others instead"
    )

    show = commands.add_parser("map", help="show a place on the map, on this computer")
    show.add_argument("place", help="a slug, such as clumber-park")
    show.add_argument(
        "--landscape", metavar="FILE", help="a .zip of its ground, trees and photographs, if they aren't in build/ already"
    )
    show.add_argument("--port", type=int, default=8000)

    publish = commands.add_parser("publish", help="send finished places to the public map")
    publish.add_argument("places", nargs="*", help="slugs. Everything that changed since the last time if left out")
    publish.add_argument(
        "--landscape",
        metavar="FILE",
        nargs="?",
        const="",
        help="send one place's ground, trees and photographs instead of its models: a .zip of them, or what is in build/",
    )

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
        "review": run_review,
        "photos": run_photos,
        "map": run_map,
        "publish": run_publish,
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
    from .check import check

    unknown = [slug for slug in options.places if slug not in places()]
    if unknown:
        print(f"There is no folder for {', '.join(unknown)} in data/models/places")
        return 2
    report = check(options.places)
    if options.online and not report.problems:
        from .osm import check_ids

        for slug in options.places or places():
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

    for slug in options.places or places():
        for path in build(slug):
            print(f"{path} ({path.stat().st_size / 1e6:.1f} MB)")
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
        steps.run(options.place, options.steps)
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    print(f"Done. To see it, run: python3 -m pipeline map {options.place}")
    return 0


def run_photos(options):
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
    if count < most:
        print(f"It could have {most}, but no others have an open licence and say that they are of this place")
    if added:
        print(f"Now look at each one, because titles are often wrong: python3 -m pipeline landscape {options.place} photos")
        print(
            f"They are put in build/{options.place}/photos. Take out any that don't show the place with --without and their ids"
        )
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
    from .publish import Bucket, publish, publish_by_hand
    from .serve import unpack
    from .shapes import Problem

    if unknown := [slug for slug in options.places if slug not in places()]:
        print(f"There is no folder for {', '.join(unknown)} in data/models/places")
        return 2
    by_hand = options.landscape is not None
    if by_hand and len(options.places) != 1:
        print("Say which place the landscape is for")
        return 2
    try:
        bucket = Bucket()
        if by_hand:
            if options.landscape:
                unpack(options.places[0], options.landscape)
            publish_by_hand(bucket, options.places[0])
        elif not publish(bucket, options.places or None):
            print("No places have changed")
    except Problem as problem:
        print(f"✗ {problem}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
