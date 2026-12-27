# Compagnon Nova II : firmware modifié, éditeur de sons et circuit bending pour le synthé Novation Nova II

**Français** · [English](#english)

https://ko-fi.com/komakzik

**[Ouvrir l'application](https://komak1983.github.io/compagnon-nova-ii/)** (Chrome ou Edge) · **[Open the app](https://komak1983.github.io/compagnon-nova-ii/)** (Chrome or Edge)


Un petit logiciel pour le **Novation Nova II** (Nova 2), le synthétiseur à clavier du constructeur anglais Novation : une seule page web, sans rien à installer. Le logiciel est en français ou en anglais, avec un bouton en haut à droite.

![La façade : tous les réglages du son sur un seul écran](docs/img/facade.png)

- **Régler le son** : tout sur une façade rangée comme celle du Nova, sans sous-menus. Un tableau « Qui bouge quoi » montre d'un coup tout ce que font la molette, la pression des touches, les LFO et les enveloppes, et dans l'autre sens, tout ce qui bouge un réglage. Dans une sauvegarde, il retrouve aussi les sons qui réagissent à l'appui des touches ou à la molette. Elle suit aussi les vrais boutons du synthé.
- **Garder ses sons** : sauvegarder toute la mémoire dans un fichier, la remettre, revenir aux sons d'usine.
- **Faire du circuit bending** : tordre le son à la source, sans fer à souder. [Voir plus bas](#circuit-bending).
- **Installer un firmware modifié** (expérimental) : un OS alternatif, non officiel, où l'écran du synthé dessine les enveloppes et dit ce qui module quoi, avec un looper et un [menu d’arpégiateur refait](docs/menu-arp.md). [Tout est expliqué ici](docs/firmware.md), y compris ce qu'on a trouvé dans la machine. On peut toujours renvoyer l'OS officiel.

## Circuit bending

Le Nova II est entièrement numérique. On peut donc le détourner par le logiciel : on change les courbes que lisent ses puces audio, et on y ajoute même un programme à nous, sans ouvrir le synthé.

**Dans l'ordinateur, même sans Nova** : ouvre `index.html`, onglet « Circuit bending ». Choisis une matière, ouvre une table d'ondes ou dessine la courbe à la souris, joue au clavier, plie l'onde, enregistre et partage ta courbe.

**Dans le Nova, avec l'OS modifié** (expérimental, essayé seulement sur le Nova simulé) :

- **Mode corde et tube** : l'oscillateur 3 devient une vraie corde, pincée ou frottée à l'archet, ou un tube dans lequel on souffle (clarinette, flûte de Pan, flûte traversière, hautbois, duduk, saxophone), ou une lame qu'on frappe (marimba, cloche, tom). Un par note, avec dix-huit sons prêts à jouer. [Le tuto](docs/corde.md).
- **Un vocodeur qui parle sans micro** : dis une phrase à l'ordinateur, l'application l'envoie au vocodeur du Nova, et le synthé la prononce avec le son que tu joues. Des voyelles aussi, à chaque note ou à la molette. Et au tempo : un accord tenu joue une batterie, ou passe dans un filtre qui danse à chaque pas. [Comment](docs/vocodeur.md).
- **Couleur** : une autre matière pour les oscillateurs (Métal, Verre, Voix…), ta propre courbe, ou une matière qui suit la note : elle s'ouvre tant que tu tiens la touche, ou part sauvage et se calme.
- **Table d'ondes** : la courbe devient l'onde entière, et la position glisse dans une table de huit ondes, à la main ou avec la note. Voyelles, orgue, cloches, au hasard, ou une table tirée de ta voix ou d'un petit son (.wav, .mp3).
- **Pliage** : le bouton Overdrive replie l'onde, avec un son proche de la FM, ou la casse en morceaux. L'effet Distorsion peut plier tout l'accord.
- **Notre effet** : un petit programme à nous dans les puces d'effets, avec Lo-fi, Ring (modulation en anneau) et Sub (une octave en dessous).
- **Des patterns d'arpège qu'on voit** : l'écran dessine le motif à côté de son numéro.
- **Réverbe et écho** : une réverbe à plaque, une pièce, une réverbe presque sans fin ou une traîne qui monte d'octave en octave (Shimmer) à la place de l'ancienne, plus chaudes et plus larges, et un écho à bande qui s'use.
- **Chorus, flanger et peigne** : un chorus vraiment stéréo, un phaser et un flanger « jet » qui balaient par octaves, un côté monte quand l'autre descend, et un filtre en peigne accordé sur la note, comme une corde pincée.
- **Boucle** : ce qui sort revient dans l'entrée audio, repasse par les filtres, les enveloppes et les effets, et finit par s'auto-osciller. À volume bas !
- **Un tempo qui tient** : avec l'OS d'origine, tourner un bouton fait trembler l'arpégiateur, et peut même l'arrêter. C'est corrigé.
- **Brancher sans menu** : tiens le bouton d'une source (LFO 1, LFO 2, Env 2, Env 3, Wheel) et tourne le bouton de ce qu'elle doit faire bouger : la coupure, la résonance, la vitesse d'un LFO, ou le bouton de valeur des oscillateurs. Le lien se crée, l'écran le confirme. Wheel tenu et touches bien enfoncées : la source devient l'aftertouch.
- **Un écran qui explique** : pousse la molette de modulation, l'écran dit ce qu'elle module dans ce son, et ce que fait la pression des touches. Garde les touches bien enfoncées : pareil pour la pression seule. Tourne un bouton : sa valeur d'avant reste affichée, avec ce qui bouge ce réglage. Tourne un bouton d'enveloppe ou de LFO : l'écran dit aussi ce qu'il fait bouger.
- **Des dessins sur l'écran du synthé** : tourne un bouton d'enveloppe, de LFO ou de filtre, et sa forme se dessine en direct. L'écran du Nova est une grille de points, on en profite.

  ![Enveloppe, LFO et filtre dessinés sur l'écran du Nova, en simulation](docs/img/ecran.png)
- **Des dessins vivants** : joue une note, et une barre avance sur l'enveloppe ou sur le LFO, là où la note en est vraiment. Le firmware le demande aux puces du son.

  ![Une barre avance sur l'enveloppe puis sur le LFO pendant que la note joue, en simulation](docs/img/ecran-vivant.gif)
- **Un looper en temps réel** : tu joues, il reprend tes notes et tes mouvements de boutons, sur 1, 2 ou 4 mesures, et tu ajoutes des couches par-dessus. Une boucle pour chacune des six parts, avec du swing et une transposition ([mode d'emploi](docs/menu-arp.md)).
- **Ou pas à pas** : la même boucle se remplit aussi sur le pavé de choix des sons, devenu une grille de 16 pas par mesure, avec des réglages propres à chaque pas.
- **Six vumètres** : dans la page des boucles, chaque part montre ce qu'elle fait (`L` boucle, `A` arpège, `x` coupée) et son volume en direct.

  ![Les six parts et leurs vumètres, en simulation](docs/img/vumetres.gif)
- **Le niveau de sortie** : sur la page du son, deux barres, gauche et droite. Un témoin s'allume quand la sortie sature.

  ![Le niveau de sortie à côté du numéro du son, en simulation](docs/img/niveau.gif)
- **Filtres** : le type Notch peut devenir Peak, Vowel ou Phaser.

**Ton Nova à toi** : choisis tes effets, et l'application peut les écrire dans l'OS modifié. Le synthé les retrouve alors à chaque allumage (la boucle, jamais). Sinon rien n'est gardé : éteins le Nova, le son d'origine revient. Des extraits s'écoutent dans l'application, même sans Nova. Comment ça marche et ce qu'on a essayé : [docs/couleur.md](docs/couleur.md).

**Tu as trouvé un son qui te plaît ?** Enregistre ta courbe et partage-la [ici](https://github.com/komak1983/compagnon-nova-ii/issues), en disant ce que tu préfères ou ce qui ne sert à rien. Si GitHub refuse le fichier `.json`, mets-la dans un `.zip`.

![L’onglet circuit bending : la courbe à dessiner, les matières et le clavier](docs/img/bending.png)

## Utiliser

1. Brancher les deux câbles MIDI (IN et OUT) entre l'ordinateur et le Nova.
2. Ouvrir [l'application](https://komak1983.github.io/compagnon-nova-ii/) avec **Chrome** ou **Edge**, ou télécharger `index.html` et l'ouvrir (Safari ne sait pas parler en MIDI).
3. Cliquer sur **Connecter**, puis commencer par une sauvegarde.

## À savoir

> **Bon à savoir.** Changer d'OS ne touche qu'au programme du synthé : on peut remettre l'OS officiel, et le Nova garde une copie de secours. Ne coupe juste pas le courant pendant l'envoi. Projet amateur, sans lien avec Novation ni garantie, pas encore essayé sur un vrai synthé. L'application reconnaît la machine branchée : la Supernova II a son propre OS et son propre onglet, le reste est refusé.

- Testé sur un Nova II simulé (l'OS 2.0 d'origine qui tourne dans un émulateur), **pas encore sur un vrai synthé**.
- Pour changer d'OS, l'application fait d'abord renvoyer l'OS officiel : on vérifie ainsi que la manœuvre marche chez soi.
- L'OS de Novation n'est pas fourni ici : le logiciel demande ton propre fichier `n2kos2.mid`, à télécharger [chez Novation](https://downloads.focusrite.com/novation/synthesisers-legacy/nova-ii-keyboard). Il ne contient que nos modifications.
- Pour le Nova II à clavier, et en partie pour la **Supernova II** à clavier ou en rack : la corde et le tube, le filtre transformé et le tempo stable. Essayé seulement en simulation : si tu en as une, dis-nous [ici](https://github.com/komak1983/compagnon-nova-ii/issues) ce que ça donne. Projet indépendant, sans lien avec Novation.

## Pour les développeurs
**[Ce qu'on a fait, ce qu'on a trouvé, et comment](docs/developpeurs.md)** : la page à lire en premier.

Le code est dans `source/`, le looper (assembleur H8/300H) dans `looper/`, le Nova simulé dans `simulateur/`. Tout est expliqué dans [CLAUDE.md](CLAUDE.md). Le simulateur utilise le processeur émulé de [Gearmulator](https://github.com/dsp56300/gearmulator) (GPL v3), téléchargé à part.

Merci à [The Usual Suspects](https://theusualsuspects.io), auteurs de Gearmulator : sans leur processeur émulé, rien de tout ça n'aurait pu être testé.

Auteur : Simon (komakgame), suite de son éditeur « Komak Nova Edit » fait avec Max/MSP en 2011.

## Licence

[CC0 1.0](LICENSE) : chacun en fait ce qu’il veut. Elle couvre notre travail, pas l’OS de Novation.

---

<a id="english"></a>
# English: custom firmware, patch editor and circuit bending for the Novation Nova II synthesizer

[Français](#readme) · **English**

https://ko-fi.com/komakzik

A small, free app for the **Novation Nova II** (Nova 2), the keyboard synthesizer made by the English company Novation: a single web page, nothing to install. The app is in English or French: use the button at the top right.

- **Edit sounds**: every setting on one panel, laid out like the Nova's, with no submenus. A "What moves what" board shows at a glance everything the wheel, key pressure, LFOs and envelopes do, and the other way round, everything that moves a setting. In a backup, it also finds the sounds that react to key pressure or to the wheel. It also follows the synth's real knobs.
- **Keep your sounds**: save the whole memory to a file, put it back, return to the factory sounds.
- **Do circuit bending**: twist the sound at its source, no soldering iron needed. [See below](#circuit-bending-in-english).
- **Install a custom firmware** (experimental): an unofficial, alternative OS (firmware hack / mod) where the synth's display draws the envelopes and tells what modulates what, with a MIDI looper and a [redesigned arpeggiator menu](docs/menu-arp.md) (page in French). [All explained here](docs/firmware.md#custom-firmware-for-the-novation-nova-ii), including what we found inside the machine. The official OS can always be sent back.

<a id="circuit-bending-in-english"></a>
## Circuit bending

The Nova II is entirely digital, so it can be bent in software: we change the curves its audio chips read, and even add a program of our own, without opening the synth.

**In the computer, even without a Nova**: open `index.html`, "Circuit bending" tab. Pick a material, open a wavetable or draw the curve with the mouse, play the keyboard, fold the wave, save and share your curve.

**In the Nova, with the modified OS** (experimental, only tried on the simulated Nova):

- **String and tube mode** (physical modelling): oscillator 3 becomes a real string, plucked or bowed, or a tube you blow into (clarinet, pan flute, concert flute, oboe, duduk, saxophone), or a blade you strike (marimba, bell, tom). One per note, with eighteen sounds ready to play. [How to](docs/corde.md#the-string-and-tube-mode).
- **A vocoder that speaks with no microphone**: say a sentence to the computer, the app sends it to the Nova's vocoder, and the synth speaks it with the sound you play. Vowels too, at each note or with the wheel. And in tempo: a held chord plays a drum beat, or goes through a filter that dances at each step. [How](docs/vocodeur.md#the-vocoder-without-a-microphone).
- **Colour**: another material for the oscillators (Metal, Glass, Voice…), your own curve, or a material that follows the note: it opens as long as you hold the key, or starts wild and settles.
- **Wavetable synthesis**: the curve becomes the whole wave, and the position glides through a table of eight waves, by hand or with the note. Vowels, organ, bells, random, or a table made from your voice or any short sound (.wav, .mp3).
- **Wave folding**: the Overdrive knob folds the wave, for a sound close to FM, or breaks it to pieces. The Distortion effect can fold the whole chord.
- **Our own effect**: a small program of ours in the effects chips, with Lo-fi, Ring (ring modulation) and Sub (an octave down).
- **Arpeggio patterns you can see**: the display draws the pattern beside its number.
- **Reverb and echo**: a plate, a room, an almost endless reverb or a tail that climbs octave by octave (Shimmer) in place of the old one, warmer and wider, and a tape echo that wears out.
- **Chorus, flanger and comb**: a chorus that is truly stereo, a phaser and a "jet" flanger that sweep by octaves, one side up while the other goes down, and a comb filter tuned to the note, like a plucked string.
- **Feedback loop**: what goes out comes back into the audio input, through the filters, envelopes and effects again, until it oscillates by itself. At low volume!
- **A steady tempo**: with the original OS, turning a knob makes the arpeggiator shake, and can even stop it. Fixed.
- **Patch without menus**: hold a source button (LFO 1, LFO 2, Env 2, Env 3, Wheel) and turn the knob of what it should move: cutoff, resonance, an LFO's speed, or the oscillators' value knob. The routing is made and the display confirms it. Wheel held with the keys pressed hard: the source becomes aftertouch.
- **A display that explains**: push the modulation wheel and the display says what it modulates in this sound, and what key pressure does. Keep the keys pressed hard: the same for the pressure alone. Turn a knob: its previous value stays on the display, along with what moves that setting. Turn an envelope or LFO knob: the display also says what it moves.
- **Shapes on the synth's display**: turn an envelope, LFO or filter knob and its shape is drawn live. The Nova's display is a grid of dots, so we use it.

  ![Envelope, LFO and filter drawn on the Nova's display, simulated](docs/img/ecran.png)
- **Living drawings**: play a note, and a bar walks along the envelope or the LFO, where the note really is. The firmware asks the sound chips.

  ![A bar walks along the envelope, then the LFO, while the note plays, simulated](docs/img/ecran-vivant.gif)
- **A real-time looper**: you play, it repeats your notes and knob moves over 1, 2 or 4 bars, and you add layers on top. One loop for each of the six parts, with swing and transpose.
- **Or step by step**: the same loop can also be filled on the sound keypad, which becomes a grid of 16 steps a bar, with settings of its own for each step.
- **Six meters**: on the loop page, each part shows what it does (`L` loop, `A` arpeggio, `x` muted) and its volume, live.

  ![The six parts and their meters, simulated](docs/img/vumetres.gif)
- **The output level**: two bars, left and right, on the sound's page. A light comes on when the output clips.

  ![The output level beside the sound's number, simulated](docs/img/niveau.gif)
- **Filters**: the Notch type can become Peak, Vowel or Phaser.

**A Nova of your own**: choose your effects and the app can write them into the modified OS, so the synth starts with them (never with the feedback loop). Otherwise nothing is kept: switch the Nova off and the original sound comes back. Samples can be heard in the app, even without a Nova. How it works and what was tried: [docs/couleur.md](docs/couleur.md) (partly in French).

**Found a sound you like?** Save your curve and share it [here](https://github.com/komak1983/compagnon-nova-ii/issues), and tell us what you prefer or what is useless. GitHub may refuse `.json` files: put it in a `.zip`.

## How to use it

1. Connect both MIDI cables (IN and OUT) between the computer and the Nova.
2. Open [the app](https://komak1983.github.io/compagnon-nova-ii/) in **Chrome** or **Edge**, or download `index.html` and open it (Safari does not support MIDI).
3. Click **Connect**, then start with a backup.

## Good to know

> **Good to know.** Changing the OS only touches the synth's program: the official OS can be put back, and the Nova keeps a spare copy. Just do not cut the power while it is being sent. Amateur project, not affiliated with Novation, no warranty, not yet tried on a real synth. The app recognises the machine: the Supernova II has an OS and a tab of its own, anything else is refused.

- Tested on a simulated Nova II (the original OS 2.0 running in an emulator), **not yet on a real synth**.
- To change the OS, the app has you send the official one first: that way you know it works for you.
- Novation's OS is not provided here: the app asks for your own `n2kos2.mid` file, which you can download [from Novation](https://downloads.focusrite.com/novation/synthesisers-legacy/nova-ii-keyboard). This repository only contains our changes.
- For the Nova II keyboard, and partly for the **Supernova II** keyboard or rack: string and tube, the transformed filter and the steady tempo. Only tried in simulation: if you own one, tell us [here](https://github.com/komak1983/compagnon-nova-ii/issues) how it goes. Independent project, not affiliated with Novation.

## For developers
**[What we did, what we found, and how](docs/developers.md)**: read this first.

The code is in `source/`, the looper (H8/300H assembly) in `looper/`, the simulated Nova in `simulateur/`. Everything is explained in [CLAUDE.md](CLAUDE.md), in English. The simulator uses the emulated processor from [Gearmulator](https://github.com/dsp56300/gearmulator) (GPL v3), downloaded separately.

Thanks to [The Usual Suspects](https://theusualsuspects.io), authors of Gearmulator: without their emulated processor, none of this could have been tested.

Author: Simon (komakgame), following on from his "Komak Nova Edit" editor made with Max/MSP in 2011.

## License

[CC0 1.0](LICENSE): do whatever you like with it. It covers our work, not Novation's OS.
