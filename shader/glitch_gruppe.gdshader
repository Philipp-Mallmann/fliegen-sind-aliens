// Derselbe Glitch wie bei der Teleport-Fliege (glitch.gdshader), aber fuer eine CanvasGroup: Die Gruppe malt erst alles,
// was in ihr liegt (beim Titel: Rand und Schrift), in einen Zwischenspeicher, und dieser Shader liest daraus.
// So wird der ganze Schriftzug als ein Bild in waagerechte Streifen geschnitten. Auf eine einzelne Schrift (Label)
// ginge das nicht: Dort ist jeder Buchstabe ein eigenes kleines Bild.
// Wie der Zwischenspeicher gelesen wird (screen_texture an SCREEN_UV, textureLod), steht so in der Godot-Doku zu CanvasGroup.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

// Wie stark der Glitch gerade ist, von 0 bis 1. 0 heisst: ganz normal, 1: fast alles weg. Setzt titel.gd.
uniform float staerke = 0.0;
// Wie hoch ein Streifen ist, in Bildschirm-Pixeln. 16 gibt beim Titel (230 hoch) etwa 14 Streifen, wie bei der Fliege.
uniform float streifen_hoehe = 16.0;
// Wie weit ein Streifen hoechstens zur Seite rutscht, in Bildschirm-Pixeln.
uniform float versatz = 120.0;
// Eine Zahl, die das Skript in jedem Bild neu auswuerfelt. So sieht jedes Bild anders aus.
uniform float zufall = 0.0;

float wuerfeln(float zahl) {
	return fract(sin(zahl * 12.9898) * 43758.5453);
}

void fragment() {
	// In welchem Streifen dieser Bildpunkt liegt, gezaehlt von oben auf dem Bildschirm.
	float zeile = floor(FRAGCOORD.y / streifen_hoehe);
	float verschiebung = (wuerfeln(zeile + zufall) * 2.0 - 1.0) * versatz * staerke;
	vec2 stelle = SCREEN_UV + vec2(verschiebung * SCREEN_PIXEL_SIZE.x, 0.0);
	vec4 c = textureLod(screen_texture, stelle, 0.0);
	// So steht es in der Doku: Der Zwischenspeicher hat die Farbe schon mit der Deckkraft malgenommen, das wird rueckgaengig gemacht.
	if (c.a > 0.0001) {
		c.rgb /= c.a;
	}
	// Je groesser staerke, desto mehr Streifen fallen ganz weg.
	if (wuerfeln(zeile * 3.7 + zufall + 0.5) < staerke) {
		c.a = 0.0;
	}
	COLOR *= c;
}
