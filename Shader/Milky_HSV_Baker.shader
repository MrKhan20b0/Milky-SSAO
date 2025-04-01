Shader "Unlit/Milky_HSV_Baker"
{
    Properties
    {
        _MainTex ("Albedo", 2D) = "white" {}
        _MainTex_Tint    ("Albedo Tint", Color) = (1, 1, 1, 1)
        
        _HSV_Mask ("Mask", 2D) = "white" {}

        _Hue_Shift  ("Hue", Range(-6.28318531, 6.28318531)) = 0 
        _Saturation_Shift  ("Saturation", Range(0, 2)) = 1
        _Value_Shift  ("Value", Range(0, 2)) = 1
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"
            #include "oklab.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };


            sampler2D _MainTex;
            float4 _MainTex_Tint;
            sampler2D _BumpMap;
            sampler2D _HSV_Mask;
            float _Hue_Shift;
            float _Value_Shift;
            float _Saturation_Shift;

            #include "Milky_SSAO_Globals.cginc"
            #include "Milky_SSAO_Util.cginc"

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                return get_albedo_oklab(i.uv);
            }
            ENDCG
        }
    }
}
