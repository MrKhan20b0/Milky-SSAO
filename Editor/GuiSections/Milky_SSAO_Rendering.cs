#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAORendering : MilkyStaticSection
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
                "_BlendOp"
            },
        };

        static public void SSAOTransprencyWarning(object _matEditor)
        {
            MaterialEditor matEditer = _matEditor as MaterialEditor;
            Material mat = matEditer.target as Material;
            // TODO: Keywords should be read into a object at start of GUI, easier to change toggle names int he future
            if (mat.GetFloat("USE_AO") == 1 && mat.GetFloat("USE_SSAO") == 1 && mat.renderQueue > (int) ExtRenderQueue.SSAO_Transparent) {
                EditorGUILayout.HelpBox(@"Screen Space Ambient Occlusion will not as intended with transparent materials.
                                          Use ""SSAO_Transparent"" preset instead", MessageType.Warning);
            }
        }

        protected override void DrawStaticContent(MilkySSAOGUI gui, MaterialEditor materialEditor)
        {
            Color old_color = GUI.backgroundColor;

            Material mat = materialEditor.target as Material;
            SSAOTransprencyWarning(materialEditor);

            {   // Render Presets

                Rect position = EditorGUILayout.GetControlRect();
                if (EditorGUI.DropdownButton(position, new GUIContent("Render Mode Presets"), FocusType.Passive))
                {
                    void LoadRenderPreset(object mode)
                    {
                        switch(mode) 
                        {
                            case ExtRenderQueue.Geometry: // Opaque
                                mat.SetFloat("_SourceBlend", 1);
                                mat.SetFloat("_DestinationBlend", 0);
                                mat.SetFloat("_Cull", 2);
                                mat.SetFloat("_BlendOp", 0);
                                mat.renderQueue = (int) mode;
                                break;
                            case ExtRenderQueue.SSAO_Transparent: // SSAO Transparent - same as transparent just render queue = 2500
                            case ExtRenderQueue.Transparent:      // Transparent
                                mat.SetFloat("_SourceBlend", 5);
                                mat.SetFloat("_DestinationBlend", 10);
                                mat.SetFloat("_Cull", 2);
                                mat.SetFloat("_BlendOp", 0);
                                mat.renderQueue = (int) mode;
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

            GUI.backgroundColor = old_color;
        }

    }
}


#endif