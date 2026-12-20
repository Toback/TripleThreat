shader_type canvas_item;

uniform vec4 blue_color : source_color = vec4(0.0, 0.3, 1.0, 1.0);
uniform vec4 gold_color : source_color = vec4(1.0, 0.75, 0.0, 1.0);
uniform float color_sections = 6.0;
uniform float rotation_speed = 1.0;

uniform int outline_mode = 3;
// 0 = No outline
// 1 = Blue
// 2 = Gold
// 3 = Both teams

void fragment() {
    vec4 original = texture(TEXTURE, UV);

    if (outline_mode == 0) {
        COLOR = original;
    } else {
        vec2 pixel_size = TEXTURE_PIXEL_SIZE;

        float surrounding_alpha = 0.0;

        surrounding_alpha += texture(TEXTURE, UV + vec2(pixel_size.x, 0.0)).a;
        surrounding_alpha += texture(TEXTURE, UV + vec2(-pixel_size.x, 0.0)).a;
        surrounding_alpha += texture(TEXTURE, UV + vec2(0.0, pixel_size.y)).a;
        surrounding_alpha += texture(TEXTURE, UV + vec2(0.0, -pixel_size.y)).a;

        if (original.a == 0.0 && surrounding_alpha > 0.0) {
            vec4 color = blue_color;

            if (outline_mode == 2) {
                color = gold_color;
            } else if (outline_mode == 3) {
				vec2 centered_uv = (UV - REGION_RECT.xy) / REGION_RECT.zw - vec2(0.5);

                float angle = atan(centered_uv.y, centered_uv.x);

                float rotating_angle = angle + TIME * rotation_speed;

                if (sin(rotating_angle * color_sections) > 0.0) {
                    color = blue_color;
                } else {
                    color = gold_color;
                }
            }

            COLOR = color;
        } else {
            COLOR = original;
        }
    }
}