shader_type canvas_item;

// Gives the picture the look of an old 256-colour screen: fewer colour steps,
// ordered dithering and slightly darker corners.

uniform float steps = 18.0;
uniform float grain = 0.75;
uniform float vignette = 0.35;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	vec2 texel = floor(UV / TEXTURE_PIXEL_SIZE);
	int index = int(mod(texel.y, 4.0)) * 4 + int(mod(texel.x, 4.0));
	float threshold = (BAYER[index] + 0.5) / 16.0 - 0.5;
	vec3 graded = pow(color.rgb, vec3(0.95));
	graded = mix(vec3(dot(graded, vec3(0.3, 0.59, 0.11))), graded, 0.92);
	graded = floor(graded * steps + 0.5 + threshold * grain) / steps;
	vec2 centered = UV - 0.5;
	graded *= 1.0 - vignette * smoothstep(0.25, 0.75, dot(centered, centered) * 2.0);
	COLOR = vec4(graded, 1.0);
}
