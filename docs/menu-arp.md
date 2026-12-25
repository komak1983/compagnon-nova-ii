# Le nouveau menu de l'arpégiateur

État : programmé et testé sur le Nova simulé (23 décembre 2026), jamais essayé sur un vrai synthé.

Chaque part a **un seul mode : OFF, ARP ou LOOP**. Le bouton Menu de l'arpégiateur ouvre la page 1. Les boutons Page passent d'une page à l'autre ; ils s'allument quand il y a une suite. Menu referme.

**Page 1** : Data du haut choisit le mode. La ligne du bas montre les 6 parts : `L` boucle, `A` arpège, `x` boucle coupée, `R` enregistre, `?` attend la première note, `-` rien. À côté, un petit vumètre par part.

![Les six parts et leurs vumètres](img/vumetres.gif)

    Part 1          LOOP
    1L 2A 3x 4- 5- 6-

En mode Program, il n'y a pas de boucle : OFF ou ARP.

**LOOP**, une page de plus. Si la boucle est vide, l'écran rappelle le geste.

    Loop 2 bars  PLAYING     Empty
    Quantise        1/16     Latch + Part 1 = rec

**ARP**, sept pages de plus, les plus utiles d'abord :

| Page | En haut | En bas |
|---|---|---|
| 2 | Style : Single, Chord, User U, User V | Pattern : 000 à 127 |
| 3 | Step length : 1/32T à 8 bar. | Restart : Each key, Never |
| 4 | Latch : Forever, Once | Timing : Free, On beat, Relaxed, On beat lock, Relaxed lock |
| 5 | Note order : Up, Down, Played | Velocity : Played, Full, Half, Pattern |
| 6 | Fill in | Transpose zone |
| 7 | Notes to : Nova, Nova + MIDI, MIDI | MIDI channel |
| 8 | Constant pitch | Output ranging |

« Relaxed » : une note jouée un peu en retard sonne tout de suite, la suite se recale. « lock » : calé aussi sur le séquenceur et les autres arpèges. `T` = triolet, `.` = pointé.

| Nouveau nom | Nom d'origine |
|---|---|
| Style | Pattern bank (Mono, Poly, User U, User V) |
| Step length | Sync |
| Restart | Keysync |
| Latch Forever, Once | Latch type Constant, Pattern |
| Timing | Quantise : Off, Mode 1, 2, 3, 4 |
| Transpose zone | Real time trans |

- Passer une part en ARP coupe sa boucle sans l'effacer ; revenir en LOOP la relance, bien en place, et arrête l'arpège.
- Les réglages sont les mêmes qu'avant en dessous : les sons existants ne changent pas.
- Un bouton Data ne prend la main que quand on le tourne vraiment, pour ne rien changer en ouvrant une page.
- Range, Tune et Assign ouvrent leurs pages d'origine.
- L'éditeur de patterns (menu Global) n'a pas changé.
