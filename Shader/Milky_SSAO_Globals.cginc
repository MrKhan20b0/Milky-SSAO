#ifndef _MILKY_SSAO_GLOBALS_
#define _MILKY_SSAO_GLOBALS_

struct LightData {
    float3 L;      // light direction
    float  L_unity_att;  // light attenuation
    float4 L_col;  // light color
    float  L_distance; // distance from light to fragment. 1 for directional light
    float4 ambient_col;
    float3 V;      // direction to viewer
    float3 H;      // half way vector
    float3 N;      // world normal
    float  dotNV;
    float  dotNH;
    float  dotNL;
    float  dotHV;
};

static LightData gLightData;

#endif