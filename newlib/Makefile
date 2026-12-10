all: rebuild-newlib

ifeq ($(NEWLIB_VERSION),)
  $(error Need to set the NEWLIB_VERSION variable to choose which to build.)
endif

ifeq ($(PATCH_VERSION),)
  $(error Need to set the PATCH_VERSION variable to configure the version in the output filename.)
endif

OUT_FOLDER := libtock-newlib-$(NEWLIB_VERSION).$(PATCH_VERSION)
OUT_ZIP    := $(OUT_FOLDER).zip

# Determine which RISC-V toolchain is installed.
ifneq (,$(shell which riscv64-none-elf-gcc 2>/dev/null))
  TOOLCHAIN_rv32i := riscv64-none-elf
else ifneq (,$(shell which riscv32-none-elf-gcc 2>/dev/null))
  TOOLCHAIN_rv32i := riscv32-none-elf
else ifneq (,$(shell which riscv64-elf-gcc 2>/dev/null))
  TOOLCHAIN_rv32i := riscv64-elf
else ifneq (,$(shell which riscv64-unknown-elf-clang 2>/dev/null))
  TOOLCHAIN_rv32i := riscv64-unknown-elf
else ifneq (,$(shell which riscv32-unknown-elf-clang 2>/dev/null))
  TOOLCHAIN_rv32i := riscv32-unknown-elf
else
  TOOLCHAIN_rv32i := riscv64-unknown-elf
endif

newlib-$(NEWLIB_VERSION).tar.gz:
	@echo "Downloading newlib source $(@F)"
	@wget -q -O $@ https://sourceware.mirror.garr.it/newlib/newlib-$(NEWLIB_VERSION).tar.gz

newlib-$(NEWLIB_VERSION): newlib-$(NEWLIB_VERSION).tar.gz
	@echo "Extracting $(<F)"
	@tar -xzf $<
	@touch $@ # Touch so directory appears newer than tarball

newlib-arm-$(NEWLIB_VERSION)-install/arm-none-eabi/lib/libc.a: newlib-$(NEWLIB_VERSION)
	@echo ""
	@echo "=== BEGINNING ARM BUILD =========================="
	@echo ""
	@mkdir -p newlib-arm-$(NEWLIB_VERSION)-out
	@mkdir -p newlib-arm-$(NEWLIB_VERSION)-install
	@echo "Entering directory newlib-arm-$(NEWLIB_VERSION)-out"
	cd newlib-arm-$(NEWLIB_VERSION)-out; ../build-arm.sh ../$< ../newlib-arm-$(NEWLIB_VERSION)-install | tee build-arm.log

newlib-riscv-$(NEWLIB_VERSION)-medlow-install/$(TOOLCHAIN_rv32i)/lib/libc.a: newlib-$(NEWLIB_VERSION)
	@echo ""
	@echo "=== BEGINNING MEDLOW RISC-V BUILD ================"
	@echo ""
	@mkdir -p newlib-riscv-$(NEWLIB_VERSION)-medlow-out
	@mkdir -p newlib-riscv-$(NEWLIB_VERSION)-medlow-install
	@echo "Entering directory newlib-riscv-$(NEWLIB_VERSION)-medlow-out"
	cd newlib-riscv-$(NEWLIB_VERSION)-medlow-out; ../build-riscv.sh ../$< ../newlib-riscv-$(NEWLIB_VERSION)-medlow-install $(TOOLCHAIN_rv32i) medlow | tee build-riscv-medlow.log

newlib-riscv-$(NEWLIB_VERSION)-medany-install/$(TOOLCHAIN_rv32i)/lib/libc.a: newlib-$(NEWLIB_VERSION)
	@echo ""
	@echo "=== BEGINNING MEDANY RISC-V BUILD ================"
	@echo ""
	@mkdir -p newlib-riscv-$(NEWLIB_VERSION)-medany-out
	@mkdir -p newlib-riscv-$(NEWLIB_VERSION)-medany-install
	@echo "Entering directory newlib-riscv-$(NEWLIB_VERSION)-medany-out"
	cd newlib-riscv-$(NEWLIB_VERSION)-medany-out; ../build-riscv.sh ../$< ../newlib-riscv-$(NEWLIB_VERSION)-medany-install $(TOOLCHAIN_rv32i) medany -fPIC | tee build-riscv-medany.log

newlib-riscv-$(NEWLIB_VERSION)-medany-pic-install/$(TOOLCHAIN_rv32i)/lib/libc.a: newlib-$(NEWLIB_VERSION)
	@echo ""
	@echo "=== BEGINNING MEDANY PIC RISC-V BUILD ============"
	@echo ""
	@mkdir -p newlib-riscv-$(NEWLIB_VERSION)-medany-pic-out
	@mkdir -p newlib-riscv-$(NEWLIB_VERSION)-medany-pic-install
	@echo "Entering directory newlib-riscv-$(NEWLIB_VERSION)-medany-pic-out"
	cd newlib-riscv-$(NEWLIB_VERSION)-medany-pic-out; ../build-riscv.sh ../$< ../newlib-riscv-$(NEWLIB_VERSION)-medany-pic-install $(TOOLCHAIN_rv32i) medany -fPIC | tee build-riscv-medany-pic.log

# Helper targets to run this from the docker script incrementally
.PHONY: arm riscv-medlow riscv-medany riscv-medany-pic
arm: newlib-arm-$(NEWLIB_VERSION)-install/arm-none-eabi/lib/libc.a
riscv-medlow: newlib-riscv-$(NEWLIB_VERSION)-medlow-install/$(TOOLCHAIN_rv32i)/lib/libc.a
riscv-medany: newlib-riscv-$(NEWLIB_VERSION)-medany-install/$(TOOLCHAIN_rv32i)/lib/libc.a
riscv-medany-pic: newlib-riscv-$(NEWLIB_VERSION)-medany-pic-install/$(TOOLCHAIN_rv32i)/lib/libc.a

rebuild-newlib: arm riscv-medlow riscv-medany riscv-medany-pic
	@echo ""
	@echo "=== PACKAGING NEWLIB ARTIFACTS ==================="
	@echo ""
	@mkdir -p $(OUT_FOLDER)/arm
	@mkdir -p $(OUT_FOLDER)/riscv
	@mkdir -p $(OUT_FOLDER)/riscv-pic
	@echo "Copying ARM libraries"
	@cp -r newlib-arm-$(NEWLIB_VERSION)-install/arm-none-eabi $(OUT_FOLDER)/arm
	@echo "Copying RISC-V medlow libraries for rv32i"
	@cp -r newlib-riscv-$(NEWLIB_VERSION)-medlow-install/$(TOOLCHAIN_rv32i) $(OUT_FOLDER)/riscv
	@rm -rf $(OUT_FOLDER)/riscv/$(TOOLCHAIN_rv32i)/lib/rv64*
	@echo "Copying RISC-V medany libraries for rv64i"
	@cp -r newlib-riscv-$(NEWLIB_VERSION)-medany-install/$(TOOLCHAIN_rv32i)/lib/rv64* $(OUT_FOLDER)/riscv/$(TOOLCHAIN_rv32i)/lib/
	@echo "Copying RISC-V medany PIC libraries"
	@cp -r newlib-riscv-$(NEWLIB_VERSION)-medany-pic-install/$(TOOLCHAIN_rv32i) $(OUT_FOLDER)/riscv-pic
	@echo "Patching ARM libraries (if needed)"
	@cd $(OUT_FOLDER)/arm/arm-none-eabi; [ -f ../../../newlib-$(NEWLIB_VERSION).patch ] && patch -p1 < ../../../newlib-$(NEWLIB_VERSION).patch || true
	@echo "Patching RISC-V libraries (if needed)"
	@cd $(OUT_FOLDER)/riscv/$(TOOLCHAIN_rv32i); [ -f ../../../newlib-$(NEWLIB_VERSION).patch ] && patch -p1 < ../../../newlib-$(NEWLIB_VERSION).patch || true
	@echo "Patching RISC-V PIC libraries (if needed)"
	@cd $(OUT_FOLDER)/riscv-pic/$(TOOLCHAIN_rv32i); [ -f ../../../newlib-$(NEWLIB_VERSION).patch ] && patch -p1 < ../../../newlib-$(NEWLIB_VERSION).patch || true
	@echo "Copying log files"
	@cp newlib-arm-$(NEWLIB_VERSION)-out/build-arm.log newlib-riscv-$(NEWLIB_VERSION)-medlow-out/build-riscv-medlow.log newlib-riscv-$(NEWLIB_VERSION)-medany-out/build-riscv-medany.log newlib-riscv-$(NEWLIB_VERSION)-medany-pic-out/build-riscv-medany-pic.log $(OUT_FOLDER)
	@zip -r $(OUT_ZIP) $(OUT_FOLDER)
	@echo ""
	@echo "=== FINISHED NEWLIB ZIP =========================="
	@echo ""
	@sha256sum $(OUT_ZIP)
