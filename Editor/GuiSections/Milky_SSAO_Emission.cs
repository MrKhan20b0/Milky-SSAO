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
        // static private string emission_toggle = "USE_EMISION";
        // static private List<string> use_emission_props = new List<string>() {
        //     "_Emmission_Tint" ,
        //     "_EmissionMap" ,
        //     "_EmissionMask",
        // };

        static private PropertyGroup prop_group = new PropertyGroup(
            "USE_EMISION",
            new List<PropertyGrouping>(){
                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Emmission_Tint"), 
                    new Property("_EmissionMap"),
                    new Property("_EmissionMask"),
                    }
                )}
        );


        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
            //IsEnabledAndDrawSection(gui, materialEditor, emission_toggle, use_emission_props);
        }
    }
}


#endif