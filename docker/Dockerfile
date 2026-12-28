ARG SOURMASH_VERSION=4.10.0
ARG DEBIAN_MIRROR=https://deb.debian.org/debian
ARG DEBIAN_SECURITY_MIRROR=https://deb.debian.org/debian-security
ARG PIP_INDEX_URL=https://pypi.org/simple

FROM python:3.12-slim-bookworm@sha256:632b142d1919e68b62ff253ce73cec78dc0ea7ae7809f096f50e36311ac3d0b2 AS builder

ARG SOURMASH_VERSION
ARG PIP_INDEX_URL
ARG TARGETARCH

ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PIP_NO_CACHE_DIR=1
ENV PIP_DEFAULT_TIMEOUT=120
ENV PIP_RETRIES=5
ENV PIP_INDEX_URL=${PIP_INDEX_URL}
ENV PYTHONNOUSERSITE=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV MPLBACKEND=Agg
ENV XDG_CACHE_HOME=/tmp

# Use the official 4.10.0 wheels only. A mirror must serve identical bytes.
# Transitive versions can move. Inspect the install report and frozen list
# before rebuilding with a replacement index or updating either wheel hash.
RUN set -eu; \
    case "${TARGETARCH}" in \
      amd64) digest=b4fd950520800e3456ba65f0e199312ddc009b2961d0f8663baebcf3c3633996 ;; \
      arm64) digest=2478244e21234fb69d430edd413b56f422429156bc1adeec115d391324a87462 ;; \
      *) exit 1 ;; \
    esac; \
    python -m venv /opt/sourmash; \
    export PATH="/opt/sourmash/bin:${PATH}"; \
    doc=/opt/sourmash/share/doc/sourmash; \
    mkdir -p "$doc" /opt/sourmash/share/testdata; \
    python -m pip install --no-compile --upgrade pip setuptools wheel; \
    python -m pip download --no-deps --only-binary=:all: -d /tmp/wheel "sourmash==${SOURMASH_VERSION}"; \
    set -- /tmp/wheel/sourmash-*.whl; test "$#" -eq 1; \
    printf '%s  %s\n' "$digest" "$1" | sha256sum -c -; \
    python -m pip install --no-compile --report "$doc/install.json" "${1}[storage]"; \
    python -m pip check; \
    python -m pip freeze --all > "$doc/requirements.freeze.txt"; \
    printf '%s\n' "${SOURMASH_VERSION}" > "$doc/VERSION"

COPY docker/sourmash_smoke.sh /opt/sourmash/share/testdata/sourmash_smoke.sh

RUN chmod 0755 /opt/sourmash/share/testdata/sourmash_smoke.sh

FROM python:3.12-slim-bookworm@sha256:632b142d1919e68b62ff253ce73cec78dc0ea7ae7809f096f50e36311ac3d0b2

ARG SOURMASH_VERSION
ARG DEBIAN_MIRROR
ARG DEBIAN_SECURITY_MIRROR

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONNOUSERSITE=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV MPLBACKEND=Agg
ENV OPENBLAS_NUM_THREADS=1
ENV OMP_NUM_THREADS=1
ENV XDG_CACHE_HOME=/tmp
ENV PATH=/opt/sourmash/bin:/usr/local/bin:/usr/bin:/bin
ENV SOURMASH_HOME=/opt/sourmash
ENV SOURMASH_TESTDATA=/opt/sourmash/share/testdata

# Use signed bookworm indexes. With a different mirror or after an update,
# compare the installed package list and rerun the offline checks.
RUN set -eux; \
    sed -i \
      -e "s|http://deb.debian.org/debian-security|${DEBIAN_SECURITY_MIRROR}|g" \
      -e "s|http://deb.debian.org/debian|${DEBIAN_MIRROR}|g" \
      /etc/apt/sources.list.d/debian.sources; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=5 update \
       && apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            bash \
            bzip2 \
            ca-certificates \
            fontconfig \
            fonts-dejavu-core \
            gzip \
            libgomp1 \
            libstdc++6 \
            xz-utils; then \
        break; \
      fi; \
      if [ "$attempt" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/sourmash /opt/sourmash

# Leave plotting and full file checks to runtime smoke on the final image.
RUN set -eu; \
    test -x "$SOURMASH_TESTDATA/sourmash_smoke.sh"; \
    python -c 'import sourmash, screed, numpy, scipy, matplotlib, cffi, redis, ipfshttpclient, sys; assert sourmash.VERSION == sys.argv[1]' "$SOURMASH_VERSION"; \
    version=$(sourmash --version 2>&1); test "$version" = "sourmash $SOURMASH_VERSION"; \
    sourmash --help >/dev/null; \
    python -c 'import sourmash; m = sourmash.MinHash(10, 21); m.add_hash(7); assert list(m.hashes) == [7]'; \
    dpkg-query -W > /opt/sourmash/share/doc/sourmash/debian-packages.txt

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=sourmash
