#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOEmission : MilkySSAOSection
    {
        static private string emission_toggle = "USE_EMISION";
        // static private List<string> use_emission_props = new List<string>() {
        //     "_Emmission_Tint" ,
        //     "_EmissionMap" ,
        //     "_EmissionMask",
        // };

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            // IsEnabledAndDrawSection(gui, materialEditor, emission_toggle, use_emission_props);
            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(emission_toggle);
            gui.DrawProperty(materialEditor, prop);

            if (targetMat.GetFloat(emission_toggle) == 1)
            {
                gui.DrawSingleLineTexColor(materialEditor, gui.GetProp("_EmissionMap"), gui.GetProp("_Emmission_Tint"));
                gui.DrawSingleLineTex(materialEditor, gui.GetProp("_EmissionMask"));
            }
        }
    }
}


#endif