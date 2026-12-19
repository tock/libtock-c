###
### Dockerfile to build libtock-newlib-4.6.0-g06add56f
###

FROM debian:forky

LABEL maintainer="Tock Project Developers <tock-dev@googlegroups.com>"
LABEL version="0.1"
LABEL description="Dockerfile to build libtock-c newlib 4.6.0-g06add56f."

# Disable Prompt During Packages Installation
ARG DEBIAN_FRONTEND=noninteractive
# Update Ubuntu Software repository
RUN apt update

# Install our toolchains
RUN apt install -y gcc-arm-none-eabi gcc-riscv64-unknown-elf

# Install needed tools
RUN apt install -y git build-essential wget rsync texinfo zip

# Use the pinned libtock-c build scripts and newlib snapshot from docker-create.sh
ADD libtock-c.tar /
COPY newlib-4.6.0-g06add56f.tar.gz libtock-c/newlib/

# Actually build the toolchain
RUN cd libtock-c/newlib && make arm NEWLIB_VERSION=4.6.0-g06add56f
RUN cd libtock-c/newlib && make riscv-medlow NEWLIB_VERSION=4.6.0-g06add56f
RUN cd libtock-c/newlib && make riscv-medany NEWLIB_VERSION=4.6.0-g06add56f
RUN cd libtock-c/newlib && make NEWLIB_VERSION=4.6.0-g06add56f
