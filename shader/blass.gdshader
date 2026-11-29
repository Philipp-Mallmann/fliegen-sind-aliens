// Macht ein Bild etwas blasser: weniger Farbe und ein wenig heller. Fuer den Hintergrund (Pappe),
// damit Fliegen und Figur davor staerker herausstechen. Die Bilddatei bleibt unveraendert.
shader_type canvas_item;

// Wie viel Farbe bleibt. 1 heisst: alles, 0 heisst: grau.
uniform float saettigung = 0.7;
// Wie weit zu Weiss hin aufgehellt wird. 0 heisst: gar nicht.
uniform float aufhellen = 0.08;
// Wie hell das Bild am Ende ist: 1 heisst unveraendert, 0.8 heisst 20 Prozent dunkler. Setzt hintergrund.gd je Pappe.
uniform float helligkeit = 1.0;
// Wie stark die Rillen der Pappe zu sehen sind: 1 heisst wie im Bild, 0.5 heisst halb so viel Hell-Dunkel, 0 heisst glatt.
// Dafuer wird ueber eine ganze Rille gemittelt (rillen_abstand, in Bildpunkten der Textur, senkrecht, weil die Rillen
// waagrecht laufen) und das Bild mit diesem Mittel gemischt. Die Farbe bleibt, nur die Streifen werden ruhiger.
// Setzt hintergrund.gd je Pappe (Philipp, 29.11.: auf der blauen Pappe verschwimmt die gestreifte schnelle Fliege).
uniform float rillen = 1.0;
uniform float rillen_abstand = 16.11;

void fragment() {
	vec4 farbe = texture(TEXTURE, UV) * COLOR;
	if (rillen < 1.0) {
		// 8 Proben, gleichmaessig ueber eine Rille verteilt, von einer halben Rille ueber bis eine halbe Rille unter dem Punkt.
		vec4 mittel = vec4(0.0);
		for (int i = 0; i < 8; i++) {
			float versatz = (float(i) - 3.5) / 8.0 * rillen_abstand;
			mittel += texture(TEXTURE, UV + vec2(0.0, versatz) * TEXTURE_PIXEL_SIZE);
		}
		farbe = mix(mittel / 8.0 * COLOR, farbe, rillen);
	}
	// Grau mit gleicher Helligkeit: Gruen zaehlt fuer das Auge am meisten, Blau am wenigsten.
	float grau = dot(farbe.rgb, vec3(0.299, 0.587, 0.114));
	farbe.rgb = mix(vec3(grau), farbe.rgb, saettigung);
	farbe.rgb = mix(farbe.rgb, vec3(1.0), aufhellen);
	farbe.rgb *= helligkeit;
	COLOR = farbe;
}
