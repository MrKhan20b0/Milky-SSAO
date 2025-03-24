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
        static private List<string> props = new List<string>() {"_MainTex", "_MainTex_Tint", "_BumpMap"};

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            // MaterialProperty mainTex = gui.GetProp("_MainTex");
            // MaterialProperty mainTex_Tint = gui.GetProp("_MainTex_Tint");
            // MaterialProperty normal = gui.GetProp("_BumpMap");
            
            // gui.DrawSingleLineTexColor(materialEditor, mainTex, mainTex_Tint);
            // gui.DrawSingleLineTex(materialEditor, normal);
            // //gui.DrawProperty(materialEditor, gui.GetProp("_TransparencyHarshness"));

            DrawSection(gui, materialEditor, props);
        }
    }
}


#endif