shader_type canvas_item;

// Captures everything rendered behind the ColorRect
uniform sampler2D screen_texture : hint_screen_texture, repeat_enable, filter_nearest;

// Controls how much the screen shifts horizontally (0.0 to 1.0)
uniform float offset_x : hint_range(-1.0, 1.0) = 0.0;
uniform float offset_y : hint_range(-1.0, 1.0) = 0.0;

void fragment() {
    // Shift the X coordinate and use fract() to wrap values outside 0.0 - 1.0
    vec2 wrapped_uv = vec2(fract(SCREEN_UV.x + offset_x), fract(SCREEN_UV.y + offset_y));
    
    // Sample the screen at the new wrapped coordinates
    COLOR = texture(screen_texture, wrapped_uv);
}
