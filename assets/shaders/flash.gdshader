// Tints a sprite toward a flat colour. Used for hit flashes: a ColorRect can
// just change its colour, but a sprite has its own pixels, and modulate can
// only darken them. This runs once per pixel on the GPU, a bit like a
// per-pixel map() over the image.
shader_type canvas_item;

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// COLOR already holds the sprite's pixel at this point. Mix only the
	// colour, never the alpha, so the transparent edges stay transparent.
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash_amount);
}
