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
        
public class MilkySSAOGUI : ShaderGUI
{

    static public bool fo_render = true;

    static public Color secondary_color = new Color(0.9f,0.8f,0.8f, 1f);  
    static public Color primary_color = new Color(0.9f,0.85f,0.85f, 1f);  
    static public Color default_bgColor;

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

    public MaterialProperty GetProp(string name)
    {
        return FindProperty(name, this.properties, false);
    }

    public bool BeginSection(ref bool fo_state, string name, MilkySSAOSection section, Material mat)
    {
        // GUIStyle largeLabelStyle = new GUIStyle(EditorStyles.foldoutHeader);
        // largeLabelStyle.fontSize = 15;
        // largeLabelStyle.fontStyle = FontStyle.Bold; 
        // largeLabelStyle.normal.textColor = Color.white; 


        // fo_state = EditorGUILayout.BeginFoldoutHeaderGroup(fo_state, name, largeLabelStyle);

        // EditorGUI.BeginChangeCheck();
        // if (fo_state)
        //     {BeginWindow();}
        // return fo_state;

        var rect = EditorGUILayout.GetControlRect();
        var toggle_rect = new Rect(rect.x + 8f, rect.y + 7f, 13f, 13f);

        bool toggle_value = mat.GetFloat(section.GetToggleName()) == 1;

        if (Event.current.type == EventType.MouseDown && Event.current.button == 0 && toggle_rect.Contains(Event.current.mousePosition))
        {
            toggle_value = !toggle_value;
            mat.SetFloat(section.GetToggleName(), toggle_value ? 1 : 0);
            if (toggle_value)
            {
                mat.EnableKeyword(section.GetToggleName());
            }
            else
            {
                mat.DisableKeyword(section.GetToggleName());
            }
            Event.current.Use();
        }
		

        var style = new GUIStyle(EditorStyles.miniButton)
            {
                contentOffset = new Vector2(22, 0),
                fixedHeight = 27,
                alignment = TextAnchor.MiddleLeft,
            };

        if (GUI.Button(rect, new GUIContent(name), style))
        {
            fo_state = !fo_state;
        }
        
			
        EditorGUI.Toggle(toggle_rect, string.Empty, toggle_value);
        
        EditorGUILayout.Space();
        return fo_state;
    }

    public void EndSection(bool fo_state)
    {
        // if (fo_state)
        //     { EndWindow(); }

        // EditorGUILayout.EndFoldoutHeaderGroup();
        // //EditorGUI.indentLevel--;
        // EditorGUI.EndChangeCheck();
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
        largeLabelStyle.normal.textColor = Color.white; // Optional: change the text color
        largeLabelStyle.alignment = TextAnchor.MiddleCenter;
        largeLabelStyle.normal.textColor = MilkySSAOGUI.secondary_color;

        // Use the custom style to display a large label
        EditorGUILayout.BeginVertical();
        GUILayout.FlexibleSpace();
        EditorGUILayout.LabelField($"Milky SSAO    {GConfig.version}", largeLabelStyle);
        GUILayout.FlexibleSpace();
        EditorGUILayout.EndVertical();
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
        Material material = materialEditor.target as Material;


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

        GConfig.Init(material.shader);                
        DrawShaderHeader();   

        // Render section
        foreach (var section in sections)
        {
            if (BeginSection(ref section.fo_state, section.title, section, material))
            {
                section.Draw(this, materialEditor, this.properties);
            }
            EndSection(section.fo_state);
        }
        
        // Render static sections.
        // Static sections are not generic enough to be rendered through MilkySSAOSection drawing
        // if (BeginSection(ref fo_render, "Rendering"))
        // {
        //     MilkySSAORendering.Draw(this, materialEditor, this.properties);
        // }
        // EndSection(fo_render);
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