#!/bin/sh
set -eu

outdir="${1:-/tmp/taf-sourmash-smoke}"
# Refuse an occupied path, including a symlink. Never remove caller data.
mkdir -m 700 -- "$outdir"

run_check() {
    stage=$1
    shift
    log="$outdir/$stage.log"
    if "$@" >"$log" 2>&1; then
        return 0
    else
        code=$?
        printf 'smoke-stage=%s exit=%s\n' "$stage" "$code" >&2
        tail -n 80 "$log" >&2 || :
        exit "$code"
    fi
}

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

for name in a b; do
    run_check "sketch-$name" sourmash sketch dna \
      -p k=21,scaled=1 --name "sample_$name" \
      -o "$outdir/$name.sig" "$outdir/sample_$name.fa"
    grep -F "sample_$name" "$outdir/$name.sig" >/dev/null
done
run_check describe sourmash sig describe "$outdir/a.sig"
mv "$outdir/describe.log" "$outdir/describe.txt"
grep -F sample_a "$outdir/describe.txt" >/dev/null

run_check compare sourmash compare "$outdir/a.sig" "$outdir/b.sig" -k 21 -o "$outdir/cmp"
test -s "$outdir/cmp"
(
    cd -- "$outdir"
    outdir=.
    run_check plot sourmash plot cmp --labels
)
test -s "$outdir/cmp.matrix.png"
test -s "$outdir/cmp.dendro.png"

run_check search sourmash search "$outdir/a.sig" "$outdir/a.sig" "$outdir/b.sig" --threshold 0
mv "$outdir/search.log" "$outdir/search.txt"
grep -F sample_a "$outdir/search.txt" >/dev/null
echo "sourmash smoke ok"
