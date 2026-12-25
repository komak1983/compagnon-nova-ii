# Une « couleur » pour les oscillateurs

État : **programmé et testé sur le Nova simulé** (23 décembre 2026), jamais essayé sur un vrai synthé. Dans l'application, l'onglet « Circuit bending » dessine la courbe, la fait entendre dans l'ordinateur et l'envoie au Nova.

## L'idée
Le Nova n'a pas d'onde enregistrée. La puce de voix dessine chaque front de l'onde avec une courbe d'environ 1000 points, commune aux trois oscillateurs. Le carré, c'est deux fronts décalés ; la double dent de scie aussi. Changer cette courbe change la matière de tout le synthé, avant le filtre.

- **Harden** (déjà dans le Nova) règle la vitesse à laquelle la courbe est parcourue : à 0 le son est rond, à 127 il est net. Il est propre à chaque oscillateur, et modulable par les enveloppes 2 et 3, les LFO et la molette.
- **Couleur** (notre ajout) change le dessin de la courbe. Une courbe avec des vagues donne une résonance, et Harden la promène, presque comme un second filtre.

Les deux se combinent. On ne remplace pas Harden : les sons existants changeraient, et on perdrait ses modulations.

## Sur le Nova
Bouton **Harden**, puis **Page ▲** : la page Couleur. Encore Page ▲ : Overdrive, puis Distortion, puis Extra effect, Reverb, Delay, Feedback, puis Notch filter. Page ▼ revient en arrière, n'importe quel autre bouton quitte.

    Colour (all)   Metal        Overdrive all Fold 1
    Amount           085        Amount           127

Data du haut : le choix. Data du bas : la dose, 0 = son d'origine. « all » : le réglage vaut pour tout le synthé. Rien n'est gardé à l'extinction.

Couleurs : Original, Metal, Glass, Voice, Hollow, Hoarse, Dirty, Extreme, User (la courbe reçue de l'application), Bloom et Settle (elles suivent la note), Table, Table up et Table dn (la table d'ondes). Overdrive et Distortion : Normal, Fold 1, Fold 2, Fold 3, Broken, Holes. Notch filter : Normal, Peak, Vowel, Phaser, dès la note suivante.

## La table d'ondes
La puce joue « phase × courbe ». Quand Harden est à 50, elle lit la courbe exactement une fois par demi-onde : la courbe peut alors être l'onde entière, et non plus seulement son bord. **Le Nova fait de la table d'ondes sans une instruction de plus.**
- Une table, c'est huit ondes. **Table** : Amount choisit la position. **Table up** : la note parcourt la table, comme Bloom. **Table dn** : l'inverse, comme Settle.
- Harden étire et tord l'onde : à 50 elle est juste, ailleurs elle devient autre chose. Une enveloppe sur Harden donne un mouvement note par note.
- Le Nova démarre avec la table Voyelles. L'application en envoie d'autres : cinq toutes faites, une au hasard, ou un fichier son : une onde seule, des ondes de 2048 points, ou un vrai son de moins de six secondes. Dans ce dernier cas, l'application cherche sa hauteur et relève ses harmoniques à huit instants : la note refait le chemin du son, à sa propre hauteur.
- Limites : 32 harmoniques, et au-dessus d'environ 1200 Hz la puce ne lit plus toute la courbe, l'onde change. Une onde faite seulement d'harmoniques aigus est faible : on la pousse jusqu'à trois fois, son milieu s'aplatit un peu.

## Le pliage
La saturation du Nova lit une table de 512 mots. On la multiplie par un cosinus qui fait 1, 2 ou 3 tours : au lieu de s'écraser, l'onde se replie. **La puce ne fait pas une opération de plus**, et tout reste réglable son par son :
- le bouton **Overdrive** de la façade devient le bouton de pliage ; à 0, le son ne change pas ;
- plus l'oscillateur est fort, plus il se plie : une enveloppe ou un LFO sur le niveau de l'oscillateur fait bouger le pli.

Deux autres façons, au même endroit et au même prix : au lieu d'un cosinus, huit marches.
- **Broken** (« Cassé ») : des marches qui sautent du positif au négatif. Un son numérique en miettes.
- **Holes** (« Troué ») : deux marches sur quatre tombent au quart. L'onde est hachée, le grave reste. À zéro, le bouton coupait le son vers 30.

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
- **Bloom** (« S'ouvre ») : la courbe voyage tant que la note est tenue, de Métal à Voix, Verre, Extrême, en trois secondes, puis elle reste au bout. Relâcher la touche la ramène au début, même avec la pédale. Une note courte reste simple, une note longue s'ouvre.
- **Settle** (« Se calme ») : le même chemin à l'envers, en une seconde et demie. Sauvage à l'attaque, calme ensuite, même après le relâcher.
- Pour ces deux-là, le voyage appartient à une puce, donc à quatre voix : dans un accord, une nouvelle note relance celles de sa puce. Dans l'application, chaque note a le sien. Un premier essai tournait tout seul comme un LFO lent : fatigant, retiré (avis de Simon). Pour un mouvement vraiment note par note : Harden, ou le niveau de l'oscillateur avec un pliage, par l'enveloppe 2 ou 3.
- **Pliée, façon « Net »** : un pli en triangle, douze instructions à ajouter au programme de la puce. On l'entend dans l'application seulement : la puce est déjà presque pleine.
- **Court-circuit** : les oscillateurs lisent la mémoire de travail de la puce au lieu de leur courbe (Y:$17 = $060).
- **Gamme en cinq** : la table des hauteurs en marches, cinq notes égales par octave (Y:$400).

## Des effets plus modernes
Demande de Simon : la réverbe, le chorus et le flanger du Nova sont un peu faibles, l'écho sans plus, la distorsion parfaite (on n'y touche pas). Les effets d'origine restent, les nôtres sont des choix en plus, pour tout le synthé.
- **Réverbe** (page Reverb) : Plate, Room, Endless, Shimmer. Une plaque comme on en fait aujourd'hui, d'après l'article de Jon Dattorro (1997) : le son est étalé, puis tourne dans deux longues boucles dont la longueur bouge lentement (Movement). Elle suit la durée, les aigus et l'envoi du son : de 0,8 à 7,5 secondes pour Plate. Endless reste près de vingt secondes, quelle que soit la durée réglée. Shimmer : à chaque tour, une grande part de la traîne est relue deux fois plus vite, donc une octave plus haut.
- **Écho** (page Delay) : Tape. Chaque répétition sature un peu, perd des aigus et flotte (Wear). Elle perd aussi ses graves sous 80 Hz : sans ça, ils s'empilaient d'un écho à l'autre et couvraient le reste. La bande flotte rond et lentement, avec un petit frisson de 6 Hz. Temps, retour et largeur restent ceux du son.
- Dans l'OS, huit types de réverbe marchent (Gated reverse, rising, gentle, falling, Dry chamber, Echo chamber, Small room, Big room), choisis par le demi-octet haut de l'octet 269 du son. Les huit noms suivants existent mais lisent n'importe quoi. Nos premiers extraits de réverbe, « boîte » et « longue », étaient faits sur Gated reverse.
- **Chorus** (page Chorus). Mesuré : chez Novation, chaque retard du chorus, du flanger et du phaser sort pareil à gauche et à droite. Une note au centre y reste, d'où l'impression de mollesse. **Wide** sépare les deux côtés, sans changer les retards ni la vitesse ; Amount va de l'original à la stéréo complète. En mono, rien ne s'annule. **Ensemble** : Wide, plus un frisson rapide sur les quatre retards, chacun un quart de tour après l'autre, comme dans les machines à cordes des années 70. Amount dose le frisson.
- **Flanger** (même page, Jet et Jet neg) : l'original s'arrête souvent avant zéro. Le nôtre descend jusqu'au bout, un côté monte quand l'autre descend, et Jet neg retourne le son : il se creuse au lieu de gonfler. La vitesse, la profondeur et le retour restent ceux du son. Depuis le 25 décembre, le balayage va par octaves : autant de temps dans l'aigu que dans le grave, alors qu'en ligne droite on n'en entend que le bout.
- **Phaser** (même page, tous les choix sauf Novation) : mesuré, celui d'origine balaie en ligne droite de 50 Hz jusqu'en haut. La moitié du temps, ses creux sont trop graves ou trop aigus pour s'entendre. Le nôtre va par octaves autour de 1,5 kHz, la profondeur dit jusqu'où (200 Hz à 7 kHz au plus), et un côté monte quand l'autre descend.
- **Peigne** (page Comb, String) : le filtre en peigne s'accorde sur la dernière note jouée de la part et perd des aigus à chaque tour, comme une corde pincée. Ring règle la tenue. Avec String, une seule corde par part : dans un accord, elle suit la dernière note. Avec 2 strings, chaque côté a la sienne : une nouvelle note prend la corde qui a joué il y a le plus longtemps, l'autre continue de sonner. En dessous de La1 (note 45), la mémoire de la puce est trop courte : la corde sonne une ou deux octaves plus haut. Elle remplace les réglages Fréquence et Boost, et s'entend par les mêmes sorties que le peigne d'origine : le niveau direct des effets et les envois.

## La corde dans les oscillateurs
Idée de Simon : le peigne accordé devient un oscillateur, une corde par note. Le mode d'emploi est dans [corde.md](corde.md).

**Plus chaude, la réverbe ?** Mesuré avec un clac : au début, non. Nos réverbes étaient plus larges que celle de Novation (aucune ressemblance entre gauche et droite, contre un cinquième), mais aussi brillantes, et le réglage des aigus agissait à l'envers. Corrigé : l'entrée est adoucie vers 4,6 kHz, la brillance moyenne passe de 9000 à 4400 Hz, et la plaque se répète un quart de moins que Big room (0,21 contre 0,28 ; un bruit parfait fait 0,07). La pièce, trop petite, sonnait comme un tuyau (0,36) : agrandie, 0,25.

**Un grain plus fin, sans rien coûter.** Une réverbe est du bruit qui s'éteint ; quand ses échos se répètent, l'oreille entend du métal. On a mesuré combien la traîne se ressemble à elle-même après un clac (un bruit parfait : 0,07), sa densité au début, les bosses de sa couleur, et la régularité de sa chute. Les longueurs reprises de l'article donnaient 0,21 pour la plaque et 0,24 pour la pièce. Une copie rapide du programme a essayé plus de 150 000 jeux de longueurs : 0,12 et 0,13, environ trois fois moins d'échos isolés au début, une couleur environ deux fois plus égale, et une chute régulière au lieu d'un gonflement vers 130 ms. Le programme de la puce est le même, seuls les nombres changent.

## Notre propre effet
Les puces d'effets ont du temps et de la place : on y ajoute un petit programme à nous (`lofi`, `ring` et `sub` dans `looper/dsp`). Il passe juste après la distorsion, part par part, avant l'égaliseur, le chorus, le delay et la réverbe. Au repos, le son ressort identique, au bit près.
- **Lo-fi** : moins d'échantillons par seconde, jusqu'à environ 1700. Un vieux sampleur, avec ses fausses notes dans l'aigu.
- **Ring** : modulation en anneau avec une sinusoïde. De 0,2 Hz (trémolo) à 3 kHz (cloches et robots), réglée par Amount.
- **Sub** : une vague sur deux est retournée, le son descend d'une octave. Net sur une note seule, sale sur un accord.

Tous nos programmes partent dans la puce à l’allumage, derrière celui de Novation, et y dorment. Choisir un effet le branche à la place d’une instruction de Novation ; revenir à Normal remet l’instruction. Sans choix, la puce joue le programme de Novation, à un petit appel près. Si un vrai Nova démarre sans effets, c’est quand même ici qu’il faut chercher en premier.

## La boucle (idée de Simon)
Le son qui sort du Nova revient dans son entrée audio, sans câble : un deuxième passage par l'oscillateur, les filtres, les enveloppes et les effets, puis un troisième… À partir d'une certaine force, le synthé s'auto-oscille.
- Page **Feedback** : Off, Main outs, Aux A, Aux B. Amount : la force.
- Il faut un son dont un oscillateur est sur « Entrée audio 1 » ou 2 (gauche ou droite). Les autres oscillateurs, eux, nourrissent la boucle.
- Avec Aux A ou Aux B, seules les parts envoyées sur ces sorties tournent en rond ; les autres restent propres. Laquelle des deux paires est « Aux 1 » : à vérifier sur un vrai Nova.
- Un delay, une réverbe ou Ring dans la boucle changent tout, puisque chaque tour y repasse.
- **La corde comme oscillateur** (idée de Simon) : avec Comb sur String dans la boucle, c'est la corde qui choisit la note. Elle s'entretient toute seule, monte comme sous un archet, et s'éteint quand on lâche la touche, parce que la boucle passe par l'enveloppe du son. En simulation, elle reste juste à 3 centièmes de demi-ton près. Réglage essayé : oscillateur 1 sur « Entrée audio 1 », presque à fond ; oscillateur 2 très bas (14), juste pour lancer la corde ; filtre ouvert à 100, Distorsion 40, Comb String avec Ring 100, Feedback Main outs avec Amount vers 110. Moins de retour : elle monte plus lentement. Plus de distorsion : elle part tout de suite et devient plus rauque. Tout se joue une note à la fois.
- **Volume bas, sans casque** : une boucle peut hurler d'un coup. Le son est limité et la tension continue retirée, mais il peut être très fort. Éteindre remet la boucle à zéro.
- Sans notre OS, un câble d'une sortie vers une entrée audio fait la même chose.

Programme : `looper/dsp/loop.asm`, 62 mots dans la puce de mixage. Au repos, l'entrée audio passe intacte, au bit près. Essayé en simulation avec une puce de voix et une puce d'effets en rond ; les retards entre les vraies puces sont inconnus, donc les hauteurs où ça chante aussi.

## Les filtres ajoutés
Un type de filtre, dans le Nova, c'est un dosage : combien de grave, de milieu et d'aigu sort de chacun de ses deux étages. D'autres dosages donnent d'autres filtres, sans rien coûter à la puce. Ils prennent la place du type **Notch**, dans tous les sons qui l'utilisent ; les autres types ne bougent pas.
- **Peak** : une bosse qui se promène, le reste du son demeure.
- **Vowel** : un passe-bas avec une bosse, le second étage décalé par Width. Tourne la fréquence : ça ouvre la bouche.
- **Phaser** : deux creux qui se déplacent. Mets un LFO sur la fréquence.

## Le multi-effet, premiers essais
Les puces d'effets (8 et 9) servent trois parts chacune, et il leur reste environ 30 % de temps libre : on peut y ajouter du programme, pas seulement changer des valeurs.
- **Distorsion pliée** : la distorsion lit la même table que l'overdrive des voix. Le pli agit sur toute la part mélangée : les notes d'un accord se mordent entre elles. Programmé : page Distortion, et dans l'application. C'est le bouton Distortion du son qui dose.
- **Réverbe boîte** (pas programmée) : longueurs des lignes très courtes, résonance métallique.
- **Réverbe longue** (pas programmée) : gain de boucle presque à 1.
Pas réussi : accorder les lignes de la réverbe comme des cordes. Elles sont enchaînées, pas parallèles.

## For whoever continues (technical)
- Loop: `loop.asm`, at P:$7BD of the mixing chip (chip 0, program at 0x30910 in the OS), called from P:$24B and P:$278 where the audio inputs are stored in X:$8 and X:$9 before going to every chip (Y:$C02 there). Output pairs, left/right: Y:$54/$5C main, $53/$5B and $52/$5A the others. Gains at Y:$7F0-7F2, times 4, high-pass at about 50 Hz with its memory at Y:$7F3-7F4, peaks of the main outputs at Y:$7F5-7F6 (`looper/out.s` reads them and sets them back to 0). 1918 cycles before, 2014 after. 67 words at most fit there (program kept below 2K): both sides share one routine.
- String oscillator: `strosc.asm` (every sample, from P:$31A), `strnote.asm` (note start, from P:$299), `strslow.asm` (settings, from P:$5FD, in four turns) and `strhost.asm` sit behind Novation's words in each voice chip, at P:$75A. The voice chip is full, so the string takes the place of oscillator 3 instead of adding to it. A voice is a string when the wave of oscillator 3 (byte 90) is 23, Audio input 2. State X:$480 to $493 + $10E per voice, lines of 768 samples at X:$800, $B00, $1000 and $1300: memory up to X:$15FF must exist, to check on a real chip. What feeds it is oscillators 1 and 2 and four times the noise, softened (the softer the darker the string: kept highs to the power 4) and with nothing below 100 Hz. The mixer's own noise is taken away again, so only the string is heard: heard raw, that burst was twenty times louder than the note (Simon's ear found it).
- `strhost` is a door: the main processor writes a word to X:$47F, then sends an address with bits 23 and 16 set, and the chip copies that word to that place of its program. It costs nothing when unused. `os_push` in `bend.s` puts the three hooks in all the voice chips (about 7.5 ms) at the first note of a string sound, and puts Novation's words back when the mode goes off.
- Cycles a sample on a voice chip, emulator's count, steady: Novation 2836; four strings 2226, four tubes 2229 (cones 2333), since oscillators 1 and 2 are left out when their level and the rings' are at zero; with oscillator 1, 2706 to 2813; with both, 3090 and 3199; four ordinary voices with the mode on, 2881. One hook for all that, at P:$31A (`hook_gate`), in place of the one at $65C. When oscillators 1 and 2 are needed, a copy of Novation's loop (P:$600-65B) runs from P:$75C: `my_send` takes those 92 words in the OS at power-up, so they are not in this repository. Tuning within 0.6 cent from note 33 to 81, up to 5 cents at the top when dark. The tube (`tube` in `strosc.asm`, wave 22, Audio input 1) is the same line, half as long, turned over at the end, with a reed 0.7 - 0.3 x pressure and the breath held at 0.8 or below: harmonics 1, 1/3, 1/5…, within 5 cents from note 33 to 69, 11 at note 81. The eleven sounds are `source/strings.json`, 374 bytes each.
- Our chip programs: sources in `looper/dsp/*.asm`, made into `looper/chips.s` by `dspasm.py` (it needs dsp56300's assembler, which silently drops half of some lines: every line is read back and compared; an operation with moves beside it is put together by `moves` in `dspasm.py`, the assembler doesn't know most of them). The OS keeps the chips' programs as length, address, words (0x30910 mixing, 0x32054 voices, 0x3366E effects) and sends them with 0x4776, called at 0x22CA. `build.py` makes the lengths longer, `my_send` sends our words after Novation's.
- The chips are eight DSP56362 (3K of program, 5.5K of X and of Y) and one DSP56303 (mixing), says the web; the ones here are not checked. External memory costs two more cycles an access (BCR = 2), not counted by the emulator.
- Effects chips: our programs wait behind Novation's and cost nothing until one is chosen. `poll.asm` is called once per sample from P:$530; the main processor sends it a word (X:$46) then its address (X:$47), and it writes that word in the running program. So a choice puts a call in place of one of Novation's instructions, and going back puts the instruction back: with nothing chosen, the chip runs Novation's program word for word, but for that one call. The list is `hooktab` in `bend.s`.
- The hooks: P:$55F `lofi`, `ring` or `sub`; $731 `tape`; $68B `plate` (back at $71F); $393 `mirror` and $40E `wide` or `jet`; $337 `tune` and $5AC `string` (back at $5CC). The slow movements of tape, plate and ring are computed once for the three parts (`tapelfo` one sample in two, `platelfo` one in four, `ringlfo` every sample), from empty places inside `poll`. $538 `gate` and `doze` come with any of them: a part whose input and effects have been under -100 dB for 65536 samples is skipped (its delay lines stand still) and works again at the very sample something comes in.
- Memory of ours: X:$34-47, X:$300 (+$67 per part), X:$508-509 tape, $510-519 plate, $520-523 string, $524 silence (+$99 per part), X:$690-699, X:$6A0-6D1 the plate's table (`plate_at` in `dspasm.py`), Y:$25-3E. X:$600-60F is where the chip receives from the others: never use it. X:$400-4FF looks empty but belongs to the phaser.
- Real cost of a sample. The emulator counts neither the chip's waiting (a register written, then used as an address less than four instructions later: up to 3 cycles; an accumulator computed, then moved at the next instruction: 1) nor the external memory (2 an access). Novation's programs almost never wait, which says the count is right. With all of it, on an effects chip: Novation 2403 at most, and 2848 on a voice chip, so that much is proven to fit. Ours, three parts playing: everything on at once was 3590 to 3620, now 2960 to 3030, 2850 without the shimmer; plate + echo + chorus + string 2830; our plate alone costs no more than Novation's reverb. With one part of three playing, everything on: 1550. The gain comes from `plate`, `string` and `tape` rewritten without waiting (same sound: compared with the old ones to the last bit, or one bit away) and from `gate`. Everything on at once with three parts playing on the same chip stays 6 % above what is proven to fit: to check on a real one.
- To write without waiting: load every address register four instructions ahead, put moves beside operations, let one pointer read a delay ahead of the one that writes. `plate.asm` is written that way; its table is laid out in the order it is read (";=" comments, worked out by `dspasm.py`).
- Echo: byte 281 is the left/right ratio, 32 (1:1) to 46. With 0, as in a blank sound, both echoes come 4 to 8 samples after the sound: the tape's waver can't be heard then.
- Chorus: `mirror.asm` turns the wave of the other side upside down when a type has only one, `wide.asm` rewrites the levels (each delay to one side) and `jet.asm` the two delays as well. Both are in the slow part of the program: nothing more per sample. X:$3F width, X:$41 sweep, X:$42 its level. For the phaser, `wide` also writes the two coefficients of each side again: p - 1 and its square / 2, at Y:$E6-E7 and F0-F1, p = (0.6 - 0.6 x depth x wave) cubed, 1 = the top; Novation has p = center - depth x wave. The type is bits 0-1 of byte 275: 0 quad, 1 chorus/flanger, 2 phaser, 3 ensemble. Delays are Y:$E6, E9, F0, F3 (samples × 4096, the step beside), levels Y:$EC-EF and F6-F9 (parts 2 and 3: +$99).
- String: `string.asm` takes over the comb, `tune.asm` sets its two lengths. X:$43 highs kept, X:$44 what goes in, X:$45 what comes back, X:$300 (+$67 per part) one turn of the left string's note, X:$301 the right one's. A3 (note 57) is 191.14 samples, checked on the voice chips' output; the string is within 0.2 cent of it from note 45 to 81. Notes come from `my_note`, at the head of the OS routine 0x17D48. Byte 260 is the level of distortion, EQ and comb on their own way out. A ringing string never changes length at once: what comes back fades out in eight steps, the length changes, then it fades in (about 5 ms in all; X:$302-305). Below 26 Hz nothing goes in, or the string would hold it (X:$521-522).
- Effects chip, part 1 (parts 2 and 3: +$67): X:$141/142 levels, X:$143 inputs (bit 0 = the part), X:$144 distortion, X:$146/147 its gain, X:$14C-14F EQ and comb boost, X:$155 comb frequency, X:$15B chorus speed, X:$166-168 depth, X:$169 feedback, X:$170 reverb loop gain, X:$171 damping, X:$173-178 line lengths, X:$179-17E diffusers, X:$17F delay time, X:$184 its feedback, X:$190/192/194 chorus, reverb and delay sends. Same overdrive table at Y:$600. Its busiest path takes 2015 cycles a sample.
- For the OS to work out a part's effects, the part needs a sound: pointers at 0x39BA0 (sound + 254) and 0x39BA4, bit 6 of 0x5C708 = use the sound's own effects.
- Filter: a type is X:$CD (1 = second stage shifted by Width, 2 = stages in parallel), then two times four weights from X:$CE: input, band, low, high. The OS tables at 0x3063C and 0x30684 only hold 0 or ±0.5. The OS sends them from two places, both hooked: 0x3F64 (type changed) and 0x63F6 (each note start). Raising the resonance limits (Y:$4, Y:$5) changed nothing.
- How the chip reads the curve: phase p goes from -1 to 1 over a period, output = p × curve(x), x = (1-|p|)/2 × K, clamped at the end of the curve. K = 61 × (2^(h/16+1) - 1) points per period with h = harden × 127/128, at most about 30 points per sample. Square = edge(p) - edge(p + width), double saw = the sum. `source/bend.js` does exactly this. Against the simulated chip, sawtooth, three curves: mostly under 1 dB by octave, 2 to 3 dB brighter in the top octave; more only where the level is very low.
- Wave folder: replace the instruction at P:$6EA by a short jsr to free program memory after $75A. There, with b = signal before the filter: gain by shifts, b = (b+1)/2 wrapped, then 1 - 2|b|; reload y1 from Y:$0 before returning. Time left in the chip with four voices: not measured.
- Audio chips are DSP563xx, uploaded by the OS at each boot. Host port at 0x8r000s: `s` = chip, `r` = register (0 ICR, 2 ISR, 5/6/7 data high/mid/low). Chips 1 to 6 = voices (4 each), 8 and 9 = effects, 0 = mix, audio inputs and vocoder.
- Writing to a chip: wait ISR bit 2, ICR = 8, wait ISR bit 4, ICR = 0, send the address word, wait for ISR bit 4 to clear, then the data words (ISR bit 1 before each). Address word: bits 0-14 address, bit 15 = Y memory, bit 23 = read. The OS routines are 48E8 (address), 4A0A (next word), 499A (address if needed, then word); er5 = the chip's base.
- The edge curve is at Y:$800 in each voice chip, last index used $3EF plus one for interpolation. The audio program itself needs no change.
- A whole curve is 1012 words: about 9 ms per chip and 53 ms for the six, from the word rate seen in the simulator. Rewriting it point by point every 250 ms while notes play gave no click in simulation; that is about a fifth of the main processor.
- Method: the real OS runs in our simulator, its writes to chip 1 are logged for one note, then replayed into the chip's own program running in `dsp56kEmu` (GPL v3, github.com/dsp56300/dsp56300). Pitch was set so that note 69 = 440 Hz; the real sample rate is not known. No effects, one note at a time, mixed afterwards.
- To get a plain waveform from a blank sound, set for each oscillator: pitch level, harden and formant width = 127, and sustain time = 127 for the envelopes.
- Code: `looper/bend.s` (curve, fold, pages, MIDI), `looper/shapes.js` makes `shapes.s` from `source/bend.js`. Checked by `simulateur/bend.cpp` and `tests/bend_nova.js`.
- Wavetable (11 still, 12 up, 13 down): K = 988 points a period at Harden 50 (measured, 494 per half wave), output = p × curve((1-|p|)/2 × K), so curve(x) = w(p)/p with p = 1 - x/494 for any odd wave w = sum of sines. Signs of the harmonics are free (not heard) and chosen for loudness: `BEND.table`. 20 random harmonics came back within 1 % on the simulated chip, notes 33 to 69. Synth side: `waves` (8 × 127 points), `wave` in `bend.s`, MIDI `8 number points sum`, one message every 95 ms.
- Bloom (9) and Settle (10): `alive_step` in `bend.s` reads bit 6 of 0x39C4A + 24 per voice (key held). The sustain pedal does not count: the OS clears that bit when the key goes up, and only keeps the pedal of the parts played by MIDI (0x3A290 + 128 per channel + 64), not the keyboard's, moves each chip's place in ms, and gives one moved chip its curve: about 55 ms. Voices fill chip 1 first, then chip 2. `my_filt2`, which runs at each voice start with er5 = 0x80000 + chip, restarts the travel.
- MIDI, type 60 after the usual header: `0` and `1` = half a curve (127 points of 14 bits, one in four, then the 7-bit sum); `2 colour amount`; `4 fold amount`; `5 distortion-fold amount`; `6 filter`; `7 effect amount`; `8 number points sum` a wave of the table; `9 outputs amount` the loop; `10 kind movement` the reverb; `11 kind wear` the echo; `12 kind amount` the chorus; `13 kind ring` the comb; `14 on` the string oscillator; `3` asks, the answer is `3 colour amount busy fold amount distortion-fold amount filter effect amount`. The official OS ignores all of it.
- Overdrive: a = 1 - d(1-|s|), d = 1 - ((127-knob)/128)²; a is doubled until it reaches 0.5 to 1, that picks a word of Y:$600-$7FF, Novation's being 1/(4a). m6 wraps the address in 512 words.
- Load: the voice program takes 2857 cycles a sample whatever it plays (emulator's count, stalls ignored). With the master tune centred, A = 440 gives about 40650 samples a second: at 120 MHz, 2950 cycles. Clock and margin are guesses, so prefer changing tables to adding code.
- Never commit the dumped chip programs, the original curve or the logs: they are Novation's.

## Écartée : une petite batterie échantillonnée
Simon n'en veut pas. Les chiffres restent, la place peut servir aux effets.

Dans chaque puce d'effets, Novation n'utilise jamais environ 2300 mots de mémoire X ($2DD-$5FC et $606-$BFF, en simulation, tous effets en marche) : trois octets par mot, donc environ 7000 points de 8 bits, un tiers de seconde à 20 kHz par puce. La puce jouerait, le processeur principal donnerait seulement le départ. Il reste 53 mots de programme avant P:$800.

## Reste à vérifier
- Sur un vrai Nova : tout. En simulation, réécrire la courbe sans arrêt avec six boucles retarde l'horloge de 1,5 ms au pire ; 3 ms avec Bloom.
- Où ranger le réglage pour qu'il survive à l'extinction, sans gêner la sauvegarde.
- Quelles matières garder : c'est Simon qui choisit à l'oreille.
- The simulated voice chip never answers when the OS asks how loud a voice is, so the OS cuts each voice about 10 ms after the key is let go (word $3C1 in the voice's flags), with a click. The real chip answers. For listening tests with releases, drop that word from the log.
