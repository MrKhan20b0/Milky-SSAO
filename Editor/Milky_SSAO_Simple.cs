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

    static public bool foldout_Test {get; set;}
    static public bool fo_ao = true;
    static public bool fo_basic = true;
    static public bool fo_diffuse = true;
    static public bool fo_spec = true;
    static public bool fo_matcap = true;
    static public bool fo_emiss = true;
    static public bool fo_aniso = true;

    private MaterialProperty[] properties;

    public MaterialProperty GetProp(string name)
    {
        return FindProperty(name, properties, false);
    }

    static MaterialProperty FindAndRemoveProperty(string propertyName, List<MaterialProperty> propertyList)
    {
        return FindAndRemoveProperty(propertyName, propertyList, false);
    }
 
    static MaterialProperty FindAndRemoveProperty(string propertyName, List<MaterialProperty> propertyList, bool propertyIsMandatory)
    {
        for (var i = 0; i < propertyList.Count; i++)
            if (propertyList[i] != null && propertyList[i].name == propertyName)
            {
                var property = propertyList[i];
                propertyList.RemoveAt(i);
                return property;
            }
 
 
        // We assume all required properties can be found, otherwise something is broken
        if (propertyIsMandatory)
            throw new ArgumentException("Could not find MaterialProperty: '" + propertyName + "', Num properties: " + propertyList.Count);
        return null;
    }

    static void RemoveIfDisabled(string propertyName, string[] proppertiesToRemove, List<MaterialProperty> propertyList, Material targetMat) {
        if (targetMat.GetFloat(propertyName) == 0) {
            foreach (string s in proppertiesToRemove) {
                FindAndRemoveProperty(s, propertyList);
            } 
        }
    }

    static void RemoveIfEnabled(string propertyName, string[] proppertiesToRemove, List<MaterialProperty> propertyList, Material targetMat) {
        if (targetMat.GetFloat(propertyName) == 1) {
            foreach (string s in proppertiesToRemove) {
                FindAndRemoveProperty(s, propertyList);
            } 
        }
    }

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

    public bool BeginSection(ref bool fo_state, string name)
    {
        fo_state = EditorGUILayout.BeginFoldoutHeaderGroup(fo_state, name, EditorStyles.foldoutHeader);
        EditorGUI.indentLevel++;
        EditorGUI.BeginChangeCheck();
        return fo_state;
    }

    public void EndSection()
    {
        EditorGUILayout.EndFoldoutHeaderGroup();
        EditorGUI.indentLevel--;
        EditorGUI.EndChangeCheck();
        EditorGUILayout.Space(20);
    }

    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] _properties)
    {
        properties = _properties;
        Material targetMat = materialEditor.target as Material;
        List<MaterialProperty> propertyList = new List<MaterialProperty>(_properties);


        if (BeginSection(ref fo_basic, "Main Textures & Tint"))
        {
            MilkySSAOBasic.Draw(this, materialEditor, this.properties);
        }
        EndSection();

        if (BeginSection(ref fo_diffuse, "Diffuse Shading"))
        {
            MilkySSAODiffuse.Draw(this, materialEditor, this.properties);
            
        }
        EndSection();

        if (BeginSection(ref fo_ao, "Ambient Occlusion"))
        {
            MilkySSAOAO.Draw(this, materialEditor, this.properties);
            
        }
        EndSection();

        if (BeginSection(ref fo_spec, "Metallic and Specular"))
        {
            MilkySSAOSpecular.Draw(this, materialEditor, this.properties);
            
        }
        EndSection();

        if (BeginSection(ref fo_matcap, "Mat Cap"))
        {
            MilkySSAOMatCap.Draw(this, materialEditor, this.properties);
            
        }
        EndSection();

        if (BeginSection(ref fo_emiss, "Emissions"))
        {
            MilkySSAOEmission.Draw(this, materialEditor, this.properties);
            
        }
        EndSection();

        if (BeginSection(ref fo_aniso, "Anisotropic Specular"))
        {
            MilkySSAOAniso.Draw(this, materialEditor, this.properties);
            
        }
        EndSection();
        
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