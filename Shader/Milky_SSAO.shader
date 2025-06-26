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

        // Pass
        // {   // Main pass
        //     Tags {"LightMode"="ForwardBase"}
        //     Cull [_Cull]
        //     ZClip [_ZClip]
        //     ZWrite [_ZWrite]
        //     ZTest [_ZTest]
        //     Blend [_SourceBlend][_DestinationBlend]
        //     BlendOp [_BlendOp]
            
        //     CGPROGRAM

        //     #define FORWARD_BASE (1)
            
        //     #include "Milky_SSAO_Main.cginc"

        //     ENDCG
        // }

        Pass
        {
            Tags {"LightMode"="ForwardAdd"}
            Cull [_Cull]
            ZClip [_ZClip]
            //ZWrite Off
            ZTest [_ZTest]
            //Blend [_SourceBlend][_DestinationBlend], Zero One
            //Blend One One
            BlendOp [_BlendOp]
            
            CGPROGRAM

            #define FORWARD_ADD (1)
            #define POINT (1)
            
            #include "Milky_SSAO_Main.cginc"

            ENDCG

        }
    }

    CustomEditor "Equanimity.MilkySSAOGUI"
}
