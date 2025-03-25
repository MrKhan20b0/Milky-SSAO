#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOBasic : MilkySSAOSection
    {
        //static private List<string> props = new List<string>() {"_MainTex", "_MainTex_Tint", "_BumpMap"};

        static private PropertyGroup prop_group = new PropertyGroup(
            new List<PropertyGrouping>(){
                    new Property("_MainTex"), 
                    new Property("_MainTex_Tint"),
                    new Property("_BumpMap"),
            }
        );


        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
            //DrawSection(gui, materialEditor, props);
        }
    }
}


#endif