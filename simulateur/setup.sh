#!/bin/bash
# Prepares build/ (never committed): H8 assembler, processor core, simulated Nova, looper.
# usage: simulateur/setup.sh path/to/n2kos2.mid     (Novation's official OS 2.0 file, supplied by its owner)
# Needs: git, g++ (C++20), make, texinfo, curl, python3. The core is Gearmulator's (GPL v3), fetched, not copied here.
set -e
R=$(cd "$(dirname "$0")/.."; pwd); B=$R/build; mkdir -p "$B"; cp "$1" "$B/n2kos2.mid"; cd "$B"
if [ -z "$H8" ]; then
 if [ ! -x h8/bin/h8300-elf-as ]; then
  curl -fL https://ftp.gnu.org/gnu/binutils/binutils-2.42.tar.xz | tar xJ; mkdir -p bu; (cd bu && ../binutils-2.42/configure --target=h8300-elf --disable-nls --disable-gdb --disable-werror --disable-gprofng --prefix="$B/h8" && make -j"$(nproc)" MAKEINFO=true && make install MAKEINFO=true) >bu.log
 fi; export H8=$B/h8/bin/h8300-elf-
fi
C=ad02e303ac2a390243de8136ef15ba2b14eba2b9
if [ ! -d gearmulator/source ]; then git init -q gearmulator; git -C gearmulator fetch -q --depth 1 --filter=blob:none https://github.com/dsp56300/gearmulator.git $C
 git -C gearmulator sparse-checkout set source/cpu; git -C gearmulator checkout -q FETCH_HEAD; fi
"$R/simulateur/build.sh"
