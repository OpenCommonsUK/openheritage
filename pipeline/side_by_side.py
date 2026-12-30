"""Does the same work for many places at once, with a process for each core of this computer."""

import os
from concurrent.futures import ProcessPoolExecutor, as_completed
from multiprocessing import get_context

from .changed import seconds

CORES = min(4, os.cpu_count() or 1)  # the largest places take nearly 3 GB of memory each


def side_by_side(work, slugs):
    """Each place and what `work` returned for it, as they finish. `work` has to be a function that a module has by name.

    Those that take longest begin first, so that none of them is left to run by itself at the end.
    """
    if min(CORES, len(slugs)) < 2:
        yield from ((slug, work(slug)) for slug in slugs)
        return
    with ProcessPoolExecutor(min(CORES, len(slugs)), mp_context=get_context("spawn")) as pool:
        waiting = {pool.submit(work, slug): slug for slug in sorted(slugs, key=seconds, reverse=True)}
        for done in as_completed(waiting):
            yield waiting[done], done.result()
