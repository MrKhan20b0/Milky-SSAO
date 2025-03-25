#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOAniso : MilkySSAOSection
    {
        static private string anio_toggle = "USE_ANISO";
        static private List<List<string>> use_aniso_props = new List<List<string>>() {
            new List<string>() {
                "_Anisio_Rotation_0"
            },

            new List<string>() {
                "_Anisio_Band_0" ,
                "_Anisio_Range_0",
            },

            new List<string>() {
                "_Anisio_Band_1",
                "_Anisio_Range_1",
            },

            new List<string>() {
                "_Anisio_Tint_0",
                "_Anisio_Tint_1",
            },

            new List<string>() {
                "_Anisio_Amt"
            },

        };

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            if (IsEnabledAndDrawToggle(gui, materialEditor, anio_toggle))
            {
                foreach (List<string> section in use_aniso_props)
                {
                    DrawSection(gui, materialEditor, section);
                    EditorGUILayout.Space(10);
                }
            }
        }
    }
}


#endif