// Macht ein Bild etwas blasser: weniger Farbe und ein wenig heller. Fuer den Hintergrund (Pappe),
// damit Fliegen und Figur davor staerker herausstechen. Die Bilddatei bleibt unveraendert.
shader_type canvas_item;

// Wie viel Farbe bleibt. 1 heisst: alles, 0 heisst: grau.
uniform float saettigung = 0.7;
// Wie weit zu Weiss hin aufgehellt wird. 0 heisst: gar nicht.
uniform float aufhellen = 0.08;
// Wie hell das Bild am Ende ist: 1 heisst unveraendert, 0.8 heisst 20 Prozent dunkler. Setzt hintergrund.gd je Pappe.
uniform float helligkeit = 1.0;

void fragment() {
	vec4 farbe = texture(TEXTURE, UV) * COLOR;
	// Grau mit gleicher Helligkeit: Gruen zaehlt fuer das Auge am meisten, Blau am wenigsten.
	float grau = dot(farbe.rgb, vec3(0.299, 0.587, 0.114));
	farbe.rgb = mix(vec3(grau), farbe.rgb, saettigung);
	farbe.rgb = mix(farbe.rgb, vec3(1.0), aufhellen);
	farbe.rgb *= helligkeit;
	COLOR = farbe;
}
