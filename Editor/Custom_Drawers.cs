using UnityEngine;
using UnityEditor;
using System;


public abstract class MilkySSAO_Drawer : MaterialPropertyDrawer
{
    public string group { get; protected set; }
}

// public class SubGroupDrawer : MilkySSAO_Drawer
// {
//     public SubGroupDrawer() { }

//     public SubGroupDrawer(string group)
//     {
//         this.group = group;
//         Debug.Log($"Group {group}");
//     }

//     // Draw the property inside the given rect
//     public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
//     {
//         editor.DefaultShaderProperty(position, prop, label);
//     }
// }

// public class SubToggleDrawer : MilkySSAO_Drawer
// {

//     string shader_feature = "";

//     public SubToggleDrawer(string group, string shader_feature)
//     {
//         this.group = group;
//         this.shader_feature = shader_feature;
//         Debug.Log($"Group {group}");
//     }

//     public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
//     {
//         bool value = (prop.floatValue != 0.0f);

//         EditorGUI.BeginChangeCheck();
//         EditorGUI.showMixedValue = prop.hasMixedValue;

//         value = EditorGUI.Toggle(position, label, value);

//         EditorGUI.showMixedValue = false;
//         if (EditorGUI.EndChangeCheck())
//         {
//             prop.floatValue = value ? 1.0f : 0.0f;
//             Material mat = editor.target as Material;
//             if (value)
//             {
//                 mat.EnableKeyword(this.shader_feature);
//             }
//             else
//             {
//                 mat.DisableKeyword(this.shader_feature);
//             }
//         }
//     }
// }

// public class BakeDrawer : MilkySSAO_Drawer
// {
//     static bool state = false;
//     public BakeDrawer() {}

//     public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
//     {

//         Event current = Event.current;

//         if(current.type == EventType.ContextClick && position.Contains(current.mousePosition))
//         {
//             //Do a thing, in this case a drop down menu

//             GenericMenu menu = new GenericMenu();

//             menu.AddDisabledItem(new GUIContent(prop.displayName));
//             menu.AddItem(new GUIContent("Bake to constant"), state, () => {Debug.Log($"Bakeing {label}"); state = !state;});
//             menu.ShowAsContext();

//             current.Use(); 
//         }

//         editor.DefaultShaderProperty(position, prop, label);
//     }
// }



public class DataTexDrawer : MaterialPropertyDrawer
{
    protected string tint_name = string.Empty;
    protected MaterialProperty tint_prop = null;
    protected bool showWarning = false;
    protected TextureImporter importer = null;
    protected string texture_name = string.Empty;

    protected virtual bool sRGBTexture { get {return false;} }
    protected virtual string warning_msg { get {return "Texture is stored in sRGB space; should be linear";}}

    public DataTexDrawer() {}
    public DataTexDrawer(string tintName) {tint_name = tintName;}

    /// <summary>
    /// Will return the correct texture importer associated with this material property.
    /// Only if the texture is changed will we actually gather the new texture import.
    /// </summary>
    protected TextureImporter GetTexImporter(MaterialEditor editor, MaterialProperty prop)
    {
        Material mat = editor.target as Material;
        Texture2D texture = mat.GetTexture(prop.name) as Texture2D;
        
        // Is there a texture assigned?
        if (texture != null)
        {
            // If so, is it the texture we think it is?
            if (texture.name != texture_name)
            {
                // Debug.Log($"New Texture Found! Getting new importer for {prop.name}");
                texture_name = texture.name;
                string texturePath = AssetDatabase.GetAssetPath(texture);
                importer = (TextureImporter) TextureImporter.GetAtPath(texturePath);
            }
        }
        return importer;
    }

    public override float GetPropertyHeight(MaterialProperty prop, string label, MaterialEditor editor) => 0;

    public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
    {
        // Find the tint property if we havn't
        if (tint_prop == null && tint_name != string.Empty)
        {
            tint_prop = Array.Find(MaterialEditor.GetMaterialProperties(new UnityEngine.Object[]{editor.target}), item => item.name == tint_name);
            if (tint_prop == null)
            {
                Debug.LogError($"Could not find {tint_name} in material props");
            }
        }

        EditorGUI.BeginChangeCheck();

        // Draw texture and tint. if tint_prop is null it will only draw the texture
        GUIContent _label = new GUIContent(prop.displayName);
        editor.TexturePropertySingleLine(_label, prop, tint_prop);

        // Only when this property field changes, or material validation call is made by unity do we gather the texture importer if needed.
        if (EditorGUI.EndChangeCheck() || GConfig.force_texture_sRGB_check) {
            // See if a texture has been assigned. if so, get the texture importer just once
            importer = GetTexImporter(editor, prop);
        }

        if (importer != null && importer.textureType == TextureImporterType.Default) {
            
            // Is the texture import settings configured correctly?
            if (importer.sRGBTexture != this.sRGBTexture)
            {
                // If not, offer to fix it
                if (editor.HelpBoxWithButton(new GUIContent(warning_msg), new GUIContent("FIX")))
                {

                    // when forcing to check texture import settings, importer is arleady in hand
                    if (importer == null) { importer = GetTexImporter(editor, prop); }
                    if (importer != null) {
                        importer.sRGBTexture = !importer.sRGBTexture;
                        importer.SaveAndReimport();
                    }
                    showWarning = false;
                } 
            }
        }    
    }
}

public class sRGBTexDrawer : DataTexDrawer
{
    protected override bool sRGBTexture { get {return true;} }
    protected override string warning_msg { get {return "Texture is stored in linear space; should be sRGB";}}

    public sRGBTexDrawer() : base() {}
    public sRGBTexDrawer(string tintName) : base(tintName) {}
}
