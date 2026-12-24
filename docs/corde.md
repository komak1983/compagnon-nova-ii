# Le mode corde

[English below](#the-string-mode)

L'oscillateur 3 du Nova devient une corde : on la pince, ou on la frotte à l'archet. Chaque note a la sienne, avec son filtre et ses enveloppes, comme un oscillateur ordinaire. Les 24 notes de polyphonie restent (12 sans la carte d'extension).

**Essayé seulement sur le Nova simulé**, jamais encore sur un vrai.

## Le mettre en place

1. **Vérifier l'alimentation, puis faire une sauvegarde complète.** Une coupure pendant le changement d'OS peut bloquer le synthé.
2. Dans l'application, onglet **Firmware** : envoyer d'abord l'OS officiel, puis l'OS modifié. La page guide pas à pas.
3. Onglet **Cordes** : cliquer **Écouter** à côté d'un son. La page allume la corde et envoie le son. Rien n'est écrit dans le Nova.
4. Pour le garder : **Ranger…**, et choisir un emplacement.

Le réglage de la corde s'oublie quand on éteint. Pour la rallumer sans ordinateur : bouton **Harden**, puis **Page ▲** jusqu'à la page **String osc**, et mettre **On**.

## Fabriquer son propre son de corde

1. Allumer la corde (page String osc sur On).
2. **Oscillateur 3** : bouton **Special**, choisir **String**. C'est l'ancien « Audio input (2) » : il change de nom quand la corde est allumée. Monter son niveau.
3. **Oscillateurs 1 et 2** : niveau à zéro, pour commencer.
4. **Le doigt qui pince, c'est le bruit.** On ne l'entend pas lui-même, seulement la corde qu'il met en route. Laisser son niveau à zéro et le faire monter par l'enveloppe 2, avec une attaque à 0, un decay vers 20 et un sustain à 0.
5. **Enveloppe 1** : attaque à 0 pour un médiator, vers 16 pour un doigt plus doux. Sustain au maximum, sinon elle coupe la corde trop tôt. Son release règle ce qui reste quand on lâche la touche.
6. Filtre ouvert. On le ferme ensuite, au goût.

Les boutons de l'oscillateur 3 :

| Bouton | Ce qu'il fait |
|---|---|
| **Width** | La tenue. Au milieu, la note s'éteint vite ; à fond, elle dure longtemps. |
| **Harden** | La brillance, et la dureté du doigt : nylon vers 80, métal vers 100. |
| **Sync** | L'archet. À zéro, la corde est pincée. Vers 60, l'archet entre lentement ; au-dessus de 100, il tient fort. |
| **Level** | Le volume. |

La hauteur, l'accord fin et les modulations marchent comme avant. Tout est gardé dans le son.

Quelques pistes :
- Decay de l'enveloppe 2 plus long : le doigt devient plus doux, puis souffle.
- Vélocité sur l'enveloppe 2 : jouer fort pince plus fort.
- Molette sur Sync : une guitare qui devient violon. Les cinq sons pincés le font déjà.
- LFO 1 sur le pitch : le vibrato.
- Un peu d'oscillateur 1 : il pousse la corde lui aussi, et s'entend en plus.

## Ce qu'il faut savoir

- Les sons ordinaires ne changent pas : la corde ne remplace que l'onde « Audio input (2) » de l'oscillateur 3. Un son qui écoute vraiment l'entrée audio 2 avec cet oscillateur ne marche donc plus tant que la corde est allumée.
- Sous le La1 (55 Hz), la mémoire est trop courte : la corde sonne une octave plus haut.
- Tout en haut du clavier, au-dessus de la note MIDI 93, la corde s'éteint très vite.
- Mélanger dans un même moment des cordes et des sons ordinaires charge un peu plus les puces que l'OS d'origine (environ 4 %). Si un vrai Nova craque, ce sera sans doute là. Que des cordes : pas plus chargé que l'original.

---

# The string mode

The Nova's oscillator 3 becomes a string: you pluck it, or you bow it. Every note has its own, with its own filter and envelopes, like an ordinary oscillator. You keep all 24 notes (12 without the expansion board).

**Only tried on the simulated Nova**, never yet on a real one.

## Setting it up

1. **Check the power supply, then make a full backup.** A power cut while the OS is changing can lock up the synth.
2. In the app, **Firmware** tab: send the official OS first, then the modified OS. The page guides you.
3. **Strings** tab: click **Listen** next to a sound. The page turns the string on and sends the sound. Nothing is written in the Nova.
4. To keep it: **Store…**, and pick a slot.

The setting is forgotten at power-off. To turn it on again without a computer: **Harden** button, then **Page ▲** up to the **String osc** page, and choose **On**.

## Making your own string sound

1. Turn the string on (String osc page on On).
2. **Oscillator 3**: **Special** button, choose **String**. It is the old "Audio input (2)", renamed while the string is on. Raise its level.
3. **Oscillators 1 and 2**: level at zero to begin with.
4. **The finger that plucks is the noise.** You do not hear it, only the string it sets going. Leave its level at zero and let envelope 2 raise it, with attack 0, decay around 20 and sustain 0.
5. **Envelope 1**: attack at 0 for a pick, around 16 for a softer finger. Sustain at maximum, or it cuts the string short. Its release sets what is left when you let go of the key.
6. Filter open. Close it afterwards, to taste.

The knobs of oscillator 3:

| Knob | What it does |
|---|---|
| **Width** | How long it rings. In the middle the note dies quickly; at the top it lasts. |
| **Harden** | How bright it is, and how hard the finger: nylon around 80, metal around 100. |
| **Sync** | The bow. At zero the string is plucked. Around 60 the bow comes in slowly; above 100 it holds firmly. |
| **Level** | The volume. |

Pitch, fine tuning and modulations work as before. Everything is saved in the sound.

## Good to know

- Ordinary sounds do not change: the string only replaces the "Audio input (2)" wave of oscillator 3. A sound that really listens to audio input 2 with that oscillator will not work while the string is on.
- Below A1 (55 Hz) there is not enough memory: the string plays an octave higher.
- At the very top, above MIDI note 93, the string dies very quickly.
- Playing strings and ordinary sounds at the same moment loads the chips slightly more than the original OS (about 4 %). If a real Nova crackles, it will probably be there. Strings alone: no more than the original.
