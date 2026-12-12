shader_type canvas_item;
// Limpa transparência residual dos atlas na renderização, sem alterar os PNGs.
void fragment() {
	if (COLOR.a < 0.40) { discard; }
}
