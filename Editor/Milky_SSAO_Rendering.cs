#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAORendering : MilkySSAOSection
    {
        // Mirror of RenderQueue, but has additional queues
        enum ExtRenderQueue
        {
            Geometry = RenderQueue.Geometry,
            Transparent = RenderQueue.Transparent,
            SSAO_Transparent = RenderQueue.AlphaTest + 50,
        }

        static private List<List<string>> props = new List<List<string>>() {
            new List<string>() {
                "_Cull",
                "_ZClip",
                "_ZWrite",
                "_ZTest",
            },
            new List<string>() {
                "_SourceBlend",
                "_DestinationBlend",
            },
        };

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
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

            {   // Draw render queue
                GUI.backgroundColor = MilkySSAOGUI.secondary_color;
                EditorGUILayout.BeginVertical(GUI.skin.box);
                materialEditor.RenderQueueField();
                EditorGUILayout.EndVertical();
            }

            EditorGUILayout.HelpBox("This is a custom notice message!", MessageType.Warning);

            {
                // string[] presets    = new string[2] {"Opaque", "Transparent"};
                // int selection = -1;
                // EditorGUI.BeginChangeCheck();
                // selection = EditorGUILayout.Popup("Render Presets", selection, presets);
                // if (EditorGUI.EndChangeCheck())
                // {
                //     Material mat = materialEditor.target as Material;
                //     switch(selection) 
                //     {
                //         case 0: // Opaque
                //             mat.SetFloat("_SourceBlend", 1);
                //             mat.SetFloat("_DestinationBlend", 0);
                //             mat.renderQueue = (int) RenderQueue.Geometry;
                //             Debug.Log("GEOME");
                //             break;
                //         case 1: // Transparent

                //             Debug.Log("Transparent");
                //             break;
                //         default:
                //             Debug.LogError($"Unknown render preset selected. Recieved {selection}");
                //             break;
                //     }
                // }

                Rect position = EditorGUILayout.GetControlRect();
                if (EditorGUI.DropdownButton(position, new GUIContent("Render Mode Presets"), FocusType.Passive))
                {
                    void LoadRenderPreset(object mode)
                    {
                        Material mat = materialEditor.target as Material;
                        switch(mode) 
                        {
                            case ExtRenderQueue.Geometry: // Opaque
                                mat.SetFloat("_SourceBlend", 1);
                                mat.SetFloat("_DestinationBlend", 0);
                                mat.SetFloat("_Cull", 2);
                                mat.renderQueue = (int) mode;
                                Debug.Log("GEOME");
                                break;
                            case ExtRenderQueue.SSAO_Transparent:
                            case ExtRenderQueue.Transparent: // Transparent
                                mat.SetFloat("_SourceBlend", 5);
                                mat.SetFloat("_DestinationBlend", 10);
                                mat.SetFloat("_Cull", 2);
                                mat.renderQueue = (int) mode;
                                Debug.Log("Transparent");
                                break;

                            default:
                                Debug.LogError($"Unknown render preset selected. Recieved {mode}");
                                break;
                        }
                    }

                    GenericMenu menu = new GenericMenu();
                    menu.AddItem(new GUIContent("Opaque"),      false, LoadRenderPreset, ExtRenderQueue.Geometry);
                    menu.AddItem(new GUIContent("Transparent"), false, LoadRenderPreset, ExtRenderQueue.Transparent);
                    menu.AddItem(new GUIContent("SSAO Transparent"), false, LoadRenderPreset, ExtRenderQueue.SSAO_Transparent);
                    menu.DropDown(position);
                }
            }
            GUI.backgroundColor = old_color;
        }

    }
}


#endif