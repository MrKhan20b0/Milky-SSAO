#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    
    public interface IMilkySection
    {
        public void DrawSection(MilkySSAOGUI gui, MaterialEditor materialEditor);
    }

    public abstract class MilkySection : IMilkySection
    {
        public string title;
        public bool fo_state = true;
        protected PropertyGroup prop_group = null;

        public void AddProperty(MaterialProperty prop, list<string> prop_paths)
        {
            prop_group.AddProperty(prop, prop_paths, 1);
        }

        public void AssignToggleToGroup(string toggle_name, list<string> prop_paths)
        {
            prop_group.AssigneToggleToGroup(prop, prop_paths, 1);
        }

        public void DrawSection(MilkySSAOGUI gui, MaterialEditor materialEditor)
        {
            if (BeginSection(gui, materialEditor.target as Material, materialEditor)) {
               DrawContent(gui, materialEditor);
            }
            EndSection();
        }

        protected virtual void DrawContent(MilkySSAOGUI gui, MaterialEditor materialEditor) { 
                prop_group.Draw(gui, materialEditor); 
        }

        public string GetToggleName() {return prop_group.toggle_name;}
        public bool   HasKeywordToggle()     {return prop_group.toggle_name != string.Empty;}

        protected bool BeginSection(MilkySSAOGUI gui, Material mat, MaterialEditor editor)
        {
            GUIStyle largeLabelStyle = new GUIStyle(EditorStyles.foldoutHeader);
            largeLabelStyle.fontSize = 15;
            largeLabelStyle.fontStyle = FontStyle.Bold; 
            largeLabelStyle.normal.textColor = Color.white; 

            // Get rects for header and toggles
            var rect = EditorGUILayout.GetControlRect();
            var toggle_rect = new Rect(rect.x, rect.y, 17f, 18f);

            bool has_toggle = HasKeywordToggle();
            bool toggle_value = true;
            bool show_mixed = false; // show mixed values when multiple mats selcted
            
            if (has_toggle)
            {
                // Offset header and change color of header depending if section is enabled or not
                largeLabelStyle.contentOffset = new Vector2(15, 0);
                largeLabelStyle.normal.textColor = gui.KeyWordEnabled(GetToggleName()) ? Color.white : MilkySSAOGUI.header_disabled_color; 

                toggle_value = mat.GetFloat(GetToggleName()) == 1;
                
                // need to consume click event if it is over the toggle before the BeginFoldoutHeaderGroup can
                if (Event.current.type == EventType.MouseDown && Event.current.button == 0 && toggle_rect.Contains(Event.current.mousePosition))
                {
                    toggle_value = !toggle_value;
                    gui.SetShaderKeywordForTargets(editor, GetToggleName(), toggle_value);
                    Event.current.Use();
                }

                show_mixed = gui.ShouldShowToggleMixedValue(editor, GetToggleName());
            }

            // Draw foldout header, color it depending if enabled or if any are enabled if multiple mats selected
            GUI.contentColor = (toggle_value || show_mixed) ? MilkySSAOGUI.enabled_color : MilkySSAOGUI.header_disabled_color;
            fo_state = EditorGUI.BeginFoldoutHeaderGroup(rect, fo_state, title, largeLabelStyle);
            GUI.contentColor = MilkySSAOGUI.enabled_color;

            // Draw toggle
            if (has_toggle) {
                EditorGUI.showMixedValue = show_mixed;
                EditorGUI.Toggle(rect, string.Empty, toggle_value);
                EditorGUI.showMixedValue = false;
            }
            
            // If this section is folded out, draw window
            if (fo_state)
                {MilkySSAOGUI.BeginWindow();}

            return fo_state;
        }

        protected void EndSection()
        {
            if (fo_state)
                { MilkySSAOGUI.EndWindow(); }

            EditorGUILayout.EndFoldoutHeaderGroup();
            //EditorGUI.indentLevel--;
            EditorGUILayout.Space(20);
        }
    }

    public abstract class MilkyStaticSection : IMilkySection
    {
        public bool fo_state = true;
        public string name = "Rendering";


        public void DrawSection(MilkySSAOGUI gui, MaterialEditor materialEditor)
        {
            if (BeginStaticSection()) {
               DrawStaticContent(gui, materialEditor);
            }
            EndStaticSection();
        }

        protected abstract void DrawStaticContent(MilkySSAOGUI gui, MaterialEditor materialEditor);


        protected bool BeginStaticSection()
        {
            GUIStyle largeLabelStyle = new GUIStyle(EditorStyles.foldoutHeader);
            largeLabelStyle.fontSize = 15;
            largeLabelStyle.fontStyle = FontStyle.Bold; 
            largeLabelStyle.normal.textColor = Color.white; 

            var rect = EditorGUILayout.GetControlRect();

            fo_state = EditorGUI.BeginFoldoutHeaderGroup(rect, fo_state, name, largeLabelStyle);
            GUI.contentColor = MilkySSAOGUI.enabled_color;
            EditorGUI.BeginChangeCheck();
            if (fo_state)
                {MilkySSAOGUI.BeginWindow();}

            return fo_state;
        }

        protected void EndStaticSection()
        {
            if (fo_state)
                { MilkySSAOGUI.EndWindow(); }

            EditorGUILayout.EndFoldoutHeaderGroup();
            //EditorGUI.indentLevel--;
            EditorGUILayout.Space(20);
        }

        public bool IsEnabledAndDrawSection(MilkySSAOGUI gui, 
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

        public bool IsEnabledAndDrawToggle(MilkySSAOGUI gui, MaterialEditor materialEditor, string name)
        {
            Material targetMat = materialEditor.target as Material;
            MaterialProperty prop = gui.GetProp(name);
            gui.DrawProperty(materialEditor, prop);

            return targetMat.GetFloat(name) == 1;
        }

        public void DrawSection(MilkySSAOGUI gui, MaterialEditor materialEditor, List<string> props)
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