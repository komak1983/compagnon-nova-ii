# Le mode corde et tube

[English below](#the-string-and-tube-mode)

L'oscillateur 3 du Nova devient une corde, pincée ou frottée à l'archet, ou un tube dans lequel on souffle. Chaque note a le sien, avec son filtre et ses enveloppes, comme un oscillateur ordinaire. Les 24 notes de polyphonie restent (12 sans la carte d'extension).

**Essayé seulement sur le Nova simulé**, jamais encore sur un vrai.

## Le mettre en place

1. **Vérifier l'alimentation, puis faire une sauvegarde complète.** Une coupure pendant le changement d'OS peut bloquer le synthé.
2. Dans l'application, onglet **Firmware** : envoyer d'abord l'OS officiel, puis l'OS modifié. La page guide pas à pas.
3. Onglet **Cordes et tubes** : cliquer **Écouter** à côté d'un son. La page allume la corde et envoie le son. Rien n'est écrit dans le Nova.
4. Pour le garder : **Ranger…**, et choisir un emplacement.

Le réglage de la corde s'oublie quand on éteint. Pour la rallumer sans ordinateur : bouton **Harden**, puis **Page ▲** jusqu'à la page **String/Tube**, et mettre **On**.

## Fabriquer son propre son de corde

1. Allumer la corde (page String/Tube sur On).
2. **Oscillateur 3** : bouton **Special**, choisir **String**. C'est l'ancien « Audio input (2) » : il change de nom quand la corde est allumée. Monter son niveau.
3. **Oscillateurs 1 et 2** : niveau à zéro, pour commencer.
4. **Le doigt qui pince, c'est le bruit.** On ne l'entend pas lui-même, seulement la corde qu'il met en route. Laisser son niveau à zéro et le faire monter par l'enveloppe 2, avec une attaque à 0, un decay vers 20 et un sustain à 0.
5. **Enveloppe 1** : attaque à 0 pour un médiator, vers 16 pour un doigt plus doux. Sustain au maximum, sinon elle coupe la corde trop tôt. Son release règle ce qui reste quand on lâche la touche.
6. Filtre ouvert. On le ferme ensuite, au goût.

Les boutons de l'oscillateur 3 :

| Bouton | Ce qu'il fait |
|---|---|
| **Width** | La tenue. Au milieu, la note s'éteint vite ; à fond à droite, la corde dure longtemps. À gauche du milieu, ce n'est plus une corde mais **une lame** qu'on frappe : tom, marimba, puis cloche tout à gauche. |
| **Harden** | La brillance, et la dureté du doigt : nylon vers 80, métal vers 100. À l'archet, de sourd (60) à mordant (96). |
| **Sync** | L'archet. À zéro, la corde est pincée. Vers 60, l'archet entre lentement ; au-dessus de 100, il tient fort. |
| **Level** | Le volume. |

La hauteur, l'accord fin et les modulations marchent comme avant. Tout est gardé dans le son.

Quelques pistes :
- Decay de l'enveloppe 2 plus long : le doigt devient plus doux, puis souffle.
- Vélocité sur l'enveloppe 2 : jouer fort pince plus fort.
- Molette sur Sync : une guitare qui devient violon. Les cinq sons pincés le font déjà.
- LFO 1 sur le pitch : le vibrato.
- Un peu d'oscillateur 1 : il pousse la corde lui aussi, et s'entend en plus.

## Fabriquer son propre son de tube

1. Mode allumé, **oscillateur 3**, bouton **Special**, choisir **Tube** (l'ancien « Audio input (1) »). Oscillateurs 1 et 2 à zéro.
2. **Sync, c'est le souffle.** Trop bas, le tube ne chante pas ; il démarre vers 100. Le mieux : Sync à 64, et l'enveloppe 2 qui le pousse à fond, avec une attaque vers 25 et un sustain au maximum.
3. **Le bruit, c'est l'air.** Vers 6 pour une clarinette, 20 pour une flûte.
4. **Harden** : la brillance. Vers 100, une clarinette ; vers 40, une flûte.
   **Width** : la forme du tube. À fond, un tube droit (clarinette, flûte de Pan). Un cran plus bas, un tube conique avec une anche : hautbois vers 100, duduk vers 80, saxophone vers 40. **À zéro, une flûte traversière** : plus d'anche, un filet d'air sur le bord du trou. On peut le bouger avec un LFO ou l'enveloppe 2.
5. Pour une flûte, fermer un peu le filtre passe-bas (vers 90) et ajouter un léger vibrato.

Le tube droit n'a que les harmoniques impairs ; le tube conique les a tous.

Le vocodeur peut y ajouter une caisse (guitare, violoncelle, violon) : bouton Vocoder tenu, premier Data au bout.

## Ce qu'il faut savoir

- Les sons ordinaires ne changent pas : la corde ne remplace que l'onde « Audio input (2) » de l'oscillateur 3, et le tube l'onde « Audio input (1) ». Un son qui écoute vraiment une entrée audio avec cet oscillateur ne marche donc plus tant que la corde est allumée.
- Sous le La1 (55 Hz), la mémoire est trop courte : la corde sonne une octave plus haut.
- Tout en haut du clavier, au-dessus de la note MIDI 93, une corde pincée s'éteint vite. À l'archet et dans les tubes, ça tient.
- Le travail des puces, compté par l'émulateur : quatre cordes ou quatre tubes demandent 18 à 22 % de moins que quatre sons d'origine, parce que les oscillateurs 1 et 2 ne sont plus calculés quand leur niveau est à zéro. Avec l'oscillateur 1 en plus, c'est comme l'original. Avec les deux, 7 à 12 % de plus : si un vrai Nova craque, ce sera là. Les sons ordinaires joués pendant que le mode est allumé : 2 % de plus.

---

# The string and tube mode

The Nova's oscillator 3 becomes a string, plucked or bowed, or a tube you blow into. Every note has its own, with its own filter and envelopes, like an ordinary oscillator. You keep all 24 notes (12 without the expansion board).

**Only tried on the simulated Nova**, never yet on a real one.

## Setting it up

1. **Check the power supply, then make a full backup.** A power cut while the OS is changing can lock up the synth.
2. In the app, **Firmware** tab: send the official OS first, then the modified OS. The page guides you.
3. **Strings and tubes** tab: click **Listen** next to a sound. The page turns the string on and sends the sound. Nothing is written in the Nova.
4. To keep it: **Store…**, and pick a slot.

The setting is forgotten at power-off. To turn it on again without a computer: **Harden** button, then **Page ▲** up to the **String/Tube** page, and choose **On**.

## Making your own string sound

1. Turn the string on (String/Tube page on On).
2. **Oscillator 3**: **Special** button, choose **String**. It is the old "Audio input (2)", renamed while the string is on. Raise its level.
3. **Oscillators 1 and 2**: level at zero to begin with.
4. **The finger that plucks is the noise.** You do not hear it, only the string it sets going. Leave its level at zero and let envelope 2 raise it, with attack 0, decay around 20 and sustain 0.
5. **Envelope 1**: attack at 0 for a pick, around 16 for a softer finger. Sustain at maximum, or it cuts the string short. Its release sets what is left when you let go of the key.
6. Filter open. Close it afterwards, to taste.

The knobs of oscillator 3:

| Knob | What it does |
|---|---|
| **Width** | How long it rings. In the middle the note dies quickly; all the way right the string lasts. Left of the middle it is no longer a string but **a blade** you strike: tom, marimba, then a bell all the way left. |
| **Harden** | How bright it is, and how hard the finger: nylon around 80, metal around 100. Under the bow, from muffled (60) to biting (96). |
| **Sync** | The bow. At zero the string is plucked. Around 60 the bow comes in slowly; above 100 it holds firmly. |
| **Level** | The volume. |

Pitch, fine tuning and modulations work as before. Everything is saved in the sound.

## Making your own tube sound

1. Mode on, **oscillator 3**, **Special** button, choose **Tube** (the old "Audio input (1)"). Oscillators 1 and 2 at zero.
2. **Sync is the breath.** Too low and the tube stays silent; it starts around 100. Best: Sync at 64 and envelope 2 pushing it all the way, with attack around 25 and sustain at maximum.
3. **The noise is the air.** Around 6 for a clarinet, 20 for a flute.
4. **Harden**: how bright it is. Around 100 for a clarinet, 40 for a flute.
   **Width**: the shape of the tube. At the top, a straight tube (clarinet, pan flute). Just below, a cone with a reed: oboe around 100, duduk around 80, saxophone around 40. **At zero, a concert flute**: no reed any more, a jet of air on the edge of the hole. An LFO or envelope 2 can move it.
5. For a flute, close the low-pass filter a little (around 90) and add a light vibrato.

The straight tube only has odd harmonics; the cone has them all.

The vocoder can add a body (guitar, cello, violin): hold the Vocoder button, first Data knob at its end.

## Good to know

- Ordinary sounds do not change: the string only replaces the "Audio input (2)" wave of oscillator 3, and the tube its "Audio input (1)" wave. A sound that really listens to an audio input with that oscillator will not work while the string is on.
- Below A1 (55 Hz) there is not enough memory: the string plays an octave higher.
- At the very top, above MIDI note 93, a plucked string dies quickly. Bowed strings and tubes hold.
- The chips' load, as the emulator counts it: four strings or four tubes take 18 to 22 % less than four original sounds, because oscillators 1 and 2 are no longer worked out when their level is zero. With oscillator 1 added, about the same as the original. With both, 7 to 12 % more: if a real Nova crackles, it will be there. Ordinary sounds played while the mode is on: 2 % more.
