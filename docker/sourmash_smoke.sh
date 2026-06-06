#!/bin/sh
set -eu

outdir="${1:-/tmp/taf-sourmash-smoke}"
rm -rf "$outdir"
mkdir -p "$outdir"

python - "$outdir" <<'PY'
import pathlib
import random
import sys

outdir = pathlib.Path(sys.argv[1])
rng = random.Random(42)
alphabet = "ACGT"
seq_a = "".join(rng.choice(alphabet) for _ in range(2200))
seq_b_list = list(seq_a)
for i in range(0, len(seq_b_list), 41):
    original = seq_b_list[i]
    seq_b_list[i] = {"A": "C", "C": "G", "G": "T", "T": "A"}[original]
seq_b = "".join(seq_b_list)

for name, seq in [("sample_a", seq_a), ("sample_b", seq_b)]:
    with (outdir / f"{name}.fa").open("w") as fp:
        fp.write(f">{name}\n")
        for start in range(0, len(seq), 80):
            fp.write(seq[start:start + 80] + "\n")
PY

sourmash sketch dna \
  -p k=21,scaled=1 \
  --name sample_a \
  -o "$outdir/a.sig" \
  "$outdir/sample_a.fa" \
  >"$outdir/sketch-a.log" 2>&1

sourmash sketch dna \
  -p k=21,scaled=1 \
  --name sample_b \
  -o "$outdir/b.sig" \
  "$outdir/sample_b.fa" \
  >"$outdir/sketch-b.log" 2>&1

test -s "$outdir/a.sig"
test -s "$outdir/b.sig"
grep -F "sample_a" "$outdir/a.sig" >/dev/null
grep -F "sample_b" "$outdir/b.sig" >/dev/null

sourmash sig describe "$outdir/a.sig" >"$outdir/describe.txt" 2>&1
grep -F "sample_a" "$outdir/describe.txt" >/dev/null

sourmash compare \
  "$outdir/a.sig" "$outdir/b.sig" \
  -k 21 \
  -o "$outdir/cmp" \
  >"$outdir/compare.log" 2>&1

test -s "$outdir/cmp"

(
  cd "$outdir"
  sourmash plot cmp --labels > plot.log 2>&1
)

test -s "$outdir/cmp.matrix.png"
test -s "$outdir/cmp.dendro.png"

sourmash search \
  "$outdir/a.sig" \
  "$outdir/a.sig" "$outdir/b.sig" \
  --threshold 0 \
  >"$outdir/search.txt" 2>&1

test -s "$outdir/search.txt"
grep -F "sample_a" "$outdir/search.txt" >/dev/null

echo "sourmash smoke ok"
