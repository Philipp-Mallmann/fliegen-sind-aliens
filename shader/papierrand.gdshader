// Weisser Papierrand: Das Bild sieht aus, als waere es aus Papier gerissen und aufgeklebt.
// So sind alle Dinge markiert, die zu dir gehoeren (Figur, Kanone, Hand). Vorbild: Pineapple und Mond.
shader_type canvas_item;

// Wie breit der Rand ist, in Spiel-Pixeln (das Spielbild ist 1440 x 1080). Ueberall gleich breit, egal wie gross das Bild ist.
// Spiel-Pixel heisst: Wird das Fenster groesser oder kleiner, waechst und schrumpft der Rand mit, wie alle anderen Bilder
// (Philipp, 29.11.). Bis dahin waren es echte Bildschirm-Pixel (4,5): In einem kleinen Fenster wirkte der Rand dicker.
// 5,4 ist dieselbe Breite wie vorher im Startfenster (1200 x 900, also 1200 / 1440 = 0,833): 4,5 / 0,833 = 5,4.
uniform float breite_px = 5.4;
// Wie grob der Rand zackt, in Spiel-Pixeln. Gross heisst: wenige, breite Ausrisse. (Vorher 10 Bildschirm-Pixel.)
uniform float zacken_px = 12.0;
// Wie stark das Spielbild gerade auf dem Bildschirm vergroessert ist (0,5 heisst: halb so gross). Gilt fuer alle Shader
// gleichzeitig (global, in project.godot unter shader_globals). Setzt papierrand.gd, auch wenn sich das Fenster aendert.
global uniform float fenster_massstab;
// Die Papierfarbe und ein etwas dunklerer Ton fuer die Fasern.
uniform vec4 papier : source_color = vec4(0.96, 0.93, 0.86, 1.0);
uniform vec4 papier_schatten : source_color = vec4(0.84, 0.79, 0.70, 1.0);
// Ein Bild mit Papierkorn (aus Pineapple). Davon kommen die Fasern im Rand.
uniform sampler2D papier_korn : repeat_enable, filter_linear;
// Ab welcher Deckkraft ein Bildpunkt als "Bild" zaehlt. 0.5 fuer Fotos. Bei halb durchsichtigen Bildern (Wolken)
// klein, sonst zieht der Rand auch innen um jede duenne Stelle.
uniform float schwelle = 0.5;
// true heisst: Reicht das Bild bis an den Rand seiner Datei, liegt dort der Papierrand innen.
uniform bool innen_rand = true;
// Ein Rechteck (x, y, Breite, Hoehe in Bildschirm-Koordinaten der Ebene), in dem KEIN Rand gemalt wird. Breite 0 heisst: aus.
// Die Naegel auf dem Regler bekommen so nur dort einen Rand, wo sie ueber das Brett hinausragen. Setzt regler.gd.
uniform vec4 aussparen = vec4(0.0);
// Nur fuer Menuebilder, die bis an ihren Rand gehen (die Holzbretter): ihre Groesse in Pixeln. Dann wird die Flaeche,
// auf die gemalt wird, um aussen_px nach aussen vergroessert, und der Rand liegt aussen statt innen. 0 heisst: aus.
// Setzt papierrand.gd.
uniform vec2 flaeche = vec2(0.0);
// Wie viel Farbe das Bild selbst behaelt (1 = alles) und wie weit es zu Weiss hin aufgehellt wird (0 = gar nicht).
// Fuer die Wolken, damit der Hintergrund hinter Fliegen und Figur zuruecktritt. Der Papierrand bleibt weiss.
uniform float bild_saettigung = 1.0;
uniform float bild_aufhellen = 0.0;
uniform float aussen_px = 12.0;
// Nur fuer die Wolken in der Startszene (spiel.gd): Unterhalb der Linie unten_ab_y wird das Bild so deckend wie
// unten_deckkraft. unten_ab_y ist eine Hoehe in der Welt (wie welt), sie faehrt also nicht mit der Kamera mit.
// Mit 1e9 (ganz weit unten) und 1.0 (so steht es hier) aendert sich nichts.
uniform float unten_ab_y = 1e9;
uniform float unten_deckkraft = 1.0;

// Wie viele Bildschirm-Pixel ein Bildpunkt der Textur gerade gross ist. Wird im vertex-Teil gemessen.
varying float massstab;
// Die Farbe des Knotens (modulate).
varying vec4 knoten_farbe;
// Wo dieser Bildpunkt auf der Ebene liegt. Zum Vergleich mit aussparen.
varying vec2 welt;
// Die Ecke des Bildes, in der eigenen Einheit des Knotens (bei einem Sprite Bildpunkte der Textur, bei einem
// Menuebild Pixel der Flaeche). Daran sieht man, ob ein Menuebild seine Textur verkleinert zeigt.
varying vec2 lokal;

// Eine scheinbar zufaellige Zahl zwischen 0 und 1 fuer eine Stelle.
float wuerfeln(vec2 stelle) {
	return fract(sin(dot(stelle, vec2(127.1, 311.7))) * 43758.5453);
}

// Weiches Rauschen: zwischen den ganzzahligen Stellen wird gleitend gemischt. Das gibt die Zacken des Risses.
float rauschen(vec2 stelle) {
	vec2 ganz = floor(stelle);
	vec2 rest = fract(stelle);
	rest = rest * rest * (3.0 - 2.0 * rest);
	float unten = mix(wuerfeln(ganz), wuerfeln(ganz + vec2(1.0, 0.0)), rest.x);
	float oben = mix(wuerfeln(ganz + vec2(0.0, 1.0)), wuerfeln(ganz + vec2(1.0, 1.0)), rest.x);
	return mix(unten, oben, rest.y);
}

void vertex() {
	knoten_farbe = COLOR;
	// Wie stark das Bild auf dem Bildschirm vergroessert ist: eigene Groesse mal Kamera-Zoom.
	massstab = length((CANVAS_MATRIX * MODEL_MATRIX)[0].xy);
	if (flaeche.x > 0.0) {
		// UV ist an den Ecken 0 oder 1. richtung zeigt darum von der Mitte weg zur Ecke (-1 oder +1 je Achse).
		vec2 richtung = UV * 2.0 - 1.0;
		VERTEX += richtung * aussen_px;
		UV += richtung * aussen_px / flaeche;
	}
	welt = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	lokal = VERTEX;
}

void fragment() {
	vec4 farbe = texture(TEXTURE, UV);
	// Ausserhalb des Bildes (in der vergroesserten Flaeche) ist es durchsichtig.
	if (UV.x < 0.0 || UV.x > 1.0 || UV.y < 0.0 || UV.y > 1.0) {
		farbe = vec4(0.0);
	}
	COLOR = farbe * knoten_farbe;
	float grau = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(mix(vec3(grau), COLOR.rgb, bild_saettigung), vec3(1.0), bild_aufhellen);
	vec2 px = TEXTURE_PIXEL_SIZE;
	// Ein Menuebild (TextureRect) zeigt seine Textur oft verkleinert, ohne dass der Knoten selbst verkleinert ist.
	// dFdx misst, wie viel sich ein Wert von einem Bildpunkt zum naechsten aendert: einmal die Flaeche, einmal die Textur.
	// Das Verhaeltnis ist die Verkleinerung. Bei einem Sprite ist es 1, dort bleibt alles wie vorher.
	// length statt nur x: Ein gedrehtes Bild (die Maus auf dem Brett liegt um 90 Grad gedreht) aendert sich von einem
	// Bildpunkt zum naechsten in y statt in x. Die Laenge der Aenderung ist in jeder Drehung gleich.
	float gezeigt = massstab * length(dFdx(lokal)) / max(length(dFdx(UV / px)), 0.0001);
	// massstab misst in Bildschirm-Pixeln. Geteilt durch fenster_massstab sind es Spiel-Pixel: So rechnen breite_px und zacken_px
	// in der Groesse des Spielbilds, nicht in der des Fensters. max verhindert eine Teilung durch 0, bevor der Wert gesetzt ist.
	gezeigt = gezeigt / max(fenster_massstab, 0.0001);
	// Breite und Zacken in Bildpunkten der Textur.
	float zacken = max(zacken_px / gezeigt, 1.0);
	float breite = breite_px / gezeigt * (0.55 + 0.9 * rauschen(UV / px / zacken));
	float rand = 0.0;
	if (farbe.a < schwelle) {
		// Durchsichtige Stelle: Liegt in Randbreite das Bild? Dann steht hier Papier ueber.
		for (int i = 0; i < 8; i++) {
			float winkel = float(i) * 0.785398;
			vec2 nachbar = UV + vec2(cos(winkel), sin(winkel)) * breite * px;
			// Ausserhalb des Bildes ist nichts. Ohne diese Zeile liefert texture() dort den naechsten Randpunkt des Bildes
			// (bei den Brettern deckend): Dann wurde der ganze vergroesserte Streifen gleichmaessig weiss und gerade.
			bool draussen = nachbar.x < 0.0 || nachbar.x > 1.0 || nachbar.y < 0.0 || nachbar.y > 1.0;
			if (!draussen) {
				rand = max(rand, texture(TEXTURE, nachbar).a);
			}
		}
		rand = smoothstep(schwelle * 0.6, schwelle * 1.6, rand);
	} else if (innen_rand) {
		// Deckende Stelle ganz am Rand der Textur: Aussen ist kein Platz fuer Papier, darum liegt der Rand hier innen.
		float bis_kante = min(min(UV.x, 1.0 - UV.x) / px.x, min(UV.y, 1.0 - UV.y) / px.y);
		rand = 1.0 - smoothstep(breite * 0.6, breite, bis_kante);
	}
	// Im ausgesparten Rechteck kein Rand.
	if (aussparen.z > 0.0 && welt.x > aussparen.x && welt.x < aussparen.x + aussparen.z
			&& welt.y > aussparen.y && welt.y < aussparen.y + aussparen.w) {
		rand = 0.0;
	}
	if (rand > 0.01) {
		float korn = texture(papier_korn, UV / px * gezeigt / 400.0).r;
		vec3 ton = mix(papier.rgb, papier_schatten.rgb, 0.3 * korn);
		COLOR.rgb = mix(COLOR.rgb, ton, rand);
		COLOR.a = max(COLOR.a, rand * knoten_farbe.a);
	}
	// welt.y ist die Hoehe dieses Bildpunkts in der Welt (unten groesser). Um die Linie herum wird auf 60 Pixel weich ueberblendet.
	// Bis 29.11. stand hier SCREEN_UV (die Stelle auf dem Bildschirm): Dann fuhr die Linie beim Abheben mit der Kamera
	// mit und verdeckte auch Wolken weiter oben.
	float unten = smoothstep(unten_ab_y - 30.0, unten_ab_y + 30.0, welt.y);
	COLOR.a *= mix(1.0, unten_deckkraft, unten);
}
