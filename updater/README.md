# The list Core Updater reads

`cores.txt` names the newest build of every core in `downloads/`, with checksums. The handheld's
Core Updater downloads only what is listed here, and replaces only a file that is listed as older.
Anything else on a card stays, so a newer or private build is never overwritten.

Written by `scripts/updater-list.py`. Run it after the zips in `downloads/` change.
`stock.txt` and `same.txt` are kept by hand.
