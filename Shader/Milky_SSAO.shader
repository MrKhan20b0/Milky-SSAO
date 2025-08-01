Shader "_equanimity/Milky_SSAO"
{
    // TODO: Add Wide, Medium, and Small radius kernels
    //       Add Compile guards

    
    Properties
    {
        //
        // Basic Settings
        //
        // TODO: we could organize properties by denoting their path in their display name
        //       For ex: [sRGBTex(_MainTex_Tint)] _MainTex ("Albedo$Primary Textures", 2D) = "white" {}
        //               _Diffuse_Tint_0   ("Diffuse Primary Tint$Diffuse Shading::Layer1", Color) = (0.8745099, 0.764706, 0.9568627, 0.9019608)
        //       Otherwise we could make decorators, but that is more involved than string parsing
        [sRGBTex(_MainTex_Tint)] _MainTex ("Albedo", 2D) = "white" {}
        [HideInInspector]        _MainTex_Tint    ("Albedo Tint", Color) = (1, 1, 1, 1)
        [Toggle(OKLAB_HSV_SHIFT)] OKLAB_HSV_SHIFT ("Adjust Hue Saturation Value", int) = 0
        [DataTex] _HSV_Mask ("Mask", 2D) = "white" {}
        _Hue_Shift  ("Hue", Range(-6.28318531, 6.28318531)) = 0 
        _Saturation_Shift  ("Saturation", Range(0, 2)) = 1
        _Value_Shift  ("Value", Range(0, 2)) = 1
        [DataTex()]_BumpMap("Normal Map", 2D) = "bump" {}

        _SH_Baked_Mix ("Spherical Harmonic to Baked Ambient Mix", Range(0, 1)) = 1
        //_TransparencyHarshness ("Transparency Harshness", Range(0, 100)) = 0


        //
        // Diffuse Shading
        //
        [Toggle(USE_DIFFUSE_SHADING)] USE_DIFFUSE_SHADING ("Enable Diffuse Shading", int) = 1
        _Flat_Diffuse_Tint ("Flat Shade Tint", Color) = (1, 1, 1, 1)
        _Diffuse_Tint_0   ("Diffuse Primary Tint", Color) = (0.8745099, 0.764706, 0.9568627, 0.9019608)
        _Diffuse_Band_0 ("Diffuse Band", Range(0, 10)) = 1.39
        _Diffuse_Blur_0 ("Diffuse Blur", Range(0.0, 10)) = 2.8
        _Diffuse_Noise_Amt_0 ("Diffuse Noise", Range(0.0, 1)) = 0

        _Diffuse_Tint_1   ("Diffuse 1 Secondary Tint", Color) = (0.9215687, 0.7333333, 0.8901961, 0.8196079)
        _Diffuse_Band_1 ("Diffuse 1 Secondary Band", Range(0, 1)) = 0.82
        _Diffuse_Blur_1 ("Diffuse 1 Secondary Blur", Range(0.0, 10)) = 10
        _Diffuse_Noise_Amt_1 ("Diffuse 1 Noise", Range(0.0, 1)) = 0

        _Diffuse_Tint_2   ("Diffuse Secondary Tint", Color) = (0.6784314, 0.5568628, 0.8196079, 1)
        _Diffuse_Band_2 ("Diffuse Secondary Band", Range(0, 1)) = 0.686
        _Diffuse_Blur_2 ("Diffuse Secondary Blur", Range(0.0, 10)) = 6.45
        _Diffuse_Noise_Amt_2 ("Diffuse Noise", Range(0.0, 1)) = 0

        _Diffuse_Border ("Diffuse Border", Range(0, 1)) = 0.149
        _Diffuse_Border_Blur ("Diffuse Blur", Range(0.0, 10)) = 5.59
        _Diffuse_Boarder_Tint ("Diffuse Tint", Color) = (1, .0, .0, 1)

        [Toggle(USE_FILM_GRAIN)] USE_FILM_GRAIN ("Film Grain overlay", int) = 0
        _Noise_Grain_Opacity ("Noise Opacity", Range(0, 1)) = 1
        _Noise_Grain_Density ("Noise Grain Density", Range(1, 10000)) = 500
        _Noise_Grain_Anim ("Noise Anim Speed", Range(0, 10)) = 1

        [Toggle(DIFFUSE_AFFECTED_BY_SHADOW)] DIFFUSE_AFFECTED_BY_SHADOW ("Affected By Shadows", int) = 0

  
        //
        // Ambient Occlusion
        //
        [Toggle(USE_AO)] USE_AO ("Enable AO", int) = 0
        _AO_Color ("AO color", Color) =   (0.3679245, 0.08851012, 0.1002957, 1)

        [Toggle(USE_BAKED_AO)] USE_BAKED_AO ("Enable Baked AO", int) = 0
        [DataTex] _Baked_AO_Map ("AO Map", 2D) = "white" {}
        _Baked_AO_Intensity ("AO Map Intensity", Range(0.0, 1)) = 1
        
        [Toggle(USE_SSAO)] USE_SSAO ("Enable Screen Space AO", int) = 0
        _SSAO_Intensity ("SSAO Intensity", Range(0.0, 3)) = 1
        _Kernel_Samples ("SSAO Samples", Range(0.0, 64)) = 32
        _Normal_Map_Depth_Str ("Normal Map SSAO Strength", Range(0.0, 1)) = 0
        _KernelRadius ("SSAO Radius", Range(0.0, 1)) = 0.0112
        _Bias ("SSAO Threshold", Range(0.0, 0.2)) = 0.0
        _SSAO_Drive ("SSAO Drive / Blur", Range(0.0, 1)) = 0.00
        _Glow ("Depth GLow", Range(0.0, 1)) = 1
        _Noise_Bias ("Noise Bias", Range(0.0, 1000)) = 58
        _Noise_Amount ("Noise Amount", Range(0.0, 1)) = 0.045


        //
        // PBR Metal & Specular
        //
        [Toggle(USE_PBR_SPECULAR)] USE_PBR_SPECULAR ("Enable Metallic & Specular", int) = 0

        // NOTE: while these are commonly linear. You can get different, potentially more appealing looks,
        //       if you interpret them in gamma space.
        //       The showcase images have these set to sRGB=true, which gives a nice look. However this look does not match what Substance Painter renders
        //       ??? Should we add a toggle to swtich between ???
        [DataTex]_MetallicMap ("MetallicMap", 2D) = "white" {}
        [DataTex]_RoughnessMap ("Smoothness", 2D) = "white" {}
        _Metallic  ("Metalic", Range(0, 1)) = 0.5
        [Toggle(USE_GEOMETRIC_ROUGHNESS)] USE_GEOMETRIC_ROUGHNESS ("Use geometric roughness (use normal map)", int) = 0
        
        _Roughness ("Smoothness", Range(0.0, 1)) = 1
        [Toggle(INVERT_ROUGHNESS)] INVERT_ROUGHNESS ("INVERT SMOOTHNESS (Become Roughness)", int) = 0
        _Specular_Str ("Specular Str", Range(0.0, 1)) = 1
        _Specular_Tint ("Specular Tint", Color) = (1, 1, 1, 1)
         

        //
        // Matcap
        //
        [Toggle(USE_MATCAP)]     USE_MATCAP ("1st Mat Cap", int) = 0
        [HideInInspector]       _MatCap_Tint ("MatCap Tint", Color) = (1, 1, 1, 1)
        [sRGBTex(_MatCap_Tint)] _MatCapMap  ("MatCap", 2D) = "white" {}
        [DataTex()]             _MatCapMask ("MatCapMask", 2D) = "white" {}
                                _MatCap_Replace ("Replace", Range(0.0, 1)) = 1
                                _MatCap_Add ("Add", Range(0.0, 1)) = 0
                                _MatCap_Multiply ("Multiply", Range(0.0, 1)) = 0


        [Toggle(USE_MATCAP_1)]  USE_MATCAP_1 ("2nd Mat Cap", int) = 0
        [HideInInspector]       _MatCap_Tint_1 ("MatCap Tint", Color) = (1, 1, 1, 1)
        [sRGBTex(_MatCap_Tint_1)] _MatCapMap_1  ("MatCap", 2D) = "white" {}
        [DataTex()]             _MatCapMask_1 ("MatCapMask", 2D) = "white" {}
                                _MatCap_Replace_1 ("Replace", Range(0.0, 1)) = 1
                                _MatCap_Add_1 ("Add", Range(0.0, 1)) = 0
                                _MatCap_Multiply_1 ("Multiply", Range(0.0, 1)) = 0


        //
        // Emission
        //
        [Toggle(USE_EMISION)]       USE_EMISION ("Enable Emission", int) = 0
        [sRGBTex(_Emmission_Tint)] _EmissionMap  ("Emission Map", 2D) = "white" {}
        [HideInInspector]          _Emmission_Tint ("Emission Tint", Color) = (1, 1, 1, 1)
        [DataTex]                  _EmissionMask ("Emission Mask", 2D) = "white" {}

        //
        // Anisotropic
        //
        [Toggle(USE_ANISO)] USE_ANISO ("Enable Aniso", int) = 0
        _Anisio_Rotation_0 ("Aniso Rotation", Range(0, 1)) = 1
 
        _Anisio_Band_0 ("Aniso 0 Band", Range(-1, 1)) = 0.65
        _Anisio_Range_0 ("Aniso 0 Range", Range(0.0, 1)) = 0.5
        
        _Anisio_Band_1 ("Aniso 1 Band", Range(-1, 1)) = 0.65
        _Anisio_Range_1 ("Aniso 1 Range", Range(0.0, 1)) = 0.5

        _Anisio_Tint_0 ("Aniso Tint 0", Color) = (1, 1, 1, 1)
        _Anisio_Tint_1 ("Aniso Tint 1", Color) = (1, 1, 1, 1)

        _Anisio_Amt ("Aniso Amount", Range(0.0, 2)) = 1



        //
        // Glitter
        //
        [Toggle(USE_GLITTER)] USE_GLITTER ("Enable Glitter", int) = 0
        [DataTex]_Glitter_Mask ("Mask", 2D) = "white" {}
        [KeywordEnum(CIRCLE,SQUARE)] _GLITTER_SHAPE ("Glitter Shape", int) = 0
         _Glitter_Density ("Density", Range(0, 1000)) = 200
         _Glitter_Aspect   ("Aspect", Vector) = (1, 1, 0, 0)
         _Glitter_Rotation  ("Rotation", Range(-6.28, 6.28)) = 0
         _Glitter_Offset    ("Offset",Vector) = (0, 0, 0, 0)
         _Glitter_Rotation_Jitter  ("Rotation Jitter", Range(-6.28, 6.28))=0
         _Glitter_Size_Jitter ("Size Jitter", Range(0, 1))= 0

         _Glitter_Anim_Speed  ("Anim Speed", Range(0, 100))=0

         _Glitter_Glow_Size  ("Glow Size", Range(0, 5)) = 0.5
         _Glitter_Glow_Amt  ("Glow Amt", Range(0, 1)) = 0.3
         _Glitter_Glow_Anim ("Glow Anim", Range(0, 1)) = 1 

         _Glitter_Tint ("Glitter Tint", Color) = (1, 1, 1, 1)
         _Glitter_Glow_Tint ("Glow Tint", Color) = (1, 1, 1, 1)
         _Glitter_view_angle_influence ("View Angle Influence", Range(0, 1)) = 1
         _Glitter_Dir_Light_Influence ("Directional Light Influence", Range(0, 1))= 1
         _Glitter_Specular_Power ("Specular Power", Range(0, 256))= 5
         _Glitter_Brightness ("Brightness", Range(0, 100)) =1


        //
        // Rim light
        //
        [Toggle(USE_RIM_LIGHT)] USE_RIM_LIGHT ("Enable Rim Light", int) = 0
        [KeywordEnum(Multiply, Add, Replace)] _Rim_Light_Mode ("Operation", int) = 1
        _Rim_Light_Tint   ("In-Light Tint", Color) = (1, 1, 1, 1)
        _Rim_Light_Shadow_Tint   ("In-Shadow Tint", Color) = (1, 1, 1, 1)
        _Rim_Light_Band   ("Band", Range(0, 20)) = 1.39
        _Rim_Light_Blur   ("Blur", Range(0.0001, 20)) = 2.8
        _Rim_Light_Shadow_Blur ("Shadow Border", Range(0.0, 1)) = 0.8
        _Rim_Light_Intensity ("Saturation", Range(0.0, 2)) = 1

        //
        // Render Options
        //
        [KeywordEnum(Off, Front, Back)] _Cull ("Backface Culling", int) = 2
        [KeywordEnum(Off, On)] _ZClip   ("Depth Cliping", int) = 1
        [KeywordEnum(Off, On)] _ZWrite  ("Depth Writting", int) = 1

        [Enum(UnityEngine.Rendering.CompareFunction)]   _ZTest         ("Depth Testing", int) = 4
        [Enum(UnityEngine.Rendering.BlendMode)]         _SourceBlend      ("Source Blend", Int) = 1
        [Enum(UnityEngine.Rendering.BlendMode)]         _DestinationBlend ("Destination Blend", Int) = 0
        [Enum(UnityEngine.Rendering.BlendOp)]           _BlendOp ("Blend Operation", Int) = 0
        // [Enum(UnityEngine.Rendering.BlendMode)]         _SourceBlendAlpha ("Source Blend Alpha", Int) = 1
        // [Enum(UnityEngine.Rendering.BlendMode)]         _DestinationBlendAlpha ("Destination Blend Alpha", Int) = 10

        //
        // Lighting Options
        //
        _Min_Luminance   ("Minimum Brightness", Range(0, 10)) = 0
        _Max_Luminance   ("Maximum Brightness", Range(0, 10)) = 1
        _Ambient_Factor  ("Ambeint Lighting Influence", Range(0, 1)) = 0.6666666666666
        [Toggle(USE_VRC_LIGHT_VOLUMES)] USE_VRC_LIGHT_VOLUMES ("Enable VRC Light Volumes", int) = 1
    }

    SubShader
    {
        
        LOD 100
        Pass
        {   // Write our mesh to the depth buffer
            Name "MilkyDepth"
            Tags {"Queue"="Geometry" "LightMode"="ShadowCaster"}
            ZWrite On
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_shadowcaster
            #include "UnityCG.cginc"

            struct v2f {
                V2F_SHADOW_CASTER;
            };

            v2f vert(appdata_base v)
            {
                v2f o;
                TRANSFER_SHADOW_CASTER_NORMALOFFSET(o)
                return o;
            }

            float4 frag(v2f i) : SV_Target
            {
                SHADOW_CASTER_FRAGMENT(i)
            }
            ENDCG
        }

        Pass
        {
            Tags {"LightMode"="ForwardBase"}
            Cull [_Cull]
            ZClip [_ZClip]
            ZWrite [_ZWrite]
            ZTest [_ZTest]
            Blend [_SourceBlend][_DestinationBlend]
            BlendOp [_BlendOp]
            CGPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #pragma multi_compile_fwdbase
            #pragma multi_compile_fwdbase_fullshadow

            // make fog work
            #pragma multi_compile_fog
            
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
            #pragma shader_feature_local USE_VRC_LIGHT_VOLUMES
            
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

                UNITY_FOG_COORDS(11)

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
                UNITY_TRANSFER_FOG(o,o.pos);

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



                    {
                        init_spherical_harmonics(i.worldSpacePos);

                        float3 baked_light_dir = get_baked_light_dir();

                        gLightData.L_col = _LightColor0 + get_SH_col(baked_light_dir);

                        // We clamp here since some specular calculations will be brighter without it
                        gLightData.L_col.rgb = luminance_clamp(gLightData.L_col.rgb, _Min_Luminance, _Max_Luminance);
                        
                        // Note that if a directional light is enabled, the baked_light_dir should be _WorldSpaceLightPos0
                        gLightData.L = normalize(baked_light_dir + _WorldSpaceLightPos0.xyz);
                    }

                    
                    // Todo: Should we luminance clamp ambient lighting? Sometimes this can be greater than 1 in some worlds
                    gLightData.ambient_col =  get_SH_ambient_lighting(worldNormal) * _Ambient_Factor;

                    gLightData.V = normalize(_WorldSpaceCameraPos.xyz - i.worldSpacePos.xyz);

                    gLightData.H = normalize(gLightData.L + gLightData.V);

                    gLightData.N = worldNormal;

                    gLightData.dotNV = dot(gLightData.N, gLightData.V);
                    gLightData.dotNL = dot(gLightData.N, gLightData.L);
                    gLightData.dotHV = dot(gLightData.H, gLightData.V);
                    gLightData.dotNH = dot(gLightData.N, gLightData.H);

                    gLightData.L_unity_att = LIGHT_ATTENUATION(i);
                    
                }

                

                

                float occlusion = 0;
#if defined(USE_SSAO) && defined(USE_AO)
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


#if defined(USE_MATCAP) || defined(USE_MATCAP_1)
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
                                                    (1 - _Specular_Str),
                                                    1,
                                                    kD),
                                        1);

                    specular *= _Specular_Tint * _Specular_Tint.a;
                    albedo.rgb *= kD;
                }
#endif

                // Multi-layer math shading
                float4 diffuse_col = 0;
                float diffuse = 0;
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

                float4 emmision = 0;
#ifdef USE_EMISION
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
                       out_c.rgb = out_c.rgb * luminance_clamp(diffuse_col.rgb + gLightData.ambient_col.rgb, _Min_Luminance, _Max_Luminance);
                       
                    
#if defined(USE_AO) && (defined(USE_BAKED_AO) || defined(USE_SSAO))
                       out_c.rgb = lerp(out_c.rgb, out_c.rgb * (occlusion * _AO_Color.rgb), _SSAO_Intensity *_AO_Color.a * occlusion);
#endif
                       out_c.rgb += emmision.rgb;


#ifdef USE_GLITTER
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

#ifdef USE_RIM_LIGHT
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

                UNITY_APPLY_FOG(i.fogCoord, out_c);
                return out_c;

            }
            ENDCG
        }
    }

    CustomEditor "Equanimity.MilkySSAOGUI"
}
