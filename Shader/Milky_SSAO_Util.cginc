
#if defined(USE_VRC_LIGHT_VOLUMES)
    #include "./Include/VRCLightVolumes/LightVolumes.cginc"
#endif

float rand_1_05(in float2 uv)
{
    float2 noise = (frac(sin(dot(uv ,float2(12.9898,78.233)*2.0)) * 43758.5453));
    return abs(noise.x + noise.y) * 0.5;
}

float random_1_01 (float2 uv)
{
    return frac(sin(dot(uv,float2(12.9898,78.233)))*43758.5453123);
}

float random_2_01 (float2 uv)
{
    return frac( sin(mul(uv,float2(12.9898,78.233)))*43758.5453123 );
}

inline
float4 random_2_rgb(float2 id)
{
    return float4(
        random_1_01(id / 415.),
        random_1_01(id / 15.),
        random_1_01(id / 19.),
        1
    );
}

// https://stackoverflow.com/questions/596216/formula-to-determine-perceived-brightness-of-rgb-color
inline float rgb_to_luminance(float3 col)
{
    return dot(col, float3(0.299, 0.587, 0.114));
}

float3 screen(float3 a, float3 b)
{
    a = 1 - a;
    b = 1 - b;
    return 1 - (a * b);
}

// overlay b onto a
float3 overlay(float3 a, float3 b)
{
    return rgb_to_luminance(b) > 0.5 ? screen(a, b) : a * b;
}

float2 rotateUV(float2 uv, float angle) {
    float c = cos(angle);
    float s = sin(angle);

    float2 rotatedUV = float2(
        uv.x * c - uv.y * s,
        uv.x * s + uv.y * c
    );

    return rotatedUV;
}

// ref: https://github.com/lukis101/VRCUnityStuffs/blob/master/Shaders/DJL/Overlays/WorldPosOblique.shader
// ref: An Efficient Depth Linearization Method For Oblique View Frustums by Alexander V. Popov
//      https://jcgt.org/published/0005/04/03/paper.pdf
    #define PM UNITY_MATRIX_P
    inline float4 CalculateFrustumCorrection()
    {
        float x1 = -PM._31/(PM._11*PM._34);
        float x2 = -PM._32/(PM._22*PM._34);
        return float4(x1, x2, 0, PM._33/PM._34 + x1*PM._13 + x2*PM._23);
    }
    inline float CorrectedLinearEyeDepth(float z, float B)
    {
        return 1.0 / (z / PM._34 + B);
    }
    #undef PM

inline float rangeFlip01(float a)
{
    return (1 - a);
}



static SphericalHarmonics harmonics;

inline void init_spherical_harmonics(float3 world_pos)
{
    #if defined(VRC_LIGHT_VOLUMES_INCLUDED)
        if(LightVolumesEnabled())
        {
            float3 L0, L1r, L1g, L1b = 0;
            LightVolumeSH(world_pos, L0, L1r, L1g, L1b);
            
            harmonics.SHAr.xyz = L1r;
            harmonics.SHAr.w   = L0.r;

            harmonics.SHAg.xyz = L1g;
            harmonics.SHAg.w   = L0.g;

            harmonics.SHAb.xyz = L1b;
            harmonics.SHAb.w   = L0.b;
        } else {
            harmonics.SHAr = unity_SHAr;
            harmonics.SHAg = unity_SHAg;
            harmonics.SHAb = unity_SHAb;
        }
    #else
        harmonics.SHAr = unity_SHAr;
        harmonics.SHAg = unity_SHAg;
        harmonics.SHAb = unity_SHAb;
    #endif
}

/*  Get baked light prominent direction.
*   This seems to inlcude _WorldSpaceLightPos0 along with what is baked
*/
inline float3 get_baked_light_dir()
{
    // In some worlds, unitySHArgb are all zero, therefore the normalized vector is
    // also zero. Can't sample from SHAs with a zero vector, hence we add a small bias
    // to guarantee the vector is non-zero.
    const float3 BIAS = float3(0.01, 0.01, 0.01);
    return normalize(harmonics.SHAr.xyz + harmonics.SHAg.xyz + harmonics.SHAb.xyz + BIAS );
}

/*  Gets ambient lighting of scene only. Just a flat color
*  
*/
inline float4 get_baked_ambient_lighting()
{
    return float4(harmonics.SHAr.w, harmonics.SHAg.w, harmonics.SHAb.w, 1);
}

/*  Gets ambient lighting from spherical harmonics (SH). Includes some lighting
*   Info from directional lights.
*   More expensive that get_baked_ambient_lighting, but looks nicer
*  
*   In ForwardAdd passes, some point light info can be gathered from SHs.
*/
inline float4 get_SH_ambient_lighting(float3 worldNormal)
{
    #if defined(VRC_LIGHT_VOLUMES_INCLUDED)
        if(LightVolumesEnabled()) {
            return max(float4(LightVolumeEvaluate(worldNormal, 
                                get_baked_ambient_lighting().xyz, 
                                harmonics.SHAr.rgb,
                                harmonics.SHAg.rgb,
                                harmonics.SHAb.rgb), 1), 0);
        } else {
            return max(float4(ShadeSH9(half4(worldNormal, 1)), 1), 0);
        }
    #else
        return max(float4(ShadeSH9(half4(worldNormal, 1)), 1), 0);
    #endif
}

/*  Gets color encoded in spherical harmonics pointed to by dir
*   Note; This does not seem to inlcude _LightColor0.
*/
inline float4 get_SH_col(float3 world_dir)
{
    return get_SH_ambient_lighting(world_dir);
}




inline float3 luminance_clamp(float3 col, float _min, float _max)
{
    float lum = rgb_to_luminance(col.xyz);
    float clamped_lum = clamp(lum, _min, _max);

    col.rgb *= (clamped_lum / lum);

    return col;
}

inline float4 luminance_clamp(float4 col, float _min, float _max)
{
    return float4(luminance_clamp(col.rgb, _min, _max), col.w);
}

inline float calc_diffuse_range(in float _band, 
                                in float _blur, 
                                in float _diff_amt, 
                                in float _noise_amt,
                                in float2 _uv)
{
    // If no directional light is found, just assume the light is directly above us
    float light_dot = exp(-pow(_band*(1 - gLightData.dotNL), _blur));
    float diffuse = (_diff_amt * (1 - smoothstep(0, 1, light_dot)));
    diffuse = saturate(diffuse);
    float noisy_diffuse = diffuse * (saturate(random_1_01(_uv + _Time.x)));
    diffuse = lerp(diffuse, noisy_diffuse, _noise_amt);
    return diffuse;
}

inline float4 get_albedo(float2 uv)
{
    float4 albedo = tex2D(_MainTex, uv);                
    albedo.rgb = lerp(albedo.rgb, albedo.rgb * _MainTex_Tint.rgb, _MainTex_Tint.a);
    return albedo;
}

inline float4 get_albedo_oklab(float2 uv)
{
    float4 albedo = tex2D(_MainTex, uv);                
    albedo.rgb = lerp(albedo.rgb, albedo.rgb * _MainTex_Tint.rgb, _MainTex_Tint.a);

    // OKLab Hue, Saturation, Value
    {
        float3 oklab_color = linear_srgb_to_oklab(albedo.xyz);
        oklab_color = oklab_hue_shift(oklab_color, _Hue_Shift, _Value_Shift, _Saturation_Shift);
        albedo.xyz = lerp(albedo.xyz, saturate(oklab_to_linear_srgb(oklab_color)), tex2D(_HSV_Mask, uv));
    }

    return albedo;
}