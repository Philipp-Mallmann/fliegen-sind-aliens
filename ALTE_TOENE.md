# Alte Toene - vorerst ausgebaut (29.11.2026)

Philipp (29.11.2026): "alle bisherigen Soundeffekte, die vor meinen jetzt drin waren ... fürs Erste die alle rausnimmst, damit ich wirklich alle neu mache und danach können wir nochmal gegenchecken, ob du irgendwelche besseren gemacht hast. Also merk dir, wo die waren und welche das waren".

**Was ausgebaut heisst:** In der Szene ist nur die Zeile `stream = ExtResource("...")` am Abspieler geloescht. Abspieler, Lautstaerke, Kanal und Code bleiben. Ein Abspieler ohne Stream spielt einfach nichts. **Wieder einsetzen:** die Zeile aus der Spalte "Stream-Zeile" unter den Knoten zurueckschreiben (die `ext_resource`-Zeilen oben in der Szene stehen noch, solange der Editor die Szene nicht neu speichert; sonst die Datei neu als `ext_resource` eintragen). Die Dateien liegen alle noch in `assets/`.

**Bleiben drin:** Musik (`Musik/Schleife`, `Musik/Ende`), Philipps neue Toene `TonNagel` (Regler) und `HolzTon` (Einstellungen).

| Szene | Knoten | Datei | Stream-Zeile | Lautstaerke / Extras | Wann |
|---|---|---|---|---|---|
| `szenen/spiel.tscn` | `Hindernisse/TonKlotz` | `assets/audio/sfx/klotz.wav` | `stream = ExtResource("15_klotz")` | -8 dB, max_polyphony 3 | Klotz/Stein trifft |
| `szenen/spiel.tscn` | `Hindernisse/TonMatsch` | `assets/audio/sfx/matsch.wav` | `stream = ExtResource("16_matsch")` | -11 dB, max_polyphony 4 | Matsch-Hindernis |
| `szenen/spiel.tscn` | `Kanone/Uebergabe/TonArm` | `assets/audio/sfx/arm.wav` | `stream = ExtResource("11_arm")` | -18 dB | Arm bei der Uebergabe |
| `szenen/spiel.tscn` | `Kanone/TonSchuss` | `assets/audio/sfx/schuss.wav` | `stream = ExtResource("10_schuss")` | -12 dB | Schuss der Kanone (29.11.: Abspieler hat jetzt Philipps `abschuss.wav`) |
| `szenen/spiel.tscn` | `Ton/Steigen` | `assets/audio/sfx/steigen.ogg` | `stream = ExtResource("12_steigen")` | -8 dB | Steigen |
| `szenen/spiel.tscn` | `Ton/Absturz` | `assets/audio/sfx/steigen.ogg` | `stream = ExtResource("12_steigen")` | -8 dB, pitch 0,6 (derselbe Ton tiefer) | Absturz |
| `szenen/spiel.tscn` | `Ton/Aufstehen` | `assets/audio/sfx/aufstehen.wav` | `stream = ExtResource("13_aufstehen")` | -14 dB | Figur steht auf |
| `szenen/spiel.tscn` | `Ton/Sieg` | `assets/audio/sfx/sieg.ogg` | `stream = ExtResource("14_sieg")` | -6 dB | Sieg |
| `szenen/spiel.tscn` | `Einstellungen/Wand/Dank/Liste/KonfettiTon` | `assets/audio/sfx/konfetti.wav` (aus Pineapple, nicht im Repo) | `stream = ExtResource("konfetti_ton")` | -5 dB | Klick auf "Thanks to" |
| `szenen/fliege_normal.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | -20 dB, autoplay, max_distance 760 | Fliege summt |
| `szenen/fliege_boss.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | wie oben | Fliege summt |
| `szenen/fliege_heuschrecke.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | wie oben | Fliege summt |
| `szenen/fliege_koeder.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | wie oben | Fliege summt |
| `szenen/fliege_scheu.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | wie oben | Fliege summt |
| `szenen/fliege_schnell.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | wie oben | Fliege summt |
| `szenen/fliege_teleport.tscn` | `Summen` (2D) | `assets/audio/sfx/summen.ogg` | `stream = ExtResource("2_summen")` | wie oben | Fliege summt |
| `szenen/hindernis.tscn` | `TonWarnung` | `assets/audio/sfx/warnung.wav` | `stream = ExtResource("3_warnung")` | -30 dB, Lautstaerke steigt im Code (`hindernis.gd`, ton_leise bis ton_laut) | Warnung vor Hindernis |
| `szenen/nadel.tscn` | `TonTreffer` | `assets/audio/sfx/treffer.wav` | `stream = ExtResource("3_treffer")` | -11 dB | Nadel trifft Fliege |
| `szenen/intro.tscn` | `TonAn` | `assets/intro/logo-glas-klick.wav` (nicht im Repo) | `stream = ExtResource("4_an")` | 0 dB | Logo erscheint |
| `szenen/intro.tscn` | `TonAus` | `assets/intro/logo-aus-band-stopp.wav` (nicht im Repo) | `stream = ExtResource("5_aus")` | 0 dB | Logo verschwindet |

## Philipps Kritik, beim Vergleich beachten

- **Logo-Ton (`TonAn`), 29.11.2026:** "viel zu laut" und "passt auch nicht vom Timing her ... weil man das Logo noch nicht direkt sieht und dann kommt schon dieser Sound." Befund im Code (`skripte/intro.gd`, `zeigen`): `an.play()` laeuft im selben Moment, in dem der Glitch bei voller Staerke beginnt; ganz zu sehen ist das Logo erst nach `glitch_dauer` (0,4 s). Beide Logo-Toene spielen mit 0 dB, alle anderen Effekte liegen bei -5 bis -30 dB. Wenn er wieder rein soll: leiser (etwa -10 dB) und spaeter starten, nicht ungeprueft, sondern mit ihm anhoeren.

## Wieder drin

- **29.11.2026, Logo-Toene (`TonAn`, `TonAus`):** auf Philipps Wunsch zurueck, mit seiner Kritik umgesetzt: -10 dB statt 0 dB, `TonAn` erst, wenn das Logo ganz zu sehen ist (`intro.gd`, `zeigen`).
- **30.11.2026, Summen (alle sieben `fliege_*.tscn`):** Philipps Aufnahme `fliege_summen.wav` statt `summen.ogg`, jede Art mit eigenem Ton, Schwarm am Anfang ueber den Chor (`fliege_chor.wav`, Knoten `Chor` in `spiel.tscn`). Siehe ERKLAERUNG.md, "Fliegen-Summen". Zum Vergleich mit dem alten: `stream` am Knoten Summen wieder auf `ExtResource("2_summen")`.
