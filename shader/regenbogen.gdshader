// Schrift wie ein Holo-Sticker: silbrig-helle Pastellfarben laufen schraeg ueber die Buchstaben, und ein Glanzstreifen
// wandert darueber. Die Farben kommen aus der Einstellungsfliege (Violett, Lavendel, Gruen, Mintgruen), aufgehellt.
// Vorbild: der WARNING-Sticker im Video von lahija_dl_sapo (Alexandria, Thema Styleform).
// Nur die helle Fuellung der Schrift wird gefaerbt; die dunkle Kontur bleibt.
shader_type canvas_item;

uniform vec4 farbe_1 : source_color = vec4(0.42, 0.29, 0.58, 1.0);
uniform vec4 farbe_2 : source_color = vec4(0.62, 0.6, 0.86, 1.0);
uniform vec4 farbe_3 : source_color = vec4(0.47, 0.66, 0.45, 1.0);
uniform vec4 farbe_4 : source_color = vec4(0.78, 0.9, 0.78, 1.0);
// Wie stark die Farben zum Silberweiss hin aufgehellt werden. 0 heisst: die Farben wie sie sind.
uniform float silber = 0.1;
// Ueber wie viele Pixel alle vier Farben einmal durchlaufen, und wie schnell sie wandern.
uniform float breite = 700.0;
uniform float tempo = 0.12;
// Der Glanzstreifen: wo seine Mitte liegt, schraeg gemessen (x + y * 0.6) in Pixeln, und wie weit er nach jeder Seite reicht.
// Den Ort setzt titel.gd: Er wandert einmal ueber die Schrift, dann ist 3 Sekunden Pause (Philipp, 28.11.).
// Vorher lief er ohne Pause im Kreis, 490 Pixel pro Sekunde.
uniform float glanz_ort = -10000.0;
uniform float glanz_halbe_breite = 84.0;

// Wo dieser Bildpunkt in der Schrift liegt, in Pixeln.
varying vec2 stelle;

void vertex() {
	stelle = VERTEX;
}

// Eine Farbe aus den vieren, weich ineinander uebergehend. t geht von 0 bis 1 einmal rundherum.
vec3 farbe_bei(float t) {
	float ort = fract(t) * 4.0;
	float rest = smoothstep(0.0, 1.0, fract(ort));
	if (ort < 1.0) {
		return mix(farbe_1.rgb, farbe_2.rgb, rest);
	} else if (ort < 2.0) {
		return mix(farbe_2.rgb, farbe_3.rgb, rest);
	} else if (ort < 3.0) {
		return mix(farbe_3.rgb, farbe_4.rgb, rest);
	}
	return mix(farbe_4.rgb, farbe_1.rgb, rest);
}

void fragment() {
	// COLOR ist hier schon die Farbe der Schrift: weiss in der Fuellung, dunkel in der Kontur.
	if (COLOR.r > 0.5) {
		// Schraeg: x und y zusammen, so laufen die Farben diagonal wie auf einer Holo-Folie.
		float schraeg = (stelle.x + stelle.y * 0.8) / breite;
		vec3 holo = mix(farbe_bei(schraeg - TIME * tempo), vec3(1.0), silber);
		// Ein feiner zweiter Farbverlauf in die andere Richtung macht das Schillern unruhiger, wie bei Folie.
		holo = mix(holo, mix(farbe_bei(schraeg * 2.3 + TIME * tempo * 0.7), vec3(1.0), silber), 0.3);
		// Der Glanz: ein heller Streifen, der schraeg ueber die Schrift wandert.
		float glanz = 1.0 - smoothstep(0.0, glanz_halbe_breite, abs(stelle.x + stelle.y * 0.6 - glanz_ort));
		COLOR.rgb = mix(holo, vec3(1.0), glanz * 0.55);
	}
}
