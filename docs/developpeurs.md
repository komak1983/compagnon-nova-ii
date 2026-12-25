# Pour les développeurs : comment on a ouvert le Nova II

[English version](developers.md)

Comment on a modifié le système d'un synthé de 2000 sans son code source : ce qu'on a fait, ce qu'on a trouvé, comment on l'a trouvé, et où on s'est trompés. Pour qui veut continuer, ou essayer la même chose sur une autre machine.

**À lire d'abord.** Tout ici tourne sur un Nova II *simulé*. Ce qui est dit « mesuré » l'a été là. Une vraie machine peut différer : la dernière partie dit où.

Qui a fait quoi : Simon possède le synthé, a eu les idées, a choisi, et a jugé les sons à l'oreille. Le code, la lecture de l'OS et les tests ont été faits par Claude, une IA d'Anthropic, en discutant avec lui.

## La machine en une minute

| Partie | Ce que c'est |
|---|---|
| Processeur principal | Hitachi H8/300H, 16 MHz. Il lit les boutons, écrit les textes, fait tourner l'arpégiateur et le MIDI |
| Son | des puces Motorola DSP563xx : une pour le mixage (puce 0), une pour quatre voix, deux pour les effets (8 et 9) |
| OS | copié de la mémoire flash vers la mémoire vive à l'allumage, il tourne là. Il restait environ 78 Ko libres |
| Écran | une grille de 132 × 18 points, dessinée par la *puce de mixage*, pas par le processeur principal |

Deux choses rendent tout le reste possible :

1. **Le fichier de l'OS n'est pas protégé.** C'est un fichier MIDI fait de paquets SysEx avec des sommes de contrôle, sans signature.
2. **Le processeur principal envoie leur programme aux puces du son à chaque allumage.** En changeant ce qu'il envoie, on change le moteur sonore.

## Comment on a fait, étape par étape

### 1. Déballer l'OS
`unpack` dans [`looper/build.py`](../looper/build.py) : des paquets de 448 octets, sept bits par octet MIDI, les deux octets de chaque mot inversés. `mkmid`, dans le même fichier, le remballe.

### 2. Le faire tourner sur un ordinateur
[`simulateur/board.hpp`](../simulateur/board.hpp) est un Nova II construit autour du processeur H8 de [Gearmulator](https://github.com/dsp56300/gearmulator) : mémoires, boutons, touches, LED, MIDI, et les portes des puces du son. On a ajouté des morceaux jusqu'à ce que l'OS d'origine démarre, écrive ses textes et réponde en MIDI. À partir de là, une question sur l'OS devient une expérience : on appuie sur un bouton, on regarde quelle mémoire change.

### 3. Trouver les bons endroits
En regardant la mémoire et l'exécution, on a repéré les routines utiles : bouton lu, réglage tourné, battement d'horloge, note jouée, écran redessiné, SysEx reçu. On n'a jamais cherché à comprendre tout l'OS, seulement les endroits dont on avait besoin.

### 4. S'accrocher
Notre code est placé après l'OS (0x6BF40). À une vingtaine d'endroits, une instruction est remplacée par un saut vers nous : on fait notre travail, on exécute l'instruction remplacée, on revient. `patch(adresse, octets attendus, nouveaux octets)`, dans `build.py`, s'arrête si les octets ne sont pas ceux attendus. C'est aussi pour ça qu'on ne publie que nos modifications : tu apportes ton propre `n2kos2.mid`.

### 5. Ouvrir les puces du son
L'OS garde leurs programmes sous la forme longueur, adresse, mots de 24 bits. On les a fait tourner dans l'émulateur de DSP [dsp56300](https://github.com/dsp56300/dsp56300), nourris avec ce que l'OS envoie pour une vraie note, enregistré sur le synthé simulé. On avait alors une puce de voix ou d'effets qu'on pouvait jouer, mesurer et arrêter à n'importe quelle instruction.

### 6. Y mettre nos programmes
Les sources sont dans [`looper/dsp`](../looper/dsp), assemblées par `dspasm.py`. Elles voyagent derrière les programmes de Novation et dorment là.

- **Dans une puce d'effets**, `poll.asm` est appelé une fois par échantillon. Le processeur principal lui donne un mot et une adresse, et il écrit ce mot dans le programme en marche. Choisir un effet remplace donc une instruction de Novation par un appel vers la nôtre ; revenir en arrière la remet. La liste est `hooktab`, dans [`looper/bend.s`](../looper/bend.s).
- **Dans une puce de voix**, déjà presque pleine, la corde *remplace* l'oscillateur 3.

### 7. Comparer, toujours
Chaque réécriture est comparée à la version d'avant, échantillon par échantillon. Pareil pour « éteint » : sans effet choisi, le son doit ressortir identique.

## Ce qu'on a trouvé

- **L'écran sait dessiner.** La puce de mixage fabrique l'image avec une table de 169 caractères, en X:$100, que l'OS envoie à l'allumage. Avec d'autres points, 20 caractères côte à côte deviennent une image de 120 × 8. La puce redessine environ toutes les millisecondes : changer deux caractères suffit pour animer.
- **La table d'ondes est gratuite.** L'oscillateur lit la courbe de son bord en Y:$800. Avec Harden à 50, il la lit exactement une fois par demi-onde : la courbe peut alors être une onde entière.
- **Le pliage est gratuit.** L'overdrive lit une table de 512 mots. Avec un cosinus dedans, il plie au lieu d'écraser.
- **Un type de filtre n'est qu'un dosage.** Huit nombres. D'autres nombres donnent une bosse, une voyelle ou un phaser, sans rien coûter.
- **On peut lire les puces pendant qu'elles jouent** : niveau des enveloppes, position des LFO, crêtes. C'est ce qui fait bouger les barres à l'écran.
- **L'arpégiateur tremblait pour une raison simple.** Un cran de bouton coûtait 10 ms à l'OS, dont 8 pour l'écran. On dessine maintenant juste après un battement.
- **Harden et Sync sont bridés dans l'aigu.** Difficile à remarquer sur une onde ordinaire, fatal pour une corde ou un tube : les notes aiguës devenaient muettes. `strslow.asm` contourne ça.
- **Le phaser de Novation balaie en ligne droite**, de 50 Hz jusqu'en haut : la moitié du tour s'entend à peine. Le nôtre va par octaves.
- **Un menu MIDI caché** : appuyer sur Range environ deux secondes après l'allumage.

Les adresses sont dans [CLAUDE.md](../CLAUDE.md) (processeur principal) et à la fin de [couleur.md](couleur.md#for-whoever-continues-technical) (puces du son), en anglais.

## Compter le temps dans une puce

Une puce a un nombre fixe de cycles par échantillon. Un de trop, et le son se casse. Le compte de l'émulateur est trop gentil : il oublie les attentes de la puce. On les ajoute :

- un registre écrit, puis utilisé comme adresse moins de quatre instructions plus tard : jusqu'à 3 cycles ;
- un résultat calculé, puis déplacé par l'instruction juste après : 1 cycle ;
- chaque accès à la mémoire externe : 2 cycles.

Avec ce compte, les programmes de Novation n'attendent presque jamais, ce qui laisse penser que la règle est bonne. Leur puce la plus chargée demande 2848 cycles par échantillon : cette charge-là devrait donc tenir. Les nôtres, tout allumé avec trois parts qui jouent, en demandaient environ 3600. Réécrits dans un autre ordre, et en sautant les parts muettes, ils en demandent environ 3000, avec le même son (au bit près, ou à un bit).

## Les erreurs bonnes à connaître

- **L'assembleur du DSP oublie parfois la moitié d'une ligne sans rien dire.** Chaque ligne est maintenant relue et comparée.
- **L'assembleur du H8 coupe sans rien dire un saut court qui va trop loin.** `jumps.py` les cherche.
- **Un mauvais réglage peut cacher un effet absent.** Notre écho à bande était essayé avec un rapport gauche/droite de 0, qui n'est pas un vrai réglage : le flottement ne s'entendait pas, et on ne l'avait pas remarqué.
- **Une mémoire vide n'est pas toujours libre.** X:$600 à $60F semble inutilisé, mais c'est là que les puces s'écrivent entre elles.
- **Un test peut mentir.** L'un d'eux comptait des notes deux fois quand une interruption tombait sur l'instruction surveillée.
- **Mesurer ne remplace pas l'oreille.** C'est l'oreille de Simon qui a trouvé que les cordes démarraient par une bouffée environ vingt fois plus forte que la note. Aucun test ne l'avait dit.

## Essayer

Il faut Linux (le seul système qu'on a utilisé), `git`, un compilateur C++20, Python 3, Node, Chrome, et le fichier `n2kos2.mid` de Novation.

```sh
simulateur/setup.sh chemin/vers/n2kos2.mid   # une fois : va chercher l'assembleur et le processeur
simulateur/build.sh                          # après chaque changement
(cd tests && npm i)                          # une fois
tests/run.sh                                 # vérifications rapides
tests/run.sh all                             # tout, avant de publier
```

| Où | Quoi |
|---|---|
| `looper/*.s` | notre code pour le processeur principal |
| `looper/dsp/*.asm` | nos programmes pour les puces du son |
| `simulateur/` | le synthé simulé et ses tests |
| `source/` | la page web. `index.html` est fabriqué : ne jamais le modifier |

**Pour ajouter un effet :** écrire `looper/dsp/letien.asm`, ajouter son nom à la liste de `dspasm.py` et le lancer (il lui faut un petit assembleur, `fxasm.cpp` : voir le début de `dspasm.py`), ajouter une ligne `HOOK` dans `bend.s` avec l'adresse, l'instruction de Novation et la tienne, puis une ligne de menu. `ring.asm` est un bon exemple, court.

Absents du dépôt : les petits programmes qui font tourner une puce du son toute seule et comptent ses cycles. Ils ont besoin des programmes de Novation, qu'on ne publie pas. Si tu les veux, demande dans une [issue](https://github.com/komak1983/compagnon-nova-ii/issues).

## Ce que seul un vrai Nova II peut dire

- si les puces du son suivent avec tout allumé à la fois (environ 6 % au-dessus du maximum de Novation, avec trois parts qui jouent sur la même puce) ;
- si les puces de voix ont de la mémoire jusqu'à X:$15FF, dont la corde a besoin ;
- les retards entre les puces, donc les hauteurs exactes de la boucle ;
- la fréquence d'échantillonnage exacte ;
- la version de l'OS de secours en mémoire morte.

L'OS modifié répond en MIDI à une question en lecture seule (« qu'y a-t-il à cette adresse ? »). L'application en fait un fichier de diagnostic, dans l'onglet Secours. **Ce fichier contient du code de Novation : ne jamais le publier.**

## Les règles pour participer

- Jamais de fichiers de Novation, de désassemblages, de programmes de puces ni de fichiers de diagnostic dans le dépôt. Seulement nos modifications.
- Notre travail est en CC0. Gearmulator est en GPL v3 : il est téléchargé, jamais copié ici.
- Dire ce qui est mesuré, ce qui est entendu, et ce qui est deviné.
