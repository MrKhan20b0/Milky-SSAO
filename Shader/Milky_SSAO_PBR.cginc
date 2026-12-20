#ifndef _MILKY_SSAO_PBR_CGINC_
#define _MILKY_SSAO_PBR_CGINC_

// Ref: https://learnopengl.com/PBR/Lighting
//      PBR fucntions converted from glsl to hlsl

float DistributionGGX(float roughness)
{
    float a      = roughness*roughness;
    float a2     = a*a;
    float NdotH  = max(gLightData.dotNH, 0.0);
    float NdotH2 = NdotH*NdotH;
	
    float num   = a2;
    float denom = (NdotH2 * (a2 - 1.0) + 1.0);
    denom = PI * denom * denom;
	
    return num / denom;
}

float GeometrySchlickGGX(float NdotV, float roughness)
{
    float r = (roughness + 1.0);
    float k = (r*r) / 8.0;

    float num   = NdotV;
    float denom = NdotV * (1.0 - k) + k;
	
    return num / denom;
}
float GeometrySmith(float roughness)
{
    float NdotV = max(gLightData.dotNV, 0.0);
    float NdotL = max(gLightData.dotNL, 0.0);
    float ggx2  = GeometrySchlickGGX(NdotV, roughness);
    float ggx1  = GeometrySchlickGGX(NdotL, roughness);
	
    return ggx1 * ggx2;
}


inline half3 fresnelSchlick(half cosTheta, half3 F0)
{
    half x = saturate(1.0h - cosTheta);
    half x2 = x * x;
    return F0 + (1.0h - F0) * (x2 * x2 * x);
}


inline half3 PBR_Specular(half3 albedo,
                          half metallic,
                          float roughness,
                          float _light_distance,
                          out half3 _kD)
{
    float NdotV = max((float)gLightData.dotNV, 0.0);
    float NdotL = max((float)gLightData.dotNL, 0.0);
    float NdotH = max((float)gLightData.dotNH, 0.0);

    half3 F0 = lerp(half3(0.04h, 0.04h, 0.04h), albedo, metallic);
    half3 F  = fresnelSchlick(max(gLightData.dotHV, 0.0h), F0);

    half3 kD = 1.0h - F * (half)NdotL;
    kD *= (1.0h - metallic);
    _kD = kD;

    // Cook-Torrance BRDF in float (a2 underflows FP16 at low roughness).
    // NdotV * NdotL in Smith G cancels with 4 * NdotV * NdotL in the Cook-Torrance denominator,
    // collapsing 5 divisions (NDF, 2x G, attenuation, BRDF) into a single rcp().
    float a = roughness * roughness;
    float a2 = a * a;
    float denomNDF = NdotH * NdotH * (a2 - 1.0) + 1.0;

    float r = roughness + 1.0;
    float k = (r * r) * 0.125;
    float denomV = NdotV * (1.0 - k) + k;
    float denomL = NdotL * (1.0 - k) + k;

    float dist = max(_light_distance, 0.005);
    float totalDenom = (4.0 * PI) * (denomNDF * denomNDF) * denomV * denomL * dist + 1e-6;
    float specScalar = (a2 * NdotL * step(1e-5, NdotV)) * rcp(totalDenom);

    return saturate((half3)(specScalar * (float3)gLightData.L_col) * F);
}

#endif