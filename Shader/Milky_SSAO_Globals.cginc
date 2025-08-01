#ifndef _MILKY_SSAO_GLOBALS_
#define _MILKY_SSAO_GLOBALS_

struct LightData {
    float3 L;      // light direction
    float  L_unity_att;  // light attenuation
    float4 L_col;  // light color
    float4 ambient_col;
    float3 V;      // direction to viewer
    float3 H;      // half way vector
    float3 N;      // world normal
    float  dotNV;
    float  dotNH;
    float  dotNL;
    float  dotHV;
};


struct SphericalHarmonics {
    float4 SHAr;
    float4 SHAg;
    float4 SHAb;
};

static LightData gLightData;

#endif