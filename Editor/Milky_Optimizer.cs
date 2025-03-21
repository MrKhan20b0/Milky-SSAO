#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using System;
using System.IO;
using System.Text.RegularExpressions;
using System.Text;


namespace Equanimity
{
    static class MilkyOptimizer
    {
        static readonly string UNIFORM_START = "<UNIFORMS>";
        static readonly string UNIFORM_END = "</UNIFORMS>";

        static Regex uniform_regex = new Regex(@"(\S+)\s+(\S+)\s*;");

        // TODO: Take a look at IVRCSDKPreprocessAvatarCallback
        static public void BakeUniforms(Material mat, MaterialProperty[] props)
        {
            /*
                - Find which properties should be baked. Texture props are not baked!
                - In the future, animated props should not be baked

                - Find location of uniforms with <UNIFORMS>.
                - Regex match to find uniform type and names.
                - Look up prop value set in material and create define.
                
                - Take unchanged lines from original shader and mix/replace with new defines

                ! Similarly do the same for the properties section of the shader file.
            */

            var props_to_be_baked = GetBakedProps(props);


            string path = AssetDatabase.GetAssetPath(mat.shader);

            var baked_defines = new StringBuilder();

            try
            {
                using (StreamReader reader = new StreamReader(path))
                {
                    string line;
                    while ((line = reader.ReadLine()) != null)
                    {
                        if (line.Contains(UNIFORM_START))
                        {
                            break;
                        }
                    }

                    // parse uniforms
                    while ((line = reader.ReadLine()) != null && !line.Contains(UNIFORM_END))
                    {
                        string name, type;
                        ReadPropNameAndType(line, out type, out name);
                        
                        if (props_to_be_baked.ContainsKey(name))
                        {
                            //Debug.Log($"#define {name} ({type}({mat.GetFloat(name)}))");
                            baked_defines.Append($"#define {name} ({type}({mat.GetFloat(name)})){Environment.NewLine}");
                        }
                        else
                        {
                            baked_defines.Append($"{line}{Environment.NewLine}");
                        }
                        
                    }
                }
            }
            catch (Exception ex)
            {
                Debug.LogWarning("An error occurred: " + ex.Message);
            }

            Debug.Log(baked_defines.ToString());
        }

        static private Dictionary<string, MaterialProperty> GetBakedProps(MaterialProperty[] props)
        {
            var dict = new Dictionary<string, MaterialProperty>();
            foreach (var prop in props)
            {
                if (PropShouldBeBaked(prop))
                {
                    dict.Add(prop.name, prop);
                }
            }
            return dict;
        }


        static private bool PropShouldBeBaked(MaterialProperty prop)
        {
            return prop.type == MaterialProperty.PropType.Range;
        }


        static private void ReadPropNameAndType(string line, out string type, out string name)
        {
            Match m = uniform_regex.Match(line);
            if (m.Success)
            {
                type = m.Groups[1].Value;
                name = m.Groups[2].Value;

                //Debug.Log($"NAME FOUND {name} with type {type}");
            }
            else
            {
                type = string.Empty;
                name = string.Empty;
            }
        }
    }
}
#endif