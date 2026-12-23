# Une « couleur » pour les oscillateurs

État : **idée écoutée en simulation** (23 décembre 2026). Dans l'application, l'onglet « Circuit bending » permet de dessiner la courbe et de l'entendre dans l'ordinateur. Rien n'est encore ajouté au système du Nova, rien n'a tourné sur un vrai synthé.

## L'idée
Le Nova n'a pas d'onde enregistrée. La puce de voix dessine chaque front de l'onde avec une courbe d'environ 1000 points, commune aux trois oscillateurs. Le carré, c'est deux fronts décalés ; la double dent de scie aussi. Changer cette courbe change la matière de tout le synthé, avant le filtre.

- **Harden** (déjà dans le Nova) règle la vitesse à laquelle la courbe est parcourue : à 0 le son est rond, à 127 il est net. Il est propre à chaque oscillateur, et modulable par les enveloppes 2 et 3, les LFO et la molette.
- **Couleur** (notre ajout) change le dessin de la courbe. Une courbe avec des vagues donne une résonance, et Harden la promène, presque comme un second filtre.

Les deux se combinent. On ne remplace pas Harden : les sons existants changeraient, et on perdrait ses modulations.

## L'écran prévu
Une seule page dans le menu des oscillateurs, à côté de « Harden level » et « Harden mod. » :

    Edge colour     METAL
    Amount            085

Data du haut : la matière. Data du bas : la dose, 0 = son d'origine, 127 = tout. Le réglage vaut pour tout le synthé, pas pour un seul son : l'écran doit le dire. Il doit survivre à l'extinction.

Ensuite : envoyer sa courbe depuis l'application dans des emplacements « User », et bouger la dose par MIDI. Simon y tient beaucoup.

## Les matières essayées
`i` va de 0 à 1011. Toutes partent de 0, et finissent à 0,822 comme l'original : le grave et le volume bougent peu.

    c(p) = cos(2π (i-24) / p)      e(t) = exp(-i / t)
    courbe = min(i/24, 1) × (0,822 + anneau × fondu), limitée à ±0,98
    fondu  = (952 - i) / 250, limité entre 0 et 1

| Matière | Anneau | Volume |
|---|---|---|
| Métal | 0,16 - 0,31 (1-c(250)) e(500) - 0,16 (1-e(500)) | -0,7 dB |
| Verre | -0,375 (1-c(92)) e(700) + 0,1 e(300) | -1,9 dB |
| Voix | -0,225 (1-c(330)) e(650) - 0,25 (1-c(118)) e(420) + 0,1 e(300) | -2,1 dB |
| Creux | -1,5 exp(-((i-330)/130)²) | -2,3 dB |
| Rauque | -1,1 × (((i-24) mod 170) / 170) × e(900) | -3,4 dB |
| Sale | -1 × hasard entre 0 et 1, nouveau tous les 45 points, × e(700) | -3,5 dB |

Un escalier régulier a été écarté : trop sourd et trop faible (-6,5 dB). Une courbe simplement douce fait double emploi avec Harden.

## Plus loin
- **Extrême** : une courbe qui ne se calme jamais, `0,05 + 0,55 c(330) + 0,4 c(97)`, sans fondu.
- **Vivante** : la courbe voyage toute seule entre plusieurs formes. Demande environ un quart du processeur principal, en continu. Pas encore dans l'application.
- **Pliée** : l'onde se replie sur elle-même au lieu de saturer. Ce n'est plus la courbe, mais douze petites instructions ajoutées au programme de la puce de voix.

## For whoever continues (technical)
- How the chip reads the curve: phase p goes from -1 to 1 over a period, output = p × curve(x), x = (1-|p|)/2 × K, clamped at the end of the curve. K = 61 × (2^(harden/16+1) - 1) points per period, at most about 30 points per sample. Square = edge(p) - edge(p + width), double saw = the sum. `source/bend.js` does exactly this. Against the simulated chip, sawtooth, three curves: mostly under 1 dB by octave, 2 to 3 dB brighter in the top octave; more only where the level is very low.
- Wave folder: replace the instruction at P:$6EA by a short jsr to free program memory after $75A. There, with b = signal before the filter: gain by shifts, b = (b+1)/2 wrapped, then 1 - 2|b|; reload y1 from Y:$0 before returning. Time left in the chip with four voices: not measured.
- Audio chips are DSP563xx, uploaded by the OS at each boot. Host port at 0x8r000s: `s` = chip, `r` = register (0 ICR, 2 ISR, 5/6/7 data high/mid/low). Chips 1 to 6 = voices (4 each), 8 and 9 = effects, 0 = mix, audio inputs and vocoder.
- Writing to a chip: wait ISR bit 2, ICR = 8, wait ISR bit 4, ICR = 0, send the address word, wait for ISR bit 4 to clear, then the data words (ISR bit 1 before each). Address word: bits 0-14 address, bit 15 = Y memory, bit 23 = read. The OS routines are 48E8 (address), 4A0A (next word), 499A (address if needed, then word); er5 = the chip's base.
- The edge curve is at Y:$800 in each voice chip, last index used $3EF plus one for interpolation. The audio program itself needs no change.
- A whole curve is 1012 words: about 9 ms per chip and 53 ms for the six, from the word rate seen in the simulator. Rewriting it point by point every 250 ms while notes play gave no click in simulation; that is about a fifth of the main processor.
- Method: the real OS runs in our simulator, its writes to chip 1 are logged for one note, then replayed into the chip's own program running in `dsp56kEmu` (GPL v3, github.com/dsp56300/dsp56300). Pitch was set so that note 69 = 440 Hz; the real sample rate is not known. No effects, one note at a time, mixed afterwards.
- To get a plain waveform from a blank sound, set for each oscillator: pitch level, harden and formant width = 127, and sustain time = 127 for the envelopes.
- Never commit the dumped chip programs, the original curve or the logs: they are Novation's.

## Reste à vérifier
- Le processeur suit-il quand on tourne la dose avec le looper en marche ? (mesurer avec `mod`)
- L'écriture de la courbe ne doit pas couper celle d'une note : même port, même adresse courante.
- Où ranger le réglage pour qu'il survive à l'extinction, sans gêner la sauvegarde.
- Quelles matières garder : c'est Simon qui choisit à l'oreille.
