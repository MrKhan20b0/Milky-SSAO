#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;
using Path = System.IO.Path;
using Directory = System.IO.Directory;

namespace Equanimity
{
    public class MilkySSAOBasic : MilkySection
    {
        //static private List<string> props = new List<string>() {"_MainTex", "_MainTex_Tint", "_BumpMap"};
        public MilkySSAOBasic() {
            title = "Primary Textures";

            prop_group = new PropertyGroup(
                new List<PropertyGrouping>(){
                        new Property("_MainTex"), 
                        new Property("_MainTex_Tint"),
                        new Property("OKLAB_HSV_SHIFT"),
                        new PropertyGroup("OKLAB_HSV_SHIFT", new List<PropertyGrouping>(){
                                new Property("_HSV_Mask"),
                                new Property("_Hue_Shift"),
                                new Property("_Saturation_Shift"),
                                new Property("_Value_Shift")
                            },
                            ShowBakeHSVButton
                        ),
                        new Property("_BumpMap"),
                }
            );
        }

        static public void ShowBakeHSVButton(object _matEditor)
        {
            Material mat = (_matEditor as MaterialEditor).target as Material; 
            if (mat.GetFloat("OKLAB_HSV_SHIFT") == 1){
                if (GUILayout.Button("Bake HSV & Tint into new texture"))
                {
                    Debug.LogError("Not implemented!");
                    MilkyUtils.BakeHSVIntoNewTexture(_matEditor as MaterialEditor);
                }
                EditorGUILayout.HelpBox(@"Baking HSV & Tint changes into a new texture is recommended!", MessageType.Info);
            }
        }
    }
}


#endif