#!/bin/bash
# Assembles the looper, refreshes the page's patch and index.html, builds the simulated Nova and its tests.
set -e
R=$(cd "$(dirname "$0")/.."; pwd); B=$R/build; S=$B/gearmulator/source; export H8=${H8:-$B/h8/bin/h8300-elf-}
cd "$R/looper"; python3 -c "import build;open('$B/os.bin','wb').write(build.unpack('$B/n2kos2.mid'))"
python3 jumps.py
python3 build.py "$B/n2kos2.mid" "$B/looper_os.bin" "$B/looper.mid"
python3 "$R/source/make_patch.py" "$B/os.bin" "$B/looper_os.bin"; (cd "$R/source" && python3 make.py)
cd "$B"; for f in adc cpu disasm exec periph; do [ -f $f.o ] || g++ -std=c++20 -O2 -I"$S" -I"$S/cpu" -c "$S/cpu/h8300h/$f.cpp" -o $f.o; done
for t in ${1:-srv v3 suite menu bend soak2 mod upd cut rescue tempo links talk live vu step}; do g++ -std=c++20 -O2 -I"$S" -I"$S/cpu" "$R/simulateur/$t.cpp" adc.o cpu.o disasm.o exec.o periph.o -o $t; done
