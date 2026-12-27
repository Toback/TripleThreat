shader_type canvas_item;

uniform vec4 text_color : source_color = vec4(1.0);

uniform float warp_frequency : hint_range(0.0, 50.0) = 10.0;
uniform float warp_amplitude : hint_range(0.0, 50.0) = 5.0;
uniform float warp_speed : hint_range(0.0, 10.0) = 2.0;

uniform float pixel_size : hint_range(1.0, 16.0) = 1.0;

void vertex() {
    // No vertex warping
}

void fragment() {
    // Calculate wave based on horizontal position
    float wave = sin(
        UV.x * warp_frequency + TIME * warp_speed
    ) * warp_amplitude;

    // Snap wave displacement to pixel grid
    wave = round(wave / pixel_size) * pixel_size;

    // Convert displacement into texture UV units
    vec2 warped_uv = UV;

    warped_uv.y -= wave * TEXTURE_PIXEL_SIZE.y;

    // Sample text at warped position
    float original_alpha = texture(TEXTURE, warped_uv).a;

    COLOR = vec4(text_color.rgb, original_alpha * text_color.a);
}
