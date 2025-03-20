using UnityEngine;
using UnityEditor;
using System;


public abstract class MilkySSAO_Drawer : MaterialPropertyDrawer
{
    public string group { get; protected set; }

    public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor) {}

    
}

// [Group(GROUPNAME)]
// [Group(GROUPNAME_SUBGROUPNAME)]
public class GroupDrawer : MilkySSAO_Drawer
{
    public GroupDrawer() { }

    public GroupDrawer(string group)
    {
        this.group = group;
    }

    // Draw the property inside the given rect
    public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
    {
        editor.DefaultShaderProperty(position, prop, label);
    }
}

// [Group(GROUPNAME, color_var_name)]
public class GTexColDrawer : MilkySSAO_Drawer
{
    private string color_prop_name = "";

    public GTexColDrawer(string group, string color_prop_name)
    {
        this.group = group;
    }

    // Draw the property inside the given rect
    public override void OnGUI (Rect position, MaterialProperty prop, String label, MaterialEditor editor)
    {
        // TODO: we need to get the property from GConfig later on
        //MaterialProperty color_prop = FindProperty(color_prop_name, editor.GetMaterialProperties, true);

        //editor.TexturePropertySingleLine(label, prop, color_prop);
    }
}

public class GroupHeaderDecorator : MilkySSAO_Drawer
{
    public string header = string.Empty;

    public GroupHeaderDecorator(string _header) {
        header = _header;
    }
    
    public override float GetPropertyHeight(MaterialProperty prop, string label, MaterialEditor editor) => 0;
}

public class GroupToggleDrawer : MilkySSAO_Drawer
{
    string shader_feature = "";

    public GroupToggleDrawer(string group, string shader_feature)
    {
        this.group = group;
        this.shader_feature = shader_feature;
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