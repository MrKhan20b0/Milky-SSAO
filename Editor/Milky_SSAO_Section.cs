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