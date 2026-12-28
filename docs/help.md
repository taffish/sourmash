taf-sourmash 4.10.0-r1
Usage:
  taf-sourmash --help
  taf-sourmash --version
  taf-sourmash --compile sourmash --version
  taf-sourmash -- --help
  taf-sourmash -- --version
  taf-sourmash sourmash sketch dna --help
The first two describe the wrapper. --compile prints the shell command.
Use -- for native options. Name the default program sourmash before its
subcommands. A leading sketch selects a separate program and fails even after --.
Try the bundled offline check in a fresh, writable project directory
  taf-sourmash /opt/sourmash/share/testdata/sourmash_smoke.sh demo
  taf-sourmash sourmash sig describe demo/a.sig
  taf-sourmash sourmash sig cat demo/a.sig demo/b.sig -o pair.zip
  taf-sourmash sourmash sig grep -l sample pair.zip
  taf-sourmash sourmash search demo/a.sig pair.zip --threshold 0.05
The check refuses an existing demo path. It leaves two synthetic inputs,
signatures, logs, a comparison matrix with labels, plots and search text.
grep -l prints matching names. search writes a table to the terminal.
Create and compare signatures with your own files
  taf-sourmash sourmash sketch dna -p k=31,scaled=1000 -o sample.sig sample.fna.gz
  taf-sourmash sourmash compare A.sig B.sig -k 31 -o distances.cmp
  taf-sourmash sourmash plot distances.cmp --labels
Use gzip input for sketch and compatible k=31 signatures for compare. Keep
distances.cmp.labels.txt by the matrix. Plot writes PNGs here. Plain files can
be replaced. ZIP and SQLite can grow. Use copies. Check exit status and data.

Check imports, manifests, outputs and command spelling
- Without --csv, sig ingest and sig import read only sketches[0] per Mash
  JSON file. Both can exit 0 and silently skip later sketches. Keep the
  originals. Split copies into one sketch per file and verify counts and hashes.
- Legacy import_csv without -o can exit 0 and say "saving" yet write no
  file or stdout. Use -o - for stdout or -o with a new path. Check counts.
- sig collect defaults to SQLite despite help saying CSV. Use -F csv for
  CSV. Check the header and rows. Keep the referenced collections.
- storage convert can exit 1 after pointing the source SBT JSON to an
  existing ZIP missing all required members. The ZIP stayed unchanged. A
  missing source can leave an empty ZIP. Convert a complete copy to a new ZIP.
  Check its path and members. On failure restore the original JSON and storage.
- With one positional argument and no --from-file, sig rename takes it as
  the name and sig grep as the pattern. Both have zero inputs. sig rename
  can exit 0 and overwrite a separate .sig with [] while leaving the source
  intact. An explicit empty name counts as an argument. Give the name or pattern
  separately from the input. Use new outputs and verify counts and names.
- If a renamed SBT ZIP no longer matches its internal descriptor name,
  index --append can exit 0 yet the ZIP can reopen with zero signatures.
  Keep originals. In a new directory, append to a copy under the original
  name or rebuild from all inputs. Verify SBT type, count and names on reopen.
- If the lineage table lacks the taxpath column, tax metagenome with
  bioboxes can exit 1 (TypeError), leaving a header-only profile and any
  earlier kreport. Keep originals. Use fresh paths and a matching table with
  valid taxpath IDs. Check the exit status and data rows in every report.
- In 4.10.0 a search with tiny, partially matching sketches can exit 1
  with "varN <0.0!" (seen with two 4-hash signatures at threshold 0.05).
  Treat any results as incomplete. Keep the originals and avoid that
  comparison. A higher threshold can hide matches and changes the query.
- With no hits, gather can exit 0 without creating or replacing its CSV.
  A failed search can leave an old CSV untouched. Failed reads in sig cat
  can leave a ZIP. Use fresh names and verify diagnostics and member counts.
- These 4.10.0 spellings parse but can exit 1 with AttributeError before
  producing results. Use sketch dna for sketch nt or sketch nucleotide,
  tax for taxonomy, tax genome for tax classify, and lca compare_csv for
  lca compare. A successful help screen alone does not verify execution.
- sourmash --quiet alone exits 1 with TypeError and no result. Use --help.
  In tests, --quiet before sig cat left citation and progress messages on
  stderr. Using sig cat --quiet suppressed both and wrote the same file.

Run a Python script saved as version.py in the working directory
    import sourmash
    print(sourmash.VERSION)
  taf-sourmash python version.py
This prints 4.10.0. sourmash.__version__ raises AttributeError. Core
0.13.0 joins arguments as shell text. Ordinary outer quotes can leave
spaces or code exposed to splitting or shell interpretation. Use trusted
simple paths and script files. Avoid untrusted arguments and python -c.

Select a backend and check resources
  TAFFISH_CONTAINER_BACKEND=docker taf-sourmash sourmash --version
  TAFFISH_CONTAINER_BACKEND=podman taf-sourmash sourmash --version
  TAFFISH_CONTAINER_BACKEND=apptainer taf-sourmash sourmash --version
Use linux/amd64. Native ARM64 exited 139. Docker and Podman need AMD64
emulation on ARM. Apptainer needs a matching AMD64 SIF on Linux.
Use the demo ZIP or get a versioned collection and any matching lineage table
from the provider. Check hashes and parameters. Keep files and sidecars in
the mounted project. Verify with --compile. Python 3.12 and storage clients
are included. Reference databases, Redis/IPFS services and plugins are external.

TAFFISH packaging is Apache-2.0. sourmash is BSD-3-Clause.
Cite Irber et al. (2024), DOI 10.21105/joss.06830, and your data sources.
