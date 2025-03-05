float3 shift_tangent(float3 T, float shift)
{
    return normalize(T + shift * gLightData.N);
}

float AnisioSpecular (float3 T, float3 exponent)
{
	float3 H = gLightData.H;
	float dotTH = dot(T, H);
	float sinTH = sqrt(1 - dotTH * dotTH);
	float dirAtten = smoothstep(-1, 0, dotTH);
	return dirAtten * pow(sinTH, exponent);
}