# Le vocodeur sans micro

**Français** · [English](#the-vocoder-without-a-microphone)

Le Nova II a un vocodeur de 42 bandes. D'origine, il écoute une entrée audio ou une part, et il donne la forme de ce son à celui que tu joues. Avec notre OS, il peut écouter autre chose. Essayé seulement en simulation.

## S'en servir

**Dans l'application**, onglet Vocodeur : enregistre ta voix, ouvre un fichier son ou prends une phrase toute prête. « Écouter » donne un aperçu, « Envoyer au Nova » la met dans le synthé. Choisis un son riche (des dents de scie), joue une note : le Nova parle.

**Sur le Nova** : tiens le bouton Vocoder de la section Effets. Le premier bouton Data choisit ce que le vocodeur écoute, le deuxième comment les mots avancent.

| Écran | Ce qu'il écoute |
|---|---|
| as set | comme dans le menu du Nova (entrée 1 ou 2, ou une part) |
| the synth | la sortie du synthé lui-même |
| vowels | A, É, I, O, OU |
| phrase | la phrase envoyée par l'application |
| (frozen) | rien : le timbre du moment reste figé |
| the body | la caisse d'une guitare, d'un violoncelle ou d'un violon (deuxième Data), pour nos cordes et nos tubes. Dessinées d'après leurs résonances habituelles, pas mesurées |

Les mots avancent à chaque note (note), tout seuls en boucle (itself), avec la molette (the wheel) ou avec le tempo (the beat). Le bouton Level des effets dose le vocodeur : au milieu, on n'entend que lui.

**Avec le tempo**, ce qui a été envoyé est étiré sur une mesure, une image par battement d'horloge (24 par noire), en place avec les boucles et les pas. Un accord tenu joue alors une batterie, ou passe dans un filtre qui saute à chaque pas. L'application a des mesures toutes prêtes, une mesure vide où dessiner, et accepte ta propre boucle d'une mesure. Pour entendre une vraie batterie : un son avec beaucoup de bruit et un oscillateur grave.

En tenant **Vocoder**, deux boutons du filtre changent de rôle : **Cutoff** règle la taille de la bouche (à gauche un géant, à droite un enfant, au milieu rien ; pour les voyelles et la phrase), **Resonance** la largeur du vocodeur, sans ouvrir son menu.

Le menu d'origine : bouton Vocoder, puis Menu. Quatre pages : sibilance, source et destination (Voc input, Voc insert), largeur, et le spectre.

## Comment ça marche

Rien n'est changé dans la puce de mixage, où le vocodeur tourne. On a lu son programme :

- il lit sa source à l'adresse Y:($674 + Y:$39). « Input 1 », « Input 2 » et « Part » sont les valeurs 0, 1 et 2, mais n'importe quelle autre marche : la sortie du synthé, ou un mot muet ;
- le niveau de chaque bande est gardé de Y:$600 à Y:$629. À chaque échantillon, il retombe un peu, d'un facteur rangé dans le quatrième des sept mots de chaque bande, à partir de X:$400 ;
- sans signal, et avec ce facteur à 1, les niveaux ne bougent plus : le processeur principal n'a qu'à les écrire. Une phrase, c'est au plus 96 images de 42 niveaux de 4 bits, 2 Ko.

Une vérification amusante : on a fait dire « one two three four five » au Nova simulé, sans micro, et un logiciel de reconnaissance vocale a compris les cinq mots.

---

# The vocoder without a microphone

The Nova II has a 42-band vocoder. Out of the box it listens to an audio input or a part, and gives the shape of that sound to the one you play. With our OS it can listen to something else. Tested only in simulation.

**In the app**, Vocoder tab: record your voice, open a sound file or take a ready-made phrase, then send it. Pick a rich sound (sawtooth waves), play a note: the Nova speaks.

**On the Nova**: hold the Vocoder button of the Effects section. The first Data knob picks what the vocoder listens to (as set, the synth itself, vowels, the phrase, frozen, or the body of a guitar, cello or violin, for our strings and tubes), the second one how the words move on (each note, by itself, the wheel, the beat). By the beat, what was sent is stretched over one bar, a frame per clock (24 per quarter note), in time with the loops and steps: a held chord plays a drum beat, or goes through a filter that jumps at each step. The app has ready-made bars, an empty one to draw on, and takes your own one-bar loop. While Vocoder is held, the filter's Cutoff knob sets the size of the mouth (left a giant, right a child, for the vowels and the phrase) and Resonance the vocoder's width. The effects' Level knob sets the balance: in the middle, only the vocoder is heard.

**How it works.** Nothing is changed in the mixing chip, where the vocoder runs. It reads its source at Y:($674 + Y:$39): input 1, input 2 and part are only the values 0, 1 and 2. Band levels are kept at Y:$600 to $629 and fall a little at each sample, by a factor held in the fourth of each band's seven words, from X:$400. With no signal and that factor at 1 the levels stay still, and the main processor simply writes them. A phrase is at most 96 frames of 42 levels of 4 bits, 2 KB.

A fun check: the simulated Nova was made to say "one two three four five" with no microphone, and speech recognition software understood all five words.
