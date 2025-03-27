#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;
using Path = System.IO.Path;
using File = System.IO.File;
using Newtonsoft.Json.Linq;

/// <summary>
/// Class <c>GConfig</c>; a singleton config used to guarantee information is gathered for this
/// shader exactaly once. No need to read from disk each time someone clicks on a material to edit.
/// </summary>
public sealed class GConfig
{

    // NOTE: We never use this? Whey did we make it again???
    private static readonly GConfig instance = new GConfig();

    private static bool initial_setup_done = false;

    public static GConfig Instance
    {
        get
        {
            return instance;
        }
    }

    public static string version { get; private set; } = "?";
    public static string github_url { get; private set; } = "https://github.com/MrKhan20b0/Milky-SSAO";

    // // Used by DataTexDrawer & sRGBTexDrawer
    // //      On each OnGUI, check if the texture is correct.
    // //      Otherwise, only when the texture is changed in the GUI
    // public static bool force_texture_sRGB_check = true;

    // Explicit static constructor to tell C# compiler
    // not to mark type as beforefieldinit
    static GConfig()
    {
        
    }

    private GConfig()
    {
        
    }

    public static void Init(Shader shader)
    {
        if (!initial_setup_done)
        {
            string shader_path = AssetDatabase.GetAssetPath(shader);
            string package_path = Path.Combine(Path.GetDirectoryName(shader_path), "../package.json");

            if (File.Exists(package_path))
            {
                JObject data = JObject.Parse(File.ReadAllText(package_path)); 

                if (data.ContainsKey("version")) {
                    version = data["version"].ToString();
                }
                else
                {
                    Debug.LogWarning("package.json does not contain \"version\"");
                }

                if (data.ContainsKey("url")) {
                    github_url = data["url"].ToString();
                }
                else
                {
                    Debug.LogWarning("package.json does not contain \"url\"");
                }
            }
            else
            {
                Debug.LogWarning("Failed to find package.json");
            }
            initial_setup_done = true;
        }
    }
}

#endif