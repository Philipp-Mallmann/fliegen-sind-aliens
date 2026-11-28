// Papierrand an den Raendern des Bildschirms: oben, links, rechts und unten, solange keine Wiese zu sehen ist.
// Wie beim Papierrand um die Bilder (papierrand.gdshader): weiss, gerissen, mit Papierkorn.
shader_type canvas_item;

// Die Groesse des Bildschirms in Pixeln.
uniform vec2 groesse = vec2(1440.0, 1080.0);
// Wie breit der Rand ist, in Pixeln, und wie grob er zackt.
uniform float breite_px = 12.0;
uniform float zacken_px = 16.0;
// 1 heisst: Rand auch unten. 0 heisst: unten kein Rand (dort ist die Wiese). Setzt bildrand.gd.
uniform float unten = 1.0;
uniform vec4 papier : source_color = vec4(0.96, 0.93, 0.86, 1.0);
uniform vec4 papier_schatten : source_color = vec4(0.84, 0.79, 0.70, 1.0);
uniform sampler2D papier_korn : repeat_enable, filter_linear;

float wuerfeln(vec2 stelle) {
	return fract(sin(dot(stelle, vec2(127.1, 311.7))) * 43758.5453);
}

float rauschen(vec2 stelle) {
	vec2 ganz = floor(stelle);
	vec2 rest = fract(stelle);
	rest = rest * rest * (3.0 - 2.0 * rest);
	float u = mix(wuerfeln(ganz), wuerfeln(ganz + vec2(1.0, 0.0)), rest.x);
	float o = mix(wuerfeln(ganz + vec2(0.0, 1.0)), wuerfeln(ganz + vec2(1.0, 1.0)), rest.x);
	return mix(u, o, rest.y);
}

// 1 heisst: Dieser Punkt liegt im Rand einer Kante. abstand: wie weit er von der Kante weg ist.
// entlang: die Stelle entlang der Kante (davon haengt die Zacke ab), nummer: jede Kante zackt anders.
float kante(float abstand, float entlang, float nummer) {
	float breite = breite_px * (0.55 + 0.9 * rauschen(vec2(entlang / zacken_px, nummer * 17.0)));
	return 1.0 - smoothstep(breite - 1.0, breite, abstand);
}

void fragment() {
	vec2 p = UV * groesse;
	float rand = kante(p.x, p.y, 1.0);
	rand = max(rand, kante(groesse.x - p.x, p.y, 2.0));
	rand = max(rand, kante(p.y, p.x, 3.0));
	rand = max(rand, kante(groesse.y - p.y, p.x, 4.0) * unten);
	float korn = texture(papier_korn, p / 400.0).r;
	COLOR = vec4(mix(papier.rgb, papier_schatten.rgb, 0.3 * korn), rand);
}
