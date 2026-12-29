"""Leaves files on GitHub in a commit that no branch has, for pictures that are too big to keep in git."""

import re
import subprocess

from .place import ROOT
from .shapes import Problem


def aside(files, message):
    """Send files to the branch in a commit of their own, and take that commit off again. `files` has a path for each name.

    GitHub still gives out what is in it, and nothing is added to what people download. Returns the commit and the repository.
    """
    branch = _git("branch", "--show-current")
    if branch in ("", "main"):
        raise Problem("Change to the branch of your pull request first")
    where = re.search(r"([\w.-]+/[\w.-]+?)(\.git)?/?$", _git("remote", "get-url", "--push", "origin"))
    ref = f"refs/heads/{branch}"
    here, there = _git("rev-parse", "HEAD"), _git("ls-remote", "origin", ref).partition("\t")[0]
    if here != there:
        raise Problem(f"Push your work first, so that GitHub has the same {branch} as you do: git push -u origin {branch}")
    lines = [f"100644 blob {_git('hash-object', '-w', str(path))}\t{name}\n" for name, path in files.items()]
    commit = _git("commit-tree", _git("mktree", said="".join(lines)), "-p", here, "-m", message)
    _git("push", "--quiet", "origin", f"{commit}:{ref}")
    try:
        _git("push", "--quiet", f"--force-with-lease={ref}:{commit}", "origin", f"{here}:{ref}")
    except Problem as problem:
        raise Problem(
            f"The pictures are still in the branch. Take them off: git push --force origin {here}:{ref}\n{problem}"
        ) from None
    return commit, where[1]


def _git(*words, said=None):
    done = subprocess.run(["git", *words], input=said, capture_output=True, text=True, cwd=ROOT, check=False)
    if done.returncode:
        raise Problem(f"`git {words[0]}` stopped: {done.stderr.strip()[-300:]}")
    return done.stdout.strip()
