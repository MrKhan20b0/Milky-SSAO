#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;

namespace Equanimity
{
public class MilkySSAOGUI : ShaderGUI
{

    // public sealed class SingletonConfig
    // {
    //     private static readonly SingletonConfig instance = new SingletonConfig();

    //     // Explicit static constructor to tell C# compiler
    //     // not to mark type as beforefieldinit
    //     static SingletonConfig()
    //     {
    //     }

    //     private SingletonConfig()
    //     {
    //         Debug.Log("I AM HERE");
    //     }

    //     public static SingletonConfig Instance
    //     {
    //         get
    //         {
    //             return instance;
    //         }
    //     }
    // }


    static public bool foldout_Test {get; set;}
    static public bool fo_ao = true;
    static public bool fo_basic = true;
    static public bool fo_diffuse = true;
    static public bool fo_spec = true;
    static public bool fo_matcap = true;
    static public bool fo_emiss = true;
    static public bool fo_aniso = true;
    static public bool fo_glitt = true;

    static public Color secondary_color = new Color(0.9f,0.8f,0.8f, 1f);  
    static public Color primary_color = new Color(0.9f,0.85f,0.85f, 1f);  
    static public Color default_bgColor;


    private MaterialProperty[] properties;

    public MaterialProperty GetProp(string name)
    {
        return FindProperty(name, this.properties, false);
    }

    // static MaterialProperty FindAndRemoveProperty(string propertyName, List<MaterialProperty> propertyList)
    // {
    //     return FindAndRemoveProperty(propertyName, propertyList, false);
    // }
 
    // static MaterialProperty FindAndRemoveProperty(string propertyName, List<MaterialProperty> propertyList, bool propertyIsMandatory)
    // {
    //     for (var i = 0; i < propertyList.Count; i++)
    //         if (propertyList[i] != null && propertyList[i].name == propertyName)
    //         {
    //             var property = propertyList[i];
    //             propertyList.RemoveAt(i);
    //             return property;
    //         }
 
 
    //     // We assume all required properties can be found, otherwise something is broken
    //     if (propertyIsMandatory)
    //         throw new ArgumentException("Could not find MaterialProperty: '" + propertyName + "', Num properties: " + propertyList.Count);
    //     return null;
    // }

    // static void RemoveIfDisabled(string propertyName, string[] proppertiesToRemove, List<MaterialProperty> propertyList, Material targetMat) {
    //     if (targetMat.GetFloat(propertyName) == 0) {
    //         foreach (string s in proppertiesToRemove) {
    //             FindAndRemoveProperty(s, propertyList);
    //         } 
    //     }
    // }

    // static void RemoveIfEnabled(string propertyName, string[] proppertiesToRemove, List<MaterialProperty> propertyList, Material targetMat) {
    //     if (targetMat.GetFloat(propertyName) == 1) {
    //         foreach (string s in proppertiesToRemove) {
    //             FindAndRemoveProperty(s, propertyList);
    //         } 
    //     }
    // }

    public void DrawGlobalMaps(MaterialEditor materialEditor, MaterialProperty[] properties)
    {
        GUILayout.Label("Main Maps", EditorStyles.boldLabel);
        bool show = EditorGUILayout.BeginFoldoutHeaderGroup(true, "status");
        
        if (show){
        MaterialProperty mainTex = FindProperty("_MainTex", properties);
		GUIContent albedoLabel = new GUIContent(mainTex.displayName);

        MaterialProperty tint = FindProperty("_MainTex_Tint", properties);
		materialEditor.TexturePropertySingleLine(albedoLabel, mainTex, tint);

        MaterialProperty normalTex = FindProperty("_BumpMap", properties);
		GUIContent normalLabel = new GUIContent(normalTex.displayName);

		materialEditor.TexturePropertySingleLine(normalLabel, normalTex);
        }
        EditorGUILayout.EndFoldoutHeaderGroup();
    }

    public void DrawSingleLineTex(MaterialEditor materialEditor, MaterialProperty property)
    {
		GUIContent label = new GUIContent(property.displayName);
        //MaterialProperty tint = FindProperty("_MainTex_Tint", properties);

		materialEditor.TexturePropertySingleLine(label, property);
    }

    public void DrawSingleLineTexColor(MaterialEditor materialEditor, MaterialProperty property1, MaterialProperty property2)
    {
        GUIContent label = new GUIContent(property1.displayName);
		materialEditor.TexturePropertySingleLine(label, property1, property2);
    }

    public bool BeginSection(ref bool fo_state, string name)
    {
        GUIStyle largeLabelStyle = new GUIStyle(EditorStyles.foldoutHeader);
        largeLabelStyle.fontSize = 15;
        largeLabelStyle.fontStyle = FontStyle.Bold; 
        largeLabelStyle.normal.textColor = Color.white; 


        fo_state = EditorGUILayout.BeginFoldoutHeaderGroup(fo_state, name, largeLabelStyle);

        EditorGUI.BeginChangeCheck();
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
        EditorGUI.EndChangeCheck();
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
        EditorGUILayout.LabelField($"Milky SSAO", largeLabelStyle);
        GUILayout.FlexibleSpace();
        EditorGUILayout.EndVertical();
    }

    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] _properties)
    {
        properties = _properties;

        MilkySSAOGUI.default_bgColor = GUI.backgroundColor;
// Get the material associated with the shader
        Material material = materialEditor.target as Material;
        //Debug.Log(material.shader);

        
        DrawShaderHeader();
  
        
        if (BeginSection(ref fo_basic, "Main Textures & Tint"))
        {
            MilkySSAOBasic.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_basic);
        

        if (BeginSection(ref fo_diffuse, "Diffuse Shading"))
        {
            MilkySSAODiffuse.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_diffuse);

        if (BeginSection(ref fo_ao, "Ambient Occlusion"))
        {
            MilkySSAOAO.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_ao);

        if (BeginSection(ref fo_spec, "Metallic and Specular"))
        {
            MilkySSAOSpecular.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_spec);

        if (BeginSection(ref fo_matcap, "Mat Cap"))
        {
            MilkySSAOMatCap.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_matcap);

        if (BeginSection(ref fo_emiss, "Emissions"))
        {
            MilkySSAOEmission.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_emiss);

        if (BeginSection(ref fo_aniso, "Anisotropic Specular"))
        {
            MilkySSAOAniso.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_aniso);


        if (BeginSection(ref fo_glitt, "Glitter"))
        {
            Debug.Log("Drawing glitter from gui");
            MilkySSAOGlitter.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_glitt);
        
        return;
    }

    public void DrawProperty(MaterialEditor materialEditor, MaterialProperty prop)
    {
        if (prop.type == MaterialProperty.PropType.Texture)
        {
            DrawSingleLineTex(materialEditor, prop);
        }
        else
        {
            materialEditor.ShaderProperty(prop, prop.displayName);
        }
    }
}
}
#endif