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

    /// <summary>
    /// Class <c>GConfig</c>; a singleton config used to guarantee information is gathered for this
    /// shader exactaly once. No need to read from disk each time someone clicks on a material to edit.
    /// </summary>
    public sealed class GConfig
    {
        private static readonly GConfig instance = new GConfig();

        private static bool initial_setup_done = false;

        // TODO: we need to populate this
        // mat_prop_lookup[material][property_name] => matieral property
        private static Dictionary<Material, Dictionary<string, MaterialProperty>> mat_prop_lookup = new Dictionary<Material, Dictionary<string, MaterialProperty>>();

        public static GConfig Instance
        {
            get
            {
                return instance;
            }
        }

        public static string version { get; private set; } = "?";

        // Explicit static constructor to tell C# compiler
        // not to mark type as beforefieldinit
        static GConfig()
        {
            
        }

        private GConfig()
        {
            
        }

        public static void Init(Shader shader)
        {
            if (!initial_setup_done)
            {
                Debug.Log("Gathering version");
                string shader_path = AssetDatabase.GetAssetPath(shader);
                string package_path = Path.Combine(Path.GetDirectoryName(shader_path), "../package.json");

                if (File.Exists(package_path))
                {
                    JObject data = JObject.Parse(File.ReadAllText(package_path)); 

                    if (data.ContainsKey("version")) {
                        version = data["version"].ToString();
                    }
                    else
                    {
                        Debug.LogWarning("package.json does not contain \"version\"");
                    }
                }
                else
                {
                    Debug.LogWarning("Failed to find package.json");
                }
                initial_setup_done = true;
            }
        }
    }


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
        EditorGUILayout.LabelField($"Milky SSAO    {GConfig.version}", largeLabelStyle);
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

        GConfig.Init(material.shader);
        
        DrawShaderHeader();

        var gT = TreeBuilder.Build(material, _properties);
        gT.LogTree();
  
        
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
            MilkySSAOGlitter.Draw(this, materialEditor, this.properties);
        }
        EndSection(fo_glitt);
        
        return;
    }

    public void DrawProperty(MaterialEditor materialEditor, MaterialProperty prop)
    {
        // Material material = materialEditor.target as Material;
        // var drawer = ReflectionHelper.GetPropertyDrawer(material.shader, prop, out var decoratorDrawers);
        // var baseDrawer = drawer as MilkySSAO_Drawer;
        // if (baseDrawer != null)
        // {
        //     Debug.Log($"base drawer group {baseDrawer.group}");
        // }


        if ((prop.flags & MaterialProperty.PropFlags.HideInInspector) == 0)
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
}
#endif