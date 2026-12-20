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
        _Kernel_Samples ("SSAO Samples", Range(1, 64)) = 16
        _Normal_Map_Depth_Str ("Normal Map SSAO Strength", Range(0.0, 1)) = 0
        _KernelRadius ("SSAO Radius", Range(0.0, 1)) = 0.0112
        _Bias ("SSAO Threshold", Range(0.0, 0.2)) = 0.0
        _SSAO_Drive ("SSAO Drive / Blur", Range(0.0, 1)) = 0.00
        _Glow ("Depth GLow", Range(0.0, 1)) = 1
        _Noise_Bias ("Noise Bias", Range(0.001, 1000)) = 58
        _Noise_Amount ("Noise Amount", Range(0.0, 1)) = 0.045
        [Toggle(SSAO_STATIC_NOISE)] SSAO_STATIC_NOISE ("Static SSAO Noise", int) = 0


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
        [Enum(Multiply, 0, Add, 1, Replace, 2)] _Rim_Light_Mode ("Operation", int) = 1
        _Rim_Light_Tint   ("In-Light Tint", Color) = (1, 1, 1, 1)
        _Rim_Light_Shadow_Tint   ("In-Shadow Tint", Color) = (1, 1, 1, 1)
        _Rim_Light_Band   ("Band", Range(0, 20)) = 1.39
        _Rim_Light_Blur   ("Blur", Range(0.0001, 20)) = 2.8
        _Rim_Light_Shadow_Blur ("Shadow Border", Range(0.0, 1)) = 0.8
        _Rim_Light_Intensity ("Saturation", Range(0.0, 2)) = 1

        //
        // Render Options
        //
        [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Backface Culling", int) = 2
        [Enum(Off, 0, On, 1)] _ZClip   ("Depth Cliping", int) = 1
        [Enum(Off, 0, On, 1)] _ZWrite  ("Depth Writting", int) = 1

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
        [Toggle(VRC_LIGHT_VOLUMES_VERTEX)] VRC_LIGHT_VOLUMES_VERTEX ("Per-Vertex VRC Light Volumes", int) = 0
    }

    SubShader
    {
        
        LOD 100
        Pass
        {   // Write our mesh to the depth buffer
            Name "MilkyDepth"
            Tags {"LightMode"="ShadowCaster"}
            Cull [_Cull]
            ZWrite On
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_shadowcaster
            #pragma multi_compile_instancing
            #include "UnityCG.cginc"

            struct v2f {
                V2F_SHADOW_CASTER;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            v2f vert(appdata_base v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                TRANSFER_SHADOW_CASTER_NORMALOFFSET(o)
                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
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

            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag

            #pragma multi_compile_fwdbase nolightmap nodirlightmap nodynlightmap novertexlight noshadowmask

            // make fog work
            #pragma multi_compile_fog
            #pragma multi_compile_instancing
            
            #define KERNEL_SIZE (64)
            #define PI (3.14159265359)
            #define MIN_DIR_LIGHT_AMT (0.05)
            #define MAX_DIR_LIGHT_AMT (1.10)
            #define WORLD_UP (half3(0,1,0))
            #define CAM_FORWARD (UNITY_MATRIX_V[2].xyz)


            #pragma shader_feature_local USE_AO
            #pragma shader_feature_local USE_SSAO 
            #pragma shader_feature_local SSAO_STATIC_NOISE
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
            #pragma shader_feature_local VRC_LIGHT_VOLUMES_VERTEX

            // Auto-managed opt-out keywords set by MilkySSAOGUI when optional textures are unassigned
            #pragma shader_feature_local _MILKY_NO_BUMPMAP
            #pragma shader_feature_local _MILKY_NO_HSV_MASK
            #pragma shader_feature_local _MILKY_NO_MATCAP_MASK
            #pragma shader_feature_local _MILKY_NO_MATCAP_MASK_1
            #pragma shader_feature_local _MILKY_NO_EMISSION_MASK
            #pragma shader_feature_local _MILKY_NO_GLITTER_MASK
            #pragma shader_feature_local _MILKY_NO_METALLIC_MAP
            #pragma shader_feature_local _MILKY_NO_ROUGHNESS_MAP

            #if (defined(USE_DIFFUSE_SHADING) && defined(DIFFUSE_AFFECTED_BY_SHADOW)) || defined(USE_RIM_LIGHT)
                #define MILKY_NEEDS_SHADOW_ATTEN 1
            #endif
            #if defined(USE_AO) && defined(USE_SSAO)
                #define MILKY_SSAO_ACTIVE 1
            #endif
            #ifndef _MILKY_NO_BUMPMAP
                #define MILKY_HAS_BUMPMAP 1
            #endif
            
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

            #ifdef MILKY_HAS_BUMPMAP
                // .xyz = TBN matrix rows (tangent, bitangent, normal); .w = worldSpacePos.(x, y, z)
                float4 tspace0 : TEXCOORD1;
                float4 tspace1 : TEXCOORD2;
                float4 tspace2 : TEXCOORD3;
            #else
                float3 worldSpacePos : TEXCOORD1;
                half3  wNormal       : TEXCOORD2;
                #ifdef USE_ANISO
                half3  worldSpaceTangent : TEXCOORD3;
                #endif
            #endif

            #ifdef MILKY_SSAO_ACTIVE
                float4 ssaoBase : TEXCOORD4; // (screenX, screenY, clipW = eyeDepth, frustumB_clip)
            #endif

                half3 vertLightDir : TEXCOORD5;
                half3 vertLightCol : TEXCOORD6;

            #ifdef MILKY_NEEDS_SHADOW_ATTEN
                LIGHTING_COORDS(7, 8)
            #endif

                UNITY_FOG_COORDS(9)

            #if defined(USE_VRC_LIGHT_VOLUMES) && defined(VRC_LIGHT_VOLUMES_VERTEX)
                half4 lvSHAr : TEXCOORD10;
                half4 lvSHAg : TEXCOORD11;
                half4 lvSHAb : TEXCOORD12;
            #endif

                UNITY_VERTEX_OUTPUT_STEREO
            };

            // TODO: 1. So, we could use the guards to know where the uniforms are, 
            //       2. or we could do a regex to find where Shader uniforms are located. "(\S+)\s+(\S+)\s*;"
            //          To find material properties in property section "\s*((\[.*\])*)(\s*\S*)\s*\("

            // <UNIFORMS>
            sampler2D _MainTex;
            float4 _MainTex_Tint;
#ifdef MILKY_HAS_BUMPMAP
            sampler2D _BumpMap;
#endif
#ifndef _MILKY_NO_HSV_MASK
            sampler2D _HSV_Mask;
#endif
            float _Hue_Shift;
            float _Value_Shift;
            float _Saturation_Shift;
            //float _TransparencyHarshness;


#if defined(USE_AO) && (defined(USE_BAKED_AO) || defined(USE_SSAO))
            float4 _AO_Color;
#endif

#if defined(USE_AO) && defined(USE_BAKED_AO)
            sampler2D _Baked_AO_Map;
            float _Baked_AO_Intensity;
#endif

#if defined(USE_AO) && defined(USE_SSAO)
            float _SSAO_Intensity;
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
    #ifndef _MILKY_NO_METALLIC_MAP
            sampler2D _MetallicMap;
    #endif
            float _Roughness;
            float _Specular_Str;
    #if !defined(USE_GEOMETRIC_ROUGHNESS) && !defined(_MILKY_NO_ROUGHNESS_MAP)
            sampler2D _RoughnessMap;
    #endif
            float4 _Specular_Tint;
#endif


#ifdef USE_MATCAP
            sampler2D _MatCapMap;
    #ifndef _MILKY_NO_MATCAP_MASK
            sampler2D _MatCapMask;
    #endif
            float4    _MatCap_Tint;
            float _MatCap_Add;
            float _MatCap_Replace;
            float _MatCap_Multiply;
#endif
#if defined(USE_MATCAP_1)
            sampler2D _MatCapMap_1;
    #ifndef _MILKY_NO_MATCAP_MASK_1
            sampler2D _MatCapMask_1;
    #endif
            float4    _MatCap_Tint_1;
            float _MatCap_Add_1;
            float _MatCap_Replace_1;
            float _MatCap_Multiply_1;
#endif


#ifdef USE_EMISION
            sampler2D _EmissionMap;
    #ifndef _MILKY_NO_EMISSION_MASK
            sampler2D _EmissionMask;
    #endif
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
    #ifndef _MILKY_NO_GLITTER_MASK
            sampler2D _Glitter_Mask;
    #endif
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
            // </UNIFORMS>

            #include "oklab.cginc"
            #include "Milky_SSAO_Globals.cginc"
            #include "Milky_SSAO_Util.cginc"
            #include "Milky_SSAO_PBR.cginc"
            #include "Kajiya_Kay.cginc"
#ifdef MILKY_SSAO_ACTIVE
            #include "./kernels/Milky_SSAO_Kernel.cginc"
#endif

            v2f vert (appdata v)
            {
                v2f o;
                UNITY_INITIALIZE_OUTPUT(v2f, o);
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);

                float3 worldPos = mul(unity_ObjectToWorld, float4(v.vertex.xyz, 1.0)).xyz;
                o.pos = UnityWorldToClipPos(worldPos);
                o.uv = v.uv;

                half3 wNormal = UnityObjectToWorldNormal(v.normal);

            #ifdef MILKY_HAS_BUMPMAP
                half3 wTangent = UnityObjectToWorldDir(v.tangent.xyz);
                half tangentSign = v.tangent.w * unity_WorldTransformParams.w;
                half3 wBitangent = cross(wNormal, wTangent) * tangentSign;
                o.tspace0 = float4(wTangent.x, wBitangent.x, wNormal.x, worldPos.x);
                o.tspace1 = float4(wTangent.y, wBitangent.y, wNormal.y, worldPos.y);
                o.tspace2 = float4(wTangent.z, wBitangent.z, wNormal.z, worldPos.z);
            #else
                o.worldSpacePos = worldPos;
                o.wNormal = wNormal;
                #ifdef USE_ANISO
                o.worldSpaceTangent = UnityObjectToWorldDir(v.tangent.xyz);
                #endif
            #endif

            #ifdef MILKY_SSAO_ACTIVE
                o.ssaoBase = ProjectToScreenAndFrustum(o.pos, CalculateFrustumCorrection());
            #endif

            #if defined(USE_VRC_LIGHT_VOLUMES) && defined(VRC_LIGHT_VOLUMES_VERTEX)
                UNITY_BRANCH
                if (LightVolumesEnabled())
                {
                    float3 L0, L1r, L1g, L1b;
                    LightVolumeSH(worldPos, L0, L1r, L1g, L1b);
                    o.lvSHAr = half4(L1r, L0.r);
                    o.lvSHAg = half4(L1g, L0.g);
                    o.lvSHAb = half4(L1b, L0.b);

                    half3 bakedDir = get_baked_light_dir_from_sh(o.lvSHAr.xyz, o.lvSHAg.xyz, o.lvSHAb.xyz);
                    half3 shCol = max((half3)LightVolumeEvaluate((float3)bakedDir, L0, L1r, L1g, L1b), 0.0h);
                    o.vertLightCol = luminance_clamp((half3)_LightColor0.rgb + shCol, (half)_Min_Luminance, (half)_Max_Luminance);
                    o.vertLightDir = normalize(bakedDir + (half3)_WorldSpaceLightPos0.xyz);
                }
                else
                {
                    compute_unity_sh_light((half3)_LightColor0.rgb, (half)_Min_Luminance, (half)_Max_Luminance, o.vertLightDir, o.vertLightCol);
                }
            #else
                compute_unity_sh_light((half3)_LightColor0.rgb, (half)_Min_Luminance, (half)_Max_Luminance, o.vertLightDir, o.vertLightCol);
            #endif

            #ifdef MILKY_NEEDS_SHADOW_ATTEN
                TRANSFER_VERTEX_TO_FRAGMENT(o);
            #endif
                UNITY_TRANSFER_FOG(o, o.pos);

                return o;
            }



            half4 frag (v2f i) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);

            #ifdef MILKY_HAS_BUMPMAP
                float3 worldSpacePos = float3(i.tspace0.w, i.tspace1.w, i.tspace2.w);
                half3 wNormal_no_bump = normalize(half3(i.tspace0.z, i.tspace1.z, i.tspace2.z));
                half3 tnormal = UnpackNormal(tex2D(_BumpMap, i.uv));
                half3 worldNormal = normalize(half3(
                    dot((half3)i.tspace0.xyz, tnormal),
                    dot((half3)i.tspace1.xyz, tnormal),
                    dot((half3)i.tspace2.xyz, tnormal)
                ));
                #ifdef USE_ANISO
                half3 worldSpaceTangent = half3(i.tspace0.x, i.tspace1.x, i.tspace2.x);
                #endif
            #else
                float3 worldSpacePos = i.worldSpacePos;
                half3 wNormal_no_bump = normalize(i.wNormal);
                half3 worldNormal = wNormal_no_bump;
                #ifdef USE_ANISO
                half3 worldSpaceTangent = i.worldSpaceTangent;
                #endif
            #endif

                {   // Collect lighting info globally
                #if defined(USE_VRC_LIGHT_VOLUMES)
                    UNITY_BRANCH
                    if (LightVolumesEnabled())
                    {
                    #ifdef VRC_LIGHT_VOLUMES_VERTEX
                        gLightData.L = normalize(i.vertLightDir);
                        gLightData.L_col = i.vertLightCol;
                        half4 n4 = half4(worldNormal, 1.0h);
                        gLightData.ambient_col = max(half3(dot(i.lvSHAr, n4), dot(i.lvSHAg, n4), dot(i.lvSHAb, n4)), 0.0h) * (half)_Ambient_Factor;
                    #else
                        float3 L0, L1r, L1g, L1b;
                        LightVolumeSH(worldSpacePos, L0, L1r, L1g, L1b);
                        half3 bakedDir = get_baked_light_dir_from_sh((half3)L1r, (half3)L1g, (half3)L1b);
                        half3 shCol = max((half3)LightVolumeEvaluate((float3)bakedDir, L0, L1r, L1g, L1b), 0.0h);
                        gLightData.L_col = luminance_clamp((half3)_LightColor0.rgb + shCol, (half)_Min_Luminance, (half)_Max_Luminance);
                        gLightData.L = normalize(bakedDir + (half3)_WorldSpaceLightPos0.xyz);
                        gLightData.ambient_col = max((half3)LightVolumeEvaluate((float3)worldNormal, L0, L1r, L1g, L1b), 0.0h) * (half)_Ambient_Factor;
                    #endif
                    }
                    else
                    {
                        gLightData.L = i.vertLightDir;
                        gLightData.L_col = i.vertLightCol;
                        gLightData.ambient_col = max(ShadeSH9(half4(worldNormal, 1.0h)), 0.0h) * (half)_Ambient_Factor;
                    }
                #else
                    gLightData.L = i.vertLightDir;
                    gLightData.L_col = i.vertLightCol;
                    gLightData.ambient_col = max(ShadeSH9(half4(worldNormal, 1.0h)), 0.0h) * (half)_Ambient_Factor;
                #endif

                    gLightData.V = (half3)normalize(_WorldSpaceCameraPos.xyz - worldSpacePos);
                    gLightData.H = normalize(gLightData.L + gLightData.V);
                    gLightData.N = worldNormal;

                    gLightData.dotNV = dot(gLightData.N, gLightData.V);
                    gLightData.dotNL = dot(gLightData.N, gLightData.L);
                    gLightData.dotHV = dot(gLightData.H, gLightData.V);
                    gLightData.dotNH = dot(gLightData.N, gLightData.H);

                #ifdef MILKY_NEEDS_SHADOW_ATTEN
                    gLightData.L_unity_att = (half)LIGHT_ATTENUATION(i);
                #else
                    gLightData.L_unity_att = 1.0h;
                #endif
                }

                half occlusion = 0.0h;
                half aoWeight = 0.0h;
#ifdef MILKY_SSAO_ACTIVE
                {
                    int maxSamples = clamp(_Kernel_Samples, 1, KERNEL_SIZE);

                    // Distance / Screen-Radius LOD & Early-Out: skip SSAO when projected radius < 1 pixel
                    float eyeDepth = max(i.ssaoBase.z, 1e-4);
                    float screenRadiusPx = _KernelRadius * abs(UNITY_MATRIX_P._11) * (0.5 * _ScreenParams.x) * rcp(eyeDepth);

                    UNITY_BRANCH
                    if (screenRadiusPx > 1.0)
                    {
                        float lodFade = saturate((screenRadiusPx - 1.0) * 0.6666667);
                        int sampleCount = clamp((int)ceil(maxSamples * saturate(screenRadiusPx * 0.125)), 1, maxSamples);

                    #ifdef MILKY_HAS_BUMPMAP
                        float normalHeightOffset = smoothstep(1.0, 0.0, (float)dot(wNormal_no_bump, gLightData.N)) * (_Normal_Map_Depth_Str * 0.02);
                    #else
                        const float normalHeightOffset = 0.0;
                    #endif

                        // Branchless orthonormal basis (Duff et al. 2017) in view space + screen-space IGN rotation
                        float3 viewN = normalize(mul((float3x3)UNITY_MATRIX_V, (float3)gLightData.N));
                        float signZ = viewN.z >= 0.0 ? 1.0 : -1.0;
                        float onbA = -rcp(signZ + viewN.z);
                        float onbB = viewN.x * viewN.y * onbA;
                        float3 baseT = float3(1.0 + signZ * viewN.x * viewN.x * onbA, signZ * onbB, -signZ * viewN.x);
                        float3 baseB = float3(onbB, signZ + viewN.y * viewN.y * onbA, -viewN.y);

                        float biasNoise;
                    #ifdef SSAO_STATIC_NOISE
                        float noiseSeed = interleaved_gradient_noise(i.pos.xy);
                        biasNoise = noiseSeed;
                    #else
                        float noiseSeed = ssao_noise_animated(i.pos.xy, _Time.y, biasNoise);
                    #endif
                        float rotAngle = noiseSeed * (2.0 * PI) * saturate(_Noise_Amount * 22.0);
                        float sRot, cRot;
                        sincos(rotAngle, sRot, cRot);

                        float3 viewT = (baseT * cRot + baseB * sRot) * _KernelRadius;
                        float3 viewB = (-baseT * sRot + baseB * cRot) * _KernelRadius;
                        float3 viewNR = viewN * _KernelRadius;

                        // Pre-project linear screen/frustum step vectors ONCE outside the sample loop
                        float4 frustumCorr = CalculateFrustumCorrection();
                        float invP34 = rcp(UNITY_MATRIX_P._34);
                        float4 stepT = ProjectToScreenAndFrustum(mul(UNITY_MATRIX_P, float4(viewT, 0.0)), frustumCorr);
                        float4 stepB = ProjectToScreenAndFrustum(mul(UNITY_MATRIX_P, float4(viewB, 0.0)), frustumCorr);
                        float4 stepN = ProjectToScreenAndFrustum(mul(UNITY_MATRIX_P, float4(viewNR, 0.0)), frustumCorr);

                        float noiseBiasScale = _Noise_Amount * rcp(max(_Noise_Bias, 1e-4));
                        bool useRangeCheck = (_Glow < 0.999);

                        float occAccum = 0.0;
                        [loop]
                        for (int j = 0; j < sampleCount; j++)
                        {
                            float3 k = kernel[j];
                            float4 s = i.ssaoBase + stepT * k.x + stepB * k.y + stepN * k.z;
                            float invW = rcp(max(s.z, 1e-4));
                            float2 proj_screenUV = s.xy * invW;

                            float rawDepth = SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture, float4(proj_screenUV, 0.0, 0.0));
                            float sampled_depth = rcp(rawDepth * invP34 + s.w * invW);
                            float actual_depth = s.z + normalHeightOffset;

                            biasNoise = frac(biasNoise + 0.61803398875);
                            float bias = _Bias + noiseBiasScale * biasNoise;

                            float diff = actual_depth - sampled_depth;
                            // For VRC: mirrors work for local user, but remote users may have unpopulated depth (sampled_depth <= 0).
                            if (sampled_depth > 0.0 && diff > bias)
                            {
                                float rangeCheck = 1.0;
                                UNITY_BRANCH
                                if (useRangeCheck)
                                {
                                    float rc = saturate(_KernelRadius * rcp(max(diff, 1e-5)));
                                    rangeCheck = saturate(rc * rc * (3.0 - 2.0 * rc) + _Glow);
                                }
                                occAccum += rangeCheck;
                            }
                        }

                        float occ = occAccum * rcp((float)sampleCount) * lodFade;
                        occ = occ * occ * (3.0 - 2.0 * occ);
                        UNITY_BRANCH
                        if (_SSAO_Drive > 0.0)
                        {
                            float d = occ - 0.5;
                            occ = lerp(occ, (d * rcp(1.0 + abs(d) * 10.0)) * 6.0 + 0.5, _SSAO_Drive);
                        }
                        occlusion = (half)occ;
                        aoWeight = saturate(occlusion * (half)_SSAO_Intensity);
                    }
                }
#endif

#if defined(USE_BAKED_AO) && defined(USE_AO)
                {
                    half bakedOcc = (1.0h - (half)tex2D(_Baked_AO_Map, i.uv).r) * (half)_Baked_AO_Intensity;
                    occlusion = max(occlusion, bakedOcc);
                    aoWeight = max(aoWeight, bakedOcc);
                }
#endif
                
#ifdef OKLAB_HSV_SHIFT
                half4 albedo = get_albedo_oklab(i.uv);
#else
                half4 albedo = get_albedo(i.uv);
#endif


#if defined(USE_MATCAP) || defined(USE_MATCAP_1)
                {   // Mat cap
                    // Create projected basis vectors orthogonal to V; guard vertical pole (abs(V.y) == 1) against NaN
                    half3 upVec = half3(-gLightData.V.x * gLightData.V.y, 1.0h - gLightData.V.y * gLightData.V.y, -gLightData.V.z * gLightData.V.y);
                    half upLenSq = dot(upVec, upVec);
                    half3 viewProjUp = upLenSq > 1e-5h ? upVec * rsqrt(upLenSq) : half3(0.0h, 0.0h, 1.0h);
                    // V and viewProjUp are orthogonal unit vectors, so cross(V, viewProjUp) is already unit length
                    half3 viewProjRight = cross(gLightData.V, viewProjUp);

                    float2 capUV = float2(dot(gLightData.N, viewProjRight), dot(gLightData.N, viewProjUp)) * 0.5 + 0.5;

                    #ifdef USE_MATCAP
                    {   // Matcap 0
                        half3 mat_col = tex2D(_MatCapMap, capUV).rgb;
                        mat_col *= lerp(1.0h, (half3)_MatCap_Tint.rgb, (half)_MatCap_Tint.a);

                        #ifndef _MILKY_NO_MATCAP_MASK
                            half mask = tex2D(_MatCapMask, i.uv).r;
                        #else
                            const half mask = 1.0h;
                        #endif

                        albedo.rgb = lerp(albedo.rgb, mat_col, (half)_MatCap_Replace * mask);
                        albedo.rgb *= lerp(1.0h, mat_col, (half)_MatCap_Multiply * mask);
                        albedo.rgb += (mask * (half)_MatCap_Add) * mat_col;
                    }
                    #endif

                    #ifdef USE_MATCAP_1
                    {   // Matcap 1
                        half3 mat_col = tex2D(_MatCapMap_1, capUV).rgb;
                        mat_col *= lerp(1.0h, (half3)_MatCap_Tint_1.rgb, (half)_MatCap_Tint_1.a);

                        #ifndef _MILKY_NO_MATCAP_MASK_1
                            half mask = tex2D(_MatCapMask_1, i.uv).r;
                        #else
                            const half mask = 1.0h;
                        #endif

                        albedo.rgb = lerp(albedo.rgb, mat_col, (half)_MatCap_Replace_1 * mask);
                        albedo.rgb *= lerp(1.0h, mat_col, (half)_MatCap_Multiply_1 * mask);
                        albedo.rgb += (mask * (half)_MatCap_Add_1) * mat_col;
                    }
                    #endif
                }
#endif

                
                half3 specular = 0.0h;
#ifdef USE_PBR_SPECULAR
                {
                    float sampled_roughness = 1.0;

                    #ifdef USE_GEOMETRIC_ROUGHNESS
                    {   // GEOM roughness
                        float3 nddx = ddx((float3)gLightData.N);
                        float3 nddy = ddy((float3)gLightData.N);
                        float maxDeriv = max(dot(nddx, nddx), dot(nddy, nddy));
                        sampled_roughness = saturate(1.0 - pow(max(maxDeriv, 1e-6), 0.3333333));
                    }
                    #elif !defined(_MILKY_NO_ROUGHNESS_MAP)
                    {
                        sampled_roughness = tex2D(_RoughnessMap, i.uv).r;
                    }
                    #endif

                    #ifdef INVERT_ROUGHNESS
                        float roughness = _Roughness * sampled_roughness;
                    #else
                        float roughness = _Roughness * (1.0 - sampled_roughness);
                    #endif

                    #ifndef _MILKY_NO_METALLIC_MAP
                        half metallic = (half)_Metallic * (half)tex2D(_MetallicMap, i.uv).r;
                    #else
                        half metallic = (half)_Metallic;
                    #endif

                    half3 kD = 0.0h;
                    specular = PBR_Specular(
                        albedo.rgb,
                        metallic,
                        roughness * 2.0,
                        1.0 - _Specular_Str,
                        kD
                    );

                    specular *= (half3)_Specular_Tint.rgb * (half)_Specular_Tint.a;
                    albedo.rgb *= kD;
                }
#endif

                // Multi-layer math shading
                half3 diffuse_col = 0.0h;
                half diffuse = 0.0h;
#ifdef USE_DIFFUSE_SHADING
                {
                    diffuse_col = (half3)_Diffuse_Tint_0.rgb;
                    float dif_band_1 = _Diffuse_Band_1 * _Diffuse_Band_0;
                    float dif_band_2 = _Diffuse_Band_2 * _Diffuse_Band_0;

                    float4 bands = float4(_Diffuse_Band_0, dif_band_1, dif_band_2, _Diffuse_Band_0 * (1.0 - _Diffuse_Border));
                    float4 blurs = float4(_Diffuse_Blur_0, _Diffuse_Blur_1, _Diffuse_Blur_2, _Diffuse_Border_Blur);
                    float4 amts  = float4(_Diffuse_Tint_0.a, _Diffuse_Tint_1.a, _Diffuse_Tint_2.a, _Diffuse_Tint_0.a);
                    float4 noise = float4(_Diffuse_Noise_Amt_0, _Diffuse_Noise_Amt_1, _Diffuse_Noise_Amt_2, _Diffuse_Noise_Amt_0);

                    half4 d = (half4)calc_diffuse_bands(bands, blurs, amts, noise, i.uv);
                    diffuse = d.x;
                    half diffuse_1 = d.y;
                    half diffuse_2 = d.z;
                    half diffuse_border = d.w;

                    // Algebraically reduced from 6 float4 lerps without mutating uniforms
                    diffuse_col = lerp(diffuse_col, (half3)_Diffuse_Tint_1.rgb, (half)_Diffuse_Tint_1.a * (1.0h - (diffuse - diffuse_1)));
                    diffuse_col = lerp(diffuse_col, (half3)_Diffuse_Tint_2.rgb, (half)_Diffuse_Tint_2.a * (1.0h - (max(diffuse, diffuse_1) - diffuse_2)));
                    diffuse_col = lerp(diffuse_col, (half3)_Diffuse_Boarder_Tint.rgb, (half)_Diffuse_Boarder_Tint.a * (diffuse - diffuse_border));

                    #ifdef DIFFUSE_AFFECTED_BY_SHADOW
                        half3 light_col_att = gLightData.L_col * gLightData.L_unity_att;
                    #else
                        half3 light_col_att = gLightData.L_col;
                    #endif
                    diffuse_col = light_col_att * lerp(1.0h, diffuse_col, diffuse);

#ifdef USE_FILM_GRAIN
                    {
                        float2 id = floor(i.pos.xy * (_ScreenParams.zw - 1.0) * _Noise_Grain_Density);
                        half3 rgb = random_2_rgb(id + (_Time.x * _Noise_Grain_Anim));

                        diffuse_col *= lerp(1.0h, rgb, (half)_Noise_Grain_Opacity * diffuse);
                    }
#endif
                }
#else           
                {   // diffuse shading is disabled, just assume entire mesh is lit
                    diffuse_col = gLightData.L_col * ((half3)_Flat_Diffuse_Tint.rgb * (half)_Flat_Diffuse_Tint.a);
                }
#endif

                half3 emmision = 0.0h;
#ifdef USE_EMISION
                {
                    emmision = tex2D(_EmissionMap, i.uv).rgb * ((half3)_Emmission_Tint.rgb * (half)_Emmission_Tint.a);
                    #ifndef _MILKY_NO_EMISSION_MASK
                        emmision *= (half)tex2D(_EmissionMask, i.uv).r;
                    #endif
                }
#endif


#ifdef USE_ANISO
                {   // Anisotropic specular
                    const float ANSIO_BAND_EXP = 1024.0;
                    half3 wT = lerp(worldSpaceTangent, cross(worldSpaceTangent, gLightData.N), (half)_Anisio_Rotation_0);
                    half3 t1 = shift_tangent(wT, (half)_Anisio_Band_0);
                    half3 t2 = shift_tangent(wT, (half)_Anisio_Band_1);

                    half3 spec  = AnisioSpecular(t1, ANSIO_BAND_EXP * _Anisio_Range_0) * ((half3)_Anisio_Tint_0.rgb * (half)_Anisio_Tint_0.a);
                    half3 spec1 = AnisioSpecular(t2, ANSIO_BAND_EXP * _Anisio_Range_1) * ((half3)_Anisio_Tint_1.rgb * (half)_Anisio_Tint_1.a);

                    specular += (spec + spec1) * (gLightData.L_col * (half)_Anisio_Amt);
                }
#endif

                half4 out_c = albedo;
                out_c.rgb += specular;
                out_c.rgb *= luminance_clamp(diffuse_col + gLightData.ambient_col, (half)_Min_Luminance, (half)_Max_Luminance);

#if defined(USE_AO) && (defined(USE_BAKED_AO) || defined(USE_SSAO))
                out_c.rgb *= lerp(1.0h, occlusion * (half3)_AO_Color.rgb, saturate(aoWeight * (half)_AO_Color.a));
#endif
                out_c.rgb += emmision;


#ifdef USE_GLITTER
                {   // fabric glitter
                    #ifndef _MILKY_NO_GLITTER_MASK
                        half mask = tex2D(_Glitter_Mask, i.uv).r;
                        UNITY_BRANCH
                        if (mask > 0.001h)
                    #else
                        const half mask = 1.0h;
                    #endif
                    {
                        const float2 g_uv = i.uv * _Glitter_Density;
                        const float2 id = floor(g_uv);
                        const float random_id = hash12(id);
                        const float2 offset = _Glitter_Offset * (random_id - 0.5);

                        float2 c_uv = frac(g_uv) - 0.5 + offset;
                        c_uv = rotateUV(c_uv, _Glitter_Rotation + ((random_id - 0.5) * _Glitter_Rotation_Jitter));

                        // Single sparkle wave matching original [0.14, 0.84] range and static 0.789 value when speed == 0
                        float phase = (_Time.x + _Time.y) * _Glitter_Anim_Speed * (random_id + 0.1) * random_id;
                        float brightness = 0.49 + 0.35 * sin(phase + 1.02);

                        #ifdef _GLITTER_SHAPE_SQUARE
                            float2 scaledUV = abs(c_uv * _Glitter_Aspect);
                            float frag_len_center = max(scaledUV.x, scaledUV.y) + _Glitter_Size_Jitter * (20.0 * random_id);
                        #else
                            float frag_len_center = length(c_uv * _Glitter_Aspect) + _Glitter_Size_Jitter * (20.0 * random_id);
                        #endif

                        float glitter = smoothstep(0.3, 0.20, frag_len_center);
                        float glowDenom = max(max(1.0 - _Glitter_Glow_Anim, brightness), 1e-4);
                        float glitter_glow = max(_Glitter_Glow_Amt * smoothstep(0.3, 0.0, frag_len_center * (_Glitter_Glow_Size * rcp(glowDenom))) - glitter, 0.0);

                        half3 glitter_col = ((half)glitter * (half3)_Glitter_Tint.rgb * (half)_Glitter_Tint.a)
                                          + ((half)glitter_glow * (half3)_Glitter_Glow_Tint.rgb * (half)_Glitter_Glow_Tint.a);

                        half specBase = (half)brightness;
                        half reflDot = saturate(dot(reflect(-gLightData.V, gLightData.N), gLightData.L));
                        specBase *= lerp(1.0h, reflDot, (half)_Glitter_Dir_Light_Influence);
                        half viewDot = saturate(dot((half3)CAM_FORWARD, gLightData.V));
                        specBase *= lerp(1.0h, viewDot, (half)_Glitter_view_angle_influence);

                        half specPow = (half)pow(max((float)specBase, 1e-6), _Glitter_Specular_Power + 0.001);
                        out_c.rgb += mask * saturate(gLightData.L_col * (half)_Glitter_Brightness * glitter_col * specPow);
                    }
                }
#endif

#ifdef USE_RIM_LIGHT
                {   // Rim lighting
                    half3 rim_color = lerp((half3)_Rim_Light_Shadow_Tint.rgb * (half)_Rim_Light_Shadow_Tint.a,
                                           (half3)_Rim_Light_Tint.rgb * (half)_Rim_Light_Tint.a,
                                           smoothstep((half)_Rim_Light_Shadow_Blur, 1.0h, gLightData.L_unity_att));
                    rim_color *= (half)_Rim_Light_Intensity;

                    float rimBase = max(_Rim_Light_Band * saturate((float)gLightData.dotNV), 1e-6);
                    half rim_amt = (half)exp(-pow(rimBase, _Rim_Light_Blur));

                    // Wavefront-coherent dynamic branch on uniform _Rim_Light_Mode
                    UNITY_BRANCH
                    if (_Rim_Light_Mode == 0)
                    {
                        // Multiply
                        out_c.rgb *= lerp(1.0h, rim_color, rim_amt);
                    }
                    else if (_Rim_Light_Mode == 1)
                    {
                        // Add
                        out_c.rgb += rim_color * rim_amt;
                    }
                    else
                    {
                        // Replace
                        out_c.rgb = lerp(out_c.rgb, rim_color, rim_amt);
                    }
                }
#endif
                out_c.a = saturate(out_c.a);

                UNITY_APPLY_FOG(i.fogCoord, out_c);
                return out_c;
            }
            ENDCG
        }
    }

    CustomEditor "Equanimity.MilkySSAOGUI"
}
