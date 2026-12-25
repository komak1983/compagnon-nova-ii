# Un firmware modifié pour le Novation Nova II

**Français** · [English](#custom-firmware-for-the-novation-nova-ii)

Le Nova II (2000) n'est plus suivi par Novation depuis longtemps. Son dernier OS est le 2.0. Ici, on le modifie : un **firmware alternatif, non officiel**, qui s'installe par MIDI comme une mise à jour normale, et qui se retire de la même façon.

État : tout tourne sur un Nova II **simulé** (l'OS 2.0 d'origine dans un émulateur). Le premier essai sur une vraie machine est en cours. Rien n'est garanti.

![Le logo de démarrage du firmware modifié](img/logo.png)

## L'idée : un synthé qu'on comprend en le regardant

Le Nova II sonne très bien, mais son interface cache beaucoup de choses : des sous-menus partout, des modulations qu'on ne retrouve plus, un écran qui n'affiche que des chiffres. Le firmware modifié change ça, sans ajouter de menus.

![L'écran du Nova dessine les enveloppes, les LFO et le filtre](img/ecran.png)

- **L'écran dessine.** Tourne un bouton d'enveloppe, de LFO, de filtre, ou la largeur et la synchro d'un oscillateur : sa forme se trace en direct sur la deuxième ligne. Joue une note : une barre avance sur l'enveloppe ou le LFO, là où cette note en est.
- **Brancher sans menu.** Tiens le bouton d'une source (LFO, enveloppe, molette) et tourne le bouton de la cible : le lien est fait. L'aftertouch aussi : bouton Wheel tenu, puis touches bien enfoncées.
- **Qui bouge quoi, dans les deux sens.** Pousse la molette : l'écran dit ce qu'elle module dans ce son. Garde les touches bien enfoncées : pareil pour l'aftertouch. Tourne la coupure : l'écran dit ce qui la fait bouger (enveloppes, LFO, molette). Tourne un bouton d'enveloppe ou de LFO : il dit ce que celui-ci fait bouger.
- **La valeur d'avant.** Quand tu tournes un bouton, sa valeur de départ reste affichée à côté de la nouvelle.
- **Le niveau de sortie.** Sur la page du son, deux barres à gauche de la deuxième ligne, un point par décibel environ. Un témoin s'allume une seconde quand la sortie sature.
- **Un tempo qui tient.** Tourner un bouton ne fait plus trembler l'arpégiateur.
- **Un looper MIDI en temps réel** (tu joues, il répète, tu ajoutes des couches ; ou pas à pas) et un [menu d'arpégiateur refait](menu-arp.md), en trois modes simples : OFF, ARP, LOOP.
- **Un vocodeur qui parle sans micro** : le synthé prononce une phrase envoyée par l'application, ou des voyelles. [Le détail](vocodeur.md).
- **Du son en plus** : un oscillateur à [corde et à tube](corde.md), des effets refaits, du [circuit bending](couleur.md) sans fer à souder.

L'application qui va avec (une page web) montre la même chose en grand : un tableau « Qui bouge quoi » pour tout le son, et la liste des sons d'une sauvegarde qui réagissent à l'aftertouch ou à la molette.

## Pour les bidouilleurs : ce qu'on a trouvé dans la machine

**La page des développeurs : [comment on a fait, étape par étape](developpeurs.md).**

Tout ça vient de la lecture de l'OS 2.0. Les détails et les adresses sont dans [CLAUDE.md](../CLAUDE.md) et dans `looper/`.

- **Processeur principal** : un H8/300H à 16 MHz. L'OS est copié de la mémoire flash vers la mémoire vive et tourne là. Il restait environ 78 Ko libres : c'est là que vit notre code.
- **Le son** : des puces DSP563xx. Une pour le mixage, une par groupe de 4 voix, deux pour les effets. Le Nova II de base a 12 voix (3 puces) ; les cartes d'extension en ajoutent 12 ou 24. L'OS compte les puces qui répondent à l'allumage, jusqu'à 48 voix : c'est le même que celui de la Supernova II. L'OS leur envoie leurs programmes à l'allumage, donc on peut y glisser les nôtres.
- **L'écran** : ce n'est pas un afficheur à lettres, c'est une grille de 132 × 18 points. La puce de mixage la dessine à partir d'une table de 169 caractères (8 lignes de 6 points) que l'OS lui envoie à l'allumage. On lui prête les nôtres : 20 caractères côte à côte font une image de 120 × 8 points.
- **La mise à jour** : le fichier MIDI est reçu en entier et vérifié avant d'écrire la flash. Un OS abîmé retombe sur l'OS de secours en mémoire morte. La touche MUTE tenue à l'allumage attend un nouvel OS : c'est la porte de retour.
- **Touches cachées à l'allumage** : Part 5 (version et test mémoire), Part 6 (remettre l'OS de secours), SOLO (envoyer cet OS par MIDI), Octave − (calibrer les molettes).
- **Un menu MIDI caché** : appuyer sur Range environ 2 secondes après l'allumage (l'OS regarde ce bouton à la fin de son démarrage). Quatre pages : Channeliser Out/In, MIDI event Filter, MIDI channel Filter, Send MIDI stream.
- **Mode démo** (dans le manuel) : Global et Find ensemble, puis une touche de part.
- **Lire les puces du son pendant qu'elles jouent** : l'OS sait le faire (0x480E, après 0x46A0 qui choisit la voix), il s'en sert pour savoir quelle voix il peut reprendre. Dans chaque voix, en mémoire Y : $7F, $80, $81 = niveau des enveloppes 1, 2 et 3 ; $86 et $8B = où en sont les LFO 1 et 2. En mémoire X, $33 dit si la touche est tenue. Mesuré en faisant tourner le programme des puces. Les LFO partent toujours du même point : le carré commence en bas, le triangle en haut, la dent de scie monte.
- **Le volume de chaque part** : sa puce d'effets garde une crête en Y:$C7 (l'OS s'en sert pour le voyant de saturation), avant le volume de la part, qui est en X:$18D. On lit les deux, et on aide la crête à redescendre : seule, elle met six secondes.
- **Compare** (dans le manuel, tenu) : le son enregistré revient tant que le bouton est appuyé. Notre OS redessine alors la deuxième ligne : la forme d'avant, puis celle d'après.
- **Regarder dans une vraie machine** : l'OS modifié répond à une question MIDI en lecture seule (« qu'y a-t-il à cette adresse ? »). L'application en fait un fichier de diagnostic, pour comparer avec la simulation.
- **Méthode** : notre code s'accroche à l'OS par une vingtaine de petits détours (lecture des boutons, horloge, écran, MIDI). On ne publie que nos modifications : chacun fournit son propre fichier `n2kos2.mid` de Novation.
- **Supernova II** (clavier et rack) : ses trois programmes de puces sont identiques à ceux du Nova II. Une partie du firmware y est portée.

Pour tester sans synthé : `simulateur/` fait tourner l'OS dans un émulateur ([Gearmulator](https://github.com/dsp56300/gearmulator) pour le processeur), avec des tests automatiques.

Tu as un Nova II, une Supernova II, des idées ou des trouvailles ? [Écris ici](https://github.com/komak1983/compagnon-nova-ii/issues).

---

# Custom firmware for the Novation Nova II

Novation stopped supporting the Nova II (2000) long ago; its last OS is 2.0. This project modifies it: an **unofficial, alternative firmware** (a firmware hack, or mod), installed over MIDI like a normal OS update and removed the same way.

Status: everything runs on a **simulated** Nova II (the original OS 2.0 in an emulator). The first test on a real unit is under way. No warranty.

## The idea: a synth you understand by looking at it

The Nova II sounds great, but its interface hides a lot: submenus everywhere, modulation routings you cannot find again, a display that only shows numbers. The custom firmware changes that without adding menus.

- **The display draws.** Turn an envelope, LFO or filter knob, or an oscillator's width and sync: its shape is drawn live on the second line. Play a note: a bar walks along the envelope or the LFO, where that note is.
- **Patch without menus.** Hold a source button (LFO, envelope, wheel) and turn the target's knob: the routing is made. Aftertouch too: hold Wheel, then press the keys hard.
- **What moves what, both ways.** Push the mod wheel: the display says what it modulates in this patch. Keep the keys pressed hard: the same for aftertouch. Turn the cutoff: the display says what moves it (envelopes, LFOs, wheel). Turn an envelope or LFO knob: it says what that one moves.
- **The previous value.** While you turn a knob, the value it started from stays next to the new one.
- **The output level.** Two bars on the left of the second line, on the sound's page, about one dot a decibel. A light comes on for a second when the output clips.
- **A steady tempo.** Turning a knob no longer makes the arpeggiator shake.
- **A real-time MIDI looper** (you play, it repeats, you add layers; or step by step) and a [redesigned arpeggiator menu](menu-arp.md) with three simple modes: OFF, ARP, LOOP.
- **A vocoder that speaks with no microphone**: the synth says a phrase sent by the app, or vowels. [Details](vocodeur.md#the-vocoder-without-a-microphone).
- **More sound**: a [string and tube oscillator](corde.md#the-string-and-tube-mode) (physical modelling), rebuilt effects, [circuit bending](couleur.md) without a soldering iron.

The companion app (one web page) shows the same on a big screen: a "What moves what" board for the whole patch, and the list of sounds in a backup that react to aftertouch or to the wheel.

## For tinkerers: what we found inside

**The developers' page: [how it was done, step by step](developers.md).**

All of this comes from reading OS 2.0. Details and addresses are in [CLAUDE.md](../CLAUDE.md) and in `looper/`.

- **Main processor**: an H8/300H at 16 MHz. The OS is copied from flash to RAM and runs there. About 78 KB were free: our code lives there.
- **Sound**: DSP563xx chips. One for mixing, one per group of 4 voices, two for effects. The base Nova II has 12 voices (3 chips); expansion cards add 12 or 24. The OS counts the chips that answer at power-up, up to 48 voices: it is the same OS as the Supernova II's. The OS sends them their programs at power-up, so ours can be slipped in.
- **Display**: not a character display but a grid of 132 × 18 dots. The mixing chip draws it from a table of 169 characters (8 rows of 6 dots) that the OS sends at power-up. We lend it our own: 20 characters side by side make a 120 × 8 picture.
- **Updating**: the MIDI file is received whole and checked before flash is written. A damaged OS falls back to the rescue OS in ROM. Holding MUTE at power-up waits for a new OS: that is the way back.
- **Hidden power-up keys**: Part 5 (version and RAM test), Part 6 (restore the rescue OS), SOLO (send that OS over MIDI), Octave − (calibrate the wheels).
- **A hidden MIDI menu**: press Range about 2 seconds after power-up (the OS looks at that button at the end of its start). Four pages: Channeliser Out/In, MIDI event Filter, MIDI channel Filter, Send MIDI stream.
- **Demo mode** (in the manual): Global and Find together, then a part key.
- **Reading the sound chips while they play**: the OS can (0x480E, after 0x46A0 which picks the voice), it does so to know which voice it may take over. In each voice, in Y memory: $7F, $80, $81 = level of envelopes 1, 2 and 3; $86 and $8B = where LFO 1 and 2 are. In X memory, $33 tells whether the key is down. Measured by running the chips' program. The LFOs always start from the same point: the square starts low, the triangle high, the saw rises.
- **The volume of each part**: its effects chip keeps a peak in Y:$C7 (the OS uses it for the overload light), before the part's volume, which is in X:$18D. We read both, and help the peak down: alone it takes six seconds.
- **Compare** (in the manual, held): the stored sound comes back while the button is down. Our OS then draws the second line again: the shape before, then the one after.
- **Looking inside a real unit**: the modified OS answers a read-only MIDI question ("what is at this address?"). The app turns it into a diagnosis file, to compare with the simulation.
- **Method**: our code hooks into the OS through about twenty small detours (knob reading, clock, display, MIDI). Only our changes are published: each owner supplies their own `n2kos2.mid` from Novation.
- **Supernova II** (keyboard and rack): its three chip programs are identical to the Nova II's. Part of the firmware is ported.

To test without a synth: `simulateur/` runs the OS in an emulator ([Gearmulator](https://github.com/dsp56300/gearmulator) for the processor), with automatic tests.

Own a Nova II or a Supernova II, have ideas or findings? [Write here](https://github.com/komak1983/compagnon-nova-ii/issues).
