ARG SOURMASH_VERSION=4.9.4
ARG DEBIAN_MIRROR=http://deb.debian.org/debian
ARG DEBIAN_SECURITY_MIRROR=http://deb.debian.org/debian-security
ARG PIP_INDEX_URL=https://pypi.org/simple

FROM python:3.12-slim-bookworm AS builder

ARG SOURMASH_VERSION
ARG PIP_INDEX_URL

ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PIP_NO_CACHE_DIR=1
ENV PIP_DEFAULT_TIMEOUT=120
ENV PIP_RETRIES=5
ENV PIP_INDEX_URL=${PIP_INDEX_URL}
ENV PYTHONNOUSERSITE=1
ENV MPLBACKEND=Agg
ENV XDG_CACHE_HOME=/tmp

RUN set -eux; \
    python -m venv /opt/sourmash; \
    /opt/sourmash/bin/python -m pip install --upgrade pip setuptools wheel; \
    /opt/sourmash/bin/python -m pip install --only-binary=sourmash "sourmash[storage]==${SOURMASH_VERSION}"; \
    /opt/sourmash/bin/python -m pip check; \
    mkdir -p /opt/sourmash/share/doc/sourmash /opt/sourmash/share/testdata; \
    /opt/sourmash/bin/python -m pip freeze --all > /opt/sourmash/share/doc/sourmash/requirements.freeze.txt; \
    printf "%s\n" "${SOURMASH_VERSION}" > /opt/sourmash/share/doc/sourmash/VERSION

COPY docker/sourmash_smoke.sh /opt/sourmash/share/testdata/sourmash_smoke.sh

RUN set -eux; \
    chmod 0755 /opt/sourmash/share/testdata/sourmash_smoke.sh; \
    export PATH="/opt/sourmash/bin:${PATH}"; \
    test "$(python -c 'import importlib.metadata as md; print(md.version("sourmash"))')" = "${SOURMASH_VERSION}"; \
    python -c 'import importlib.metadata as md; import sourmash, screed, numpy, scipy, matplotlib, cffi, redis, ipfshttpclient; print(md.version("sourmash"))' | grep -Fx "${SOURMASH_VERSION}" >/dev/null; \
    sourmash --version 2>&1 | grep -Fx "sourmash ${SOURMASH_VERSION}" >/dev/null; \
    sourmash --help 2>&1 | grep -F "sourmash" >/dev/null; \
    /opt/sourmash/share/testdata/sourmash_smoke.sh /tmp/taf-sourmash-build-check; \
    rm -rf /tmp/taf-sourmash-build-check

FROM python:3.12-slim-bookworm

ARG DEBIAN_MIRROR
ARG DEBIAN_SECURITY_MIRROR

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONNOUSERSITE=1
ENV MPLBACKEND=Agg
ENV OPENBLAS_NUM_THREADS=1
ENV OMP_NUM_THREADS=1
ENV XDG_CACHE_HOME=/tmp
ENV PATH=/opt/sourmash/bin:/usr/local/bin:/usr/bin:/bin
ENV SOURMASH_HOME=/opt/sourmash
ENV SOURMASH_TESTDATA=/opt/sourmash/share/testdata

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

RUN set -eux; \
    test "$(python -c 'import importlib.metadata as md; print(md.version("sourmash"))')" = "4.9.4"; \
    python -c 'import importlib.metadata as md; import sourmash, screed, numpy, scipy, matplotlib, cffi, redis, ipfshttpclient; print(md.version("sourmash"))' | grep -Fx "4.9.4" >/dev/null; \
    sourmash --version 2>&1 | grep -Fx "sourmash 4.9.4" >/dev/null; \
    sourmash --help 2>&1 | grep -F "sourmash" >/dev/null; \
    /opt/sourmash/share/testdata/sourmash_smoke.sh /tmp/taf-sourmash-runtime-check; \
    rm -rf /tmp/taf-sourmash-runtime-check

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=sourmash
