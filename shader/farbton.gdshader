// Dreht den Farbton eines Bildes im Farbkreis, Helligkeit und Kraeftigkeit bleiben. Die Bilddatei bleibt unveraendert.
// Benutzt fuer das Feuer der Triebwerke: von Orange (etwa 44 Grad) zum Eisblau des Hoehenmessers (etwa 181 Grad).
shader_type canvas_item;

// Um wie viel Grad der Farbton gedreht wird. 360 ist einmal ganz herum.
uniform float drehung = 137.0;

// Rechnet eine Farbe von Rot-Gruen-Blau in Farbton-Saettigung-Helligkeit um (alle 0 bis 1).
vec3 zu_hsv(vec3 c) {
	vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, k.wz), vec4(c.gb, k.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}

// Und wieder zurueck.
vec3 zu_rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

void fragment() {
	vec4 farbe = texture(TEXTURE, UV) * COLOR;
	vec3 hsv = zu_hsv(farbe.rgb);
	hsv.x = fract(hsv.x + drehung / 360.0);
	COLOR = vec4(zu_rgb(hsv), farbe.a);
}
