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

    static List<IMilkySection> sections = new List<IMilkySection>() {
        new MilkySSAOBasic(),
        new MilkySSAODiffuse(),
        new MilkySSAOAO(),
        new MilkySSAOSpecular(),
        new MilkySSAOMatCap(),
        new MilkySSAOEmission(),
        new MilkySSAOAniso(),
        new MilkySSAOGlitter(),
        new MilkySSAORimLight(),
        new MilkySSAOLighting(),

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

    static readonly (string propName, string noTexKeyword)[] optionalTextureKeywords = new (string, string)[] {
        ("_BumpMap",       "_MILKY_NO_BUMPMAP"),
        ("_HSV_Mask",      "_MILKY_NO_HSV_MASK"),
        ("_MatCapMask",    "_MILKY_NO_MATCAP_MASK"),
        ("_MatCapMask_1",  "_MILKY_NO_MATCAP_MASK_1"),
        ("_EmissionMask",  "_MILKY_NO_EMISSION_MASK"),
        ("_Glitter_Mask",  "_MILKY_NO_GLITTER_MASK"),
        ("_MetallicMap",   "_MILKY_NO_METALLIC_MAP"),
        ("_RoughnessMap",  "_MILKY_NO_ROUGHNESS_MAP"),
    };

    public static void SyncOptionalTextureKeywords(Material mat)
    {
        if (mat == null) return;

        foreach (var entry in optionalTextureKeywords)
        {
            if (!mat.HasProperty(entry.propName)) continue;

            bool hasTexture = mat.GetTexture(entry.propName) != null;
            if (hasTexture)
            {
                if (mat.IsKeywordEnabled(entry.noTexKeyword))
                {
                    mat.DisableKeyword(entry.noTexKeyword);
                }
            }
            else
            {
                if (!mat.IsKeywordEnabled(entry.noTexKeyword))
                {
                    mat.EnableKeyword(entry.noTexKeyword);
                }
            }
        }
    }

    public override void ValidateMaterial(Material material)
    {
        SyncOptionalTextureKeywords(material);
    }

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


    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] _properties)
    {
        properties = _properties;

        MilkySSAOGUI.default_bgColor = GUI.backgroundColor;
        currentMat = materialEditor.target as Material;


        GConfig.Init(currentMat.shader);                
        DrawShaderHeader();   

        // Render section
        foreach (var section in sections)
        {
            section.DrawSection(this, materialEditor);
        }

        // Sync opt-out texture keywords so unassigned optional maps skip GPU texture fetches
        foreach (UnityEngine.Object target in materialEditor.targets)
        {
            SyncOptionalTextureKeywords(target as Material);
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