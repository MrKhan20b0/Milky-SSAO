#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;
using Path = System.IO.Path;
using Directory = System.IO.Directory;


namespace Equanimity {
public static class MilkyUtils
{
    static public void BakeHSVIntoNewTexture(MaterialEditor editor)
    {
        foreach (Material mat in editor.targets)
        {
            EditorUtility.DisplayProgressBar("Baking Textures", "Preparing to bake", 1f);

            // Get main texture
            Texture2D albedo = mat.GetTexture("_MainTex") as Texture2D;
            if (albedo == null)
            {
                continue;
            }

            // Setup hsv baker shader
            Material hsv_baker = new Material(Shader.Find("Unlit/Milky_HSV_Baker"));
            hsv_baker.SetFloat("_Hue_Shift", mat.GetFloat("_Hue_Shift"));
            hsv_baker.SetFloat("_Saturation_Shift", mat.GetFloat("_Saturation_Shift"));
            hsv_baker.SetFloat("_Value_Shift", mat.GetFloat("_Value_Shift"));
            hsv_baker.SetTexture("_HSV_Mask", mat.GetTexture("_HSV_Mask"));
            hsv_baker.SetColor("_MainTex_Tint", mat.GetColor("_MainTex_Tint"));

            // Create new render texture, then blit! Blit will automatically assign _MainTex for us.
            RenderTexture destRT = new RenderTexture(albedo.width, albedo.height, 0);
            Graphics.Blit(albedo, destRT, hsv_baker);

            // Create the new albedo texture, copy from render texture
            Texture2D new_albedo = new Texture2D(albedo.width, albedo.height);
            RenderTexture.active = destRT;
            new_albedo.ReadPixels(new Rect(0, 0, destRT.width, destRT.height), 0, 0);
            new_albedo.Apply(); // Is this needed?
            RenderTexture.active = null;

            // Idk if this is needed, but free up and destroy render texture
            destRT.Release();
            UnityEngine.Object.DestroyImmediate(destRT);


            string original_texture_path = AssetDatabase.GetAssetPath(albedo);
            string original_material_path = AssetDatabase.GetAssetPath(mat);

            // Create new baked textures directory next to the material for ease of access for user
            string baked_textures_dir = Path.Combine(Directory.GetParent(original_material_path).FullName, "Baked Textures");
            Directory.CreateDirectory(baked_textures_dir);

            // Create new name and get its new path
            string new_texture_name = string.Concat(
                                            Path.GetFileNameWithoutExtension(original_texture_path),
                                            $"_HSV_Baked_{AssetDatabase.AssetPathToGUID(original_texture_path)}", // add GUID, unlikly user named a file with this schema
                                            ".png"
                                        );
            string new_texture_path = Path.Combine(baked_textures_dir, new_texture_name);

            {   // Write baked texture
                // Unfortunatly, Unity cannot save images for us, we have to make it ourselves and reload it before we assign
                byte[] _bytes = new_albedo.EncodeToPNG();
                System.IO.File.WriteAllBytes(new_texture_path, _bytes);
                Debug.Log($"Baked to {new_texture_path}");

                // Get path relative to project. ImportAsset needs path relative to project to work
                string new_texture_project_path = "Assets" + new_texture_path.Substring(Application.dataPath.Length);
                AssetDatabase.ImportAsset(new_texture_project_path);

                {   // We created a new file. 
                    Texture2D loaded_texture = AssetDatabase.LoadAssetAtPath(new_texture_project_path, typeof(Texture2D)) as Texture2D;
                    if (loaded_texture != null)
                    {
                        mat.SetTexture("_MainTex", loaded_texture);
                        mat.SetColor("_MainTex_Tint", new Color(1f, 1f, 1f, 1f));
                        mat.SetFloat("OKLAB_HSV_SHIFT", 0);
                        mat.DisableKeyword("OKLAB_HSV_SHIFT");
                    }
                }
            }
        }

        EditorUtility.ClearProgressBar();
    }
}
}
#endif