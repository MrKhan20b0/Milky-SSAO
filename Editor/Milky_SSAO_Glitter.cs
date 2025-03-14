#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOGlitter : MilkySSAOSection
    {
        static private string toggle = "USE_GLITTER";
        static private List<string> props = new List<string>() {
            "_Glitter_Density" ,
         "_Glitter_Aspect"   ,
         "_Glitter_Rotation"  ,
         "_Glitter_Offset",
         "_Glitter_Rotation_Jitter" ,
         "_Glitter_Anim_Speed"  ,
         "_Glitter_Glow_Size"  ,
         "_Glitter_Glow_Amt"  ,
         "_Glitter_view_angle_influence" ,
         "_Glitter_Dir_Light_Influence" ,
         "_Glitter_Specular_Power" 
        };
        
        

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            //IsEnabledAndDrawSection(gui, materialEditor, matcap_toggle, use_matcap_props);

            DrawSection(gui, materialEditor, props);

            // Material targetMat = materialEditor.target as Material;
            // MaterialProperty prop = gui.GetProp(matcap_toggle);
            // gui.DrawProperty(materialEditor, prop);

            // if (targetMat.GetFloat(matcap_toggle) == 1)
            // {
            //     gui.DrawSingleLineTexColor(materialEditor, gui.GetProp("_MatCapMap"), gui.GetProp("_MatCap_Tint"));
            //     gui.DrawSingleLineTex(materialEditor, gui.GetProp("_MatCapMask"));
            // }
        }
    }
}


#endif