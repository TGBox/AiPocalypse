shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Turns one solid model into one small picture. The model is a list of soft shapes, see
// FigureModel for the layout. Every pixel looks along a few rays, so edges come out smooth.

const int SHAPES = 256;
const int ROWS = 5;
const int NEAR = 56;
const int DOTS = 8;

uniform vec4 shapes[1280];
uniform int shape_count = 0;
uniform float yaw = 0.0;
uniform vec2 tile = vec2(72.0, 80.0);
uniform vec2 origin = vec2(36.0, 64.0);
// Pixels per unit of the model.
uniform float detail = 1.0;
uniform float pitch = 0.40;
uniform float outline = 1.0;
// Eyes and other marks that must stay sharp: place and size in pixels, then the color.
uniform vec4 dots[8];
uniform vec4 dot_colors[8];
uniform int dot_count = 0;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1) * 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float shape(int index, vec3 p) {
	vec4 a = shapes[index * ROWS];
	vec4 b = shapes[index * ROWS + 1];
	int kind = int(a.w + 0.5) % 16;
	if (kind == 1) {
		vec3 pa = p - a.xyz;
		vec3 ba = b.xyz - a.xyz;
		float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
		return length(pa - ba * h) - mix(b.w, shapes[index * ROWS + 4].y, h);
	}
	vec3 q = p - a.xyz;
	vec4 turn = shapes[index * ROWS + 2];
	if (turn.w < 0.9999) {
		q += 2.0 * cross(-turn.xyz, cross(-turn.xyz, q) + turn.w * q);
	}
	if (kind == 0) {
		float k0 = length(q / b.xyz);
		float k1 = length(q / (b.xyz * b.xyz));
		return k0 * (k0 - 1.0) / max(k1, 0.0001);
	}
	if (kind == 2) {
		vec3 e = abs(q) - b.xyz + b.w;
		return length(max(e, 0.0)) + min(max(e.x, max(e.y, e.z)), 0.0) - b.w;
	}
	if (kind == 3) {
		return length(vec2(length(q.xz * vec2(1.0, b.y)) - b.x, q.y)) - b.w;
	}
	if (kind == 4) {
		vec2 e = vec2(length(q.xz) - b.x, abs(q.y) - b.y) + b.w;
		return min(max(e.x, e.y), 0.0) + length(max(e, 0.0)) - b.w;
	}
	float t = clamp(q.y / b.y * 0.5 + 0.5, 0.0, 1.0);
	float pleats = sin(atan(q.x, q.z) * 9.0) * 0.30 * (1.0 - t);
	return max((length(q.xz * vec2(1.0, b.w)) - mix(b.x, b.z, t) - pleats) * 0.8, abs(q.y) - b.y);
}

// Distance, then the index of the shape that gives the color.
vec2 scene(vec3 p, int near[NEAR], int count) {
	vec2 best = vec2(1000.0, -1.0);
	vec2 group = vec2(1000.0, -1.0);
	float id = -1.0;
	for (int n = 0; n < count; n++) {
		int i = near[n];
		vec4 extra = shapes[i * ROWS + 4];
		int op = int(shapes[i * ROWS].w + 0.5) / 16;
		if (extra.w != id) {
			if (group.x < best.x) {
				best = group;
			}
			group = vec2(1000.0, -1.0);
			id = extra.w;
		}
		float x = shape(i, p);
		float k = max(extra.x, 0.001);
		if (op == 2) {
			float h = max(k - abs(group.x + x), 0.0) / k;
			group.x = max(group.x, -x) + h * h * k * 0.25;
		} else {
			float h = max(k - abs(group.x - x), 0.0) / k;
			if (x < group.x) {
				group.y = float(i);
			}
			group.x = min(group.x, x) - h * h * k * 0.25;
		}
	}
	return group.x < best.x ? group : best;
}

// Stones and tiles: how close the nearest joint is, and a number for the stone itself.
vec2 masonry(vec3 p, vec2 size, float shift) {
	vec2 at = vec2(p.x + p.z * 0.8, p.y) / size;
	at.x += shift * mod(floor(at.y), 2.0);
	vec2 inside = abs(fract(at) - 0.5) * size;
	return vec2(min(size.x * 0.5 - inside.x, size.y * 0.5 - inside.y), hash(vec3(floor(at), 3.0)));
}

// Folds in cloth, strands in hair. Only the light sees them.
float relief(vec3 p, int finish) {
	if (finish == 0) {
		return noise(p * vec3(0.55, 0.38, 0.55)) * 0.52 + sin(p.y * 1.7 + p.x * 0.9) * 0.07 + noise(p * 1.4) * 0.16;
	}
	if (finish == 2) {
		float strand = noise(p * vec3(3.4, 0.75, 3.4)) * 0.34 + noise(p * vec3(7.0, 1.3, 7.0)) * 0.12;
		return strand + noise(p * 0.8) * 0.18;
	}
	if (finish == 4) {
		return noise(p * 0.9) * 0.3;
	}
	if (finish == 6) {
		return noise(p * vec3(2.6, 0.5, 2.6)) * 0.10;
	}
	if (finish == 10) {
		vec2 stone = masonry(p, vec2(13.0, 6.5), 0.5);
		return smoothstep(0.0, 0.7, stone.x) * (0.45 + stone.y * 0.25) + noise(p * 0.9) * 0.35 + noise(p * 2.6) * 0.14;
	}
	if (finish == 11) {
		return noise(p * 0.22) * 0.30 + noise(p * 2.4) * 0.09 - smoothstep(0.035, 0.0, abs(noise(p * 0.16 + 5.0) - 0.5)) * 0.25;
	}
	if (finish == 12) {
		float board = abs(fract((p.x + p.z * 0.8) / 5.5) - 0.5) * 5.5;
		return smoothstep(2.75, 2.35, board) * 0.45 + noise(p * vec3(2.2, 0.25, 2.2)) * 0.22;
	}
	if (finish == 13) {
		return noise(p * vec3(1.6, 0.9, 1.6)) * 0.55 + noise(p * 0.3) * 1.2 + noise(p * 3.6) * 0.25;
	}
	if (finish == 14) {
		return smoothstep(0.0, 0.3, masonry(p, vec2(7.0, 7.0), 0.0).x) * 0.22;
	}
	if (finish == 16) {
		return noise(p * 1.1) * 0.22 + noise(p * 3.4) * 0.07;
	}
	if (finish == 15) {
		return noise(p * 0.22) * 2.2 + noise(p * 0.8) * 0.8 + noise(p * 2.8) * 0.18;
	}
	return 0.0;
}

vec4 look_along(vec2 at, int near[NEAR], int count, float from, float to, mat3 to_model, out float closest) {
	vec3 forward = vec3(0.0, -sin(pitch), -cos(pitch));
	vec3 up = vec3(0.0, cos(pitch), -sin(pitch));
	vec3 start = vec3(at.x, 0.0, 0.0) + up * at.y;
	float t = from;
	vec2 hit = vec2(1000.0, -1.0);
	bool found = false;
	closest = 1000.0;
	for (int i = 0; i < 70; i++) {
		hit = scene(to_model * (start + forward * t), near, count);
		closest = min(closest, hit.x);
		if (hit.x < 0.025) {
			found = true;
			break;
		}
		t += hit.x * 0.8;
		if (t > to) {
			break;
		}
	}
	if (!found || hit.y < 0.0) {
		return vec4(0.0);
	}
	vec3 p = to_model * (start + forward * t);
	int main_shape = int(hit.y + 0.5);
	vec4 paint = shapes[main_shape * ROWS + 3];
	float group = shapes[main_shape * ROWS + 4].w;
	for (int i = 0; i < shape_count; i++) {
		if (int(shapes[i * ROWS].w + 0.5) / 16 == 3 && shapes[i * ROWS + 4].w == group && shape(i, p) < 0.0) {
			paint = shapes[i * ROWS + 3];
		}
	}
	int finish = int(paint.w + 0.5);
	if (finish == 8) {
		return vec4(paint.rgb, 1.0);
	}
	vec3 n = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		vec3 e = vec3(float(((i + 3) >> 1) & 1), float((i >> 1) & 1), float(i & 1)) * 2.0 - 1.0;
		vec3 q = p + e * 0.09;
		n += e * (scene(q, near, count).x - relief(q, finish));
	}
	n = normalize(n);
	vec3 seen = n * to_model;
	vec3 sun = normalize(vec3(-0.62, 0.95, 0.55));
	vec3 ray = to_model * sun;
	float open = 0.0;
	float weight = 1.0;
	for (int i = 1; i < 5; i++) {
		float reach = float(i) * 0.75;
		open += (reach - scene(p + n * reach, near, count).x) * weight * 0.42;
		weight *= 0.55;
	}
	open = clamp(1.0 - open * 0.55, 0.15, 1.0);
	// Only what lies towards the light can throw a shadow here.
	int blockers[NEAR];
	int blocking = 0;
	for (int i = 0; i < shape_count && blocking < NEAR; i++) {
		vec4 a = shapes[i * ROWS];
		if (int(a.w + 0.5) / 16 > 1) {
			continue;
		}
		vec3 middle = int(a.w + 0.5) % 16 == 1 ? (a.xyz + shapes[i * ROWS + 1].xyz) * 0.5 : a.xyz;
		vec3 way = middle - p;
		float along = dot(way, ray);
		float reach = shapes[i * ROWS + 4].z + 1.0;
		if (along > -reach && length(way - ray * along) < reach) {
			blockers[blocking] = i;
			blocking++;
		}
	}
	float light = 1.0;
	float s = 0.6;
	for (int i = 0; i < 20; i++) {
		float x = scene(p + n * 0.15 + ray * s, blockers, blocking).x;
		light = min(light, 6.0 * x / s);
		s += clamp(x, 0.3, 2.5);
		if (light < 0.01 || s > 30.0) {
			break;
		}
	}
	light = clamp(light, 0.0, 1.0);
	float coarse = noise(p * 1.3);
	float fine = noise(p * 4.0);
	vec3 color = paint.rgb;
	float shine = 0.03;
	float tight = 30.0;
	if (finish == 0) {
		color *= 0.84 + 0.24 * coarse + 0.12 * fine;
	} else if (finish == 1) {
		color = mix(color, color * vec3(1.06, 0.76, 0.70), smoothstep(0.45, 0.9, coarse) * 0.35);
		shine = 0.10;
	} else if (finish == 2) {
		color *= 0.66 + 0.44 * noise(p * vec3(4.4, 0.9, 4.4)) + 0.24 * coarse;
		shine = 0.16;
		tight = 18.0;
	} else if (finish == 3) {
		color *= 0.72 + 0.55 * coarse;
		color = mix(color, vec3(0.16, 0.06, 0.02), smoothstep(0.62, 0.85, noise(p * 0.8 + 7.0)) * 0.55);
		shine = 0.75;
		tight = 14.0;
	} else if (finish == 4) {
		color *= 0.75 + 0.45 * coarse;
		shine = 0.12;
		tight = 12.0;
	} else if (finish == 5) {
		color *= 0.95 + 0.08 * coarse;
		shine = 0.35;
	} else if (finish == 6) {
		color *= 0.70 + 0.55 * noise(p * vec3(3.0, 0.7, 3.0));
	} else if (finish == 7) {
		shine = 0.9;
		tight = 40.0;
	} else if (finish == 10) {
		vec2 stone = masonry(p, vec2(13.0, 6.5), 0.5);
		color *= (0.72 + 0.42 * stone.y) * (0.82 + 0.34 * coarse);
		color *= mix(0.45, 1.0, smoothstep(0.1, 0.6, stone.x));
	} else if (finish == 11) {
		float stain = noise(p * vec3(0.16, 0.05, 0.16));
		color *= (0.86 + 0.18 * coarse) * (0.74 + 0.40 * stain);
	} else if (finish == 12) {
		float lane = (p.x + p.z * 0.8) / 5.5;
		float board = abs(fract(lane) - 0.5) * 5.5;
		color *= (0.74 + 0.36 * hash(vec3(floor(lane), 1.0, 2.0))) * (0.72 + 0.50 * noise(p * vec3(2.6, 0.35, 2.6)));
		color *= mix(0.35, 1.0, smoothstep(2.72, 2.4, board));
	} else if (finish == 13) {
		color *= 0.55 + 0.55 * noise(p * vec3(1.8, 0.8, 1.8)) + 0.35 * noise(p * 0.25);
	} else if (finish == 14) {
		vec2 stone = masonry(p, vec2(7.0, 7.0), 0.0);
		color *= (0.88 + 0.16 * stone.y) * mix(0.55, 1.0, smoothstep(0.05, 0.25, stone.x));
		shine = 0.4;
	} else if (finish == 16) {
		color *= 0.70 + 0.42 * noise(p * 0.7) + 0.22 * coarse;
		color = mix(color, color * vec3(0.62, 0.55, 0.62), smoothstep(0.60, 0.80, noise(p * 0.9 + 3.0)) * 0.6);
		shine = 0.55;
		tight = 24.0;
	} else if (finish == 15) {
		color *= 0.55 + 0.50 * noise(p * 0.5) + 0.35 * fine * coarse;
	}
	if (finish < 10 && finish != 5 && finish != 7) {
		color = mix(color, vec3(0.12, 0.09, 0.06), smoothstep(14.0, 0.0, p.y) * 0.30);
	}
	float sunlit = max(dot(seen, sun), 0.0) * light;
	float fill = max(dot(seen, normalize(vec3(0.8, 0.25, 0.6))), 0.0);
	float rim = pow(1.0 - max(dot(seen, -forward), 0.0), 3.0) * max(seen.y * 0.5 + 0.5, 0.0);
	vec3 out_color = color * (vec3(1.0, 0.88, 0.70) * sunlit * 2.05
		+ vec3(0.32, 0.37, 0.44) * (0.55 + 0.45 * seen.y) * open * 1.15
		+ vec3(0.42, 0.30, 0.22) * fill * 0.5 * open);
	out_color += vec3(1.0, 0.82, 0.60) * rim * 0.14 * open;
	out_color += pow(max(dot(reflect(forward, seen), sun), 0.0), tight) * light * shine * vec3(1.0, 0.93, 0.8);
	out_color = out_color / (1.0 + max(out_color - 0.75, 0.0) * 0.6);
	return vec4(pow(clamp(out_color, 0.0, 1.0), vec3(1.0 / 2.2)), finish == 9 ? 0.72 : 1.0);
}

void fragment() {
	vec2 pixel = floor(UV * tile);
	vec2 at = vec2(pixel.x + 0.5 - origin.x, origin.y - pixel.y - 0.5) / detail;
	float c = cos(yaw);
	float s = sin(yaw);
	mat3 to_view = mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c));
	mat3 to_model = transpose(to_view);
	vec3 forward = vec3(0.0, -sin(pitch), -cos(pitch));
	vec3 up = vec3(0.0, cos(pitch), -sin(pitch));
	int near[NEAR];
	int count = 0;
	float from = 1000.0;
	float to = -1000.0;
	for (int i = 0; i < shape_count && count < NEAR; i++) {
		vec4 a = shapes[i * ROWS];
		if (int(a.w + 0.5) / 16 == 3) {
			continue;
		}
		vec3 middle = int(a.w + 0.5) % 16 == 1 ? (a.xyz + shapes[i * ROWS + 1].xyz) * 0.5 : a.xyz;
		middle = to_view * middle;
		float reach = shapes[i * ROWS + 4].z + 1.6 / detail;
		vec2 off = abs(vec2(middle.x, dot(middle, up)) - at);
		bool close = length(off) < reach;
		if (close && int(a.w + 0.5) % 16 == 2 && shapes[i * ROWS + 2].w > 0.9999) {
			// Long flat pieces would be in everybody's way with a round border.
			vec3 half_size = shapes[i * ROWS + 1].xyz + shapes[i * ROWS + 4].x * 0.7 + 1.6 / detail;
			vec2 extent = vec2(abs(c) * half_size.x + abs(s) * half_size.z, cos(pitch) * half_size.y + sin(pitch) * (abs(s) * half_size.x + abs(c) * half_size.z));
			close = off.x < extent.x && off.y < extent.y;
		}
		if (close) {
			near[count] = i;
			count++;
			from = min(from, dot(middle, forward) - reach);
			to = max(to, dot(middle, forward) + reach);
		}
	}
	vec4 color = vec4(0.0);
	if (count > 0) {
		float hits = 0.0;
		float closest = 1000.0;
		for (int i = 0; i < 9; i++) {
			vec2 shift = vec2(float(i % 3) - 1.0, float(i / 3) - 1.0) / 3.0 / detail;
			float miss;
			vec4 found = look_along(at + shift, near, count, from, to, to_model, miss);
			closest = min(closest, miss);
			color += vec4(found.rgb * found.a, found.a);
			hits += found.a > 0.0 ? 1.0 : 0.0;
		}
		if (hits > 4.0) {
			color = vec4(color.rgb / color.a, detail > 1.5 ? hits / 9.0 * color.a / hits : color.a / hits);
		} else if (outline > 0.0 && closest < 0.75 / detail) {
			color = vec4(0.05, 0.04, 0.035, 0.85 * outline);
		} else if (detail > 1.5 && hits > 0.0) {
			color = vec4(color.rgb / color.a, hits / 9.0);
		} else {
			color = vec4(0.0);
		}
	}
	for (int i = 0; i < dot_count; i++) {
		if (color.a > 0.5 && all(greaterThanEqual(pixel, dots[i].xy)) && all(lessThan(pixel, dots[i].xy + dots[i].zw))) {
			color = vec4(mix(color.rgb, dot_colors[i].rgb, dot_colors[i].a), color.a);
		}
	}
	COLOR = color;
}
