#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using System;
using System.Globalization;
using System.IO;
using System.Text.RegularExpressions;
using System.Text;


namespace Equanimity
{
    static class MilkyOptimizer
    {
        static readonly string PROPERTIES_START = "Properties";
        static readonly string PROPERTIES_END = "}";

        static readonly string UNIFORM_START = @"<UNIFORMS>";
        static readonly string UNIFORM_END = @"</UNIFORMS>";

        static Regex uniform_regex = new Regex(@"(\S+)\s+(\S+)\s*;");
        static Regex property_regex = new Regex(@"\s*((\[.*\])*)(\s*\S*)\s*\(");

        // Render-state properties are referenced by Pass directives (e.g. Cull [_Cull]) and must never be stripped.
        static readonly HashSet<string> render_state_props = new HashSet<string> {
            "_Cull",
            "_ZClip",
            "_ZWrite",
            "_ZTest",
            "_SourceBlend",
            "_DestinationBlend",
            "_BlendOp",
        };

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
            string path = AssetDatabase.GetAssetPath(mat.shader);
            var uniform_names = CollectUniformNames(path);
            var props_to_be_baked = GetBakedProps(props, uniform_names);

            var new_shader = new StringBuilder();

            string new_shader_name = string.Empty;

            try
            {
                using (StreamReader reader = new StreamReader(path))
                {
                    string line;

                    {
                        new_shader_name = ReplaceShaderName(reader, new_shader, AssetDatabase.AssetPathToGUID(AssetDatabase.GetAssetPath(mat)));
                    }

                    {
                        ReadToDelim(reader, PROPERTIES_START, new_shader);

                        // parse properties
                        // NOTE: This assumes properties block has the "}" by itself on a single line
                        while ((line = reader.ReadLine()) != null && line.Trim() != PROPERTIES_END)
                        {
                            string name = ReadPropertyName(line);

                           
                            
                            if (props_to_be_baked.ContainsKey(name))
                            {
                                //Debug.Log($"#define {name} ({type}({mat.GetFloat(name)}))");
                                new_shader.Append($"// {line}{Environment.NewLine}");
                            }
                            else
                            {
                                new_shader.Append($"{line}{Environment.NewLine}");
                            }
                        }
                        new_shader.Append($"{line}{Environment.NewLine}"); // add PROPERTEIS_END
                    }

                    {   // Process Uniforms
                        ReadToDelim(reader, UNIFORM_START, new_shader);

                        // parse uniforms
                        while ((line = reader.ReadLine()) != null && !line.Contains(UNIFORM_END))
                        {
                            string name, type;
                            ReadUniformPropNameAndType(line, out type, out name);
                            
                            if (props_to_be_baked.TryGetValue(name, out MaterialProperty bakedProp))
                            {
                                new_shader.Append($"{FormatBakedDefine(mat, bakedProp, type, name)}{Environment.NewLine}");
                            }
                            else
                            {
                                new_shader.Append($"{line}{Environment.NewLine}");
                            }
                        }
                        new_shader.Append($"{line}{Environment.NewLine}"); // add UNIFORM_END
                    }

                    {   // Read rest of shader file
                        while ((line = reader.ReadLine()) != null)
                        {
                            new_shader.Append($"{line}{Environment.NewLine}");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Debug.LogWarning("An error occurred: " + ex.Message);
            }

            //Debug.Log(new_shader.ToString());
            string new_shader_path = WriteOutShaer(mat, new_shader);

            Shader nShader = Shader.Find(new_shader_name);
            if (nShader != null)
            {
                mat.shader = nShader;
            }
            else
            {
                Debug.LogError($"Could not find {new_shader_path} with name {new_shader_name}");
            }
        }

        static public void UseOriginalShader(Material mat)
        {
            string shader_name = "_equanimity/Milky_SSAO";
            Shader shader = Shader.Find(shader_name);
            if (shader != null)
            {
                mat.shader = shader;
            }
            else
            {
                Debug.LogError($"Could not find original shader {shader_name}");
            }
        }

        static private string ReplaceShaderName(StreamReader reader, StringBuilder new_shader, string name_ext)
        {
            string line;
            while ((line = reader.ReadLine()) != null && !line.Contains("Shader"))
            {
                new_shader.Append($"{line}{Environment.NewLine}");
            }

            int start_idx = line.IndexOf('"')+1;
            int end_idx = line.IndexOf('/');
            string new_name = $"{line.Substring(start_idx, end_idx - start_idx)}/baked/{name_ext}";
            new_shader.Append($"Shader \"{new_name}\"{Environment.NewLine}");

            return new_name;
        }

        static private string WriteOutShaer(Material mat, StringBuilder new_shader)
        {
            string shader_path = AssetDatabase.GetAssetPath(mat.shader);
            string dir_path = Path.GetDirectoryName(shader_path);
            //System.IO.Directory.CreateDirectory(dir_path);

            string mat_guid = AssetDatabase.AssetPathToGUID(AssetDatabase.GetAssetPath(mat));
            string new_shader_path = Path.Combine(dir_path, $"{mat_guid}.shader");

            Debug.Log(new_shader_path);
            System.IO.File.WriteAllText(new_shader_path, new_shader.ToString());


            AssetDatabase.Refresh();

            return new_shader_path;
        }

        static private HashSet<string> CollectUniformNames(string shaderPath)
        {
            var names = new HashSet<string>();
            if (string.IsNullOrEmpty(shaderPath) || !File.Exists(shaderPath))
            {
                return names;
            }

            using (StreamReader reader = new StreamReader(shaderPath))
            {
                string line;
                bool inUniforms = false;
                while ((line = reader.ReadLine()) != null)
                {
                    if (!inUniforms)
                    {
                        if (line.Contains(UNIFORM_START)) inUniforms = true;
                        continue;
                    }
                    if (line.Contains(UNIFORM_END)) break;

                    string trimmed = line.TrimStart();
                    if (trimmed.StartsWith("//") || trimmed.StartsWith("#")) continue;

                    string type, name;
                    ReadUniformPropNameAndType(trimmed, out type, out name);
                    if (!string.IsNullOrEmpty(name) && type != "sampler2D")
                    {
                        names.Add(name);
                    }
                }
            }
            return names;
        }

        static private string FormatBakedDefine(Material mat, MaterialProperty prop, string type, string name)
        {
            var inv = CultureInfo.InvariantCulture;
            switch (prop.type)
            {
                case MaterialProperty.PropType.Color:
                {
                    Color c = mat.GetColor(name);
                    if (PlayerSettings.colorSpace == ColorSpace.Linear)
                    {
                        c = c.linear;
                    }
                    return $"#define {name} ({type}({c.r.ToString("R", inv)}, {c.g.ToString("R", inv)}, {c.b.ToString("R", inv)}, {c.a.ToString("R", inv)}))";
                }
                case MaterialProperty.PropType.Vector:
                {
                    Vector4 v = mat.GetVector(name);
                    if (type == "float2" || type == "half2")
                    {
                        return $"#define {name} ({type}({v.x.ToString("R", inv)}, {v.y.ToString("R", inv)}))";
                    }
                    if (type == "float3" || type == "half3")
                    {
                        return $"#define {name} ({type}({v.x.ToString("R", inv)}, {v.y.ToString("R", inv)}, {v.z.ToString("R", inv)}))";
                    }
                    return $"#define {name} ({type}({v.x.ToString("R", inv)}, {v.y.ToString("R", inv)}, {v.z.ToString("R", inv)}, {v.w.ToString("R", inv)}))";
                }
                default:
                {
                    if (type == "int")
                    {
                        int intVal = Mathf.RoundToInt(mat.GetFloat(name));
                        return $"#define {name} ({intVal.ToString(inv)})";
                    }
                    float floatVal = mat.GetFloat(name);
                    return $"#define {name} ({type}({floatVal.ToString("R", inv)}))";
                }
            }
        }

        static private Dictionary<string, MaterialProperty> GetBakedProps(MaterialProperty[] props, HashSet<string> uniformNames)
        {
            var dict = new Dictionary<string, MaterialProperty>();
            foreach (var prop in props)
            {
                if (PropShouldBeBaked(prop, uniformNames))
                {
                    dict.Add(prop.name, prop);
                }
            }
            return dict;
        }


        static private bool PropShouldBeBaked(MaterialProperty prop, HashSet<string> uniformNames)
        {
            if (render_state_props.Contains(prop.name) || !uniformNames.Contains(prop.name))
            {
                return false;
            }

            return prop.type == MaterialProperty.PropType.Range
                || prop.type == MaterialProperty.PropType.Float
                || prop.type == MaterialProperty.PropType.Int
                || prop.type == MaterialProperty.PropType.Color
                || prop.type == MaterialProperty.PropType.Vector;
        }

        static private void ReadToDelim(StreamReader reader, string delim, StringBuilder new_shader)
        {
            string line;
            while ((line = reader.ReadLine()) != null)
            {
                new_shader.Append($"{line}{Environment.NewLine}");
                if (line.Contains(delim))
                {
                    return;
                }
            }
        }

        static private string ReadPropertyName(string line)
        {
            Match m = property_regex.Match(line);
            if (m.Success)
            {
                return m.Groups[3].Value.Trim();
            }
            return string.Empty;
        }

        static private void ReadUniformPropNameAndType(string line, out string type, out string name)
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