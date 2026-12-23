# Compagnon Nova II: notes for Claude

Two things for the **Novation Nova II keyboard** (OS 2.0, abandoned by its maker): a one-page editor/librarian in the browser, and a MIDI looper added to the synth's own OS.
The owner, Simon, writes in French: answer in short, plain French, no jargon. He owns the synth, with the 24-voice expansion.

**State: everything passes on a simulated Nova. Nothing has ever run on a real one.** Say so whenever it matters.

## Rules from the owner
- Keep it simple: no pile of submenus, no complicated buttons. A looper that replays what was played, done very cleanly.
- Order of work on the real synth: new power supply, then a full backup, then reinstall the *official* OS through the MUTE key, and only then the looper. The page enforces the last step (`localStorage nova2.safe`): never loosen it.
- Never commit Novation's files: `n2kos2.mid`, OS images, full disassemblies, or the maker's SysEx documents Simon was given. We publish our changes only; each owner supplies his own `n2kos2.mid`. `build/` is ignored for that reason.
- Licence CC0 for our work. The simulator's processor core is Gearmulator's (GPL v3): fetched by `setup.sh`, never copied here.

## Where things are
- `source/src.html`: the page (vanilla JS, one file, Chrome/Edge, works from file://). `source/make.py` builds `index.html`: edit the source, never `index.html`.
- `source/params.json`: `P` = [group, name, NRPN msb (-1 = CC), lsb or CC, offset in the sound, signed]; `O` = [group, name, packed lsb, offset, [[value, label]...], value base]. Offsets were measured, and agree with Simon's own 2011 Max editor made on the real synth.
- `source/looper.json`: the looper as a patch (changed bytes + our code), made by `make_patch.py`.
- `looper/looper.s`: the looper (H8/300H assembly); hooks are listed in `looper/build.py`.
- `simulateur/`: `board.hpp` the machine, `rig.hpp` helpers, `srv.cpp` a Nova on stdin/stdout (commands in its first line), and the looper's tests.
- `tests/`: `e2l.js` short page test, `e2e.js` everything (about 7 min), `sane.syx` a full dump of random but valid data, no real sound in it.
- `docs/plan-menus-arp.md`: the next piece of work.

## Commands
- `simulateur/setup.sh path/to/n2kos2.mid` once, then `simulateur/build.sh` after any change to the looper or the page.
- `tests/run.sh` (about 3 min), `tests/run.sh all` before publishing. Chrome's path: `CHROME=...`. First `npm i` in `tests/`.
- `H8=/path/h8300-elf-` skips building the assembler.

## MIDI facts
- Header `F0 00 20 29 01 23 7F <type> ... F7`. Requests: type 03 current sound (answers 00 and 1E), 11 everything (2450 messages, 561 442 bytes). Sending 00 and 1E with buffer 9 loads a sound without storing it.
- In the page a sound is `d` = data of 00 then of 1E, each from byte 9, without F7; `params.json` offsets index `d`.
- NRPN is sent 99, 98, 6. For lsb 120 and 122 the number must be sent again before every value.
- Several switches share a packed NRPN (msb 0, lsb 0, 1, 84, 100): the value picks both the setting and its state.
- The Nova sends its own knob moves, so the page follows them. In Performance mode the effects are not in the dump of the sound.
- The looper answers the identity request with a last byte of 4C (`L`).
- Keys held at power-up: Part 5 version and RAM test; Part 6 put the ROM's OS back (Page up = yes); SOLO send the ROM's OS (about 1.5 s); MUTE wait for an OS; Octave - calibrate the wheels. Only MUTE is in Novation's notes. The ROM of a real unit may be older than the one simulated.

## Firmware facts
- H8/300H, probably an H8/3002, 16 MHz. The OS is copied from flash to RAM and runs there. About 78 KB were free after it, the looper takes under 8.
- The file is received whole and checked before flash is touched; a damaged OS falls back to the ROM's. An intact but buggy OS does not: MUTE is the way back.
- The main processor is slow: six dense loops with eight moving knobs each make the tempo waver. Measure with `mod` after any change in the tick.
- Variables must not share a page with code in the simulator.

## The looper
Performance mode. Latch held + a part's key: arm, close (rounded to 1, 2 or 4 bars), add a layer; held 1 s: erase. Latch + MUTE: mute the loop, held 1 s: erase all. Latch + SOLO: undo. Latch held 0.3 s: the page, Data knobs set the quantise.
Limits: 256 notes and 8 moving knobs a part, one undo, loops lost at power-off, sustain pedal not recorded.
