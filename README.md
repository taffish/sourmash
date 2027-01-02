# sourmash

sourmash creates compact signatures from sequences and compares them with one another or with a reference database.

sourmash is developed by the [sourmash project](https://sourmash.bio/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `sourmash` · `4.10.0-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/sourmash/4.10.0-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/sourmash) and [GHCR](https://github.com/taffish/sourmash/pkgs/container/sourmash).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**sourmash 4.10.0** provides `sourmash` for the command line and `import sourmash` in **Python 3.12.16** through `python`. Put actions such as `sketch` after `sourmash`. Supply your own reference collections.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`.

```sh
taf update
taf install sourmash 4.10.0-r1
```

## Quick Start

Start with a signature at `demo/a.sig` or substitute your own file.

```sh
taf-sourmash-v4.10.0-r1 sourmash sig describe demo/a.sig
```

Read the signature description and sketch metadata in the terminal.

## Usage

### Install and check the command

Refresh your Hub index and install the exact version.

```sh
taf update
taf install sourmash 4.10.0-r1
taf-sourmash --version
taf-sourmash --help
```

For a local checkout with the matching image available, use
`taf install --from .` in the package root. Check the native executable
and preview a command before running a job.

```sh
taf-sourmash -- --version
taf-sourmash -- --help
taf-sourmash --compile sourmash --version
taf-sourmash sourmash sketch dna --help
```

The default executable is `sourmash`. An empty native invocation prints
usage and exits 1. Use `--` to send leading options to sourmash.
The first non-option word selects an executable even after `--`, so
`taf-sourmash sketch dna` asks the runtime to find a program named
`sketch`. Include `sourmash` before its subcommands.

### A self-contained check

Start in a writable project directory with fresh output names.
The helper makes a new `demo` directory and refuses existing files,
directories and symlinks. It generates synthetic text inputs, two
signatures and diagnostic logs, compares the signatures, plots the
matrix and checks a local search. It finishes with `sourmash smoke ok`.

```sh
taf-sourmash /opt/sourmash/share/testdata/sourmash_smoke.sh demo
taf-sourmash sourmash sig describe demo/a.sig
taf-sourmash sourmash sig cat demo/a.sig demo/b.sig -o pair.zip
taf-sourmash sourmash sig grep -l sample pair.zip
taf-sourmash sourmash search demo/a.sig pair.zip --threshold 0.05
```

The ZIP contains both signatures and a manifest. The name list contains
`sample_a` and `sample_b`. Search writes its match table to standard output.
For streaming, pass a signature on standard input to `taf-sourmash sourmash
sig cat -` and keep diagnostics on standard error.

### TAFFISH help

```sh
taf-sourmash-v4.10.0-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/sourmash/4.10.0-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Local inputs and outputs

The first example needs a compressed input file. The next two use two
existing, compatible k=31 signatures and a writable output directory.

```sh
taf-sourmash sourmash sketch dna -p k=31,scaled=1000 -o sample.sig sample.fna.gz
taf-sourmash sourmash compare A.sig B.sig -k 31 -o distances.cmp
taf-sourmash sourmash plot distances.cmp --labels
```

Keep the NumPy matrix `distances.cmp` and its label file
`distances.cmp.labels.txt` together. Plotting uses the headless Agg backend
and writes PNG files in the working directory. Compare uses a similarity
metric by default. In 4.10.0, `--abundance-bray-curtis` selects a different
similarity for scaled signatures with abundance counts. Combining it with
`--ignore-abundance`, `--containment` or `--ani` fails.

| Task | Upstream commands or resources | What to check |
| --- | --- | --- |
| Create or convert signatures | `sketch`, `sig ingest`, `sig export` | Check parameters, record counts and names. A format conversion can omit metadata. |
| Select or transform | `sig grep`, `sig check`, `sig extract`, `sig cat` and related operations | `grep -l` lists distinct matched names. CSV rows can repeat. A failed picklist check can leave a missing-item report. |
| Build local collections | `index`, `sig collect`, `sig manifest` | Check member counts and reopen the collection. Retain referenced files and relative paths. |
| Query | `search`, `prefetch`, `gather`, `multigather` | Supply compatible local signatures and a database. Inspect thresholds, the exit code and any output rows. |
| Label records | `tax` and `lca` | Supply compatible identifiers and a versioned lineage table. Check joins before using downstream reports. |
| Python and storage | `python`, `python3`, `storage convert` | Use script files. Remote endpoints, access and service configuration belong to the user. |

Use a fresh output directory per run. Plain signature and matrix outputs
can overwrite files. ZIP and SQLite collections can append entries.
A directory output can create compressed members. Keep all members of a
RocksDB directory and any hidden `.sbt.*` directory next to its SBT JSON
descriptor. Copy complete collections before append, migration or
conversion. Verify that the result reopens and contains the intended
records. Preserve originals until this check succeeds.

## Technical Details

Release: [v4.10.0-r1](https://github.com/taffish/sourmash/tree/v4.10.0-r1) · [Package manifest](https://github.com/taffish/sourmash/blob/4293b5b27beb1433743a4fdc3e4cefb0dabb5d09/taffish.toml) · Image: `ghcr.io/taffish/sourmash:4.10.0-r1`

<details>
<summary>Package overview</summary>

TAFFISH tool package **sourmash 4.10.0-r1** runs the upstream command and
Python API for working with MinHash and FracMinHash signatures. The image
is `ghcr.io/taffish/sourmash:4.10.0-r1` for `linux/amd64`.

</details>

<details>
<summary>Platforms and external resources</summary>

Choose one backend available on the host.

```sh
TAFFISH_CONTAINER_BACKEND=docker taf-sourmash sourmash --version
TAFFISH_CONTAINER_BACKEND=podman taf-sourmash sourmash --version
TAFFISH_CONTAINER_BACKEND=apptainer taf-sourmash sourmash --version
```

Docker and Podman request `--platform linux/amd64`. Both require AMD64
emulation on an ARM host. Native Linux ARM64 failed during packaging
with exit 139 on import or command shutdown, even when the version was
printed. Use Linux AMD64 if emulation is unavailable. Apptainer uses a
matching AMD64 SIF on Linux. Allow writes to the project output directory
and temporary storage for caches. The interpreter disables user site
packages and bytecode writes. OpenMP and OpenBLAS default to one thread.

For local checks, the demo creates a small collection offline. For other
uses, obtain a compatible signature collection and any matching taxonomy
table from the data provider. Verify checksums, version, molecule type,
k, scaling and identifiers. Put the files and their companions under the
mounted project path. Check visibility using `--compile` and pass paths
explicitly. No reference databases, taxonomy collections, third-party
sourmash plugins, Redis or IPFS services are included. Using a client
with an outside service can transmit data to that endpoint.

</details>

## Troubleshooting

### Limits and diagnostics

**Converting SBT storage.** Work on a complete copy of the SBT JSON
descriptor and its companion storage. Give `storage convert` a new ZIP
path. With an existing ZIP that lacked all three required members, the
command rewrote the source JSON to point to that ZIP, then exited 1.
The ZIP itself was unchanged. The command reported that it had saved
the index before it failed. In a separate test, a missing source descriptor
left an empty 22-byte ZIP.

On failure, restore the original descriptor and its matching storage
together. After converting a fresh copy, check the exit status and the
storage path in the JSON. Verify that the ZIP contains every file named
by the nodes and signatures. The new ZIP in the test contained all three,
with contents matching the source files.

**A path mistaken for a name or pattern.** With one positional argument
and no `--from-file` list, `sig rename` takes that argument as the new
name. If you supply only the input path, it loads zero signatures. In
the test, it left that file intact, overwrote a separate existing `.sig`
output with `[]` and exited 0. An explicit empty name after the path is
a separate argument. That test loaded one record and gave it a blank name.

Give `sig rename` the input path followed by a separate name. Use a new
output path and check the record count and names. For `sig grep`, put
the pattern before the input path. With one positional argument and no
`--from-file`, it takes the argument as the pattern and has no input.
In that case `--count` exited 0 without printing a count.

**Appending to an SBT ZIP.** If you copy `tree.sbt.zip` to `edit.sbt.zip`,
the name no longer matches the internal descriptor `tree.sbt.json`.
The copy can still open, but `index --append` can exit 0 and leave it
with two descriptors. In the test, both original signatures and the
new one were still inside the ZIP. On reopening it, `sig fileinfo --json-out`
reported `ZipFileLinearIndex` and zero signatures. `sig describe` listed none.

Keep the original index and inputs. In another directory, append to a
copy with the original, matching name. If you already appended to a
renamed copy, start again from the untouched index or rebuild in a new
location from all inputs. Reopen the result with `sig fileinfo --json-out`
to verify the `SBT` type and the expected count. Check the names with
`sig describe`. Both the same-name copy and the rebuild yielded all three
signatures in the test.

**Partial reports.** When `tax metagenome` writes `bioboxes` output, a
missing `taxpath` column in the lineage table can cause a `TypeError`
and exit 1. The profile can contain only metadata and a header. If you
also requested `kreport`, that file may already exist with blank IDs.
Treat the run as incomplete. Keep the original files, use a matching
table with valid `taxpath` identifiers and rerun in a new directory.
Check the exit status and verify the data rows and IDs in each report.

**Mash JSON imports.** Without `--csv`, `sig ingest` and its alias
`sig import` read only `sketches[0]` from each Mash JSON file. Both can
exit 0 and report saving one signature without warning that they skipped
the remaining sketches. Keep the originals. Split copies into separate
JSON files with one sketch each, import them together to a fresh path,
and compare the count and hash values against the originals. In a test
with two sketches, the single file yielded just the first. Separate
files preserved both. The multi-file `sig ingest --csv` check also
preserved both input records.

**Legacy CSV imports.** The help for `import_csv` says output defaults
to stdout. Omitting `-o` can produce a saving message and exit 0 with
empty stdout and no output file. Keep the CSV and repeat with `-o -`
for stdout or `-o` followed by a new file path. Read back the signatures
and check counts and hash values. Both explicit destinations produced
identical results in the test.

**Manifest format.** The `sig collect` option help lists CSV as the
default. Omitting `-F` produces a SQLite manifest (`sql`). Use `-F csv`
for a text manifest. Check the file header, row count and source paths
before passing it to a reader. Keep the referenced collections in place.

**Quiet mode.** `sourmash --quiet` alone exits 1 with `TypeError` and
writes no result. Supply a command or use `sourmash --help` for usage.
In the `sig cat` test, placing `--quiet` before `sig cat` still printed
the citation and progress to stderr. Placing it after the subcommand
(`sig cat --quiet`) suppressed both. The output files matched byte for byte.

**Small search inputs.** With a four-hash query and a partially matching
four-hash signature, `search --threshold 0.05` exited 1 with
`ValueError: Error: varN <0.0!` in the unmodified 4.10.0 runtime and the
wrapper. Treat results as incomplete and retain the originals. Avoid
relying on tiny sketches for this comparison. The larger bundled example
works at the same threshold. A higher threshold can skip the partial
match and changes the query. Never interpret a failed search as zero hits.

**Output freshness.** With no matches, `gather` can exit 0 without
creating or replacing a requested CSV. A failed `search` can leave an old
CSV untouched. A failed `sig cat` read can leave a ZIP even when no
signatures were loaded. Use fresh names. Verify diagnostics, actual
members and timestamps before accepting an output.

**Command spelling.** These parser entries can show help but fail on
execution in 4.10.0. The native command and the wrapper both exit 1
with `AttributeError` before producing results. Keep the arguments and
use the tested spelling in the right column.

| Failing spelling | Tested spelling |
| --- | --- |
| `sketch nt` or `sketch nucleotide` | `sketch dna` |
| `taxonomy` (tested with `summarize`) | `tax` |
| `tax classify` | `tax genome` |
| `lca compare` | `lca compare_csv` |

**Python and shell arguments.** Create `version.py` in the working
directory with these two lines.

```python
import sourmash
print(sourmash.VERSION)
```

```sh
taf-sourmash python version.py
```

This prints `4.10.0`. The upstream module raises `AttributeError` for
`sourmash.__version__`. Independently, TAFFISH Core 0.13.0 joins arguments
into shell text. Ordinary outer quotes are consumed by the calling shell.
A path with spaces can split, and code passed to `python -c` can be
interpreted by a shell before Python starts. Prefer trusted simple paths
and script files, inspect `--compile` and keep untrusted text out of
command arguments.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: BSD-3-Clause.

### Distribution and attribution

The image installs the [official PyPI distribution](https://pypi.org/project/sourmash/4.10.0/)
with the storage extra, matching the
[upstream release](https://github.com/sourmash-bio/sourmash/releases/tag/v4.10.0).
It uses Python 3.12, the wheel's Rust library, NumPy, SciPy, matplotlib,
screed, CFFI and Redis/IPFS clients. The base image and sourmash wheel
are pinned by digest. Other dependencies can change on rebuild. See
`/opt/sourmash/share/doc/sourmash` for the install report, installed
versions and Debian package list. See the
[upstream documentation](https://sourmash.readthedocs.io/) for the API.

TAFFISH packaging is licensed under [Apache-2.0](LICENSE).
Upstream sourmash is BSD-3-Clause. Its copyright, conditions,
disclaimer and smhasher notice are included in
`/opt/sourmash/lib/python3.12/site-packages/sourmash-4.10.0.dist-info/licenses/LICENSE`.
Cite [Irber et al., JOSS 9(98), 6830 (2024)](https://joss.theoj.org/papers/10.21105/joss.06830)
and the resources you use. For earlier work see
[Brown and Irber (2016)](https://doi.org/10.21105/joss.00027).

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
