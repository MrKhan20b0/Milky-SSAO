#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;
using Path = System.IO.Path;
using File = System.IO.File;
using Newtonsoft.Json.Linq;

namespace Equanimity
{
        
public sealed class MilkySSAOGUI : ShaderGUI
{

    static public bool fo_render = true;

    static public Color secondary_color = new Color(0.9f,0.8f,0.8f, 1f);  
    static public Color primary_color = new Color(0.9f,0.85f,0.85f, 1f);  
    static public Color default_bgColor;
    static public Color text_disabled_color = new Color(0.45f, 0.45f, 0.45f);
    static public Color header_disabled_color = new Color(0.75f, 0.75f, 0.75f);
    static public Color enabled_color = new Color(1f, 1f, 1f);


    // TODO: need a mapping from a materials properties name to its actula display name.
    static private Dictionary<string, string> propNameToDisplayName = new Dictionary<string, string>();

    static private bool sections_built = false;
    static List<IMilkySection> sections = new List<IMilkySection>() {
        new MilkySSAOBasic(),
        new MilkySSAODiffuse(),
        new MilkySSAOAO(),
        new MilkySSAOSpecular(),
        new MilkySSAOMatCap(),
        new MilkySSAOEmission(),
        new MilkySSAOAniso(),
        new MilkySSAOGlitter(),

        new MilkySSAORendering()
    };

    private MaterialProperty[] properties;
    private Material currentMat;

    public MaterialProperty GetProp(string name)
    {
        return FindProperty(name, this.properties, false);
    }

    public bool KeyWordEnabled(string keyword)
    {
        return currentMat.IsKeywordEnabled(keyword);
    }

    public void SetShaderKeywordForTargets(MaterialEditor editor, string keyword, bool enable)
    {
        foreach (Material mat in editor.targets)
        {
            mat.SetFloat(keyword, enable ? 1 : 0);
            if (enable)
            {
                mat.EnableKeyword(keyword);
            }
            else
            {
                mat.DisableKeyword(keyword);
            }
        }
    }

    public bool ShouldShowToggleMixedValue(MaterialEditor editor, string keyword)
    {
        float value = (editor.targets[0] as Material).GetFloat(keyword);
        foreach (Material mat in editor.targets)
        {
            if (value != mat.GetFloat(keyword))
            {
                return true;
            }
        }
        return false;
    }



    public void DrawShaderHeader()
    {
        GUIStyle largeLabelStyle = new GUIStyle(GUI.skin.label);
        largeLabelStyle.fontSize = 15; // Set the font size to 40 (you can adjust this value)
        largeLabelStyle.fontStyle = FontStyle.Bold; // Optional: set the font style to bold
        largeLabelStyle.alignment = TextAnchor.MiddleCenter;
        largeLabelStyle.normal.textColor = MilkySSAOGUI.secondary_color;

        Rect rect = EditorGUILayout.GetControlRect();
        if (rect.Contains(Event.current.mousePosition))
        {
            // On mouse hover, make the header white
            largeLabelStyle.normal.textColor = Color.white;

            // On click, open up github page
            if (Event.current.type == EventType.MouseDown)
            {
                Application.OpenURL(GConfig.github_url);
            }
        }
        
        EditorGUI.LabelField(rect, $"Milky SSAO    {GConfig.version}", largeLabelStyle);
    }

    // public override void ValidateMaterial(Material material)
    // {
    //     /*
    //         When any texture import settings are changed, this function is called.
    //         Force sRGB check for all texture drawers in case a texuture import 
    //         settings were changed.
    //     */
    //     //GConfig.force_texture_sRGB_check = true;
    // }

    public static void BeginWindow()
    {
        GUI.backgroundColor = MilkySSAOGUI.primary_color;
        EditorGUILayout.BeginVertical(GUI.skin.window);
    }

    public static void EndWindow()
    {
        EditorGUILayout.EndVertical();
        GUI.backgroundColor = MilkySSAOGUI.default_bgColor;
    }

    private void ExperimentalBakeUniforms(Material material, MaterialEditor materialEditor)
    {
        bool frozen_shader = material.shader.name != "_equanimity/Milky_SSAO";
        if (GUILayout.Button(frozen_shader ? "Use Original Shader" : "Bake Shader"))
        {
            if (!frozen_shader)
            { 
                MilkyOptimizer.BakeUniforms(material, properties);
                return;
            }
            else
            {
                MilkyOptimizer.UseOriginalShader(material);
            }
        }

        if (frozen_shader)
        {
            foreach (var prop in properties)
            {
                DrawProperty(materialEditor, prop);
            }
            return;
        }
    }

    private void BuildSections()
    {
        if (!sections_built)
        {
            foreach (var p in properties)
            {
                int path_idx = p.displayName.IndexOf('$');
                int conditional_path_idx = p.displayName.IndexOf('?');

                List<string> path = null;
                List<string> conditonal_path = null;
                
                // A path exists for this prop
                if (path_idx > -1)
                {
                    // a conditional path exists for this prop
                    if (conditional_path_idx > -1)
                    {
                        path = p.displayName.Substring(path_idx + 1, conditional_path_idx).Split('/').ToList();
                        conditonal_path = p.displayName.Substring(conditional_path_idx + 1).Split('/').ToList();
                    }
                    else
                    {
                        path = p.displayName.Substring(path_idx + 1).Split('/').ToList();
                    }

                    propNameToDisplayName.Add(prop.name, prop.displayName.Substring(0, path_idx));

                    foreach (var s in sections)
                    {
                        if (s.title == path[0])
                        {
                            s.AddProperty(p, path);
                            if (conditonal_path != null) {
                                s.AssigneToggleToGroup(p, conditonal_path);
                            }
                        }
                    }
                }
                else
                {
                    propNameToDisplayName.Add(prop.name, prop.displayName);
                }
            }

            sections_built = true;
        }
    }


    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] _properties)
    {
        properties = _properties;

        MilkySSAOGUI.default_bgColor = GUI.backgroundColor;
        currentMat = materialEditor.target as Material;


        GConfig.Init(currentMat.shader);

        BuildSections()

        DrawShaderHeader();   

        // Render section
        foreach (var section in sections)
        {
            section.DrawSection(this, materialEditor);
        }
        
        return;
    }

    public void DrawProperty(MaterialEditor materialEditor, MaterialProperty prop)
    {
        if ((prop.flags & MaterialProperty.PropFlags.HideInInspector) == 0)
        {
            materialEditor.ShaderProperty(prop, prop.displayName);
        }
    }
}
}
#endif