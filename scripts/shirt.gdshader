shader_type canvas_item;

uniform vec4 shirt_colour: source_color;
uniform float minimum_brightness = 0.4;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float brightness = (tex.r + tex.g + tex.b) / 3.0;
	brightness = max(brightness, minimum_brightness);
	COLOR = vec4(shirt_colour.rgb * brightness, tex.a);
}