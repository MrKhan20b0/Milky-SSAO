
#ifndef _MILKY_SSAO_UTIL_CGINC_
#define _MILKY_SSAO_UTIL_CGINC_

#if defined(USE_VRC_LIGHT_VOLUMES)
    #include "./Include/VRCLightVolumes/LightVolumes.cginc"
#endif

// Fast sin-free PCG32 integer hash (Jarzynski & Olano, JCGT 2020)
inline uint pcg_hash(uint v)
{
    uint state = v * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

// Bit-exact 2D->1D hash: band-free white noise on both continuous [0,1] UVs and integer grid IDs
inline float hash12(float2 p)
{
    // Adding 0.0 normalizes -0.0 to +0.0 so identical coordinates hash identically
    uint2 u = asuint(p + 0.0);
    uint h = pcg_hash(u.x ^ pcg_hash(u.y));
    return (float)(h >> 8u) * (1.0 / 16777216.0);
}

// Screen-space Interleaved Gradient Noise (Jorge Jimenez)
inline float interleaved_gradient_noise(float2 pixelPos)
{
    float3 magic = float3(0.06711056, 0.00583715, 52.9829189);
    return frac(magic.z * frac(dot(pixelPos, magic.xy)));
}

// Per-fragment temporally animated SSAO noise: hashes each fragment's own screen position
// independently with time so neighboring pixels never share a coherent rotating/shifting pattern.
inline float ssao_noise_animated(float2 pixelPos, float timeVal, out float outBiasSeed)
{
    uint3 u = uint3((uint)pixelPos.x, (uint)pixelPos.y, asuint(timeVal + 0.0));
    uint h = pcg_hash(u.x ^ pcg_hash(u.y ^ pcg_hash(u.z)));
    outBiasSeed = (float)(h & 16383u) * (1.0 / 16384.0);
    return (float)(h >> 14u) * (1.0 / 262144.0);
}

inline float rand_1_05(in float2 uv)
{
    return hash12(uv);
}

inline float random_1_01(float2 uv)
{
    return hash12(uv);
}

inline float random_2_01(float2 uv)
{
    return hash12(uv);
}

// Fast sin-free 2D->3D RGB hash (3 independent 10-bit channels from one PCG mix)
inline half3 random_2_rgb(float2 p)
{
    uint2 u = asuint(p + 0.0);
    uint h = pcg_hash(u.x ^ pcg_hash(u.y));
    uint3 c = uint3(h, h >> 10u, h >> 20u) & 1023u;
    return (half3)((float3)c * (1.0 / 1024.0));
}

// https://stackoverflow.com/questions/596216/formula-to-determine-perceived-brightness-of-rgb-color
inline half rgb_to_luminance(half3 col)
{
    return dot(col, half3(0.299h, 0.587h, 0.114h));
}

inline float2 rotateUV(float2 uv, float angle)
{
    float s, c;
    sincos(angle, s, c);

    return float2(
        uv.x * c - uv.y * s,
        uv.x * s + uv.y * c
    );
}

// ref: https://github.com/lukis101/VRCUnityStuffs/blob/master/Shaders/DJL/Overlays/WorldPosOblique.shader
// ref: An Efficient Depth Linearization Method For Oblique View Frustums by Alexander V. Popov
//      https://jcgt.org/published/0005/04/03/paper.pdf
    #define PM UNITY_MATRIX_P
    inline float4 CalculateFrustumCorrection()
    {
        float invP34 = rcp(PM._34);
        float x1 = -PM._31 * rcp(PM._11) * invP34;
        float x2 = -PM._32 * rcp(PM._22) * invP34;
        return float4(x1, x2, 0.0, PM._33 * invP34 + x1 * PM._13 + x2 * PM._23);
    }
    inline float4 ProjectToScreenAndFrustum(float4 clipPos, float4 frustumCorr)
    {
        float4 sp = ComputeScreenPos(clipPos);
        return float4(sp.xy, sp.w, dot(clipPos, frustumCorr));
    }
    inline float CorrectedLinearEyeDepth(float z, float B)
    {
        return rcp(z * rcp(PM._34) + B);
    }
    #undef PM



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




inline half3 luminance_clamp(half3 col, half _min, half _max)
{
    half lum = rgb_to_luminance(col);
    half clamped_lum = clamp(lum, _min, _max);

    return lum > 1e-4h ? col * (clamped_lum / lum) : (half3)clamped_lum;
}

inline half4 luminance_clamp(half4 col, half _min, half _max)
{
    return half4(luminance_clamp(col.rgb, _min, _max), col.w);
}

inline half3 get_baked_light_dir_from_sh(half3 shAr, half3 shAg, half3 shAb)
{
    const half3 BIAS = half3(0.01h, 0.01h, 0.01h);
    return normalize(shAr + shAg + shAb + BIAS);
}

inline void compute_unity_sh_light(half3 lightColor0, half minLum, half maxLum, out half3 outLightDir, out half3 outLightCol)
{
    half3 bakedDir = get_baked_light_dir_from_sh(unity_SHAr.xyz, unity_SHAg.xyz, unity_SHAb.xyz);
    half3 shCol = max(ShadeSH9(half4(bakedDir, 1.0h)), 0.0h);
    outLightCol = luminance_clamp(lightColor0 + shCol, minLum, maxLum);
    outLightDir = normalize(bakedDir + (half3)_WorldSpaceLightPos0.xyz);
}

inline float4 calc_diffuse_bands(in float4 _bands,
                                 in float4 _blurs,
                                 in float4 _diff_amts,
                                 in float4 _noise_amts,
                                 in float2 _uv)
{
    float oneMinusNL = max(1.0 - (float)gLightData.dotNL, 0.0);
    float4 x = max(_bands * oneMinusNL, 1e-6);
    float4 light_dot = exp(-pow(x, _blurs));
    // light_dot is strictly in (0, 1], so inline smoothstep(0, 1, light_dot)
    float4 smooth_dot = light_dot * light_dot * (3.0 - 2.0 * light_dot);
    float4 diffuse = saturate(_diff_amts * (1.0 - smooth_dot));

    UNITY_BRANCH
    if (any(_noise_amts > 0.0))
    {
        float n = hash12(_uv + _Time.x);
        diffuse *= lerp(1.0, n, _noise_amts);
    }
    return diffuse;
}

inline half4 get_albedo(float2 uv)
{
    half4 albedo = tex2D(_MainTex, uv);
    albedo.rgb *= lerp(1.0h, (half3)_MainTex_Tint.rgb, (half)_MainTex_Tint.a);
    return albedo;
}

inline half4 get_albedo_oklab(float2 uv)
{
    half4 albedo = get_albedo(uv);

    // OKLab Hue, Saturation, Value
    #ifndef _MILKY_NO_HSV_MASK
        half mask = tex2D(_HSV_Mask, uv).r;
        UNITY_BRANCH
        if (mask > 0.001h)
        {
            float3 oklab_color = linear_srgb_to_oklab((float3)albedo.rgb);
            oklab_color = oklab_hue_shift(oklab_color, _Hue_Shift, _Value_Shift, _Saturation_Shift);
            albedo.rgb = lerp(albedo.rgb, (half3)saturate(oklab_to_linear_srgb(oklab_color)), mask);
        }
    #else
        float3 oklab_color = linear_srgb_to_oklab((float3)albedo.rgb);
        oklab_color = oklab_hue_shift(oklab_color, _Hue_Shift, _Value_Shift, _Saturation_Shift);
        albedo.rgb = (half3)saturate(oklab_to_linear_srgb(oklab_color));
    #endif

    return albedo;
}

#endif