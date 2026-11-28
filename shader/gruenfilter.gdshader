// Ein leicht warmer, gelblicher Filter ueber das ganze Bild, wie eine Folie vor der Kamera (Philipp 28.11.: "Gelblich am besten").
// Er liegt ganz oben (CanvasLayer 120) und nimmt alles, was darunter schon gemalt ist: Spiel, Menues, Schrift.
shader_type canvas_item;

// Das fertige Bild darunter. hint_screen_texture heisst: Godot reicht hier den Bildschirm herein.
uniform sampler2D bildschirm : hint_screen_texture, filter_linear_mipmap;
// Die Farbe der Folie. Mit ihr wird jede Farbe malgenommen: Blau wird schwaecher, Gruen etwas, Rot bleibt. Das waermt.
uniform vec4 folie : source_color = vec4(1.0, 0.92, 0.75, 1.0);
// Wie stark die Folie wirkt: 0 heisst gar nicht, 1 heisst voll.
uniform float staerke = 0.3;

void fragment() {
	vec3 bild = texture(bildschirm, SCREEN_UV).rgb;
	COLOR = vec4(mix(bild, bild * folie.rgb, staerke), 1.0);
}
