// Ein heller Streifen, der schraeg ueber ein Bild wandert: derselbe Glanz wie im Titel (regenbogen.gdshader),
// gleich breit und gleich hell auf dem Bildschirm. Das Bild selbst bleibt darunter, dieser Knoten liegt nur als
// weisse Schicht darueber. Nur wo das Bild deckend ist, ist auch der Glanz zu sehen. Den Ort setzt titel.gd.
shader_type canvas_item;

// Wo die Mitte des Streifens liegt, gemessen schraeg (x + y * 0.6), in Bildschirm-Pixeln. Weit weg heisst: kein Glanz.
uniform float glanz_ort = -10000.0;
// Wie weit der Streifen von seiner Mitte nach jeder Seite reicht, in Bildschirm-Pixeln: 84 wie im Titel.
uniform float glanz_halbe_breite = 84.0;
// Wie hell der Glanz hoechstens ist: 0.55 wie im Titel.
uniform float staerke = 0.55;
// Wie gross das Bild auf dem Bildschirm gezeichnet wird, in Pixeln. Das Symbol ist 1089 x 996 Pixel gross, wird aber
// nur 114 breit gezeichnet. Gemessen wird darum mit UV (0 bis 1 ueber das Bild) mal dieser Groesse, nicht in Bild-Pixeln:
// Sonst waere der Streifen fast zehnmal schmaler als im Titel (so war es am 28.11. in der ersten Fassung).
uniform vec2 groesse = vec2(114.0, 104.0);

void fragment() {
	vec2 stelle = UV * groesse;
	float abstand = abs(stelle.x + stelle.y * 0.6 - glanz_ort);
	float glanz = 1.0 - smoothstep(0.0, glanz_halbe_breite, abstand);
	COLOR = vec4(1.0, 1.0, 1.0, texture(TEXTURE, UV).a * glanz * staerke);
}
