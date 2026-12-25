# For developers: how the Nova II was opened up

[Version française](developpeurs.md)

How we changed the operating system of a synth from 2000 without its source code: what we did, what we found, how we found it, and what we got wrong. Meant for anyone who wants to continue, or to try the same on another machine.

**Read this first.** Everything here runs on a *simulated* Nova II. Facts marked "measured" were measured there. A real unit may differ; the last section lists where.

Who did what: Simon owns the synth, had the ideas, chose, and judged the sounds by ear. The code, the reading of the OS and the tests were done by Claude, an AI made by Anthropic, in conversation with him.

## The machine in one minute

| Part | What it is |
|---|---|
| Main processor | Hitachi H8/300H, 16 MHz. Reads the knobs, draws the text, runs the arpeggiator and MIDI |
| Sound | Motorola DSP563xx chips: one for mixing (chip 0), one per four voices, two for effects (8 and 9) |
| OS | copied from flash to RAM at power-up, runs there. About 78 KB of RAM were free |
| Display | a grid of 132 × 18 dots, drawn by the *mixing chip*, not by the main processor |

Two facts make everything else possible:

1. **The OS file is not protected.** It is a MIDI file of SysEx packets with checksums, no signature.
2. **The main processor sends each audio chip its program at every power-up.** Change what it sends, and you change the sound engine.

## How we did it, step by step

### 1. Unpack the OS
`unpack` in [`looper/build.py`](../looper/build.py): packets of 448 bytes, seven bits per MIDI byte, the two bytes of each word swapped. `mkmid` in the same file packs it again.

### 2. Make it run on a computer
[`simulateur/board.hpp`](../simulateur/board.hpp) is a Nova II around the H8 core of [Gearmulator](https://github.com/dsp56300/gearmulator): RAM, flash, buttons, knobs, LEDs, MIDI, and the ports of the audio chips. We added parts until the original OS started, wrote its text and answered MIDI. From then on, a question about the OS became an experiment: press a button, see which memory changes.

### 3. Find the right places
Watching memory and execution gave the routines that matter: button read, knob moved, clock tick, note played, display update, SysEx received. We never tried to understand the whole OS, only the spots we needed.

### 4. Hook in
Our code sits after the OS (0x6BF40). At about twenty places, one instruction is replaced by a jump to us; we do our work, run the instruction we replaced, and go back. `patch(address, expected bytes, new bytes)` in `build.py` stops if the bytes are not the expected ones. That is also why only our changes are published: you bring your own `n2kos2.mid`.

### 5. Open the audio chips
The OS keeps their programs as length, address, words (24 bits each). We ran those programs in the DSP emulator of [dsp56300](https://github.com/dsp56300/dsp56300), fed with what the OS sends for a real note, recorded from the simulated synth. That gave a voice or an effects chip we could play, measure and stop at any instruction.

### 6. Put our own programs in them
Sources in [`looper/dsp`](../looper/dsp), assembled by `dspasm.py`. They travel behind Novation's programs and sleep there.

- **On an effects chip**, `poll.asm` is called once per sample. The main processor hands it a word and an address, and it writes that word into the running program. So choosing an effect replaces one of Novation's instructions with a call to ours, and going back restores it. The list is `hooktab` in [`looper/bend.s`](../looper/bend.s).
- **On a voice chip**, already nearly full, the string *replaces* oscillator 3.

### 7. Compare, always
Each rewrite is compared with the version before it, sample by sample. The same for "off": with no effect chosen, the sound must come out identical.

## What we found

- **The display can draw.** The mixing chip builds the picture from a table of 169 characters at X:$100 that the OS sends at power-up. Send other dots, and 20 characters side by side become a 120 × 8 picture. The chip redraws about every millisecond, so changing two characters is enough to animate.
- **Wavetables for free.** The oscillator reads an edge curve at Y:$800. With Harden at 50 it reads it exactly once per half-wave: the curve can then be a whole wave.
- **Wave folding for free.** The overdrive reads a table of 512 words. Put a cosine there, and it folds instead of clipping.
- **Filter types are only weights.** A type is eight numbers. Other numbers give a peak, a vowel or a phaser, at no cost.
- **The chips can be read while they play**: envelope levels, LFO positions, peaks. That is what moves the bars on the display.
- **The arpeggiator shook for a simple reason.** One step of a knob cost the OS 10 ms, 8 of them for the display. We draw right after a beat instead.
- **Harden and Sync are capped on high notes.** Hard to notice on an ordinary wave, fatal for a string or a tube: high notes went silent. `strslow.asm` goes round it.
- **Novation's phaser sweeps in a straight line** from 50 Hz to the top, so half of the turn can hardly be heard. Ours goes by octaves.
- **A hidden MIDI menu**: press Range about two seconds after power-up.

Addresses are in [CLAUDE.md](../CLAUDE.md) (main processor) and at the end of [couleur.md](couleur.md#for-whoever-continues-technical) (audio chips).

## Counting time in a chip

A chip has a fixed number of cycles per sample. One too many, and the sound breaks up. The emulator's count is too kind: it leaves out the chip's waits. We add them:

- a register written, then used as an address less than four instructions later: up to 3 cycles;
- a result computed, then moved by the very next instruction: 1 cycle;
- each access to external memory: 2 cycles.

Counted this way, Novation's programs almost never wait, which suggests the rule is right. Their busiest chip needs 2848 cycles per sample, so that much should fit. Ours, everything on and three parts playing, needed about 3600. Rewritten in another order, and skipping silent parts, they need about 3000, with the same sound (to the last bit, or one bit away).

## Mistakes worth knowing

- **The DSP assembler silently drops half of some lines.** Every line is now read back and compared.
- **The H8 assembler silently cuts a short jump that lands too far.** `jumps.py` looks for them.
- **A wrong setting can hide a missing effect.** Our tape echo was tested with a left/right ratio of 0, which is not a real setting: the waver could not be heard, and we had not noticed.
- **Free memory is not always free.** X:$600 to $60F looks unused, but the chips write there to each other.
- **A test can lie.** One counted notes twice when an interrupt fell on the watched instruction.
- **Measures do not replace ears.** Simon's ear found that the strings started with a burst about twenty times louder than the note. No test had said so.

## Try it

You need Linux (the only system we used), `git`, a C++20 compiler, Python 3, Node, Chrome, and Novation's own `n2kos2.mid`.

```sh
simulateur/setup.sh path/to/n2kos2.mid   # once: fetches the assembler and the processor core
simulateur/build.sh                      # after each change
(cd tests && npm i)                      # once
tests/run.sh                             # quick checks
tests/run.sh all                         # everything, before publishing
```

| Where | What |
|---|---|
| `looper/*.s` | our code for the main processor |
| `looper/dsp/*.asm` | our programs for the audio chips |
| `simulateur/` | the simulated synth and its tests |
| `source/` | the web page. `index.html` is generated: never edit it |

**To add an effect:** write `looper/dsp/yours.asm`, add its name to the list in `dspasm.py` and run it (it needs a small assembler, `fxasm.cpp`: see the top of `dspasm.py`), add a `HOOK` line in `bend.s` with the address, Novation's instruction and yours, then a menu line. `ring.asm` is a good short example.

Not in the repository: the small programs we used to run one audio chip alone and count its cycles. They need Novation's chip programs, which we do not publish. Ask in an [issue](https://github.com/komak1983/compagnon-nova-ii/issues) if you want them.

## What only a real Nova II can tell

- whether the audio chips keep up with everything on at once (about 6 % above Novation's own maximum, with three parts playing on one chip);
- whether the voice chips have memory up to X:$15FF, which the string needs;
- the delays between chips, so the exact pitches of the feedback loop;
- the exact sample rate;
- the version of the rescue OS in its ROM.

The modified OS answers a read-only question over MIDI ("what is at this address?"). The app turns it into a diagnosis file, in the Rescue tab. **That file contains Novation's code: never post it in public.**

## Rules if you contribute

- Never commit Novation's files, disassemblies, chip programs or diagnosis files. Only our changes.
- Our work is CC0. Gearmulator is GPL v3: it is downloaded, never copied here.
- Say what was measured, what was heard and what is a guess.
