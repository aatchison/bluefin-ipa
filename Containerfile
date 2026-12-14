# CI passes a digest reference (image@sha256:...) that it has already verified
# against ublue-os.pub, so the build uses exactly the bytes that were checked.
# A tag here is only for local builds, which are never signed or pushed.
ARG BASE_REF="ghcr.io/ublue-os/bluefin-dx:latest"

FROM ${BASE_REF}

# Which image family this is. build.sh keys desktop-only packages off it, since
# ucore is a headless server image and has no use for a GUI terminal.
ARG VARIANT="bluefin"

COPY build_files/ /ctx/

# `bootc container lint`, not `ostree container commit`. The latter is
# deprecated (it says so in the build log) and refuses to run on a base with
# no /sysroot/ostree/repo -- which is what ucore-hci:stable became with FCOS
# 45.20261118: "error: Not in an ostree-based container environment". The lint
# is the documented replacement and a real gate: its errors fail the build.
# Warnings do not, deliberately -- the ucore base trips one on its own, so
# --fatal-warnings would hand upstream a way to break the nightly build.
# --no-truncate keeps the full warning list in the CI log, so a new one is
# visible before a bootc release promotes it to an error.
RUN --mount=type=cache,dst=/var/cache/libdnf5,sharing=locked \
    /ctx/build.sh "${VARIANT}" && \
    rm -rf /ctx && \
    bootc container lint --no-truncate
