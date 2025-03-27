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

    static List<MilkySSAOSection> sections = new List<MilkySSAOSection>() {
        new MilkySSAOBasic(),
        new MilkySSAODiffuse(),
        new MilkySSAOAO(),
        new MilkySSAOSpecular(),
        new MilkySSAOMatCap(),
        new MilkySSAOEmission(),
        new MilkySSAOAniso(),
        new MilkySSAOGlitter()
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

    public bool BeginStaticSection(ref bool fo_state, string name)
    {
        GUIStyle largeLabelStyle = new GUIStyle(EditorStyles.foldoutHeader);
        largeLabelStyle.fontSize = 15;
        largeLabelStyle.fontStyle = FontStyle.Bold; 
        largeLabelStyle.normal.textColor = Color.white; 

        var rect = EditorGUILayout.GetControlRect();

        fo_state = EditorGUI.BeginFoldoutHeaderGroup(rect, fo_state, name, largeLabelStyle);
        GUI.contentColor = enabled_color;
        EditorGUI.BeginChangeCheck();
        if (fo_state)
            {BeginWindow();}

        return fo_state;
    }

    public bool BeginSection(ref bool fo_state, string name, MilkySSAOSection section, Material mat, MaterialEditor editor)
    {
        GUIStyle largeLabelStyle = new GUIStyle(EditorStyles.foldoutHeader);
        largeLabelStyle.fontSize = 15;
        largeLabelStyle.fontStyle = FontStyle.Bold; 
        largeLabelStyle.normal.textColor = Color.white; 

        // Get rects for header and toggles
        var rect = EditorGUILayout.GetControlRect();
        var toggle_rect = new Rect(rect.x, rect.y, 17f, 18f);

        bool has_toggle = section.HasKeywordToggle();
        bool toggle_value = true;
        bool show_mixed = false; // show mixed values when multiple mats selcted
        
        if (has_toggle)
        {
            // Offset header and change color of header depending if section is enabled or not
            largeLabelStyle.contentOffset = new Vector2(15, 0);
            largeLabelStyle.normal.textColor = KeyWordEnabled(section.GetToggleName()) ? Color.white : header_disabled_color; 

            toggle_value = mat.GetFloat(section.GetToggleName()) == 1;
            
            // need to consume click event if it is over the toggle before the BeginFoldoutHeaderGroup can
            if (Event.current.type == EventType.MouseDown && Event.current.button == 0 && toggle_rect.Contains(Event.current.mousePosition))
            {
                toggle_value = !toggle_value;
                SetShaderKeywordForTargets(editor, section.GetToggleName(), toggle_value);
                Event.current.Use();
            }

            show_mixed = ShouldShowToggleMixedValue(editor, section.GetToggleName());
        }

        // Draw foldout header, color it depending if enabled or if any are enabled if multiple mats selected
        GUI.contentColor = (toggle_value || show_mixed) ? enabled_color : header_disabled_color;
        fo_state = EditorGUI.BeginFoldoutHeaderGroup(rect, fo_state, name, largeLabelStyle);
        GUI.contentColor = enabled_color;

        // Draw toggle
        if (has_toggle) {
            EditorGUI.showMixedValue = show_mixed;
            EditorGUI.Toggle(rect, string.Empty, toggle_value);
            EditorGUI.showMixedValue = false;
        }
        
        // If this section is folded out, draw window
        if (fo_state)
            {BeginWindow();}

        return fo_state;
    }

    public void EndSection(bool fo_state)
    {
        if (fo_state)
            { EndWindow(); }

        EditorGUILayout.EndFoldoutHeaderGroup();
        //EditorGUI.indentLevel--;
        EditorGUILayout.Space(20);
    }

    public void BeginWindow()
    {
        GUI.backgroundColor = MilkySSAOGUI.primary_color;
        EditorGUILayout.BeginVertical(GUI.skin.window);
    }

    public void EndWindow()
    {
        EditorGUILayout.EndVertical();
        GUI.backgroundColor = MilkySSAOGUI.default_bgColor;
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

    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] _properties)
    {
        properties = _properties;

        MilkySSAOGUI.default_bgColor = GUI.backgroundColor;
        currentMat = materialEditor.target as Material;


        // {   // Experimental
        //     bool frozen_shader = material.shader.name != "_equanimity/Milky_SSAO";
        //     if (GUILayout.Button(frozen_shader ? "Use Original Shader" : "Bake Shader"))
        //     {
        //         if (!frozen_shader)
        //         { 
        //             MilkyOptimizer.BakeUniforms(material, properties);
        //             return;
        //         }
        //         else
        //         {
        //             MilkyOptimizer.UseOriginalShader(material);
        //         }
        //     }

        //     if (frozen_shader)
        //     {
        //         foreach (var prop in properties)
        //         {
        //             DrawProperty(materialEditor, prop);
        //         }
        //         return;
        //     }
        // }

        GConfig.Init(currentMat.shader);                
        DrawShaderHeader();   

        // Render section
        foreach (var section in sections)
        {
            if (BeginSection(ref section.fo_state, section.title, section, currentMat, materialEditor))
            {
                section.Draw(this, materialEditor, this.properties);
            }
            EndSection(section.fo_state);
        }
        
        // Render static sections.
        // Static sections are not generic enough to be rendered through MilkySSAOSection drawing
        if (BeginStaticSection(ref fo_render, "Rendering"))
        {
            MilkySSAORendering.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_render);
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