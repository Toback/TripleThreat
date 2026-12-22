shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform float distortion_strength = 0.008;
uniform float chromatic_aberration = 0.003;
uniform float noise_strength = 0.08;
uniform float tracking_strength = 0.15;
uniform float rewind_speed = 15.0;

float random(vec2 uv) {
    return fract(
        sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453
    );
}

void fragment() {
    vec2 uv = SCREEN_UV;

    // Moving horizontal tracking distortion
    float tracking = sin(
        uv.y * 80.0 + TIME * rewind_speed
    );

    // Only distort certain horizontal bands
    float band = step(0.75, tracking);

    float horizontal_offset =
        band * distortion_strength *
        sin(TIME * 20.0 + uv.y * 100.0);

    uv.x += horizontal_offset;

    // RGB channel separation
    vec2 rgb_offset = vec2(chromatic_aberration, 0.0);

    float r = texture(
        screen_texture,
        uv + rgb_offset
    ).r;

    float g = texture(
        screen_texture,
        uv
    ).g;

    float b = texture(
        screen_texture,
        uv - rgb_offset
    ).b;

    vec3 color = vec3(r, g, b);

    // Animated static noise
    float noise = random(
        uv * 500.0 + floor(TIME * 30.0)
    );

    color += (noise - 0.5) * noise_strength;

    // Horizontal tracking lines
    float scanline = sin(
        uv.y * 400.0 + TIME * rewind_speed
    );

    color -= scanline * tracking_strength * 0.1;

    COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
}