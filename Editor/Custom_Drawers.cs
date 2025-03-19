using UnityEngine;
using UnityEditor;
using System;


public abstract class MilkySSAO_Drawer : MaterialPropertyDrawer
{
    public string group { get; protected set; }
}

public class SubGroupDrawer : MilkySSAO_Drawer
{
    public SubGroupDrawer() { }

    public SubGroupDrawer(string group)
    {
        this.group = group;
        Debug.Log($"Group {group}");
    }

    // Draw the property inside the given rect
    public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
    {
        editor.DefaultShaderProperty(position, prop, label);
    }
}

public class SubToggleDrawer : MilkySSAO_Drawer
{

    string shader_feature = "";

    public SubToggleDrawer(string group, string shader_feature)
    {
        this.group = group;
        this.shader_feature = shader_feature;
        Debug.Log($"Group {group}");
    }

    public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
    {
        bool value = (prop.floatValue != 0.0f);

        EditorGUI.BeginChangeCheck();
        EditorGUI.showMixedValue = prop.hasMixedValue;

        value = EditorGUI.Toggle(position, label, value);

        EditorGUI.showMixedValue = false;
        if (EditorGUI.EndChangeCheck())
        {
            prop.floatValue = value ? 1.0f : 0.0f;
            Material mat = editor.target as Material;
            if (value)
            {
                mat.EnableKeyword(this.shader_feature);
            }
            else
            {
                mat.DisableKeyword(this.shader_feature);
            }
        }
    }
}