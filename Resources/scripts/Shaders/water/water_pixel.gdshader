// Pixel-art isometric water for Biofense.
// Works on any CanvasItem: Sprite2D, Polygon2D, ColorRect or a TileMapLayer.
// Ripples are computed in world space, so neighbouring tiles join seamlessly
// and the water doesn't slide along when the camera moves.
shader_type canvas_item;

group_uniforms colors;
uniform vec4 deep_color : source_color = vec4(0.09, 0.27, 0.55, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.16, 0.50, 0.78, 1.0);
uniform vec4 foam_color : source_color = vec4(0.82, 0.95, 1.0, 1.0);
uniform int color_steps : hint_range(2, 8) = 4;        // posterize the body into flat bands
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

group_uniforms shape;
uniform float pixel_size : hint_range(1.0, 8.0) = 2.0;  // world px per water pixel
uniform float wave_scale = 56.0;                        // size of one ripple cell in world px
uniform float iso_squash : hint_range(0.25, 1.0) = 0.5; // 0.5 = flat on the 2:1 iso ground

group_uniforms motion;
uniform vec2 flow = vec2(1.0, 0.4);                     // drift direction (ground space)
uniform float speed = 0.6;
uniform float wobble = 0.25;                            // how much the ripples bend

group_uniforms foam;
uniform float foam_width : hint_range(0.0, 0.3) = 0.045;
uniform float foam_amount : hint_range(0.0, 1.0) = 0.8;
uniform float faint_foam : hint_range(0.0, 1.0) = 0.25;   // second, deeper ripple layer
uniform float sparkle_amount : hint_range(0.0, 0.05) = 0.004;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float hash1(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash1(i);
	float b = hash1(i + vec2(1.0, 0.0));
	float c = hash1(i + vec2(0.0, 1.0));
	float d = hash1(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Distance to the nearest border between moving voronoi cells (F2 - F1).
// Small values = on a ripple line.
float ripple_lines(vec2 p, float t) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float f1 = 8.0;
	float f2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 n = vec2(float(x), float(y));
			vec2 h = hash2(cell + n);
			vec2 point = n + 0.5 + 0.4 * sin(t + 6.2831 * h);
			float d = length(point - f);
			if (d < f1) { f2 = f1; f1 = d; }
			else if (d < f2) { f2 = d; }
		}
	}
	return f2 - f1;
}

void fragment() {
	// 1. Snap to a world-space pixel grid so the water matches the pixel art.
	vec2 px = (floor(world_pos / pixel_size) + 0.5) * pixel_size;

	// 2. Undo the iso squash: work on the flat ground plane.
	vec2 g = vec2(px.x, px.y / iso_squash) / wave_scale;
	float t = TIME * speed;
	g += flow * t * 0.15;
	g += wobble * vec2(sin(g.y * 1.7 + t * 1.3), cos(g.x * 1.9 + t));

	// 3. Body colour: slow large noise, cut into flat bands.
	float body = value_noise(g * 0.45 + t * 0.05) * 0.6 + value_noise(g * 1.1 - t * 0.08) * 0.4;
	float steps = float(color_steps);
	body = floor(body * steps) / (steps - 1.0);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, clamp(body, 0.0, 1.0));

	// 4. Foam: two ripple layers moving at different speeds.
	float r1 = ripple_lines(g, t * 1.5);
	float r2 = ripple_lines(g * 1.6 + vec2(3.1, 7.7), -t * 1.1);
	float foam = step(r1, foam_width);
	float foam_faint = step(r2, foam_width * 0.6);
	col = mix(col, foam_color.rgb, foam * foam_amount);
	col = mix(col, foam_color.rgb, faint_foam * foam_faint * (1.0 - foam));

	// 5. Sparkles: a few water pixels flash white for a moment.
	vec2 cell_id = floor(world_pos / pixel_size);
	float s = hash1(cell_id + floor(TIME * 2.0 + hash1(cell_id) * 4.0));
	col = mix(col, vec3(1.0), step(1.0 - sparkle_amount, s));

	COLOR = vec4(col, COLOR.a * opacity);
}
