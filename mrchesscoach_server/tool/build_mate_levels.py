"""Picks the levels of the checkmate puzzles from the Lichess puzzle file.

  python3 -I tool/build_mate_levels.py path/to/lichess_db_puzzle.csv.zst

Writes mate_levels.dart of the shared package. The levels a player has solved
are stored by number, so once players have them, a level must keep its puzzle:
existing levels stay as they are, and new ones only go to the end. Delete the
file first to start over."""
import csv, io, os, random, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../mrchesscoach_shared/lib/src/coach/content/mate_levels.dart")
# Levels for checkmate in 1, 2, 3 and 4 or more; easiest and hardest rating.
WANTED = {1: (3000, 400, 2000), 2: (3000, 500, 2400), 3: (2400, 700, 2600), 4: (1600, 900, 2700)}


def kind(themes):
    for n in (1, 2, 3):
        if f"mateIn{n}" in themes:
            return n
    return 4 if "mateIn4" in themes or "mateIn5" in themes else None


def existing():
    if not os.path.exists(OUT):
        return {n: [] for n in WANTED}
    text = open(OUT).read()
    return {n: re.search(rf"  {n}: r'''\n(.*?)'''", text, re.S).group(1).splitlines() for n in WANTED}


pool = {n: [] for n in WANTED}
stream = subprocess.Popen(["zstd", "-dc", sys.argv[1]], stdout=subprocess.PIPE)
for row in csv.DictReader(io.TextIOWrapper(stream.stdout)):
    themes = row["Themes"].split()
    n = kind(themes)
    if n is None or int(row["Popularity"]) < 92 or int(row["NbPlays"]) < 1000 or int(row["RatingDeviation"]) > 90:
        continue
    if len(row["Moves"].split()) // 2 < n:
        continue
    pool[n].append(row)

rng = random.Random(64)
levels = existing()
for n, (count, low, high) in WANTED.items():
    have = {line.split(",")[0] for line in levels[n]}
    missing = count - len(levels[n])
    if missing <= 0:
        continue
    # An even climb from the easiest to the hardest, a slow start.
    chosen = []
    for i in range(missing):
        t = i / max(1, missing - 1)
        want = low + (high - low) * (t ** 1.15)
        near = []
        for width in (25, 60, 120, 250, 600, 3000):
            near = [r for r in pool[n] if abs(int(r["Rating"]) - want) <= width and r["PuzzleId"] not in have]
            if len(near) >= 8:
                break
        near.sort(key=lambda r: -(int(r["Popularity"]) * 1000 + min(int(r["NbPlays"]), 50000) / 100))
        pick = rng.choice(near[:40])
        have.add(pick["PuzzleId"])
        chosen.append(pick)
    chosen.sort(key=lambda r: int(r["Rating"]))
    for r in chosen:
        levels[n].append(",".join([r["PuzzleId"], r["FEN"], r["Moves"], r["Rating"], r["Themes"].strip(), r["OpeningTags"].strip()]))

with open(OUT, "w") as f:
    f.write("""// The levels of the checkmate puzzles, from the Lichess puzzle database (CC0),
// https://database.lichess.org/#puzzles. Written by tool/build_mate_levels.py.
//
// A level keeps its puzzle for good: results are stored by level.
//
// ignore_for_file: lines_longer_than_80_chars

/// One puzzle per line and level: `id,fen,moves,rating,themes,openingTags`.
/// The key is the number of moves to checkmate, 4 meaning four and more.
const mateLevelsCsv = {
""")
    for n in WANTED:
        f.write(f"  {n}: r'''\n" + "\n".join(levels[n]) + "\n''',\n")
    f.write("};\n")
for n in WANTED:
    r = [int(l.split(",")[3]) for l in levels[n]]
    print(n, len(r), "levels, rating", r[0], "to", r[-1])
