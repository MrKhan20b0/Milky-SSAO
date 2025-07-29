// Upgrade NOTE: replaced '_LightMatrix0' with 'unity_WorldToLight'

            #pragma vertex vert
            #pragma fragment frag


            #pragma multi_compile_fwdbase
            #pragma multi_compile_fwdbase_fullshadows



            #pragma multi_compile_fwdadd
            #pragma multi_compile_fullshadows


            #define KERNEL_SIZE (64)
            #define PI (3.14159265359)
            #define MIN_DIR_LIGHT_AMT (0.05)
            #define MAX_DIR_LIGHT_AMT (1.10)
            #define WORLD_UP (float3(0,1,0))
            #define CAM_FORWARD (UNITY_MATRIX_V[2].xyz)

            #pragma shader_feature_local USE_AO
            #pragma shader_feature_local USE_SSAO 
            #pragma shader_feature_local USE_BAKED_AO 
            #pragma shader_feature_local USE_DIFFUSE_SHADING
            #pragma shader_feature_local USE_PBR_SPECULAR
            #pragma shader_feature_local USE_MATCAP
            #pragma shader_feature_local USE_MATCAP_1
            #pragma shader_feature_local INVERT_ROUGHNESS
            #pragma shader_feature_local USE_EMISION
            #pragma shader_feature_local USE_ANISO
            #pragma shader_feature_local DIFFUSE_AFFECTED_BY_SHADOW
            #pragma shader_feature_local USE_GEOMETRIC_ROUGHNESS
            #pragma shader_feature_local USE_GLITTER
            #pragma shader_feature_local _GLITTER_SHAPE_CIRCLE _GLITTER_SHAPE_SQUARE
            #pragma shader_feature_local OKLAB_HSV_SHIFT
            #pragma shader_feature_local USE_RIM_LIGHT
            #pragma shader_feature_local USE_FILM_GRAIN
            
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"
            #include "UnityLightingCommon.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float4 normal : NORMAL;
                float2 uv : TEXCOORD0;
                float4 tangent : TANGENT;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;

                float4 viewSpacePos : TEXCOORD1; // position in model-view space

                half3 tspace0 : TEXCOORD2; // tangent.x, bitangent.x, normal.x
                half3 tspace1 : TEXCOORD3; // tangent.y, bitangent.y, normal.y
                half3 tspace2 : TEXCOORD4; // tangent.z, bitangent.z, normal.z

                half3 wNormal_no_bump : TEXCOORD5;
                float frustumFactor : TEXCOORD6;
                float4 worldSpacePos : TEXCOORD7;
                half3 worldSpaceTangent : TEXCOORD8;

                float2 ScreenPos : TEXCOORD9;
                LIGHTING_COORDS(9,10)
                UNITY_VERTEX_OUTPUT_STEREO
            };

            // TODO: 1. So, we could use the guards to know where the uniforms are, 
            //       2. or we could do a regex to find where Shader uniforms are located. "(\S+)\s+(\S+)\s*;"
            //          To find material properties in property section "\s*((\[.*\])*)(\s*\S*)\s*\("

            // <UNIFORMS>
            sampler2D _MainTex;
            float4 _MainTex_Tint;
            sampler2D _BumpMap;
            sampler2D _HSV_Mask;
            float _Hue_Shift;
            float _Value_Shift;
            float _Saturation_Shift;

            float _SH_Baked_Mix;
            //float _TransparencyHarshness;


#if defined(USE_AO) && (defined(USE_BAKED_AO) || defined(USE_SSAO))
            float4 _AO_Color;
            float _SSAO_Intensity;
#endif

#if defined(USE_AO) && defined(USE_BAKED_AO)
            sampler2D _Baked_AO_Map;
            float _Baked_AO_Intensity;
#endif

#if defined(USE_AO) && defined(USE_SSAO)
            float _KernelRadius;

            float _Bias;

            float _Noise_Bias;
            float _Noise_Amount;
            float _Normal_Map_Depth_Str;
            float _Glow;
            float _SSAO_Drive;
            int _Kernel_Samples;
            UNITY_DECLARE_DEPTH_TEXTURE(_CameraDepthTexture);
#endif


#ifdef USE_DIFFUSE_SHADING
            float _Noise_Grain_Opacity;
            float _Noise_Grain_Density;
            float _Noise_Grain_Anim;
            
            float4 _Diffuse_Tint_0;
            float  _Diffuse_Band_0;
            float  _Diffuse_Blur_0;
            float  _Diffuse_Noise_Amt_0;

            float4 _Diffuse_Tint_1;
            float  _Diffuse_Band_1;
            float  _Diffuse_Blur_1;
            float  _Diffuse_Noise_Amt_1;

            float4 _Diffuse_Tint_2;
            float  _Diffuse_Band_2;
            float  _Diffuse_Blur_2;
            float  _Diffuse_Noise_Amt_2;

            float _Diffuse_Border;
            float4 _Diffuse_Boarder_Tint;
            float _Diffuse_Border_Blur;
#else
            float4 _Flat_Diffuse_Tint;
#endif


#ifdef USE_PBR_SPECULAR
            float _Metallic;
            sampler2D _MetallicMap;
            float _Roughness;
            float _Specular_Str;
            sampler2D _RoughnessMap;
            float4 _Specular_Tint;
#endif


#ifdef USE_MATCAP
            sampler2D _MatCapMap;
            sampler2D _MatCapMask;
            float4    _MatCap_Tint;
            float _MatCap_Add;
            float _MatCap_Replace;
            float _MatCap_Multiply;
#endif
#if defined(USE_MATCAP_1)
            sampler2D _MatCapMap_1;
            sampler2D _MatCapMask_1;
            float4    _MatCap_Tint_1;
            float _MatCap_Add_1;
            float _MatCap_Replace_1;
            float _MatCap_Multiply_1;
#endif


#ifdef USE_EMISION
            sampler2D _EmissionMap;
            sampler2D _EmissionMask;
            float4    _Emmission_Tint;
#endif


#ifdef USE_ANISO
            float _Anisio_Band_0;
            float _Anisio_Range_0;
            float _Anisio_Rotation_0;

            float _Anisio_Band_1;
            float _Anisio_Range_1;
            float4 _Anisio_Tint_0;
            float4 _Anisio_Tint_1;
            float _Anisio_Amt;
#endif


#ifdef USE_GLITTER
            float _Glitter_Density;
            float2 _Glitter_Aspect;
            float2 _Glitter_Offset;
            float _Glitter_Rotation;
            float _Glitter_Rotation_Jitter;
            float _Glitter_Brightness;
            float _Glitter_Size_Jitter;
            float _Glitter_Anim_Speed;
            float _Glitter_Glow_Size;
            float _Glitter_Glow_Amt;
            float4 _Glitter_Tint;
            float4 _Glitter_Glow_Tint;
            float _Glitter_view_angle_influence;
            float _Glitter_Dir_Light_Influence;
            float _Glitter_Specular_Power;
            float _Glitter_Glow_Anim;
            sampler2D _Glitter_Mask;
#endif

#ifdef USE_RIM_LIGHT
            float4 _Rim_Light_Tint;
            float4 _Rim_Light_Shadow_Tint; 
            float _Rim_Light_Band; 
            float _Rim_Light_Blur;
            float _Rim_Light_Shadow_Blur;
            int _Rim_Light_Mode;
            float _Rim_Light_Intensity;
#endif

            float _Min_Luminance;
            float _Max_Luminance;
            float _Ambient_Factor;

            #include "oklab.cginc"
            #include "Milky_SSAO_Globals.cginc"
            #include "Milky_SSAO_Util.cginc"
            #include "Milky_SSAO_PBR.cginc"
            #include "Kajiya_Kay.cginc"
            

            // </UNIFORMS>
            v2f vert (appdata v)
            {
                v2f o;
                UNITY_INITIALIZE_OUTPUT(v2f, o);
				UNITY_SETUP_INSTANCE_ID(v);

                o.pos = UnityObjectToClipPos(v.vertex);
                o.ScreenPos = ComputeScreenPos(o.pos);
                o.worldSpacePos = mul(UNITY_MATRIX_M, v.vertex);
                o.viewSpacePos = float4(UnityObjectToViewPos(v.vertex), 1);
                // o.viewSpaceNormal = mul(UNITY_MATRIX_MV, v.normal);
                o.wNormal_no_bump = mul(UNITY_MATRIX_M, v.normal);
                o.uv = v.uv;

                o.frustumFactor = dot(o.pos, CalculateFrustumCorrection());
               


                // Setup normal map
                half3 wNormal = UnityObjectToWorldNormal(v.normal);
                o.wNormal_no_bump = wNormal;
                half3 wTangent = UnityObjectToWorldDir(v.tangent.xyz);
                o.worldSpaceTangent = wTangent;
                // compute bitangent from cross product of normal and tangent
                half tangentSign = v.tangent.w * unity_WorldTransformParams.w;
                half3 wBitangent = cross(wNormal, wTangent) * tangentSign;
                // output the tangent space matrix
                o.tspace0 = half3(wTangent.x, wBitangent.x, wNormal.x);
                o.tspace1 = half3(wTangent.y, wBitangent.y, wNormal.y);
                o.tspace2 = half3(wTangent.z, wBitangent.z, wNormal.z);

                gLightData.L = normalize(unity_SHAr.xyz + unity_SHAg.xyz + unity_SHAb.xyz + _WorldSpaceLightPos0.xyz); // get baked light direction
               
                TRANSFER_VERTEX_TO_FRAGMENT(o);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o); 

                return o;
            }



            fixed4 frag (v2f i) : SV_Target
            {


                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);

                
                {   // Collect lighting info to be used globally 
                    // Many functions will use these values, done here globally to save computation and time copying variables to function calls

                                    // sample the normal map, and decode from the Unity encoding
                    float3 tnormal = UnpackNormal(tex2D(_BumpMap, i.uv));
                    // transform normal from tangent to world space
                    float3 worldNormal;
                    worldNormal.x = dot(i.tspace0, tnormal);
                    worldNormal.y = dot(i.tspace1, tnormal);
                    worldNormal.z = dot(i.tspace2, tnormal);
                    worldNormal = normalize(worldNormal);


                    #if defined(FORWARD_BASE)
                    {
                        {
                            float3 baked_light_dir = get_baked_light_dir();

                            gLightData.L_col = _LightColor0 + get_SH_col(baked_light_dir);

                            // We clamp here since some specular calculations will be brighter without it
                            gLightData.L_col.rgb = luminance_clamp(gLightData.L_col.rgb, _Min_Luminance, _Max_Luminance);
                            
                            // Note that if a directional light is enabled, the baked_light_dir should be _WorldSpaceLightPos0
                            gLightData.L = normalize(baked_light_dir + _WorldSpaceLightPos0.xyz);
                        }
                        
                        // Todo: Should we luminance clamp ambient lighting? Sometimes this can be greater than 1 in some worlds
                        gLightData.ambient_col =  get_SH_ambient_lighting(worldNormal) * _Ambient_Factor;
                        gLightData.L_distance = 1;
                    }
                    #endif

                    #if defined(FORWARD_ADD)
                    {
                        gLightData.L_col.rgb = luminance_clamp(_LightColor0.rgb, _Min_Luminance, _Max_Luminance);
                        float3 frag_to_light = _WorldSpaceLightPos0.xyz - i.worldSpacePos;
                        gLightData.L_distance = length(frag_to_light);
                        gLightData.L = normalize(frag_to_light);
                        gLightData.ambient_col = 0;
                    }
                    #endif


                    gLightData.V = normalize(_WorldSpaceCameraPos.xyz - i.worldSpacePos.xyz);

                    gLightData.H = normalize(gLightData.L + gLightData.V);

                    gLightData.N = worldNormal;

                    gLightData.dotNV = dot(gLightData.N, gLightData.V);
                    gLightData.dotNL = dot(gLightData.N, gLightData.L);
                    gLightData.dotHV = dot(gLightData.H, gLightData.V);
                    gLightData.dotNH = dot(gLightData.N, gLightData.H);

                    #   define POINT_LIGHT_ATTENUATION(destName, worldPos) \
                            unityShadowCoord3 lightCoord = mul(unity_WorldToLight, unityShadowCoord4(worldPos, 1)).xyz; \
                            fixed destName = tex2D(_LightTexture0, dot(lightCoord, lightCoord).rr).r;

                    #if defined(FORWARD_ADD)
                    {
                        POINT_LIGHT_ATTENUATION(att, i.worldSpacePos.xyz);
                        gLightData.L_unity_att = att;
                        //return gLightData.L_unity_att;
                    }
                    #endif

                    #if defined(FORWARD_BASE)
                    {
                        gLightData.L_unity_att = LIGHT_ATTENUATION(i);
                    }
                    #endif

                }

                float occlusion = 0;
#if  defined(USE_SSAO) && defined(USE_AO)
                {
                    #include "./kernels/Milky_SSAO_Kernel.cginc"

                    // Fake AO with normal maps, use map to offset depth
                    float normalHeightOffset = smoothstep(1, 0, dot(i.wNormal_no_bump, gLightData.N)) * _Normal_Map_Depth_Str / 50;
               
                    //Create View Space TBN mat to transform kernel sample vectors to view space tangent space
                    //float3x3 TBN; 
                    half3 vtspace0 ;
                    half3 vtspace1 ;
                    half3 vtspace2 ;
                    {
                        // NOTE: We use i.viewSpaceNormal, but this does not use the normal map!
                        float3 viewSpaceNormal = normalize(mul(UNITY_MATRIX_V, gLightData.N));

                        // Random bitangent 
                        float3 randVec = normalize(float3(0.1 * random_1_01(i.uv), 0.1 * random_1_01(i.uv + _Time.x), 0));
                        //float3 randVec = normalize(float3(1, 1, 0));

                        //float3 tangent = normalize(randVec - viewSpaceNormal * dot(randVec, viewSpaceNormal));
                        float3 tangent = mul(UNITY_MATRIX_V, i.worldSpaceTangent);
                        float3 bitangent = cross(viewSpaceNormal, tangent);

                        tangent = normalize(tangent + bitangent * random_1_01(i.uv) * _Noise_Amount + viewSpaceNormal * random_1_01(i.uv) * _Noise_Amount);
                        //TBN = float3x3(tangent, bitangent, viewSpaceNormal.xyz);

                        vtspace0 = half3(tangent.x, bitangent.x, viewSpaceNormal.x);
                        vtspace1 = half3(tangent.y, bitangent.y, viewSpaceNormal.y);
                        vtspace2 = half3(tangent.z, bitangent.z, viewSpaceNormal.z);
                    }

                    for (int j = 0; j <  _Kernel_Samples; j++)
                    {
                        float3 ks = (kernel[j] * _KernelRadius);
                        ks.x = dot(vtspace0, ks);
                        ks.y = dot(vtspace1, ks);
                        ks.z = dot(vtspace2, ks);

                        // NOTE: We get a painterly effect if we don't transform kernel vectors to TBN space
                        //float4 sample_vs_pos = i.viewSpacePos + float4(kernel[j] * _KernelRadius, 0);  
                        //float4 sample_vs_pos = i.viewSpacePos + float4(mul(TBN,(kernel[j] * _KernelRadius)), 0); 
                        float4 sample_vs_pos = i.viewSpacePos + float4(ks, 0); 


                        float4 proj_sample = mul(UNITY_MATRIX_P, sample_vs_pos);
                        float4 sample_screen_pos = ComputeScreenPos(proj_sample);
                        float2 proj_screenUV = sample_screen_pos.xy / sample_screen_pos.w;

                        float frustumFactor = i.frustumFactor;
                        frustumFactor = frustumFactor / sample_screen_pos.w;

                        float sampled_depth = CorrectedLinearEyeDepth(SAMPLE_DEPTH_TEXTURE(_CameraDepthTexture , proj_screenUV), frustumFactor);
                        float actual_depth =  -sample_vs_pos.z  + normalHeightOffset;

                        

                        // For VRC: mirrors work for local user, but for remote users the depth texture is not populated for some reason.
                        //          If that is the case entire model will look like it is occluded.
                        if (sampled_depth > 0.0)
                        {
                            float rangeCheck = smoothstep(0.0, 1.0, (_KernelRadius / abs(actual_depth - sampled_depth)));
                            rangeCheck = saturate(rangeCheck + _Glow);
                            float bias = _Bias + (_Noise_Amount * (rand_1_05(proj_screenUV + (_Time.x / 1000)) / _Noise_Bias));
                            occlusion += (actual_depth > sampled_depth + bias  ? 1.0 : 0.0) * rangeCheck;
                
                        }
                        
                    }

                    occlusion = (occlusion / (_Kernel_Samples));
                    occlusion = smoothstep(0, 1, occlusion);
                    occlusion = lerp(occlusion, ((occlusion-0.5) / (1+abs(occlusion-0.5)*10)) * 6 + 0.5, _SSAO_Drive);

                    
                }
#endif

#if defined(USE_BAKED_AO) && defined(USE_AO)
                {
                    occlusion = max(occlusion, (1-tex2D(_Baked_AO_Map, i.uv)) * _Baked_AO_Intensity);
                }
#endif
                
#ifdef OKLAB_HSV_SHIFT
                float4 albedo = get_albedo_oklab(i.uv);
#else
                float4 albedo = get_albedo(i.uv);
#endif
                // return gLightData.L_col * gLightData.L_unity_att;
                // return albedo;

#if defined(FORWARD_BASE) && (defined(USE_MATCAP) || defined(USE_MATCAP_1))
                {   // Mat cap

                    // create prjected basis vectors given the view direction s.t. viewProjUp is orthogonal to viewDir.
                    // Want basis vectors to represent the camera as if it was looking directly at the fragment.
                    float3 viewProjUp    = normalize(WORLD_UP - gLightData.V * dot(gLightData.V, WORLD_UP));
                    float3 viewProjRight = normalize(cross(gLightData.V, viewProjUp));

                    // Map normal relations to projected view to uv range. [-1,1] -> [0, 1]
                    float2 capUV = float2(dot(gLightData.N, viewProjRight), dot(gLightData.N, viewProjUp)) * 0.5 + float2(0.5, 0.5);

                    #ifdef USE_MATCAP
                    {   // Matcap 0
                        float4 mat_col = tex2D(_MatCapMap, capUV);
                        mat_col = lerp(mat_col, mat_col * _MatCap_Tint, _MatCap_Tint.a);

                        float mask = tex2D(_MatCapMask, i.uv);
                        // Replace
                        albedo.rgb = lerp(albedo.rgb, mat_col.rgb, _MatCap_Replace * mask);

                        // multiply
                        albedo.rgb = lerp(albedo.rgb, albedo.rgb*mat_col.rgb, _MatCap_Multiply * mask);

                        // Add
                        albedo.rgb += mask * mat_col.rgb * _MatCap_Add;
                    }
                    #endif

                    #ifdef USE_MATCAP_1
                    {   // Matcap 1
                        float4 mat_col = tex2D(_MatCapMap_1, capUV);
                        mat_col = lerp(mat_col, mat_col * _MatCap_Tint_1, _MatCap_Tint_1.a);

                        float mask = tex2D(_MatCapMask_1, i.uv);
                        // Replace
                        albedo.rgb = lerp(albedo.rgb, mat_col.rgb, _MatCap_Replace_1 * mask);

                        // multiply
                        albedo.rgb = lerp(albedo.rgb, albedo.rgb*mat_col.rgb, _MatCap_Multiply_1 * mask);

                        // Add
                        albedo.rgb += mask * mat_col.rgb * _MatCap_Add_1;
                    }
                    #endif
                }
#endif

                
                float4 specular = 0;
#ifdef USE_PBR_SPECULAR
                {

                    float sampled_roughness = 0;

                    #ifdef USE_GEOMETRIC_ROUGHNESS
                    {   // GEOM roughness
                    
                        float3 nddx = ddx( gLightData.N );
                        float3 nddy = ddy( gLightData.N );
                        sampled_roughness = saturate(1 - pow( saturate( max( dot( nddx, nddx ), dot( nddy,nddy ) ) ), 0.333 ));

                    }
                    #else
                    {
                        sampled_roughness = tex2D(_RoughnessMap, i.uv);
                    }
                    #endif
                    
                    
                    #ifdef INVERT_ROUGHNESS
                    float roughness = _Roughness * sampled_roughness;
                    #else
                    float roughness = _Roughness * (1 - sampled_roughness);
                    #endif

                    float3 kD = 0; // kD is modified by PBR_Specular
                    specular = float4(PBR_Specular(
                                                    albedo, 
                                                    _Metallic * tex2D(_MetallicMap, i.uv), 
                                                    roughness * 2, 
                                                    (1 - _Specular_Str) * gLightData.L_distance,
                                                    1,
                                                    kD),
                                        1);

                    specular *= _Specular_Tint * _Specular_Tint.a;
                    albedo.rgb *= kD;

                    // #if defined(FORWARD_ADD)
                    //     return specular;
                    // #endif
                }
#endif

                // Multi-layer math shading
                float4 diffuse_col = 0;
                float diffuse = 0;


#if defined(FORWARD_BASE) || defined(FORWARD_ADD)
    #ifdef USE_DIFFUSE_SHADING
                    {
                        diffuse_col = _Diffuse_Tint_0;
                        // Secondary diffuse bands are ratios of the primary band
                        float dif_band_1 = _Diffuse_Band_1 * _Diffuse_Band_0;
                        float dif_band_2 = _Diffuse_Band_2 * _Diffuse_Band_0;
                        
                        diffuse =              calc_diffuse_range(_Diffuse_Band_0, _Diffuse_Blur_0,  _Diffuse_Tint_0.a, _Diffuse_Noise_Amt_0,  i.uv);
                        float diffuse_1 =      calc_diffuse_range(dif_band_1, _Diffuse_Blur_1,  _Diffuse_Tint_1.a, _Diffuse_Noise_Amt_1, i.uv);
                        float diffuse_2 =      calc_diffuse_range(dif_band_2, _Diffuse_Blur_2,  _Diffuse_Tint_2.a, _Diffuse_Noise_Amt_2, i.uv);
                        float diffuse_border = calc_diffuse_range(_Diffuse_Band_0 - (_Diffuse_Band_0 *_Diffuse_Border), _Diffuse_Border_Blur, _Diffuse_Tint_0.a, _Diffuse_Noise_Amt_0, i.uv);


                        // Determine color of diffuse portion based on secondary band alphas.
                        // Secondary colors should replace layers before/ontop of it.
                        _Diffuse_Tint_1 = lerp(diffuse_col, _Diffuse_Tint_1, _Diffuse_Tint_1.a);
                        diffuse_col = lerp(_Diffuse_Tint_1, diffuse_col, diffuse - diffuse_1);

                        _Diffuse_Tint_2 = lerp(diffuse_col, _Diffuse_Tint_2, _Diffuse_Tint_2.a);
                        diffuse_col = lerp(_Diffuse_Tint_2, diffuse_col,  max(diffuse, diffuse_1) - diffuse_2);

                        _Diffuse_Boarder_Tint = lerp(diffuse_col, _Diffuse_Boarder_Tint, _Diffuse_Boarder_Tint.a);
                        diffuse_col = lerp(diffuse_col, _Diffuse_Boarder_Tint, diffuse - diffuse_border);

                        #ifdef DIFFUSE_AFFECTED_BY_SHADOW
                            float4 light_col_att = gLightData.L_col * gLightData.L_unity_att;
                        #else
                            float4 light_col_att = gLightData.L_col;
                        #endif 
                        diffuse_col = lerp(light_col_att,  light_col_att * diffuse_col, diffuse);
                        
    #ifdef USE_FILM_GRAIN
                        {
                            float2 id = floor(ComputeScreenPos(i.pos)/_ScreenParams.xy * _Noise_Grain_Density);
                            float4 rgb = random_2_rgb(id + (_Time.x * _Noise_Grain_Anim));

                            diffuse_col.rgb = lerp(diffuse_col.rgb, (diffuse_col.rgb* rgb.rgb), _Noise_Grain_Opacity * diffuse);
                        }
    #endif
                    }
    #else           
                    {   // diffuse shading is disabled, just assume entire mesh is lit
                        
                        diffuse_col.xyz = gLightData.L_col.xyz * _Flat_Diffuse_Tint.xyz * _Flat_Diffuse_Tint.w;
                    }
    #endif
#endif
                

                float4 emmision = 0;
#if defined(USE_EMISION) && defined(FORWARD_BASE)
                {
                    emmision = tex2D(_EmissionMap, i.uv) *  _Emmission_Tint * tex2D(_EmissionMask, i.uv) * _Emmission_Tint.a;
                }
#endif


#ifdef USE_ANISO
                {   // Annisio Tropic
                    const float ANSIO_BAND_EXP = 1024;
                    float3 wT = lerp(i.worldSpaceTangent, cross(i.worldSpaceTangent, gLightData.N), _Anisio_Rotation_0);
                    float3 t1 = shift_tangent(wT, _Anisio_Band_0);
                    float3 t2 = shift_tangent(wT,  _Anisio_Band_1);

                    float3 spec = AnisioSpecular(t1, ANSIO_BAND_EXP * _Anisio_Range_0) * _Anisio_Tint_0 * _Anisio_Tint_0.a * gLightData.L_col;
                    float3 spec1 = AnisioSpecular(t2, ANSIO_BAND_EXP * _Anisio_Range_1) * _Anisio_Tint_1 * _Anisio_Tint_1.a * gLightData.L_col;

                    specular += float4(spec + spec1, 0) * _Anisio_Amt; 
                    
                }
#endif

                // {   // OLD Style. Creates a marble like effect.
                //     fixed4 base_color = lerp(_MainTex_Tint, _AO_Color, occlusion + diffuse);
                //     return (base_color);

                // }

                

                float4 out_c = albedo;
                       out_c.rgb += specular.rgb;
                    #ifdef FORWARD_BASE
                       out_c.rgb = out_c.rgb * luminance_clamp(diffuse_col.rgb + gLightData.ambient_col.rgb, _Min_Luminance, _Max_Luminance);
                    #endif

                    #ifdef FORWARD_ADD
                        out_c.rgb = out_c.rgb * diffuse_col.rgb * gLightData.L_unity_att;
                    #endif 
                    
                    
#if defined(USE_AO) && (defined(USE_BAKED_AO) || defined(USE_SSAO)) && (defined(FORWARD_BASE) || defined(FORWARD_ADD))
                       out_c.rgb = lerp(out_c.rgb, out_c.rgb * (occlusion * _AO_Color.rgb), _SSAO_Intensity *_AO_Color.a * occlusion);
#endif

                       out_c.rgb += emmision.rgb;


#if defined(USE_GLITTER) && defined(FORWARD_BASE)
                {   // fabric glitter


                    // Grid UV
                    const float2 g_uv = (i.uv) * _Glitter_Density;
                    
                    // Id number for each UV grid made
                    const float2 id = floor(g_uv);

                    // Generate a random number from id. 
                    const float random_id = random_2_01(id);

                    const float2 offset = _Glitter_Offset * (random_id - 0.5);

                    const float mask = tex2D(_Glitter_Mask, i.uv );
                   
                    
                    // {   // with respect to the UV Square this fragment is in, calculate its xy coord with respect to the center of the grid.
                    //     float2 grid = frac(g_uv) - 0.5;
                    //     out_c.r += grid.x > 0.48 || grid.y > 0.48 ? 1 : 0; 
                    // }

                    // with respect to the UV Square this fragment is in, calculate its xy coord with respect to the center of the grid.
                    // Think of it as center based UV.
                    // Account for user specified offset
                    float2 c_uv = frac(g_uv) - 0.5 + offset;

                    // Rotate center uv coords randomly to break up patterns
                    c_uv = rotateUV(c_uv, _Glitter_Rotation + ((random_id - 0.5) * _Glitter_Rotation_Jitter));

                    // Animated sparkle, make each glitter have an animated glitter. Important to use sin(), when _gitter_anim_speed is 0, we want brightness to be 1.
                    float brightness = sin(sin(sin(dot(_Time.xy * _Glitter_Anim_Speed * (random_id + 0.1), random_id)) + 2));

                    // Calculate the fragments length from the center of the grid.
                    #ifdef _GLITTER_SHAPE_CIRCLE
                        float frag_len_center = length(c_uv * _Glitter_Aspect) + _Glitter_Size_Jitter * ( 20 * random_id);
                    #endif
                    #ifdef _GLITTER_SHAPE_SQUARE
                    float frag_len_center = (max(abs(c_uv.x), abs(c_uv.y)) * _Glitter_Aspect) + _Glitter_Size_Jitter * ( 20 * random_id);
                    #endif
                    
                    // Create glitter "particle" within grid. 
                    float glitter = smoothstep(0.3, 0.20, frag_len_center);

                    // Create the glowing portion of the particle
                    float glitter_glow =  _Glitter_Glow_Amt * smoothstep(0.3, 0.0, frag_len_center  * (_Glitter_Glow_Size / max(1-_Glitter_Glow_Anim, brightness))) - glitter;

                    float3 glitter_col = (glitter * _Glitter_Tint.rbg * _Glitter_Tint.a) + (glitter_glow * _Glitter_Glow_Tint.rbg * _Glitter_Glow_Tint.a);

                    // Calculate simple specular light. Can be made to ignore/use directional light, or view direction.
                    float specBase = brightness;
                    specBase = lerp(specBase, specBase * saturate(dot(reflect(-gLightData.V, gLightData.N), gLightData.L)), _Glitter_Dir_Light_Influence);
                    specBase = lerp(specBase, specBase * dot(CAM_FORWARD, gLightData.V), _Glitter_view_angle_influence) ;
                    out_c.rgb += mask * saturate(gLightData.L_col * _Glitter_Brightness * glitter_col * pow(specBase, _Glitter_Specular_Power + 0.001));                    
                }
#endif

#if defined(USE_RIM_LIGHT) && defined(FORWARD_BASE)
                {   // Rim lighting

                    float3 rim_color = lerp(_Rim_Light_Shadow_Tint *  _Rim_Light_Shadow_Tint.a,  _Rim_Light_Tint * _Rim_Light_Tint.a, smoothstep(_Rim_Light_Shadow_Blur, 1, gLightData.L_unity_att));
                           //rim_color = saturate(rim_color);
                    float  rim_amt   = exp(-pow(_Rim_Light_Band*saturate(gLightData.dotNV), _Rim_Light_Blur));
                    

                    // We want these branches to actually be dynamic. the cost of the lerp and the multiplications should be avoided.
                    // We wont diverge in a wavefront since _Rim_Light_Mode is same for every instance.
                    // Dynamic branches with D3D11+ have neglibale performance hits if the branch is take by all instances.
                    // 
                    // Using a trenary operation would evaluate both conditional values, then use a conditional move which is what I
                    // want to avoid.
                    {
                        // Multiply
                        UNITY_BRANCH // Don't let compiler flatten this
                        if (_Rim_Light_Mode == 0) {
                            out_c.xyz = lerp(out_c.xyz, out_c.xyz * rim_color * _Rim_Light_Intensity, rim_amt);
                        }
                        // Add
                        UNITY_BRANCH
                        if (_Rim_Light_Mode == 1) {
                            out_c.xyz += (rim_color * rim_amt * _Rim_Light_Intensity);
                        }

                        // Replace
                        UNITY_BRANCH
                        if (_Rim_Light_Mode == 2) {
                            out_c.xyz = lerp(out_c.xyz, rim_color * _Rim_Light_Intensity, rim_amt);
                        }
                    }

                    
                    // {
                    //     out_c.xyz = _Rim_Light_Mode == 0 ? 
                    //                 lerp(out_c.xyz, out_c.xyz * rim_color * _Rim_Light_Intensity, rim_amt) : // Multiply
                    //                 out_c.xyz + (rim_color * rim_amt * _Rim_Light_Intensity);                // Add
                    // }
                }
#endif
                //out_c.a -= _TransparencyHarshness * (1 - out_c.a);

                // Weird blending occurs when transparent objects have alpha outside of [0 - 1]
                // TODO: Let this be configurable
                out_c.a = saturate(out_c.a);
                return out_c;

            }