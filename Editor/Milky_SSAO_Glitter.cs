#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOGlitter : MilkySSAOSection
    {
        static private string toggle = "USE_GLITTER";
        static private List<List<string>> props = new List<List<string>>() {
            new List<string>() {"_Glitter_Mask","_GLITTER_SHAPE", "_Glitter_Density",
                "_Glitter_Aspect",
                "_Glitter_Rotation",
                "_Glitter_Rotation_Jitter",
                "_Glitter_Offset",
                "_Glitter_Size_Jitter",
            },

            new List<string>() {"_Glitter_Anim_Speed",
            },

            new List<string>() {"_Glitter_Glow_Size",
                "_Glitter_Glow_Amt" ,
                "_Glitter_Glow_Anim"
            },


            new List<string>() {"_Glitter_Tint",
            "_Glitter_Glow_Tint",
            "_Glitter_view_angle_influence",
                "_Glitter_Dir_Light_Influence",
                "_Glitter_Specular_Power",
                "_Glitter_Brightness"}
        };
        
        

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            Debug.Log("Drawing glitter");
            if (IsEnabledAndDrawToggle(gui, materialEditor, toggle))
            {
                Color old_color = GUI.backgroundColor;
                foreach (List<string> section in props)
                {
                    GUI.backgroundColor = MilkySSAOGUI.secondary_color;
                    EditorGUILayout.BeginVertical(GUI.skin.box);
                    DrawSection(gui, materialEditor, section);
                    EditorGUILayout.EndVertical();
                    EditorGUILayout.Space(0);
                }
                GUI.backgroundColor = old_color;
            }
        }
    }
}


#endif