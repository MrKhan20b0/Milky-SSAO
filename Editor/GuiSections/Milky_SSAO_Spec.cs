#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOSpecular : MilkySSAOSection
    {
        static private string specular_toggle = "USE_PBR_SPECULAR";
        static private List<string> use_specular_props = new List<string>() {
            "_MetallicMap" ,
            "_Metallic" ,
    "USE_GEOMETRIC_ROUGHNESS",
            "_RoughnessMap" ,
            "_Roughness" ,
       "INVERT_ROUGHNESS" ,
            "_Specular_Str",
            "_Specular_Tint"
        };

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            IsEnabledAndDrawSection(gui, materialEditor, specular_toggle, use_specular_props);
        }
    }
}


#endif