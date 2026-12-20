#ifndef _MILKY_SSAO_GLOBALS_
#define _MILKY_SSAO_GLOBALS_

struct LightData {
    half3  L;           // light direction
    half   L_unity_att; // light attenuation
    half3  L_col;       // light color
    half3  ambient_col;
    half3  V;           // direction to viewer
    half3  H;           // half way vector
    half3  N;           // world normal
    half   dotNV;
    half   dotNH;
    half   dotNL;
    half   dotHV;
};


struct SphericalHarmonics {
    half4 SHAr;
    half4 SHAg;
    half4 SHAb;
};

static LightData gLightData;

#endif