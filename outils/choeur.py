#!/usr/bin/env python3
"""Un choeur de synthèse, à partir de dents de scie. Domaine public (CC0).

    pip install numpy
    python3 choeur.py            -> choeur.wav

Trois étages, à refaire sur n'importe quel synthé :
  1. LE SOUFFLE  des dents de scie presque pareilles, chacune avec son petit vibrato
  2. LA BOUCHE   quatre bosses de filtre (les formants) qui donnent la voyelle ; toutes les notes passent dedans
  3. LA SALLE    une réverbe
Tout ce qui se règle est juste en dessous.
"""
import wave
import numpy as np

SR = 44100

# ---------------------------------------------------------------- à régler
ACCORDS = [(45, 52, 57, 60, 64),        # la mineur   (numéros de notes MIDI, 60 = do du milieu)
           (41, 53, 57, 60, 65),        # fa
           (48, 52, 55, 60, 67),        # do
           (43, 50, 59, 62, 67)]        # sol
DUREE = 2.6                             # secondes par accord
CHANTEURS = 2                           # chanteurs par note
DESACCORD = (-.09, 0, .08)              # trois scies par chanteur, en demi-tons
VIBRATO = .16                           # profondeur, en demi-tons
VIBRATO_HZ = (4.8, 5.8)                 # chacun le sien, tiré au hasard entre les deux
VIBRATO_RETARD = .3                     # il arrive après le début de la note, en .6 s
ATTAQUE, RELACHE = .35, .22             # secondes
SOUFFLE = .05                           # un peu d'air dans la voix
REVERBE = .55                           # 0 = sec
REVERBE_DUREE = 2.6                     # secondes

# La bouche : centre des quatre bosses, en Hz
VOYELLES = {'A':  (730, 1190, 2550, 3400),
            'E':  (430, 2050, 2600, 3500),
            'I':  (270, 2290, 3010, 3600),
            'O':  (450, 820, 2500, 3300),
            'OU': (310, 750, 2300, 3200)}
HAUTEUR = (0, -5, -12, -18)             # de chaque bosse, en dB
LARGEUR = (150, 185, 285, 420)          # demi-largeur, en Hz
# (à quelle seconde, quelle voyelle) ; entre deux, on glisse
CHANT = [(0, 'A'), (1.3, 'A'), (3.2, 'O'), (5.0, 'O'), (6.6, 'OU'), (8.4, 'A'), (12, 'A')]
# -------------------------------------------------------------------------


def scie(phase, pas):
    """dent de scie, adoucie au saut pour ne pas grésiller"""
    p = phase % 1
    return (2 * p - 1) * np.minimum(np.minimum(p, 1 - p) / pas, 1)


def souffle(t, hasard):
    x = np.zeros(len(t))
    for i, accord in enumerate(ACCORDS):
        debut, fin = i * DUREE, (i + 1) * DUREE + (.6 if i == len(ACCORDS) - 1 else 0)
        env = np.clip((t - debut) / ATTAQUE, 0, 1) * np.where(t < fin, 1, np.exp(-np.maximum(t - fin, 0) / RELACHE))
        ici = env > 1e-4
        ti = t[ici]
        monte = np.clip((ti - debut - VIBRATO_RETARD) / .6, 0, 1)
        for note in accord:
            for _ in range(CHANTEURS):
                vib = VIBRATO * monte * np.sin(2 * np.pi * (hasard.uniform(*VIBRATO_HZ) * ti + hasard.uniform()))
                for d in DESACCORD:
                    f = 440 * 2 ** ((note + d + vib - 69) / 12)
                    x[ici] += scie(np.cumsum(f) / SR + hasard.uniform(), f / SR) * env[ici]
    niveau = np.abs(x) > 1e-3
    return x + hasard.standard_normal(len(t)) * SOUFFLE * niveau


def reponse(freqs, voyelle):
    """ce que la bouche laisse passer à chaque fréquence"""
    p = sum(10 ** (g / 10) / (1 + ((freqs - c) / l) ** 2) for c, g, l in zip(VOYELLES[voyelle], HAUTEUR, LARGEUR))
    r = np.sqrt(p)
    return np.maximum(r / r.max(), 10 ** (-45 / 20))


def bouche(x):
    """le son découpé en petits morceaux ; chacun reçoit la forme de la voyelle du moment"""
    n, pas = 2048, 512
    fen = np.hanning(n + 1)[:-1]
    f = np.fft.rfftfreq(n, 1 / SR)
    formes = {v: np.log(reponse(f, v)) for v in VOYELLES}
    x = np.concatenate([np.zeros(n), x, np.zeros(n)])
    y = np.zeros(len(x))
    for a in range(0, len(x) - n, pas):
        t = (a - n / 2) / SR
        k = max(0, max([i for i, (s, _) in enumerate(CHANT) if s <= t], default=0))
        s0, v0 = CHANT[k]
        s1, v1 = CHANT[min(k + 1, len(CHANT) - 1)]
        z = np.clip((t - s0) / (s1 - s0), 0, 1) if s1 > s0 else 0
        g = np.exp(formes[v0] * (1 - z) + formes[v1] * z)
        y[a:a + n] += np.fft.irfft(np.fft.rfft(x[a:a + n] * fen) * g) * fen / 1.5
    return y[n:-n]


def salle(x, hasard):
    """réverbe : une queue de bruit qui s'éteint, plus vite dans l'aigu"""
    m = int(SR * REVERBE_DUREE)
    t = np.arange(m) / SR
    sorties = []
    for _ in range(2):
        b = hasard.standard_normal(m)
        F = np.fft.rfft(b)
        fr = np.fft.rfftfreq(m, 1 / SR)
        grave = np.fft.irfft(F / (1 + (fr / 1800) ** 2), m)
        aigu = np.fft.irfft(F * (1 - 1 / (1 + (fr / 1800) ** 2)) / (1 + (fr / 7000) ** 2), m)
        h = grave * np.exp(-6.9 * t / REVERBE_DUREE) + aigu * np.exp(-6.9 * t / (REVERBE_DUREE * .45))
        h[:int(.012 * SR)] = 0
        n = len(x) + m
        sorties.append(np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(h, n), n))
    r = np.stack(sorties, 1)
    sec = np.stack([np.concatenate([x, np.zeros(m)])] * 2, 1)
    return sec * .8 + r * (sec.std() / r.std()) * REVERBE


def main():
    hasard = np.random.default_rng(4)
    t = np.arange(int((len(ACCORDS) * DUREE + 1.6) * SR)) / SR
    y = salle(bouche(souffle(t, hasard)), hasard)
    y = y / np.abs(y).max() * .85
    with wave.open('choeur.wav', 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((y * 32767).astype('<i2').tobytes())
    print('choeur.wav : %.1f secondes' % (len(y) / SR))


if __name__ == '__main__':
    main()
