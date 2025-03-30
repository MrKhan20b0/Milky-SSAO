#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public abstract class PropertyGrouping 
    {
        public PropertyGrouping parent;

        public bool is_enabled;  // is this grouping enabled?
        public bool propigated_enabled; // is the chain to the root enabled?

        public abstract void SetUpParents();
        public abstract void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, int depth = 0);

    }

    public class PropertyGroup : PropertyGrouping
    {
        public string group_name;
        public string toggle_name {get; protected set;}
        
        protected List<PropertyGrouping> properties;

        protected Action<object> warning;

        public PropertyGroup(List<PropertyGrouping> props, Action<object> _warning = null) : this(string.Empty, props, _warning) {}
        public PropertyGroup(string _toggle_name, List<PropertyGrouping> props, Action<object> _warning = null) 
        {
            parent = null;
            toggle_name = _toggle_name;
            properties = props;
            warning = _warning;

            SetUpParents();
        }

        public void AddProperty(MaterialProperty prop, list<string> prop_paths, int path_idx)
        {
            // We found where we should place this group!
            if (path_idx > properties.Count)
            {
                properties.Add(new Property(prop.name));
            }
            else
            {
                // Search for a property group that has to correct name in our path
                bool found = false;
                foreach(var p in properties)
                {
                    if (p is PropertyGroup && p.group_name == prop_paths[path_idx])
                    {
                        p.AddProperty(prop, prop_paths, path_idx + 1);
                        found = true;
                        break;
                    }
                }

                // If we could not find it, then you need to add it!
                if (!found)
                {
                    var propGroup = new PropertyGroup();
                    propGroup.group_name = prop_paths[path_idx];
                    this.properties.Add(propGroup);
                    propGroup.AddProperty(prop, prop_paths, path_idx + 1);
                }
            }
        }

        public void AssigneToggleToGroup(string toggle_name, list<string> prop_paths, int path_idx)
        {
            // We found where we should place this group!
            if (path_idx > properties.Count)
            {
                this.toggle_name = toggle_name;
                return;
            }
            else
            {
                // Search for a property group that has to correct name in our path
                bool found = false;
                foreach(var p in properties)
                {
                    if (p is PropertyGroup && p.group_name == prop_paths[path_idx])
                    {
                        p.AssigneToggleToGroup(toggle_name, prop_paths, path_idx + 1);
                        found = true;
                        return;
                    }
                }

                // If we could not find it, then you need to add it!
                if (!found)
                {
                    var propGroup = new PropertyGroup();
                    propGroup.group_name = prop_paths[path_idx];
                    this.properties.Add(propGroup);
                    propGroup.AssigneToggleToGroup(toggle_name, prop_paths, path_idx + 1);
                }

            }
        }

        public override void SetUpParents()
        {
            if (properties != null)
            {
                foreach (var p in properties)
                {
                    p.parent = this;
                    p.SetUpParents();
                } 
            }
        }

        public override void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, int depth = 0)
        {
            // If we have a toggle, are we enabled? otherwise assume yes.
            this.is_enabled = toggle_name != string.Empty ? (materialEditor.target as Material).GetFloat(toggle_name) == 1 : true;
            
            // If we have a perent, have our foreparents been all enabled?
            if (this.parent == null)
            {
                this.propigated_enabled = this.is_enabled;
            }
            else
            {
                this.propigated_enabled = this.parent.propigated_enabled && this.is_enabled;
            }
            
            // If we have a potential warning to display, invoke it
            if (warning != null)
            {
                warning(materialEditor.target);
            }

            // Don't let user edit disabled portions of shader
            EditorGUI.BeginDisabledGroup(!this.propigated_enabled);
            
            // If we have rendered at a certain depth, render within boxes to better distinguish fields
            if (depth > 0) {
                Color old_color = GUI.backgroundColor;
                GUI.backgroundColor = MilkySSAOGUI.secondary_color;
                EditorGUILayout.BeginVertical(GUI.skin.box);
            
            
                foreach (var p in properties)
                {
                    
                    p.Draw(gui, materialEditor, depth + 1);
                }

                EditorGUILayout.EndVertical();
                GUI.backgroundColor = old_color;
            
            }
            else
            {
                foreach (var p in properties)
                {
                    p.Draw(gui, materialEditor, depth + 1);
                }
            }
            
            EditorGUI.EndDisabledGroup();
        }
    }


    public class Property : PropertyGrouping
    {
        protected string prop_name;

        public override void SetUpParents()
        {
            // Do nothing, we don't have children
        }

        public Property(string _prop_name)
        {
            prop_name = _prop_name;
        }

        public override void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, int depth = 0)
        {
            //GUI.contentColor = this.parent.propigated_enabled ? MilkySSAOGUI.enabled_color : MilkySSAOGUI.text_disabled_color;
            gui.DrawProperty(materialEditor, gui.GetProp(prop_name));
        }
    }

}


#endif