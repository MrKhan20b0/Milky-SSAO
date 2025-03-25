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
        //  static private string matcap_toggle = "USE_MATCAP";
        // static private List<string> use_matcap_props = new List<string>() {
        //     "_MatCap_Tint" ,
        //     "_MatCapMap" ,
        //     "_MatCapMask",
        // };

        static private PropertyGroup prop_group = new PropertyGroup(
            "USE_MATCAP",
            new List<PropertyGrouping>(){
                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_MatCap_Tint"), 
                    new Property("_MatCapMap"),
                    new Property("_MatCapMask"),
                    }
                )}
        );

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
            //IsEnabledAndDrawSection(gui, materialEditor, matcap_toggle, use_matcap_props);
        }
    }
}


#endif