# Compagnon Nova II

Un petit logiciel pour le synthé **Novation Nova II** : une seule page web, sans rien à installer.

![La façade : tous les réglages du son sur un seul écran](docs/img/facade.png)

- **Régler le son** : tout sur une façade rangée comme celle du Nova, sans sous-menus. Elle suit aussi les vrais boutons du synthé.
- **Garder ses sons** : sauvegarder toute la mémoire dans un fichier, la remettre, revenir aux sons d'usine.
- **Changer d'OS** : renvoyer l'OS officiel, ou une version avec un looper à la place de l'arpégiateur (expérimental).

## Utiliser

1. Brancher les deux câbles MIDI (IN et OUT) entre l'ordinateur et le Nova.
2. Télécharger `index.html` et l'ouvrir avec **Chrome** ou **Edge** (Safari ne sait pas parler en MIDI).
3. Cliquer sur **Connecter**, puis commencer par une sauvegarde.

## À savoir

- Testé sur un Nova II simulé (l'OS 2.0 d'origine qui tourne dans un émulateur), **pas encore sur un vrai synthé**.
- Changer d'OS est l'opération la plus délicate. À ne faire qu'avec une alimentation fiable, et en renvoyant d'abord l'OS officiel.
- L'OS de Novation n'est pas fourni ici : le logiciel demande ton propre fichier `n2kos2.mid`. Il ne contient que nos modifications.
- Pour le Nova II à clavier. Projet indépendant, sans lien avec Novation.

## Pour les développeurs

`source/src.html` est le code, `source/make.py` fabrique `index.html`. `looper/looper.s` est le looper (assembleur H8S).

Auteur : Simon (komakgame), suite de son éditeur « Komak Nova Edit » fait avec Max/MSP en 2011.

## Licence

[CC0 1.0](LICENSE) : chacun en fait ce qu’il veut. Elle couvre notre travail, pas l’OS de Novation.
