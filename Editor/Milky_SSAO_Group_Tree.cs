#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;

namespace Equanimity
{
    public class GuiGroup {
        public string name {get; private set;}

        public string header;

        // Props are drawn first.
        public List<string> props = new List<string>();

        // After props, sub_groups are drawn together
        public List<GuiGroup> sub_groups = new List<GuiGroup>();



        public bool IsChild() {return sub_groups.Count == 0;}

        public GuiGroup(string _name) => name = _name;

        /* O(N) look up, but we likely only have ~ 10 groups
         * If it does not exist, it will create one
         */
        public GuiGroup GetSubGroup(string group_name)
        {
            foreach (GuiGroup g in sub_groups)
            {
                if (g.name == group_name)
                {
                    return g;
                }
            }

            GuiGroup gr = new GuiGroup(group_name);
            sub_groups.Add(gr);

            return gr;
        }
    }

    public class GuiTree {
        public List<GuiGroup> Groups = new List<GuiGroup>();

        // Mirror list of Groups, keeps track of if group is unfolded or folded in gui.
        public static List<bool> foldout = new List<bool>();

        public GuiTree()
        {

        }

        /* O(N) look up, but we likely only have ~ 10 groups
         * If it does not exist, it will create one
         */
        public GuiGroup GetGroup(string group_name)
        {
            foreach (GuiGroup g in Groups)
            {
                if (g.name == group_name)
                {
                    return g;
                }
            }

            GuiGroup gr = new GuiGroup(group_name);

            Groups.Add(gr);
            foldout.Add(true);

            return gr;
        }

        public void LogTree()
        {
            foreach (var g in Groups)
            {
                Debug.Log($"Group {g.name} - {g.header}");
                foreach (var p in g.props)
                {
                    Debug.Log($"  Prop: {p}");
                }

                foreach (var sg in g.sub_groups)
                {
                    Debug.Log($"  SubGroup {sg.name}");
                    foreach (var p in sg.props)
                    {
                        Debug.Log($"    Prop: {p}");
                    }
                }
            }
        }
    }


    public static class TreeBuilder {

        /* Given a list of props, build out gui tree to be used in rendering.
           This should only need to be called once.
        */
        static public GuiTree Build(Material mat, MaterialProperty[] props)
        {
            GuiTree tree = new GuiTree();
            string group_name, sub_group_name, group_header = string.Empty;
            
            foreach (var p in props)
            {
                GetGroupNames(mat, p, out group_name, out sub_group_name, out group_header);

                if (group_name != string.Empty)
                {
                    // We have group, see if GUI tree has group already.
                    GuiGroup group = tree.GetGroup(group_name);
                    if (group_header != string.Empty) {group.header = group_header;}
                    
                    if (sub_group_name != string.Empty)
                    {
                        GuiGroup sub_group = group.GetSubGroup(sub_group_name);
                        sub_group.props.Add(p.name);
                    }
                    else
                    {
                        group.props.Add(p.name);
                    }
                }
            }

            return tree;
        }

        static private void GetGroupNames(Material mat, MaterialProperty prop, out string group_name, out string sub_group_name, out string group_header)
        {
            group_name = string.Empty;
            sub_group_name = string.Empty;
            group_header = string.Empty;
            
            var drawer = ReflectionHelper.GetPropertyDrawer(mat.shader, prop, out var decoratorDrawers);
            var baseDrawer = drawer as MilkySSAO_Drawer;
            if (baseDrawer != null)
            {
                // Debug.Log(drawer.GetType().Name);
                // Debug.Log($"base drawer group {baseDrawer.group}");
            }
            else
            {
                // Debug.LogWarning("Failed to get drawer");
                return;
            }

            
            if (decoratorDrawers != null) {
                foreach (var decor in decoratorDrawers)
                {
                    var header = decor as GroupHeaderDecorator;
                    if (header != null)
                    {
                        Debug.Log(header.header);
                        group_header = header.header;
                    }
                }
            }

            string[] words = baseDrawer.group.Split('_');

            if (words.Length > 2)
            {
                Debug.LogWarning("Unexpected number of groups");
            }
            else if (words.Length == 2)
            {
                group_name     = words[0];
                sub_group_name = words[1];
            }
            else
            {
                group_name = words[0];
            }
        }
    }
}

#endif