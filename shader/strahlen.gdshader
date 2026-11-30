shader_type canvas_item;

// Der Lichtsprung (Philipp, 30.11.): eine gemalte Sonne als EINE zusammenhaengende Form. Ihr Rand hat Strahlen als
// Spitzen, und zwischen zwei Strahlen verbindet ihn eine runde Bruecke (ein Bogen), keine Kugel in der Mitte.
// Der ganze Rand ist weich, er verblasst. Die Sonne waechst von einem Punkt (mitte, in Bildschirm-Pixeln), bis bei
// fortschritt = 1 alles weiss ist. Liegt auf einem ColorRect ueber dem ganzen Bild (ende.tscn, Zelle/Strahlen).

uniform vec2 mitte = vec2(720.0, 300.0);
uniform vec2 groesse = vec2(1440.0, 1080.0);
uniform float fortschritt : hint_range(0.0, 1.0) = 0.0;
// Wie viele Strahlen rundherum.
uniform float strahlen = 12.0;
// Wie stark sich die Strahlen schlaengeln und wie viele Wellen sie nach aussen machen.
uniform float welligkeit = 0.12;
uniform float wellen = 6.0;
// Wie lang die Strahlen sind, im Vergleich zum runden Teil der Sonne.
uniform float strahl_laenge = 0.9;
// Wie breit der weiche, verblassende Rand ist, gemessen an der Bilddiagonale.
uniform float weich = 0.04;

void fragment() {
	// p: dieser Bildpunkt vom Sonnenmittelpunkt aus. r: Abstand, gemessen an der Bilddiagonale (0 bis etwa 1).
	vec2 p = UV * groesse - mitte;
	float r = length(p) / length(groesse);
	// a: der Winkel um die Sonne, als Anteil einer ganzen Umdrehung (0 bis 1). Wellig: je weiter aussen,
	// desto mehr wird er hin und her verschoben.
	float a = atan(p.y, p.x) / 6.2832 + 0.5;
	float verschoben = a * strahlen + welligkeit * sin(r * wellen * 6.2832);
	// d: 1 in der Mitte eines Strahls, 0 genau zwischen zwei Strahlen (Dreieckswelle ueber dem Winkel).
	float d = 1.0 - abs(fract(verschoben) * 2.0 - 1.0);
	// Die Form des Randes: 1 - Wurzel(1 - d*d) ist an der Strahlmitte (d = 1) spitz und zwischen den Strahlen (d = 0)
	// flach und rund wie ein Kreisbogen. Das ist die runde Bruecke zwischen zwei Strahlen.
	float rand_form = 1.0 - sqrt(max(0.0, 1.0 - d * d));
	// Der Radius der Sonne in dieser Richtung: ein runder Grundteil, der zum Schluss das ganze Bild deckt,
	// plus die Strahlen. Der Grundteil waechst erst langsam (die Sonnenform bleibt laenger zu sehen) und zum Schluss
	// schnell (fortschritt hoch 3), bis er bei 1 das ganze Bild deckt.
	float grund = fortschritt * 0.2 + fortschritt * fortschritt * fortschritt * 0.95;
	float radius = grund * (1.0 + strahl_laenge * rand_form);
	// Weicher Rand: smoothstep blendet von 1 (innen) nach 0 (aussen) weich aus. Er ist am Anfang schmal und waechst mit.
	float breite = weich * (0.3 + 0.7 * fortschritt);
	float deckung = 1.0 - smoothstep(radius - breite, radius + breite, r);
	COLOR = vec4(1.0, 1.0, 1.0, deckung);
}
