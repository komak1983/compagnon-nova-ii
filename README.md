# Compagnon Nova II : éditeur de sons pour le synthé Novation Nova II

**Français** · [English](#english)


Un petit logiciel pour le **Novation Nova II** (Nova 2), le synthétiseur à clavier du constructeur anglais Novation : une seule page web, sans rien à installer. Le logiciel est en français ou en anglais, avec un bouton en haut à droite.

![La façade : tous les réglages du son sur un seul écran](docs/img/facade.png)

- **Régler le son** : tout sur une façade rangée comme celle du Nova, sans sous-menus. Elle suit aussi les vrais boutons du synthé.
- **Garder ses sons** : sauvegarder toute la mémoire dans un fichier, la remettre, revenir aux sons d'usine.
- **Circuit bending** : tordre la forme de l'onde à la souris et l'entendre tout de suite dans l'ordinateur, même sans Nova. Avec l'OS modifié, la courbe part aussi dans les puces du Nova, et son bouton Overdrive peut [replier l'onde](docs/couleur.md) comme de la FM, l'effet Distorsion aussi, et le filtre Notch peut devenir Peak, Vowel ou Phaser (expérimental).
- **Changer d'OS** : renvoyer l'OS officiel, ou une version avec un looper et un [menu d’arpégiateur refait](docs/menu-arp.md) (expérimental).

![L’onglet circuit bending : la courbe à dessiner, les matières et le clavier](docs/img/bending.png)

## Utiliser

1. Brancher les deux câbles MIDI (IN et OUT) entre l'ordinateur et le Nova.
2. Télécharger `index.html` et l'ouvrir avec **Chrome** ou **Edge** (Safari ne sait pas parler en MIDI).
3. Cliquer sur **Connecter**, puis commencer par une sauvegarde.

## À savoir

- Testé sur un Nova II simulé (l'OS 2.0 d'origine qui tourne dans un émulateur), **pas encore sur un vrai synthé**.
- Changer d'OS est l'opération la plus délicate. À ne faire qu'avec une alimentation fiable, et en renvoyant d'abord l'OS officiel.
- L'OS de Novation n'est pas fourni ici : le logiciel demande ton propre fichier `n2kos2.mid`, à télécharger [chez Novation](https://downloads.focusrite.com/novation/synthesisers-legacy/nova-ii-keyboard). Il ne contient que nos modifications.
- Pour le Nova II à clavier. Projet indépendant, sans lien avec Novation.

## Pour les développeurs

Le code est dans `source/`, le looper (assembleur H8/300H) dans `looper/`, le Nova simulé dans `simulateur/`. Tout est expliqué dans [CLAUDE.md](CLAUDE.md). Le simulateur utilise le processeur émulé de [Gearmulator](https://github.com/dsp56300/gearmulator) (GPL v3), téléchargé à part.

Merci à [The Usual Suspects](https://theusualsuspects.io), auteurs de Gearmulator : sans leur processeur émulé, rien de tout ça n'aurait pu être testé.

Auteur : Simon (komakgame), suite de son éditeur « Komak Nova Edit » fait avec Max/MSP en 2011.

## Licence

[CC0 1.0](LICENSE) : chacun en fait ce qu’il veut. Elle couvre notre travail, pas l’OS de Novation.

---

<a id="english"></a>
# English: patch editor for the Novation Nova II synthesizer

[Français](#readme) · **English**

A small, free app for the **Novation Nova II** (Nova 2), the keyboard synthesizer made by the English company Novation: a single web page, nothing to install. The app is in English or French: use the button at the top right.

- **Edit sounds**: every setting on one panel, laid out like the Nova's, with no submenus. It also follows the synth's real knobs.
- **Keep your sounds**: save the whole memory to a file, put it back, return to the factory sounds.
- **Circuit bending**: bend the shape of the wave with the mouse and hear it at once in the computer, even without a Nova. With the modified OS, the curve also goes into the Nova's chips, and its Overdrive knob can [fold the wave](docs/couleur.md), close to FM, the Distortion effect too, and the Notch filter can become Peak, Vowel or Phaser (page in French, experimental).
- **Change the OS**: send the official OS again, or a custom version with a MIDI looper and a [redesigned arpeggiator menu](docs/menu-arp.md) (page in French), still experimental.

## How to use it

1. Connect both MIDI cables (IN and OUT) between the computer and the Nova.
2. Download `index.html` and open it in **Chrome** or **Edge** (Safari does not support MIDI).
3. Click **Connect**, then start with a backup.

## Good to know

- Tested on a simulated Nova II (the original OS 2.0 running in an emulator), **not yet on a real synth**.
- Changing the OS is the most delicate operation. Only do it with a reliable power supply, and send the official OS first.
- Novation's OS is not provided here: the app asks for your own `n2kos2.mid` file, which you can download [from Novation](https://downloads.focusrite.com/novation/synthesisers-legacy/nova-ii-keyboard). This repository only contains our changes.
- For the Nova II keyboard. Independent project, not affiliated with Novation.

## For developers

The code is in `source/`, the looper (H8/300H assembly) in `looper/`, the simulated Nova in `simulateur/`. Everything is explained in [CLAUDE.md](CLAUDE.md), in English. The simulator uses the emulated processor from [Gearmulator](https://github.com/dsp56300/gearmulator) (GPL v3), downloaded separately.

Thanks to [The Usual Suspects](https://theusualsuspects.io), authors of Gearmulator: without their emulated processor, none of this could have been tested.

Author: Simon (komakgame), following on from his "Komak Nova Edit" editor made with Max/MSP in 2011.

## License

[CC0 1.0](LICENSE): do whatever you like with it. It covers our work, not Novation's OS.
