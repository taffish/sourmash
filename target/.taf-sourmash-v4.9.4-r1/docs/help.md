taf-sourmash 4.9.4-r1

TAFFISH tool app for sourmash, a k-mer sketching, comparison, search,
gather, and taxonomy analysis toolkit. The default upstream command is
sourmash.

Usage:
  taf-sourmash sourmash sketch dna -p k=31,scaled=1000 -o sample.sig sample.fna.gz
  taf-sourmash sourmash compare *.sig -k 31 -o distances.cmp
  taf-sourmash sourmash plot distances.cmp --labels
  taf-sourmash sourmash search query.sig local-db.sig.zip
  taf-sourmash --help
  taf-sourmash --version

Wrapper options:
  --help       Show this TAFFISH help text.
  --version    Show the TAFFISH package version.
  --compile    Print generated shell instead of running it.
  --           Pass following option-leading arguments to sourmash.

Default upstream command: sourmash

Upstream help and version:
  taf-sourmash -- --help
  taf-sourmash -- --version
  taf-sourmash sourmash --version
  taf-sourmash sourmash sketch dna --help
  taf-sourmash sourmash gather --help
  taf-sourmash sourmash tax --help

Common workflows:
  Create DNA sketches:
    taf-sourmash sourmash sketch dna \
      -p k=31,scaled=1000 \
      -o sample.sig \
      sample.fna.gz

  Compare and plot signatures:
    taf-sourmash sourmash compare *.sig -k 31 -o distances.cmp
    taf-sourmash sourmash plot distances.cmp --labels

  Search against a local signature database:
    taf-sourmash sourmash search query.sig /db/sourmash/gtdb-rs214-k31.zip

  Gather metagenome members from a local collection:
    taf-sourmash sourmash gather metagenome.sig /db/sourmash/gtdb-rs214-k31.zip -o gather.csv

  Use the Python API:
    taf-sourmash python -c 'import sourmash; print(sourmash.__version__)'

Command mode:
  The first non-option argument is treated as a command inside the same app
  environment. For sourmash subcommands, prefer:
    taf-sourmash sourmash <subcommand> ...
  Do not write taf-sourmash sketch ... unless there is an executable named
  sketch in the container. Use -- for option-leading arguments to the default
  sourmash command.

Packaged runtime:
  sourmash 4.9.4, Python 3.12, the official wheel-provided Rust native core,
  core scientific Python dependencies, matplotlib plotting support, and the
  storage-extra Python client libraries for Redis/IPFS-compatible workflows.

Platform:
  Native linux/amd64 only. Docker and Podman runs request --platform
  linux/amd64 through the TAFFISH wrapper. On arm64 hosts this is amd64
  emulation, not native arm64 support.

Databases and resources:
  Production signature databases, taxonomy/lineage files, GTDB/GenBank/SRA
  collections, and project references are not bundled. Store them in a project
  database directory, record their release/checksums, and pass their paths
  explicitly to search, gather, tax, prefetch, or multigather commands.

Boundaries:
  This app does not download databases during smoke, run external Redis/IPFS
  services, install sourmash plugins such as branchwater/betterplot/directsketch,
  or manage workflow provenance. Use local database paths for reproducible runs.

Smoke:
  Smoke is offline and self-contained. It checks version/imports/help plus a
  tiny FASTA workflow covering sketch dna, sig describe, compare, plot, and
  local search.

License and citation:
  TAFFISH packaging files are Apache-2.0. Upstream sourmash is BSD-3-Clause.
  Cite sourmash v4, DOI 10.21105/joss.06830, and cite the external databases
  used in each analysis.
