// Ein leicht warmer, gelblicher Filter ueber das ganze Bild, wie eine Folie vor der Kamera (Philipp 28.11.: "Gelblich am besten").
// Er liegt ganz oben (CanvasLayer 120) und nimmt alles, was darunter schon gemalt ist: Spiel, Menues, Schrift.
shader_type canvas_item;

// Das fertige Bild darunter. hint_screen_texture heisst: Godot reicht hier den Bildschirm herein.
uniform sampler2D bildschirm : hint_screen_texture, filter_linear_mipmap;
// Die Farbe der Folie. Mit ihr wird jede Farbe malgenommen: Blau wird schwaecher, Gruen etwas, Rot bleibt. Das waermt.
uniform vec4 folie : source_color = vec4(1.0, 0.92, 0.75, 1.0);
// Wie stark die Folie wirkt: 0 heisst gar nicht, 1 heisst voll.
uniform float staerke = 0.3;
// Papierkorn ueber allem: das Korn-Bild (aus Pineapple), gekachelt, so viele Pixel gross wie korn_groesse.
// korn_staerke 0 heisst: kein Korn.
uniform sampler2D korn : repeat_enable, filter_linear;
uniform float korn_staerke = 0.0;
uniform float korn_groesse = 600.0;

void fragment() {
	vec3 bild = texture(bildschirm, SCREEN_UV).rgb;
	vec3 gefaerbt = mix(bild, bild * folie.rgb, staerke);
	// Das Korn: hell und dunkel um die Mitte (0,5) herum, malgenommen. Wo das Korn-Bild hell ist, wird es etwas heller.
	float k = texture(korn, FRAGCOORD.xy / korn_groesse).r - 0.5;
	gefaerbt *= 1.0 + k * korn_staerke;
	COLOR = vec4(gefaerbt, 1.0);
}
