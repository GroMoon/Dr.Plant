shader_type canvas_item;
// 맵 그림의 윤곽을 또렷하게 한다. 1920x1080 에서는 그림 한 칸이 화면 한 칸과 같고(5760x4320), 더 큰 화면에서는 부드럽게 늘린다(3차 보간).
// 그림 파일은 건드리지 않는다.
// 이웃의 밝기 범위를 넘지 않게 눌러서 윤곽 옆에 흰 테두리가 번지지 않는다.

/// 또렷한 정도. 0 이면 부드럽게 늘리기만 한다.
uniform float strength : hint_range(0.0, 3.0) = 0.9;
/// 윤곽을 찾을 때 비교하는 거리(그림 픽셀 단위).
uniform float reach : hint_range(0.5, 2.0) = 1.25;

void fragment() {
	// 3차(Catmull-Rom) 보간. 이웃 16픽셀을 9번만 읽어서 섞는다.
	// 함수로 빼지 않는다: TEXTURE 를 함수 인자로 넘기면 화면 없이 도는 테스트(--headless)에서 엔진 오류가 난다.
	vec2 texel = TEXTURE_PIXEL_SIZE;
	vec2 point = UV / texel;
	vec2 base = floor(point - 0.5) + 0.5;
	vec2 f = point - base;
	vec2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
	vec2 w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
	vec2 w2 = f * (0.5 + f * (2.0 - 1.5 * f));
	vec2 w3 = f * f * (-0.5 + 0.5 * f);
	vec2 w12 = w1 + w2;
	vec2 p0 = (base - 1.0) * texel;
	vec2 p12 = (base + w2 / w12) * texel;
	vec2 p3 = (base + 2.0) * texel;
	vec3 top = texture(TEXTURE, p0).rgb * w0.x + texture(TEXTURE, vec2(p12.x, p0.y)).rgb * w12.x + texture(TEXTURE, vec2(p3.x, p0.y)).rgb * w3.x;
	vec3 middle = texture(TEXTURE, vec2(p0.x, p12.y)).rgb * w0.x + texture(TEXTURE, p12).rgb * w12.x + texture(TEXTURE, vec2(p3.x, p12.y)).rgb * w3.x;
	vec3 bottom = texture(TEXTURE, vec2(p0.x, p3.y)).rgb * w0.x + texture(TEXTURE, vec2(p12.x, p3.y)).rgb * w12.x + texture(TEXTURE, p3).rgb * w3.x;
	vec3 center = top * w0.y + middle * w12.y + bottom * w3.y;

	vec3 around = vec3(0.0);
	vec3 lowest = center;
	vec3 highest = center;
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * TAU / 8.0;
		vec2 direction = vec2(cos(angle), sin(angle)) * texel;
		vec3 near = texture(TEXTURE, UV + direction).rgb;
		lowest = min(lowest, near);
		highest = max(highest, near);
		around += texture(TEXTURE, UV + direction * reach).rgb;
	}
	COLOR.rgb = clamp(center + (center - around / 8.0) * strength, lowest, highest);
}
