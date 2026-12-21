shader_type canvas_item;
// Cenário pintado com chuva na janela, luminária que oscila, vinheta de perigo,
// noite de chefe (luz fria e relâmpago) e o quarto que clareia quando o paciente melhora.

uniform float perigo : hint_range(0.0, 1.0) = 0.0;
uniform float escuro : hint_range(0.0, 1.0) = 0.0;
uniform float alivio : hint_range(0.0, 1.0) = 0.0;
uniform float chefe : hint_range(0.0, 1.0) = 0.0;
uniform float relampago : hint_range(0.0, 1.0) = 0.0;
uniform float tempo = 0.0; // parado, congela a chuva e a luminária
uniform vec4 janela = vec4(0.115, 0.055, 0.37, 0.39); // x0, y0, x1, y1
uniform vec2 lampada = vec2(0.79, 0.215);

float acaso(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float chuva(vec2 uv, float t, float colunas, float velocidade) {
	uv.x += uv.y * 0.12;
	float coluna = floor(uv.x * colunas);
	float s = acaso(vec2(coluna, 7.0));
	float y = fract(uv.y * 1.6 - t * velocidade * (0.8 + s * 0.6) + s * 9.0);
	float risco = smoothstep(0.86, 0.99, y) * (1.0 - smoothstep(0.99, 1.0, y));
	float meio = abs(fract(uv.x * colunas) - 0.5);
	return risco * (1.0 - smoothstep(0.0, 0.18, meio)) * step(0.45, s);
}

void fragment() {
	vec4 cor = texture(TEXTURE, UV);
	float t = tempo;
	vec2 dentro = step(janela.xy, UV) * step(UV, janela.zw);
	float vidro = dentro.x * dentro.y * step(cor.r, 0.34); // só no vidro escuro, não no caixilho
	cor.rgb += vidro * vec3(0.55, 0.7, 0.85) * (chuva(UV, t, 90.0, 1.9) * 0.4 + chuva(UV + 0.31, t, 150.0, 1.3) * 0.22);

	float oscila = 1.0 + 0.035 * sin(t * 1.7) + 0.025 * sin(t * 11.3) * step(0.93, sin(t * 0.43));
	vec2 proporcao = vec2(0.5625, 1.0);
	float luz = exp(-distance(UV * proporcao, lampada * proporcao) * 5.5);
	cor.rgb *= 1.0 + luz * (oscila - 0.92 - 0.3 * chefe) * 2.2;

	cor.rgb = mix(cor.rgb, cor.rgb * vec3(0.62, 0.72, 1.12) + vec3(0.02, 0.0, 0.05), chefe * 0.8);
	float da_janela = exp(-distance(UV * proporcao, vec2(0.24, 0.22) * proporcao) * 2.6);
	cor.rgb += relampago * vec3(0.62, 0.74, 1.0) * (vidro * 0.8 + da_janela * 0.75);

	float borda = smoothstep(0.25, 0.85, distance(UV, vec2(0.5, 0.35)));
	cor.rgb = mix(cor.rgb, cor.rgb * vec3(1.05, 0.5, 0.48) + vec3(0.17, 0.0, 0.01), perigo * borda);
	cor.rgb *= 1.0 + alivio * vec3(0.55, 0.42, 0.24);
	cor.rgb += alivio * vec3(0.09, 0.055, 0.015) * (0.4 + luz * 2.0);
	cor.rgb *= 1.0 - escuro;
	COLOR = cor;
}
