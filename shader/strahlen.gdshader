shader_type canvas_item;

// Der Lichtsprung (Philipp, 30.11.): eine gemalte Sonne. Von einem Punkt (mitte, in Bildschirm-Pixeln) wachsen eine
// runde weisse Mitte und wellige, spitz zulaufende Strahlen ueber das Bild, bis bei fortschritt = 1 alles weiss ist.
// Die Raender sind weich (sie verblassen), nicht kantig. Liegt auf einem ColorRect ueber dem ganzen Bild
// (ende.tscn, Zelle/Strahlen).

uniform vec2 mitte = vec2(720.0, 300.0);
uniform vec2 groesse = vec2(1440.0, 1080.0);
uniform float fortschritt : hint_range(0.0, 1.0) = 0.0;
// Wie viele Strahlen rundherum.
uniform float strahlen = 12.0;
// Wie stark sich ein Strahl schlaengelt (in Strahlbreiten) und wie viele Wellen er nach aussen macht.
uniform float welligkeit = 0.18;
uniform float wellen = 9.0;
// Wie breit der weiche, verblassende Rand ist, gemessen an der Bilddiagonale.
uniform float weich = 0.035;

void fragment() {
	// p: dieser Bildpunkt vom Sonnenmittelpunkt aus. r: Abstand, gemessen an der Bilddiagonale (0 bis etwa 1).
	vec2 p = UV * groesse - mitte;
	float r = length(p) / length(groesse);
	// a: der Winkel um die Sonne, als Anteil einer ganzen Umdrehung (0 bis 1).
	float a = atan(p.y, p.x) / 6.2832 + 0.5;
	// Wellig: Je weiter aussen, desto mehr wird der Winkel hin und her verschoben (sin ueber dem Abstand).
	// So schlaengelt sich jeder Strahl nach aussen, wie gemalt.
	float verschoben = a * strahlen + welligkeit * sin(r * wellen * 6.2832);
	// Dreieckswelle: 1 in der Mitte eines Strahls, 0 zwischen zwei Strahlen. Damit laufen die Strahlen spitz zu.
	float dreieck = 1.0 - abs(fract(verschoben) * 2.0 - 1.0);
	// Jeder Strahl ist etwas anders lang (wie von Hand gemalt): floor zaehlt die Strahlen durch.
	float laenge = 0.8 + 0.2 * sin(floor(verschoben) * 2.7);
	// Wie weit der Strahl hier reicht und wie gross die runde Mitte ist. Beide wachsen mit fortschritt,
	// die Mitte langsamer am Anfang (fortschritt * fortschritt), bis sie zum Schluss alles deckt.
	float strahl = fortschritt * 1.4 * laenge * pow(dreieck, 1.6);
	float kern = 0.06 * fortschritt + fortschritt * fortschritt * 1.25;
	float reicht = max(strahl, kern);
	// Weicher Rand: smoothstep blendet von 1 (innen) nach 0 (aussen) ueber die Breite weich aus.
	float deckung = 1.0 - smoothstep(reicht - weich, reicht + weich, r);
	COLOR = vec4(1.0, 1.0, 1.0, deckung);
}
