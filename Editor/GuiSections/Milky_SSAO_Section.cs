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
        // TODO: need a way to now if a parent group is enabled or not.
        //       From there we can change how disabled portions are rendered.
        //       The diffuse section may have a different way of rendering, may want to give it 
        //       two root PropertyGroupings that it chooses to draw based on keywords

        public PropertyGrouping parent;

        public bool is_enabled;  // is this grouping enabled?
        public bool propigated_enabled; // is the chain to the root enabled?

        public abstract void SetUpParents();
        public abstract void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, int depth = 0);

    }

    public class PropertyGroup : PropertyGrouping
    {
        protected bool draw_toggle = true;
        public string toggle_name {get; protected set;}
        protected List<PropertyGrouping> properties;
        protected List<PropertyGrouping> properties_if_disabled = null;
        protected Action<object> warning;

        public PropertyGroup(List<PropertyGrouping> props, Action<object> _warning = null) : this(string.Empty, props, _warning) {}
        public PropertyGroup(string _toggle_name, List<PropertyGrouping> props, Action<object> _warning = null) : this(_toggle_name, props, null, _warning) {}
        public PropertyGroup(string _toggle_name, List<PropertyGrouping> props, List<PropertyGrouping> _properties_if_disabled, Action<object> _warning = null)
        {
            parent = null;
            toggle_name = _toggle_name;
            properties = props;
            properties_if_disabled = _properties_if_disabled;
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
            if (properties_if_disabled != null)
            {
                foreach (var p in properties_if_disabled)
                {
                    p.parent = this;
                    p.SetUpParents();
                } 
            }
        }

        public PropertyGroup DontDrawToggle()
        {
            draw_toggle = false;
            return this;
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

            List<PropertyGrouping> props_to_draw = properties;

            // If a toggle is assigned, draw that.
            if (toggle_name != string.Empty && draw_toggle)
            {
                gui.DrawProperty(materialEditor, gui.GetProp(toggle_name));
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
            
            
                foreach (var p in props_to_draw)
                {
                    
                    p.Draw(gui, materialEditor, depth + 1);
                }

                EditorGUILayout.EndVertical();
                GUI.backgroundColor = old_color;
            
            }
            else
            {
                foreach (var p in props_to_draw)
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


    public abstract class MilkySSAOSection
    {
        public string title;
        public bool fo_state = true;
        protected PropertyGroup prop_group = null;
        public virtual void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties) { prop_group.Draw(gui, materialEditor); }

        public string GetToggleName() {return prop_group.toggle_name;}
        public bool   HasKeywordToggle()     {return prop_group.toggle_name != string.Empty;}
    }

    public abstract class MilkySSAOStaticSection
    {
        public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            // Child classes must override this with "new"
            throw new NotImplementedException();
        }

        public static bool IsEnabledAndDrawSection(MilkySSAOGUI gui, 
                                            MaterialEditor materialEditor, 
                                            string name, 
                                            List<string> props, 
                                            Action<object> warning = null)
        {
            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(name);
            gui.DrawProperty(materialEditor, prop);

            // For this enabled portion, check and display any warning messages
            if (warning != null)
            {
                warning(materialEditor.target);
            }

            bool enabled = targetMat.GetFloat(name) == 1;
            if (enabled)
            {
                foreach (string s in props)
                {
                    prop = gui.GetProp(s);
                    gui.DrawProperty(materialEditor, prop);
                }
            }

            //EditorGUILayout.Space(10);
            return enabled;
        }

        public static bool IsEnabledAndDrawToggle(MilkySSAOGUI gui, MaterialEditor materialEditor, string name)
        {
            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(name);
            gui.DrawProperty(materialEditor, prop);

            return targetMat.GetFloat(name) == 1;
        }

        public static void DrawSection(MilkySSAOGUI gui, MaterialEditor materialEditor, List<string> props)
        {
            foreach (string s in props)
            {
                MaterialProperty prop = gui.GetProp(s);
                gui.DrawProperty(materialEditor, prop);
            }
            
        }
    }
}


#endif