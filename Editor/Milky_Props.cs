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
        public string toggle_name {get; protected set;}
        
        protected List<PropertyGrouping> properties;
        protected List<PropertyGrouping> properties_if_disabled = null;
        protected Action<object> warning;

        protected Color old_color;
        
        public PropertyGroup(List<PropertyGrouping> props, Action<object> _warning = null) : this(string.Empty, props, _warning) {}
        public PropertyGroup(string _toggle_name, List<PropertyGrouping> props, Action<object> _warning = null) 
        {
            parent = null;
            toggle_name = _toggle_name;
            properties = props;
            warning = _warning;

            SetUpParents();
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

        protected void BeginBox()
        {
            old_color = GUI.backgroundColor;
            GUI.backgroundColor = MilkySSAOGUI.secondary_color;
            EditorGUILayout.BeginVertical(GUI.skin.box);
        }

        protected void EndBox()
        {
            EditorGUILayout.EndVertical();
            GUI.backgroundColor = old_color;
        }

        public override void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, int depth = 0)
        {
            // If we have a toggle, are we enabled? otherwise assume yes.
            Material material = materialEditor.target as Material;
            this.is_enabled = toggle_name != string.Empty ? material.GetFloat(toggle_name) == 1 : true;
            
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
            if (depth > 0)
            {   
                BeginBox();
                foreach (var p in properties)
                {
                    
                    p.Draw(gui, materialEditor, depth + 1);
                }
                EndBox();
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