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

inline float calc_diffuse_range(in float _band, 
                                in float _blur, 
                                in float _diff_amt, 
                                in float _noise_amt,
                                in float2 _uv)
{
    // If no directional light is found, just assume the light is directly above us
    float light_dot = exp(-pow(_band*saturate(1 - gLightData.dotNL), _blur));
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