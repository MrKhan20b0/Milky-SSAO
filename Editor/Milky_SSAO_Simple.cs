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

    static Dictionary<string, List<string>> ParamGroups = new Dictionary<string, List<string>>
    {
        { "USE_AO",  new List<string>() {"_SSAO_Intensity","_AO_Color", "_Baked_AO_Map","_Baked_AO_Intensity","_Normal_Map_Depth_Str",
                                         "_KernelRadius","_Bias","_Glow", "_Noise_Bias","_Noise_Amount","_SSAO_Drive","_Kernel_Samples","USE_SSAO","USE_BAKED_AO"} },

    };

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



    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] properties)
    {
        Material targetMat = materialEditor.target as Material;
        List<MaterialProperty> propertyList = new List<MaterialProperty>(properties);

        RemoveIfDisabled("USE_AO", new[]{
                                         "_SSAO_Intensity",
                                         "_AO_Color",
                                         "_Baked_AO_Map",
                                         "_Baked_AO_Intensity",
                                         "_Normal_Map_Depth_Str",
                                         "_KernelRadius",
                                         "_Bias",
                                         "_Glow",
                                         "_Noise_Bias",
                                         "_Noise_Amount",
                                         "_SSAO_Drive",
                                         "_Kernel_Samples",
                                         "USE_SSAO",
                                         "USE_BAKED_AO"
                                        }, propertyList, targetMat);


        RemoveIfDisabled("USE_BAKED_AO", new[]{
                                         "_Baked_AO_Map",
                                         "_Baked_AO_Intensity",
                                        }, propertyList, targetMat);

        RemoveIfDisabled("USE_SSAO", new[]{
                                         "_SSAO_Intensity",
                                         "_Normal_Map_Depth_Str",
                                         "_KernelRadius",
                                         "_Bias",
                                         "_Glow",
                                         "_Noise_Bias",
                                         "_Noise_Amount",
                                         "_SSAO_Drive",
                                         "_Kernel_Samples",
                                        }, propertyList, targetMat);

        RemoveIfDisabled("USE_DIFFUSE_SHADING", new[]{"_Diffuse_Tint_0",
                                                        "_Diffuse_Band_0",
                                                        "_Diffuse_Blur_0",
                                                        "_Diffuse_Noise_Amt_0",
                                                        "_Diffuse_Tint_1",
                                                        "_Diffuse_Band_1",
                                                        "_Diffuse_Blur_1",
                                                        "_Diffuse_Noise_Amt_1",
                                                        "_Diffuse_Tint_2",
                                                        "_Diffuse_Band_2",
                                                        "_Diffuse_Blur_2",
                                                        "_Diffuse_Noise_Amt_2",
                                                        "_Diffuse_Border",
                                                        "_Diffuse_Border_Blur",
                                                        "_Diffuse_Boarder_Tint",
                                                        "DIFFUSE_AFFECTED_BY_SHADOW"
                                                    }, propertyList, targetMat);

        RemoveIfEnabled("USE_DIFFUSE_SHADING", new[]{"_Flat_Diffuse_Tint",
                                                    }, propertyList, targetMat);

        RemoveIfDisabled("USE_PBR_SPECULAR", new[]{"_MetallicMap",
                                         "_Metallic",
                                         "_RoughnessMap",
                                         "_Roughness",
                                         "_Specular_Str",
                                         "INVERT_ROUGHNESS",
                                         "USE_GEOMETRIC_ROUGHNESS"
                                        }, propertyList, targetMat);

        RemoveIfDisabled("USE_MATCAP", new[]{"_MatCap_Tint",
                                         "_MatCapMap",
                                         "_MatCapMask",
                                        }, propertyList, targetMat);

        RemoveIfDisabled("USE_ANISO", new[]{"_Anisio_Rotation_0",
                                         "_Anisio_Band_0",
                                         "_Anisio_Range_0",
                                         "_Anisio_Band_1",
                                         "_Anisio_Range_1",
                                         "_Anisio_Tint_0",
                                         "_Anisio_Tint_1",
                                         "_Anisio_Amt"
                                        }, propertyList, targetMat);

        RemoveIfDisabled("USE_EMMISION", new[]{"_Emmission_Tint",
                                         "_EmissionMap",
                                         "_EmissionMask",
                                        }, propertyList, targetMat);



        if (propertyList.Count > 0)
        {
            // EditorGUILayout.Space();

            // EditorGUILayout.BeginHorizontal();
            // foldout_Test = EditorGUILayout.BeginFoldoutHeaderGroup(foldout_Test, "test", EditorStyles.foldoutHeader);
            // foldout_Test = EditorGUILayout.ToggleLeft("", foldout_Test);
            // GUILayout.FlexibleSpace();
            // EditorGUILayout.EndHorizontal();
            // EditorGUI.indentLevel++;
            // EditorGUI.BeginChangeCheck();

            //if (foldout_Test)
            {

                Debug.Log(ParamGroups["USE_AO"][1]);
                for (int i=0; i<propertyList.Count; i++)
                {
                    Debug.Log(propertyList[i].type + propertyList[i].displayName );
                    if (propertyList[i].type == MaterialProperty.PropType.Texture)
                    {
                        DrawSingleLineTex(materialEditor, propertyList[i]);
                    }
                    // if (propertyList[i].type == MaterialProperty.PropType.FloatEnable)
                    // {
                    //     EditorGUI.indentLevel++;
                    //     materialEditor.ShaderProperty(propertyList[i], propertyList[i].displayName);
                    //     EditorGUI.indentLevel--;
                    // }
                    else
                    {
                        //EditorGUI.indentLevel++;
                        materialEditor.ShaderProperty(propertyList[i], propertyList[i].displayName);
                    }
                }
                //EditorGUI.indentLevel--;
            }
            // EditorGUILayout.EndFoldoutHeaderGroup();
            // EditorGUI.indentLevel--;
            // EditorGUI.EndChangeCheck();
        }
    }
}
}
#endif