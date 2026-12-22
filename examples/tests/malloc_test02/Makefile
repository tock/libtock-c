# Makefile for user application

# Specify this directory relative to the current application.
TOCK_USERLAND_BASE_DIR = ../../..

# Which files to compile.
C_SRCS := $(wildcard *.c)

# This test checks the behavior of malloc itself. Compilers know malloc's
# semantics, and may otherwise remove an allocation whose memory is never used
# and assume that it succeeded. Treat malloc as an ordinary function instead.
#
# This only applies to this app's own object files. `private` prevents the flag
# from propagating to prerequisites, namely the shared libtock libraries.
build/%.o: private override CFLAGS += -fno-builtin-malloc

# Include userland master makefile. Contains rules and flags for actually
# building the application.
include $(TOCK_USERLAND_BASE_DIR)/AppMakefile.mk
