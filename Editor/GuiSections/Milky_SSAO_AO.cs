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
        // static private string ao_toggle = "USE_AO";
        // static private List<string> use_ao_props = new List<string>() {"_AO_Color"};

        // static private string baked_toggle = "USE_BAKED_AO";
        // static private List<string> use_baked_props = new List<string>() {"_Baked_AO_Map","_Baked_AO_Intensity"};
                                                                
        // static private string ssao_toggle = "USE_SSAO";
        // static private List<string> use_ssao_props = new List<string>() {"_SSAO_Intensity","_Kernel_Samples", "_Normal_Map_Depth_Str","_KernelRadius","_Bias","_SSAO_Drive","_Glow","_Noise_Bias", "_Noise_Amount"};

        static private PropertyGroup prop_group = new PropertyGroup(
            "USE_AO",
            new List<PropertyGrouping>(){
                new Property("_AO_Color"),

                new PropertyGroup("USE_BAKED_AO", new List<PropertyGrouping>(){
                    new Property("_Baked_AO_Map"), 
                    new Property("_Baked_AO_Intensity")}
                ),

                new PropertyGroup("USE_SSAO", new List<PropertyGrouping>(){
                    new Property("_SSAO_Intensity"), 
                    new Property("_Kernel_Samples"), 
                    new Property("_Normal_Map_Depth_Str"), 
                    new Property("_KernelRadius"), 
                    new Property("_Bias"), 
                    new Property("_SSAO_Drive"), 
                    new Property("_Glow"), 
                    new Property("_Noise_Bias"), 
                    new Property("_Noise_Amount")
                    },
                    MilkySSAORendering.SSAOTransprencyWarning
                )
                
            }
        );

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
            // if (IsEnabledAndDrawSection(gui, materialEditor, ao_toggle, use_ao_props)) {
                
            //     GUI.backgroundColor = MilkySSAOGUI.secondary_color;
            //     EditorGUILayout.BeginVertical(GUI.skin.box);
            //     IsEnabledAndDrawSection(gui, materialEditor, baked_toggle, use_baked_props);
            //     EditorGUILayout.EndVertical();
                
            //     EditorGUILayout.BeginVertical(GUI.skin.box);
            //     IsEnabledAndDrawSection(gui, materialEditor, ssao_toggle, use_ssao_props, MilkySSAORendering.SSAOTransprencyWarning);
            //     EditorGUILayout.EndVertical();

            //     GUI.backgroundColor = MilkySSAOGUI.default_bgColor;
            // }
        }
    }
}


#endif