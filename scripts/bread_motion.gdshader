shader_type canvas_item;
uniform float motion_clock = 0.0;
uniform float motion_amount = 0.0;
void vertex() {
	// Movimento contínuo só na guarda: pés fixos, torso respira suavemente.
	float upper_body = smoothstep(12.0, 240.0, -VERTEX.y);
	float breath = sin(motion_clock * 2.6);
	VERTEX.y -= breath * 1.4 * upper_body * motion_amount;
	VERTEX.x += sin(motion_clock * 1.3) * 0.7 * upper_body * motion_amount;
}
void fragment() {
	if (COLOR.a < 0.40) { discard; }
}
