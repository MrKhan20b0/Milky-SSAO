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
        // static private string specular_toggle = "USE_PBR_SPECULAR";
        // static private List<string> use_specular_props = new List<string>() {
        //     "_MetallicMap" ,
        //     "_Metallic" ,
        //     "USE_GEOMETRIC_ROUGHNESS",
        //     "_RoughnessMap" ,
        //     "_Roughness" ,
        //     "INVERT_ROUGHNESS" ,
        //     "_Specular_Str",
        //     "_Specular_Tint"
        // };

        static private PropertyGroup prop_group = new PropertyGroup(
            "USE_PBR_SPECULAR",
            new List<PropertyGrouping>(){

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_MetallicMap"), 
                    new Property("_Metallic"),
                }),

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("USE_GEOMETRIC_ROUGHNESS"),
                    new Property("_RoughnessMap"),
                    new Property("_Roughness"), 
                    new Property("INVERT_ROUGHNESS"),
                }),

                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Specular_Str"),
                    new Property("_Specular_Tint"),
                })
            }
        );


        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
            //IsEnabledAndDrawSection(gui, materialEditor, specular_toggle, use_specular_props);
        }
    }
}


#endif