"""Does the same work for many places at once, with a process for each core of this computer."""

import os
from concurrent.futures import ProcessPoolExecutor, as_completed
from multiprocessing import get_context

from .changed import seconds

CORES = min(4, os.cpu_count() or 1)  # the largest places take nearly 3 GB of memory each


def side_by_side(work, slugs, also=None, also_for=()):
    """Each place and what `work` returned for it, as they finish. `work` has to be a function that a module has by name.

    `also` is something else to do for some of the places at the same time. What it returns is left out, and an error in it
    is only raised once `work` is done, which can have a better way to say what is wrong.

    Those that take longest begin first, so that none of them is left to run by itself at the end.
    """
    count = min(CORES, len(slugs) + len(also_for))
    if count < 2:
        yield from ((slug, work(slug)) for slug in slugs)
        for slug in also_for:
            also(slug)
        return
    with ProcessPoolExecutor(count, mp_context=get_context("spawn")) as pool:
        waiting, others = {}, []
        for slug in sorted({*slugs, *also_for}, key=seconds, reverse=True):
            if slug in also_for:
                others.append(pool.submit(also, slug))
            if slug in slugs:
                waiting[pool.submit(work, slug)] = slug
        for done in as_completed(waiting):
            yield waiting[done], done.result()
        for other in others:
            other.result()
