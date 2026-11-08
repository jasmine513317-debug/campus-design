shader_type canvas_item;

uniform vec2 pixel_size = vec2(144.0, 144.0);

void fragment() {
	vec2 uv = (floor(UV * pixel_size) + vec2(0.5)) / pixel_size;
	vec2 basin = uv * 2.0 - 1.0;
	float radius = length(basin);
	float shallow = floor(smoothstep(0.46, 0.99, radius) * 4.0) / 4.0;
	vec3 water = mix(vec3(0.16, 0.36, 0.43), vec3(0.30, 0.62, 0.61), shallow);
	float wave = sin(uv.y * 91.0 + sin(uv.x * 17.0 + TIME * 0.7) * 1.6 - TIME * 2.1);
	float gaps = sin(uv.x * 37.0 - uv.y * 9.0 + TIME * 0.55);
	water += vec3(0.045, 0.078, 0.075) * step(0.86, wave) * step(0.10, gaps);
	float glints = step(0.955, wave) * step(0.89, gaps) * step(radius, 0.85);
	water = mix(water, vec3(0.64, 0.85, 0.77), glints * 0.58);
	float rim = step(0.91, radius) * (1.0 - step(0.955, radius));
	water = mix(water, vec3(0.59, 0.75, 0.66), rim * 0.53);
	COLOR = vec4(water, 1.0 - step(1.0, radius));
}
