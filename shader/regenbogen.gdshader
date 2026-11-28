// Faerbt eine Schrift in den Farben der Einstellungsfliege, die langsam durch die Buchstaben wandern.
// Nur die helle Fuellung der Schrift wird gefaerbt; die schwarze Kontur bleibt schwarz.
shader_type canvas_item;

// Die vier Farben, aus der Einstellungsfliege genommen: Violett, Lavendel, Gruen, Mintgruen.
uniform vec4 farbe_1 : source_color = vec4(0.42, 0.29, 0.58, 1.0);
uniform vec4 farbe_2 : source_color = vec4(0.62, 0.6, 0.86, 1.0);
uniform vec4 farbe_3 : source_color = vec4(0.47, 0.66, 0.45, 1.0);
uniform vec4 farbe_4 : source_color = vec4(0.78, 0.9, 0.78, 1.0);
// Ueber wie viele Pixel der Schrift alle vier Farben einmal durchlaufen.
uniform float breite = 600.0;
// Wie schnell die Farben wandern. 0.25 heisst: einmal ganz durch in 4 Sekunden.
uniform float tempo = 0.25;

// Wie weit rechts dieser Bildpunkt in der Schrift liegt, in Pixeln.
varying float x;

void vertex() {
	x = VERTEX.x;
}

// Eine Farbe aus den vieren, weich ineinander uebergehend. t geht von 0 bis 1 einmal rundherum.
vec3 farbe_bei(float t) {
	float stelle = fract(t) * 4.0;
	float rest = smoothstep(0.0, 1.0, fract(stelle));
	if (stelle < 1.0) {
		return mix(farbe_1.rgb, farbe_2.rgb, rest);
	} else if (stelle < 2.0) {
		return mix(farbe_2.rgb, farbe_3.rgb, rest);
	} else if (stelle < 3.0) {
		return mix(farbe_3.rgb, farbe_4.rgb, rest);
	}
	return mix(farbe_4.rgb, farbe_1.rgb, rest);
}

void fragment() {
	// COLOR ist hier schon die Farbe der Schrift: weiss in der Fuellung, schwarz in der Kontur.
	if (COLOR.r > 0.5) {
		COLOR.rgb = farbe_bei(x / breite - TIME * tempo);
	}
}
