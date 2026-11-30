shader_type canvas_item;

// Der Lichtsprung (Philipp, 30.11.): Statt einer weichen Blende schiessen zackige weisse Strahlen von einem Punkt
// (mitte, in Bildschirm-Pixeln) ueber das Bild, wie ein Stern oder Speedlines, und eine weisse Mitte waechst mit,
// bis bei fortschritt = 1 alles weiss ist. Liegt auf einem ColorRect ueber dem ganzen Bild (ende.tscn, Zelle/Strahlen).

uniform vec2 mitte = vec2(720.0, 300.0);
uniform vec2 groesse = vec2(1440.0, 1080.0);
uniform float fortschritt : hint_range(0.0, 1.0) = 0.0;
// Wie viele Strahlen ungefaehr rundherum, und wie spitz sie sind (hoeher = duenner und laenger).
uniform float strahlen = 26.0;
uniform float spitz = 4.0;

void fragment() {
	// p: dieser Bildpunkt, vom Lichtpunkt aus gesehen. r: Abstand, gemessen an der Bilddiagonale (0 bis etwa 1).
	vec2 p = UV * groesse - mitte;
	float r = length(p) / length(groesse);
	// a: der Winkel um den Lichtpunkt. Drei Wellen ueber dem Winkel ergeben unregelmaessige Zacken.
	float a = atan(p.y, p.x);
	float welle = 0.5 * sin(a * strahlen) + 0.3 * sin(a * strahlen * 2.37 + 1.3) + 0.2 * sin(a * strahlen * 0.61 + 4.1);
	// welle liegt zwischen -1 und 1; auf 0 bis 1 bringen und mit pow spitz machen: nur die Spitzen reichen weit.
	float zacke = pow(clamp(welle * 0.5 + 0.5, 0.0, 1.0), spitz);
	// Wie weit ein Strahl in diese Richtung reicht, und wie gross die runde weisse Mitte schon ist.
	float strahl = fortschritt * 1.5 * (0.15 + 1.4 * zacke);
	float kern = fortschritt * fortschritt * 1.25;
	// step(r, x) ist 1, wenn r kleiner als x ist: dort ist es weiss, sonst durchsichtig.
	COLOR = vec4(1.0, 1.0, 1.0, step(r, max(strahl, kern)));
}
