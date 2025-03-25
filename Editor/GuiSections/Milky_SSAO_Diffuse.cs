#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAODiffuse : MilkySSAOSection
    {
        // static private string diffuse_toggle = "USE_DIFFUSE_SHADING";
        // static private List<List<string>> use_diffuse_props = new List<List<string>>() {
        //     new List<string>() {"_Diffuse_Tint_0",
        //         "_Diffuse_Band_0",
        //         "_Diffuse_Blur_0",
        //         "_Diffuse_Noise_Amt_0", },

        //     new List<string>() {"_Diffuse_Tint_1",
        //         "_Diffuse_Band_1",
        //         "_Diffuse_Blur_1",
        //         "_Diffuse_Noise_Amt_1",},

        //     new List<string>() {"_Diffuse_Tint_2",
        //         "_Diffuse_Band_2" ,
        //         "_Diffuse_Blur_2" ,
        //         "_Diffuse_Noise_Amt_2" ,},

        //     new List<string>() {"_Diffuse_Border",
        //         "_Diffuse_Border_Blur",
        //         "_Diffuse_Boarder_Tint",},

        //     new List<string>() {"DIFFUSE_AFFECTED_BY_SHADOW"},
        // };

        // static private List<string> use_flat_props = new List<string>() {"_Flat_Diffuse_Tint",};

        static private PropertyGroup prop_group = new PropertyGroup(
            "USE_DIFFUSE_SHADING",
            new List<PropertyGrouping>(){

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Diffuse_Tint_0"), 
                    new Property("_Diffuse_Band_0"),
                    new Property("_Diffuse_Blur_0"),
                    new Property("_Diffuse_Noise_Amt_0"),
                    }
                ),

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Diffuse_Tint_1"), 
                    new Property("_Diffuse_Band_1"),
                    new Property("_Diffuse_Blur_1"),
                    new Property("_Diffuse_Noise_Amt_1"),
                    }
                ),

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Diffuse_Tint_2"), 
                    new Property("_Diffuse_Band_2"),
                    new Property("_Diffuse_Blur_2"),
                    new Property("_Diffuse_Noise_Amt_2"),
                    }
                ),

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Diffuse_Border"), 
                    new Property("_Diffuse_Border_Blur"),
                    new Property("_Diffuse_Boarder_Tint"),
                    }
                ),

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("DIFFUSE_AFFECTED_BY_SHADOW"), 
                    }
                ),
            },

            new List<PropertyGrouping>(){
                    new Property("_Flat_Diffuse_Tint"), 
            }
        );


        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
            // if (IsEnabledAndDrawToggle(gui, materialEditor, diffuse_toggle))
            // {
            //     Color old_color = GUI.backgroundColor;
            //     foreach (List<string> section in use_diffuse_props)
            //     {
            //         GUI.backgroundColor = MilkySSAOGUI.secondary_color;
            //         EditorGUILayout.BeginVertical(GUI.skin.box);
            //         DrawSection(gui, materialEditor, section);
            //         EditorGUILayout.EndVertical();
            //     }
            //     GUI.backgroundColor = old_color;
            // }
            // else
            // {
            //     DrawSection(gui, materialEditor, use_flat_props);
            // }
        }
    }
}


#endif