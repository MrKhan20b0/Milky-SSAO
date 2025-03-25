#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOSection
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

        public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties) { }

        public static bool IsEnabledAndDrawSection(MilkySSAOGUI gui, 
                                                   MaterialEditor materialEditor, 
                                                   string name, 
                                                   List<string> props, 
                                                   Action<object> warning = null)
        {
            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(name);
            gui.DrawProperty(materialEditor, prop);

            // For this enabled portion, check and display any warning messages
            if (warning != null)
            {
                warning(materialEditor.target);
            }

            bool enabled = targetMat.GetFloat(name) == 1;
            if (enabled)
            {
                foreach (string s in props)
                {
                    prop = gui.GetProp(s);
                    gui.DrawProperty(materialEditor, prop);
                }
            }

            //EditorGUILayout.Space(10);
            return enabled;
        }

        public static bool IsEnabledAndDrawToggle(MilkySSAOGUI gui, MaterialEditor materialEditor, string name)
        {
            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(name);
            gui.DrawProperty(materialEditor, prop);

            return targetMat.GetFloat(name) == 1;
        }

        public static void DrawSection(MilkySSAOGUI gui, MaterialEditor materialEditor, List<string> props)
        {
            foreach (string s in props)
            {
                MaterialProperty prop = gui.GetProp(s);
                gui.DrawProperty(materialEditor, prop);
            }
            
        }
    }
}


#endif