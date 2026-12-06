# Taller musical

Programes per estudiar música (saxo, jazz) que funcionen al navegador, junts en una sola aplicació,
més un reproductor de música per al mòbil.

- **Web:** https://gabrieltrial.github.io/Trial/
- **App per al Mac (Dock):** `curl -fsSL https://raw.githubusercontent.com/Gabrieltrial/Trial/main/mac/install-app.sh | bash`
- **Seguiment de la feina:** [issues](https://github.com/Gabrieltrial/Trial/issues) — filtra per etiqueta
  (programa, `per provar`, `millora`, `idea`, `decidir`) o per fita
  ([Provar al Mac i a l'iPhone](https://github.com/Gabrieltrial/Trial/milestone/1),
  [Raspberry Pi](https://github.com/Gabrieltrial/Trial/milestone/2)).

## Programes

| Programa | Fitxer | Què fa |
|---|---|---|
| **Taller musical** | `index.html` (generat) | Una sola aplicació amb pestanyes per a tots els programes; l'afinador s'obre al costat de qualsevol programa. |
| **Practice Player** | `practice-player.html` | Reprodueix cançons (fitxers o YouTube/SoundCloud amb el servidor), velocitat i transposició (phase vocoder amb formants), 10 bucles, llistes (10 + botó +), aïllar el saxo o l'acompanyament (clàssic o IA amb Demucs), MP3, botó **P** per desar un bucle com a patró, pistes addicionals sota la cançó (**● Rec** o **＋ Track**: gravar amb el micròfon o la interfície, o obrir un fitxer), metrònom que segueix cada temps de la cançó (trobats amb IA, Beat This!, o amb una estimació simple sense el servidor). |
| **Pattern Practice** | `pattern-practice.html` | Practica els patrons desats en 15 tonalitats (ordre aleatori: 4es, 5es, 2es, cromàtic, aleatori). Acompanyament original transposat o sintètic (piano + baix caminant) amb la bateria original. Anàlisi amb IA de cada patró: compassos i tempo (Beat This!), acords xifrats (lv-chordia) i notes del saxo (Basic Pitch); sense el servidor, el mètode clàssic. Full d'acords (4 compassos per línia, Δ, Bb/Eb/C), notació del saxo transcrita, acords del Real Book (iReal Pro: llistes del web, enllaços de l'app o del fòrum, fitxers; desats al navegador i a `patterns/ireal-songs.json`), MP3 dels patrons, llistes desades a disc. |
| **Afinador** | `afinador.html` | Afinador amb agulla horitzontal i metrònom (accent del primer temps opcional). |
| **Chord Practice** | `chord-practice.html` | Pràctica de canvis d'acords. |
| **Neo Soul Generator** | `neo-soul-generator.html` | Acompanyaments en onze gèneres (neo soul, soul, gòspel, funk, blues shuffle, swing, bebop, balada, vals de jazz en 3/4, bossa nova, llatí) i onze fusions (flamenc-jazz, bulería i soleá en compàs de 12, latin fusion, afro 6/8, samba jazz, jazz-funk, jazz hip-hop, afrobeat, reggae, New Orleans), amb mesclador de volum per instrument. En el jazz, el baix i la bateria s'escolten (2-feel junts, el baix segueix el que fa la bateria). Botó **My chords** per escriure una progressió pròpia i tocar-la en l'estil triat (també el neo soul, amb diversos acords per compàs); les progressions es desen al disc, a `~/Documents/AI/fitxers_claude/practice_player/Progressions` (un .txt cadascuna). Al mesclador: fonts de so (sintètic, mostres i sortida MIDI, barrejables), octava del baix (normal, greu o totes dues) i volum per instrument. Bateries tocades per bateries reals ([Groove MIDI Dataset](https://magenta.tensorflow.org/datasets/groove), CC BY 4.0), baix caminant, comping per estils, i opció **Sound: Samples** amb instruments gravats ([smplr](https://github.com/danigb/smplr): piano Steinway, contrabaix, bateria VCSL, pianos elèctrics, soundfonts GM). |
| **Scale Recognizer** | `scale-recognizer.html` | Reconeix l'escala que toques. |
| **Analitzador espectral** | `analitzador_espectral.html` | Espectre, fonamental i harmònics del micròfon. |
| **Chord Rodeo / Bass Rodeo** | `guitar-rodeo.html`, `bass-rodeo.html` | Jocs d'acords (guitarra) i de baix. |
| **Cançoner** | `songer.html` | Cançoner (fora del Taller musical). |
| **Música (mòbil)** | `music/` | Servidor + pàgina per al mòbil: cerca, baixa a `autor/disc`, biblioteca, llistes, reproductor. Vegeu [`music/README.md`](music/README.md). |

## Servidor local (Mac)

`practice-player-server.py` serveix el Taller musical a `http://127.0.0.1:8765/` i afegeix:
cerca i àudio de YouTube/SoundCloud (yt-dlp), separació amb IA (Demucs) i anàlisi musical amb IA
(`/api/analyze`: [Beat This!](https://github.com/CPJKU/beat_this) per als temps,
[lv-chordia](https://pypi.org/project/lv-chordia/) per als acords, [Basic Pitch](https://github.com/spotify/basic-pitch)
per a les notes), tot en un Python a part (`mac/install-ai.sh`), còpia a disc dels patrons (`patterns/`), MP3 en una carpeta triada,
descàrrega de llistes d'iReal Pro. S'atura sol quan es tanca la pàgina.

Fitxers del Mac (a `~/Documents/AI/fitxers_claude/practice_player`):
`mac/install-app.sh` (crea *Taller musical.app*), `mac/start-taller.sh`, `mac/stop-taller.sh`,
`Taller_musical.command` (alternativa en Terminal). L'app baixa la darrera versió de GitHub cada cop que s'obre.

## Per desenvolupar

- `index.html` es **genera**: després de canviar un programa, `python3 build-hub.py`
  (fa servir `hub-template.html` i la llista de programes de `build-hub.py`).
- `pattern-practice.html` porta una còpia del motor d'àudio i de l'encoder MP3 de `practice-player.html`.
- Dades compartides (mateix origen): `localStorage['pp-patterns']`, IndexedDB `pp-audio`
  (`pat:<id>:harm|drums|sax`), còpia a disc via `/api/patterns`.

## Pendents (resum)

**Per provar al Mac i a l'iPhone** — [#1](https://github.com/Gabrieltrial/Trial/issues/1) iReal Pro amb una exportació real ·
[#2](https://github.com/Gabrieltrial/Trial/issues/2) baixar llistes del web d'iReal Pro ·
[#3](https://github.com/Gabrieltrial/Trial/issues/3) separació amb IA (Demucs) ·
[#4](https://github.com/Gabrieltrial/Trial/issues/4) Taller musical.app ·
[#5](https://github.com/Gabrieltrial/Trial/issues/5) servidor de música amb YouTube i l'iPhone ·
[#6](https://github.com/Gabrieltrial/Trial/issues/6) MP3 a Safari ·
[#7](https://github.com/Gabrieltrial/Trial/issues/7) moviment en prémer P

**Raspberry Pi** — [#8](https://github.com/Gabrieltrial/Trial/issues/8) accés de fora i sense connexió ·
[#9](https://github.com/Gabrieltrial/Trial/issues/9) passar-hi el servidor ·
[#10](https://github.com/Gabrieltrial/Trial/issues/10) llistes a GitHub

**Millores i idees** — [#11](https://github.com/Gabrieltrial/Trial/issues/11) corregir notes ·
[#12](https://github.com/Gabrieltrial/Trial/issues/12) semicorxeres i tresets ·
[#13](https://github.com/Gabrieltrial/Trial/issues/13) estils d'acompanyament ·
[#14](https://github.com/Gabrieltrial/Trial/issues/14) detecció d'acords ·
[#16](https://github.com/Gabrieltrial/Trial/issues/16) recordar la casella AI

**Per decidir** — [#15](https://github.com/Gabrieltrial/Trial/issues/15) 15 o 16 tonalitats ·
[#17](https://github.com/Gabrieltrial/Trial/issues/17) metronom-notes.html i songer.html

La llista viva és a les [issues](https://github.com/Gabrieltrial/Trial/issues): en tancar-ne una, ja està fet.
