#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOMatCap : MilkySSAOSection
    {
         static private string matcap_toggle = "USE_MATCAP";
        // static private List<string> use_matcap_props = new List<string>() {
        //     "_MatCap_Tint" ,
        //     "_MatCapMap" ,
        //     "_MatCapMask",
        // };

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            //IsEnabledAndDrawSection(gui, materialEditor, matcap_toggle, use_matcap_props);

            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(matcap_toggle);
            gui.DrawProperty(materialEditor, prop);

            if (targetMat.GetFloat(matcap_toggle) == 1)
            {
                gui.DrawSingleLineTexColor(materialEditor, gui.GetProp("_MatCapMap"), gui.GetProp("_MatCap_Tint"));
                gui.DrawSingleLineTex(materialEditor, gui.GetProp("_MatCapMask"));
            }
        }
    }
}


#endif