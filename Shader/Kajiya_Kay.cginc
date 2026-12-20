#ifndef _MILKY_KAJIYA_KAY_CGINC_
#define _MILKY_KAJIYA_KAY_CGINC_

inline half3 shift_tangent(half3 T, half shift)
{
    return normalize(T + shift * gLightData.N);
}

inline half AnisioSpecular(half3 T, float exponent)
{
    // Keep sinTH2^halfExp in float to avoid FP16 banding at high exponents (up to 1024)
    float dotTH = dot((float3)T, (float3)gLightData.H);
    float sinTH2 = max(1.0 - dotTH * dotTH, 1e-6);
    float dirAtten = smoothstep(-1.0, 0.0, dotTH);
    return (half)(dirAtten * pow(sinTH2, exponent * 0.5));
}

#endif