# Plan : refaire le menu de l'arpégiateur

État : proposé à Simon le 23 décembre 2026, pas encore validé, pas commencé.

**Le problème.** 8 pages dans le menu Arp, l'éditeur de patterns et la transposition dans Global, d'autres réglages dans le menu des parts et derrière Range et Tune. Rien ne dit ce qui joue.

**L'idée.** Chaque part a un seul mode : OFF, ARP ou LOOP. Le bouton Menu de l'arpégiateur ouvre la page 1, puis seulement les pages utiles à ce mode. Écran de 2 lignes de 20 caractères, en anglais comme le reste du Nova.

Page 1, la même partout : Data du haut = le mode, ligne du bas = les 6 parts (L loop, A arp, x coupée, - rien).

    Part 1          LOOP
    1L 2A 3Lx 4- 5- 6-

En LOOP, une page de plus, ou l'aide si la boucle est vide :

    Loop 2 bars  PLAYING     Empty
    Quantise        1/16     Latch + Part 1 = rec

En ARP, quatre pages de plus :

    Style          Chord     Step length     1/16
    Pattern          012     Restart     Each key

    Latch        Forever     Note order    Played
    Timing       On beat     Velocity      Played

| Nouveau nom | Réglage d'origine |
|---|---|
| Style, Pattern | Pattern bank (Mono, Poly, User), Pattern no. |
| Step length | Sync |
| Restart | Keysync |
| Latch | Latch type (Constant = Forever, Pattern = Once) |
| Timing | Quantise (Off et modes 1 à 4) |
| Note order | Note ordering |

- Les réglages rares (Fill in, sortie et canal MIDI, transposition, Constant pitch, Output ranging) vont au bout, dans « More ». Rien n'est supprimé.
- Les réglages restent les mêmes en dessous : les sons existants ne changent pas.
- Les boutons de la façade et les gestes du looper gardent leur rôle.
- L'éditeur de patterns reste tel quel pour l'instant.
