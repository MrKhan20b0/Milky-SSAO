#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOAO : MilkySSAOSection
    {
        static private string ao_toggle = "USE_AO";
        static private List<string> use_ao_props = new List<string>() {"_AO_Color"};

        static private string baked_toggle = "USE_BAKED_AO";
        static private List<string> use_baked_props = new List<string>() {"_Baked_AO_Map","_Baked_AO_Intensity"};
                                                                
        static private string ssao_toggle = "USE_SSAO";
        static private List<string> use_ssao_props = new List<string>() {"_SSAO_Intensity","_Kernel_Samples", "_Normal_Map_Depth_Str","_KernelRadius","_Bias","_SSAO_Drive","_Glow","_Noise_Bias", "_Noise_Amount"};


        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            if (IsEnabledAndDrawSection(gui, materialEditor, ao_toggle, use_ao_props)) {
                
                GUI.backgroundColor = MilkySSAOGUI.secondary_color;
                EditorGUILayout.BeginVertical(GUI.skin.box);
                IsEnabledAndDrawSection(gui, materialEditor, baked_toggle, use_baked_props);
                EditorGUILayout.EndVertical();
                
                EditorGUILayout.BeginVertical(GUI.skin.box);
                IsEnabledAndDrawSection(gui, materialEditor, ssao_toggle, use_ssao_props, MilkySSAORendering.SSAOTransprencyWarning);
                EditorGUILayout.EndVertical();

                GUI.backgroundColor = MilkySSAOGUI.default_bgColor;
            }
        }
    }
}


#endif