shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec2 uv = SCREEN_UV;
	
	if (intensity <= 0.001) {
		COLOR = texture(SCREEN_TEXTURE, uv);
	} else {
		// Horizontal tape scan jitter
		float jitter = sin(uv.y * 120.0 + TIME * 30.0) * 0.004 * intensity;
		jitter += sin(uv.y * 20.0 - TIME * 15.0) * 0.006 * intensity;
		
		// Chromatic aberration (RGB shift)
		float shift = 0.008 * intensity;
		float r = texture(SCREEN_TEXTURE, vec2(uv.x + shift + jitter, uv.y)).r;
		float g = texture(SCREEN_TEXTURE, vec2(uv.x + jitter, uv.y)).g;
		float b = texture(SCREEN_TEXTURE, vec2(uv.x - shift + jitter, uv.y)).b;
		
		vec3 col = vec3(r, g, b);
		
		// Scanlines
		float scanline = sin(uv.y * 360.0) * 0.08 * intensity;
		col -= scanline;
		
		// Retro rewind cyan-blue tint
		col = mix(col, col * vec3(0.5, 0.9, 1.2), 0.45 * intensity);
		
		// Vignette
		vec2 vig_uv = uv * (vec2(1.0) - uv.yx);
		float vig = vig_uv.x * vig_uv.y * 15.0;
		vig = clamp(pow(vig, 0.25), 0.0, 1.0);
		col *= mix(1.0, vig, 0.5 * intensity);
		
		COLOR = vec4(col, 1.0);
	}
}
