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

    protected virtual bool sRGBTexture { get { return false; } }
    protected virtual string warning_msg { get { return "Texture is stored in sRGB space; should be linear"; } }

    public DataTexDrawer() { }
    public DataTexDrawer(string tintName) { tint_name = tintName; }

    /// <summary>
    /// Will return the correct texture importer associated with this material property.
    /// Only if the texture is different will we actually gather the new texture import.
    /// </summary>
    protected TextureImporter GetTexImporter(Texture2D texture)
    {
        string texturePath = AssetDatabase.GetAssetPath(texture);
        return (TextureImporter)TextureImporter.GetAtPath(texturePath); ;
    }

    public override float GetPropertyHeight(MaterialProperty prop, string label, MaterialEditor editor) => 0;

    public override void OnGUI(Rect position, MaterialProperty prop, String label, MaterialEditor editor)
    {
        // TODO: Need this to work when multiple are selected
        // Find the tint property if we havn't
        MaterialProperty tint_prop = null;
        if (tint_name != string.Empty)
        {
            tint_prop = Array.Find(MaterialEditor.GetMaterialProperties(editor.targets), item => item.name == tint_name);
            if (tint_prop == null)
            {
                Debug.LogError($"Could not find {tint_name} in material props");
            }
        }
        else
        {
            tint_prop = null;
        }

        // Draw texture and tint. if tint_prop is null it will only draw the texture
        {
            Debug.Log($"{prop.targets.Length} {tint_prop?.targets.Length}");
            GUIContent _label = new GUIContent(prop.displayName);
            editor.TexturePropertySingleLine(_label, prop, tint_prop);
        }

        // Perform sRGB/Linear check
        {
            Material mat = editor.target as Material;
            Texture2D texture = mat.GetTexture(prop.name) as Texture2D;
            if (texture != null)
            {
                if (texture.isDataSRGB != this.sRGBTexture)
                {
                    // If not, offer to fix it
                    if (editor.HelpBoxWithButton(new GUIContent(warning_msg), new GUIContent("FIX")))
                    {
                        TextureImporter importer = GetTexImporter(texture);
                        importer.sRGBTexture = this.sRGBTexture;
                        importer.SaveAndReimport();
                    }
                }
            }
        }
    }
}

public class sRGBTexDrawer : DataTexDrawer
{
    protected override bool sRGBTexture { get { return true; } }
    protected override string warning_msg { get { return "Texture is stored in linear space; should be sRGB"; } }

    public sRGBTexDrawer() : base() { }
    public sRGBTexDrawer(string tintName) : base(tintName) { }
}
