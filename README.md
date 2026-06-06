# taf-sourmash

TAFFISH wrapper for sourmash 4.9.4, a command-line and Python toolkit for
k-mer sketching, FracMinHash/MinHash comparison, search, gather, metagenome
analysis, and taxonomy-aware workflows.

## Package Identity

- name: `sourmash`
- command: `taf-sourmash`
- version: `4.9.4-r1`
- kind: `tool`
- image: `ghcr.io/taffish/sourmash:4.9.4-r1`
- upstream: sourmash tag/release `v4.9.4`
- runtime version: `sourmash 4.9.4`
- default upstream command: `sourmash`
- native platforms: `linux/amd64`
- app license: Apache-2.0
- upstream license: BSD-3-Clause

## Upstream Choice

This app packages the official sourmash 4.9.4 Python distribution:

- <https://github.com/sourmash-bio/sourmash/releases/tag/v4.9.4>
- <https://pypi.org/project/sourmash/4.9.4/>
- <https://sourmash.readthedocs.io/>

The Dockerfile installs `sourmash[storage]==4.9.4` while requiring the
`sourmash` package itself to come from an official wheel. This fails early if a
platform would need an unplanned sourmash source build. sourmash is a Python CLI
with a Rust native core; users do not need Rust at runtime, and the final image
does not include `cargo` or `rustc`.

The packaged `storage` extra provides Python client dependencies for optional
remote storage backends. It does not start or bundle Redis, IPFS, or other
external services.

## Platform Support

This release is native `linux/amd64` only. The Docker and Podman wrapper
requests `--platform linux/amd64`, so arm64 hosts can run it through amd64
emulation. That is not native `linux/arm64` support. An arm64 build was checked
during packaging, but the sourmash runtime segfaulted under local Docker/QEMU
validation, so r1 deliberately does not publish an arm64 image.

## Installation

Install from the public TAFFISH Hub index:

```sh
taf update
taf install sourmash
```

Install the exact release:

```sh
taf install sourmash 4.9.4-r1
```

For local testing before public publication:

```sh
taf install --from .
```

## Basic Usage

Show TAFFISH wrapper help and version:

```sh
taf-sourmash --help
taf-sourmash --version
```

Show upstream sourmash help and runtime version:

```sh
taf-sourmash -- --help
taf-sourmash -- --version
taf-sourmash sourmash --version
```

Create DNA sketches:

```sh
taf-sourmash sourmash sketch dna \
  -p k=31,scaled=1000 \
  -o sample.sig \
  sample.fna.gz
```

Compare signatures and plot a clustered matrix:

```sh
taf-sourmash sourmash compare *.sig -k 31 -o distances.cmp
taf-sourmash sourmash plot distances.cmp --labels
```

Search a query signature against local signature databases:

```sh
taf-sourmash sourmash search query.sig genomes.sig.zip --threshold 0.05
```

Run gather against a local reference collection:

```sh
taf-sourmash sourmash gather metagenome.sig gtdb-rs214.sig.zip -o gather.csv
```

Use the Python API in the same runtime:

```sh
taf-sourmash python -c 'import sourmash; print(sourmash.__version__)'
```

## Command Mode

The default command is `sourmash`. Because this is a normal tool app with
command mode enabled, the first non-option argument is treated as a command
inside the same container.

Recommended patterns:

```sh
taf-sourmash -- --version
taf-sourmash sourmash sketch dna ...
taf-sourmash python -c 'import sourmash'
```

For upstream subcommands such as `sketch`, `compare`, `plot`, `search`,
`gather`, `index`, `prefetch`, `multigather`, `sig`, and `tax`, prefer
`taf-sourmash sourmash <subcommand> ...`. Writing `taf-sourmash sketch ...`
would ask TAFFISH command mode to run an executable named `sketch`, which is
not the same thing.

Use `--` when passing option-leading arguments to the default `sourmash`
command:

```sh
taf-sourmash -- --help
taf-sourmash -- --version
```

## Databases And Large Resources

sourmash itself is packaged, but production signature databases and taxonomy
resources are not bundled. Large resources should be downloaded, versioned, and
stored explicitly by the user or project, for example:

```text
/project/databases/sourmash/gtdb-rs214/gtdb-rs214-k31.zip
/project/databases/sourmash/gtdb-rs214/lineages.csv.gz
```

Pass those paths directly to sourmash commands:

```sh
taf-sourmash sourmash gather sample.sig \
  /project/databases/sourmash/gtdb-rs214/gtdb-rs214-k31.zip \
  -o sample.gather.csv
```

Recommended provenance for external resources:

- database name and upstream source
- database release or build date
- k-mer size, scaled value, molecule type, and sketch parameters
- download/build command
- checksum or manifest of the database file
- taxonomy/lineage file version when using `sourmash tax`

Network-based download or remote storage workflows are outside the smoke test.
For reproducible TAFFISH runs, prefer local `.sig`, `.zip`, `.sqldb`, manifest,
and lineage files passed by path.

## Packaged Runtime

The image includes:

- `sourmash 4.9.4`
- Python 3.12 runtime
- sourmash base dependencies: screed, cffi, numpy, scipy, matplotlib, and
  related packages
- sourmash storage-extra client libraries: redis and ipfshttpclient
- common compression/runtime utilities needed for local FASTA/FASTQ and plot
  workflows

The Rust core is provided through the official sourmash wheel. Rust build tools
are not part of the final runtime image.

## Boundaries

This app does not bundle GTDB, GenBank, SRA, or other production signature
collections; does not download reference databases during smoke; does not run
Redis/IPFS services; does not install optional third-party sourmash plugins such
as branchwater, betterplot, or directsketch; and does not replace a full
metagenomics workflow with explicit provenance.

Plugins and external services can still be used by building a derived image or
by mounting local resources and service endpoints as appropriate.

## Smoke Coverage

Smoke tests are offline and self-contained. They check:

- exact sourmash package/runtime version
- Python imports for sourmash and key runtime dependencies
- upstream help for core command groups
- tiny FASTA sketching with `sourmash sketch dna`
- signature description with `sourmash sig describe`
- pairwise comparison with `sourmash compare`
- plot generation with `sourmash plot`
- local signature search with `sourmash search`

Smoke intentionally does not download or query remote signature databases.

## Citation

For sourmash v4, cite:

Pierce-Ward et al. sourmash v4: A multitool to quickly search, compare, and
analyze genomic and metagenomic data sets. Journal of Open Source Software
9(98):6830 (2024). DOI: <https://doi.org/10.21105/joss.06830>

For historical sourmash work, also see Brown and Irber, Journal of Open Source
Software 1(5):27 (2016), DOI: <https://doi.org/10.21105/joss.00027>.
