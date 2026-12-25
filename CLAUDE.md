# Compagnon Nova II: notes for Claude

Two things for the **Novation Nova II keyboard** (OS 2.0, abandoned by its maker): a one-page editor/librarian in the browser, and a MIDI looper added to the synth's own OS.
The owner, Simon, writes in French: answer in short, plain French, no jargon. He owns the synth, with the 24-voice expansion.

**State: everything passes on a simulated Nova. Nothing has ever run on a real one.** Say so whenever it matters.

## Rules from the owner
- Keep it simple: no pile of submenus, no complicated buttons. A looper that replays what was played, done very cleanly.
- Order of work on the real synth: new power supply, then a full backup, then reinstall the *official* OS through the MUTE key, and only then the looper. The page enforces the last step (`localStorage nova2.safe`): never loosen it.
- Never commit Novation's files: `n2kos2.mid`, OS images, full disassemblies, audio chip programs and tables, or the maker's SysEx documents Simon was given. We publish our changes only; each owner supplies his own `n2kos2.mid`. `build/` is ignored for that reason.
- Licence CC0 for our work. The simulator's processor core is Gearmulator's (GPL v3): fetched by `setup.sh`, never copied here.

## Where things are
- `source/src.html`: the page (vanilla JS, one file, Chrome/Edge, works from file://). `source/make.py` builds `index.html`: edit the source, never `index.html`.
- `source/bend.js`: the circuit bending tab. `bendCore` is the oscillator (runs in an AudioWorklet, pure, no DOM), `BEND` the shapes and the random draw, the rest is the page. New finds from Simon become a shape in `M`, a button in `src.html`, a sentence in `m2`.
- `source/params.json`: `P` = [group, name, NRPN msb (-1 = CC), lsb or CC, offset in the sound, signed]; `O` = [group, name, packed lsb, offset, [[value, label]...], value base]. Offsets were measured, and agree with Simon's own 2011 Max editor made on the real synth.
- `source/en.json`: the page's English. The French text in `src.html` is the key, `{0}` `{1}` stand for what varies; `el`, `lcd` and `info` translate through `tr`. Any new French text needs its line here (`tests/e2l.js` looks for forgotten ones).
- `source/looper.json`: the looper as a patch (changed bytes + our code), made by `make_patch.py`.
- `looper/bend.s`: circuit bending in the synth, included by `looper.s`. `looper/dsp/`: our programs for the audio chips (`poll` puts the others in place on demand), turned into `looper/chips.s` by `dspasm.py`.
- `looper/looper.s`: the looper (H8/300H assembly); hooks are listed in `looper/build.py`.
- `simulateur/`: `board.hpp` the machine, `rig.hpp` helpers, `srv.cpp` a Nova on stdin/stdout (commands in its first line), and the looper's tests.
- `tests/`: `bend.js` circuit bending (needs Chrome only, no simulator), `bend_nova.js` the same page driving a simulated Nova, `e2l.js` short page test, `e2e.js` everything (about 7 min), `sane.syx` a full dump of random but valid data, no real sound in it.
- `docs/menu-arp.md`: the arpeggiator menu, page by page.
- Page tabs: `t-voc` the vocoder, `t-fx` effects (each choice is sent at once), `t-corde` strings and tubes, `t-bend` curves, folds and the loop. All share the state `S` in `bend.js`.
- `source/clips/`: short recordings of the simulated synth, put in the page by `make.py`. Start-up settings: `BEND.boot` lists bytes, `makeLooper` writes them at the addresses in `looper.json` (`at`), and the dirty flags make the synth send them at its first turn.
- `docs/corde.md`: how to use the string and tube oscillator, French and English. `source/strings.json`: its fourteen sounds, ours. Tube: `width` at its end = straight; below, a cone: reed at 0.2 to 0.45 of a whole turn (`strslow.asm`, slots D = 1 - that, F and 6 = the turn), second read of the same line in `strosc.asm`. Closer to the tip than 0.2 it overblows to its third harmonic.
- Supernova II, keyboard (k) and rack (r): `looper/sn2.s` + `looper/build_sn2.py` (string, tube, Notch filter, steady clock), `source/make_sn2.py` makes `source/sn2.json`, `source/sn2.js` is its tab. After any change to `strosc`, `bend.s` or `my_lcd`, rebuild it: it cuts its shared parts out of those files. The three chip programs are word for word the Nova II's; addresses were found by lining the OS code up. Each effects chip serves 4 parts there, not 3, so our effects are not ported. Tests, which need Novation's two OS files: `simulateur/sn2.cpp`, `simulateur/updsn.cpp` (Part 8 held: key 15 keyboard, 79 rack), `tests/sn2.js`.
- Tempo: one step of a knob cost the OS 10 ms, 8 of them to draw the display, so the clock beat up to 10 ms late and stopped when the knob turned fast. `my_lcd` now holds the display back while a knob is handled, `lcd_late` draws it right after a beat. At most 4 to 6.5 ms late now (the second line of the display, `mods.s`, costs up to 0.6): `simulateur/tempo.cpp`.
- `looper/mods.s`: what is connected to what. Moving the wheel (pot 27) shows its connections, then the key pressure's, two at a time, 2.5 s; keys pressed hard for 0.6 s show the pressure's alone; a knob or a button gives the display back. A knob's free second line has pages: what moves this number and its value before the move (`kbase`, from the byte the knob changed), then, for an envelope or LFO knob, what that one moves (`kmoves`). They turn every 1.5 s, for 20 s. Simon's wish: everything readable both ways, no digging through menus. Test: `simulateur/links.cpp`. In the page: `drawLinks`, top of the settings tab.
- `looper/pics.s`: shapes on the display. It is a grid of 132 x 18 dots, drawn by the mixing chip from a character table at X:$100 (169 characters, 8 rows of 6 dots, two words each; the OS sends them at power-up from 0x3663C). We lend it characters 1 to 20, one line of 120 x 8 dots, for envelopes, LFOs, the filter, and an oscillator's width (square) or sync (first page of the second line), or 1 to 12 for a gauge when a plain knob has nothing else to say (a notch marks the value before the move); `pic_off` puts the OS's signs back. Start-up picture `l<(-.-)>i`: `source/make_logo.py` -> `looper/logo.s`, shown 2.5 s at the first turn (`wshow` = 3). The directions of the LFO waves are measured (all start at phase -1: square low, triangle high, saw rising), the times are drawings. Page side: a backup's sounds can be filtered by what reacts to key pressure or the wheel (`soundLinks`); `chain` shows a source that moves an LFO or envelope that itself moves something.
- `looper/live.s`: the bar that walks along the envelope or LFO drawn while a note sounds (newest voice of that sound in the OS's voice table 0x39C3E, 24 bytes each: +0 sound, +12 level, +14 count). 25 looks a second through the OS's own reads (0x46A0 picks voice @0x39B6D, 0x480E reads Y; X address = a + @27F8C2 - @27F8C4). Per voice Y:$7F-$81 envelopes 1-3 (sustain s reads s squared, attack straight, falls exponential), Y:$86/$8B LFO phases, X:$33 = FFFFxx while the key is down. The mixing chip redraws the display from its table about every millisecond, so two characters sent are enough: no text to redraw. While `lvon`, the pages do not turn. Test: `simulateur/live.cpp` (voices played by formulas). `my_pot` hands the OS one knob move per turn of the main loop and merges repeated moves of one knob: the clock is not held up by two slow ones in a row.
- `looper/vu.s`: six meters in the blanks of the line "1L 2A 3x 4- 5- 6-" (`parts_line`), signs 1 to 6. Part @0x39B6E, 0x470C selects its effects chip; Y:$C7 = peak before the part volume, X:$18D = part volume. Test `simulateur/vu.cpp`. The simulator faults when a program writes within a line of the instruction being run: keep variables away from code. After `build.sh "one test"` the other test programs are stale (they hold the firmware's addresses): rebuild all before running the suite.
- `looper/step.s`: step sequencer. `stepon` while the loop menu shows a part in LOOP mode: keypad buttons 40-47 and 48-55 = 16 steps, 58-61 = bars 1-4 (56, 57, 62 unused, swallowed). Same event list as recorded loops. A step acts on release, so that hold + another = long note. `kcl` = last chord played. Held + Data 1 / 2 = velocity / length; held + any sound knob = that step's own setting (`step_lock`), written in the knob lanes: the value at the step, then what was there before at the next one, 0x80 = back to `lbase` (the knob's rest value). Test `simulateur/step.cpp`.
- Low free RAM (0x33680 up, OS's copy of the effects program, unused after power-up) now holds ksnap, canvas, kctext, tmp, dbuf, tkbuf, tkshb, ceff, calive; free from 0x34020 to 0x34D00.
- Vocoder held + cutoff (pot 6) = `tksize`, mouth size, our sources only; + resonance (pot 10) = Novation's width.
- `outils/choeur.py`: a synthetic choir, stand-alone (saws, formants, reverb), for any synth.
- `looper/conn.s`: connect without a menu. A source button held (104-108 in the oscillators' mod section, 120-124 in the filter's: LFO 1, LFO 2, Env 2, Env 3, Wheel) + a target knob (pots 6 cutoff, 10 resonance, 5 LFO speed, 2 the oscillator section's value) sets the amount through the OS's own knob path (`looper/ctl.s`, made by `source/make_ctl.py`). Wheel held + keys pressed hard: the pressure. The panel's state is in the sound: byte 18 = oscillator selected (0-2, 3-4 rings, 5 noise), 19 = value (bits 0-2: pitch, width, sync, level, harden) and source, 20 = the filter's source, 21 bit 2 = LFO 2.
- Voices: 4 per chip that answers at power-up (`VOICES` 0x39B6C, `VOFFS` 0x27F8CB = 4 x chips missing before the first). The simulator fits chips by `NOVA_CHIPS` (bit = address): default 37F = 24 voices; **Simon's is FF71: 12 on the main board (chips 4-6) + the 24-voice card (F down to A) = 36**; 0371 = 12. Our per-chip tables hold 12 chips (they held 6: fixed 24 Dec). `tests/run.sh all` runs the chip tests on FF71 too.
- `looper/talk.s`: the vocoder without a microphone (`docs/vocodeur.md`). Vocoder = button 63 held + Data 1 (source `tksrc`: 0 the OS's, 1 the main output, 2 vowels, 3 phrase, 4 frozen, 5 a body: `tkbody`, `bodies` in `vowels.s`) and Data 2 (`tkmove`: note, loop, wheel, beat; the beat is written by `talk_beat` at the end of `my_tick`, 96 clocks = all the frames, bars made in `source/voice.js` `BARS`). SysEx type 60 op 16 = six frames, op 17 = source, way, frames, speed. Balance = NRPN 0x66, at 0x5D20A (Program) and 0x5DC0C (Performance). Page: `source/voice.js` (analysis, pure), `source/vocpage.js`, `source/voices.json`. Vowels: `source/make_vowels.py`. Test: `simulateur/talk.cpp`.
- Room: variables end near 0x7D900, the OS's display buffers start at 0x7F000. The OS's RAM copy of the chips' programs (0x32054-0x33668 voices, 0x3366E-0x34D16 effects) is sent once at power-up and never read again (checked: the start-up code is linear): `ulanes` and `phrase` live there, 0x33680-0x34D00 is still free. Keep the mixing chip's copy (0x30910): `talk.s` reads the bands' falls in it.
- `looper/jumps.py`, run by `build.sh`: the assembler silently cuts a short jump that lands too far. Add `:16` where it says so.
- Test in Program mode too (button 101): it has its own path for the wheel (0x157DE) and its part number is 6.
- Diagnosis: SysEx type 60 op 15 = read memory (4 x 7 bits of address, count up to 64; RAM, flash, ROM only). `peek`/`diagnose` in the page, card in the Secours tab. The file holds Novation code: never commit one.
- `docs/couleur.md`: the "colour" of the oscillators and the folding overdrive. How the audio chips work, what was tried, what Simon decided.

## Commands
- `simulateur/setup.sh path/to/n2kos2.mid` once, then `simulateur/build.sh` after any change to the looper or the page.
- `tests/run.sh` (about 5 min), `tests/run.sh all` before publishing. Chrome's path: `CHROME=...`. First `npm i` in `tests/`.
- `H8=/path/h8300-elf-` skips building the assembler.

## MIDI facts
- Header `F0 00 20 29 01 23 7F <type> ... F7`. Requests: type 03 current sound (answers 00 and 1E), 11 everything (2450 messages, 561 442 bytes). Sending 00 and 1E with buffer 9 loads a sound without storing it.
- In the page a sound is `d` = data of 00 then of 1E, each from byte 9, without F7; `params.json` offsets index `d`.
- NRPN is sent 99, 98, 6. For lsb 120 and 122 the number must be sent again before every value.
- Several switches share a packed NRPN (msb 0, lsb 0, 1, 84, 100): the value picks both the setting and its state.
- The Nova sends its own knob moves, so the page follows them. In Performance mode the effects are not in the dump of the sound.
- The looper answers the identity request with a last byte of 4C (`L`).
- The tenth byte of that answer is the machine: 22 Supernova II keyboard, 23 Nova II keyboard, 24 Supernova II rack (read in their OS 2.0 files, not checked on real ones). 23 opens the Nova II pages, 22 and 24 the Supernova II tab, anything else is refused.
- Found by comparing the pages of the OS with those the buttons reach (24 Dec): Range (36) pressed about 2 s after power-up (after the first scan, before 0x2FFCE) opens hidden MIDI tools (page 0x65BFC); not in the manual as far as was read. Global + Find (110 + 109) the demo mode; Compare is 111, held (the OS loads the stored sound, writes it back at release; `knob_line` sees the value change on line 1 and draws again); the Vocoder button is 63, its menu Menu (16) after it; Global page 11 has "Knob mode", Normal or Pickup.
- Keys held at power-up: Part 5 version and RAM test; Part 6 put the ROM's OS back (Page up = yes); SOLO send the ROM's OS (about 1.5 s); MUTE wait for an OS; Octave - calibrate the wheels. Only MUTE is in Novation's notes. The ROM of a real unit may be older than the one simulated.

## Firmware facts
- H8/300H, probably an H8/3002, 16 MHz. The OS is copied from flash to RAM and runs there. About 78 KB were free after it, the looper and its menu take about 18, plus 36 of variables.
- The file is received whole and checked before flash is touched; a damaged OS falls back to the ROM's. An intact but buggy OS does not: MUTE is the way back. Checked in simulation by `cut` (power cut at every page of the write) and `rescue` (damaged, empty and hanging OS); depends on a real unit's boot ROM, which may be older.
- The main processor is slow: six dense loops with eight moving knobs each make the tempo waver. Measure with `mod` after any change in the tick.
- Variables must not share a page with code in the simulator.

## The looper and the arpeggiator menu
Performance mode. Latch held + a part's key: arm, close (rounded to 1, 2 or 4 bars), add a layer; held 1 s: erase. Latch + MUTE: mute the loop, held 1 s: erase all. Latch + SOLO: undo. Latch held 0.3 s: quick page, Data knobs set the quantise.
Limits: 256 notes and 8 moving knobs a part, one undo, loops lost at power-off, sustain pedal not recorded.

The arpeggiator's Menu button opens our menu (`docs/menu-arp.md`), drawn over the OS display in `my_lcd`. A part has one mode, OFF, ARP or LOOP: switching the arpeggio on mutes the loop (kept), bringing the loop back or arming stops the arpeggio (`one_mode`, `arp_off`).
- Pages are data: `arppages`, `ITEM label,get,set,names,count`. A setting is changed through `knob`, the OS's own "knob moved" path, so MIDI out follows.
- The OS drops a knob value equal to the last one sent: `fresh` clears that memory first.
- Data knobs are absolute: after a page change one must move by 6 before it counts.
- Range, Tune and Assign belong to the OS menu: `seq_next` presses Menu for the owner, then the button.
- Arpeggiator settings of part p: 0x5CC36 + 0x11E p (7th = Program mode); on/off in Performance: bit 4 of 0x5C708 + 0x2C p; a part's own bank and pattern: 0x5DC39 + 0x28 p.
- Data tables need `.balign 4` after them, or the code that follows sits at an odd address.
