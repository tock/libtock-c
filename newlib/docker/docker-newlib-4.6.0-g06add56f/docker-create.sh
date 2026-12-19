#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# The __call_exitprocs fix for _REENT_SMALL is newer than the 4.6.0 release.
commit=06add56f7c191aec6c13967e2286d8da6700fd19
version=4.6.0-g${commit:0:8}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Fetch on the host so no SSH credentials are needed in the image.
git init -q --bare "$tmp/upstream"
git -C "$tmp/upstream" fetch --depth=1 --no-tags \
    git@github.com:RTEMS/sourceware-mirror-newlib-cygwin.git "$commit"
mkdir "$tmp/build"
git -C "$tmp/upstream" archive --format=tar.gz --prefix="newlib-$version/" \
    "$commit" > "$tmp/build/newlib-$version.tar.gz"

# Fetch the same libtock-c build scripts as the 4.6.0 release.
libtock_commit=ec5030b2e20a13546568ab9a17d28633e180b198
git -C "$tmp/upstream" fetch --depth=1 --no-tags \
    git@github.com:tock/libtock-c.git "$libtock_commit"
git -C "$tmp/upstream" archive --prefix=libtock-c/ "$libtock_commit" newlib \
    > "$tmp/build/libtock-c.tar"

docker build -t libtock-c-newlib-$version -f Dockerfile "$tmp/build"
id=$(docker create libtock-c-newlib-$version)
docker cp $id:/libtock-c/newlib/libtock-newlib-$version.zip libtock-newlib-$version.zip
