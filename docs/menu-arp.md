# Le nouveau menu de l'arpégiateur

État : programmé et testé sur le Nova simulé (23 décembre 2026), jamais essayé sur un vrai synthé.

Chaque part a **un seul mode : OFF, ARP ou LOOP**. Le bouton Menu de l'arpégiateur ouvre la page 1. Les boutons Page passent d'une page à l'autre ; ils s'allument quand il y a une suite. Menu referme.

**Page 1** : Data du haut choisit le mode. La ligne du bas montre les 6 parts : `L` boucle, `A` arpège, `x` boucle coupée, `R` enregistre, `?` attend la première note, `-` rien. À côté, un petit vumètre par part.

![Les six parts et leurs vumètres](img/vumetres.gif)

    Part 1          LOOP
    1L 2A 3x 4- 5- 6-

En mode Program, il n'y a pas de boucle : OFF ou ARP.

**Enregistrer en jouant, en temps réel.** Pas besoin d'ouvrir le menu :

| Geste | Ce qu'il fait |
|---|---|
| Latch tenu + une part (1 à 6) | la part attend ta première note, puis enregistre notes et boutons |
| Latch + la même part | ferme la boucle sur 1, 2 ou 4 mesures ; elle tourne aussitôt |
| encore Latch + la part | ajoute une couche ; encore une fois, arrête d'enregistrer |
| Latch + la part, tenu 1 s | efface sa boucle |
| Latch + Solo | annule la dernière prise |
| Latch + Mute | coupe ou relance la boucle de la part choisie ; tenu 1 s, efface tout |
| Latch tenu + Data | Quantise : Off (tes notes restent où tu les as jouées), 1/16, 1/8 ; se change après coup |

Limites : 256 notes et 8 boutons différents par part, une seule annulation, boucles perdues à l'extinction, pédale de maintien pas enregistrée.

**LOOP**, deux pages de plus. Si la boucle est vide, l'écran rappelle le geste.

    Loop 2 bars  PLAYING     Empty
    Quantise        1/16     Latch + Part 1 = rec

    Swing        Triplet
    Loop transpose    +5

**Swing** retarde un pas sur deux : Light un peu, Triplet jusqu'au triolet, Hard encore plus. Seulement les notes posées sur la grille : ce que tu as joué librement ne bouge pas. **Loop transpose** monte ou descend la boucle, d'une octave au plus, pendant qu'elle tourne. Les deux se règlent part par part, et ne changent pas ce qui est enregistré.

**Les pas.** Tant que ce menu est ouvert sur une part en LOOP, le pavé devient sa grille :

| Boutons | Ce qu'ils font |
|---|---|
| 0 à 70 (rangée du haut) | pas 1 à 8 |
| 0 à 7 (rangée du bas) | pas 9 à 16 |
| 80, 90, 100, 110 | mesures 1 à 4 |

![Le pavé pendant que la boucle joue, en simulation](img/pas.gif)

- Joue une note ou un accord, puis appuie sur les pas : il s'y pose. Un pas allumé s'éteint.
- Garde un pas appuyé et appuie sur un autre plus loin : la note dure jusque-là.
- **Garde un pas appuyé et tourne un bouton du son** (Cutoff, Resonance, enveloppe...) : ce réglage vaut pour ce pas seulement, puis le son revient comme avant. Huit boutons différents par part.
- Garde un pas appuyé et tourne Data 1 : la force de la note. Data 2 : sa longueur.
- Une mesure plus loin que la boucle : la boucle double, avec ce qu'elle contient.
- La lumière court avec la musique. L'écran nomme les notes du pas touché.
- C'est la même boucle que celle qu'on enregistre en jouant : on peut mélanger les deux.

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

**Le pattern se voit.** À côté de son numéro, l'écran dessine ses seize premiers pas. En Single, chaque hauteur est une des touches tenues, la plus basse en bas. En Chord, l'accord entier monte ou descend. Un trait long est une note tenue, un vide un silence. Les onze premiers de Single portent un nom : Up, Down, Up+down, Up+down x2 (les bouts joués deux fois), Played (dans l'ordre où tu as joué), Bass+, Top+ et First+ (la plus basse, la plus haute ou la première revient une note sur deux), et trois Random.

![Des patterns à l'écran, en simulation](img/patterns.gif)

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
