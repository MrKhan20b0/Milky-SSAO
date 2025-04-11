#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAODiffuse : MilkySection
    {
        PropertyGroup flat_shade_group;

        public MilkySSAODiffuse()  {
            title = "Diffuse Shading";

            prop_group = new PropertyGroup(
                "USE_DIFFUSE_SHADING",
                new List<PropertyGrouping>(){

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Diffuse_Tint_0"), 
                        new Property("_Diffuse_Band_0"),
                        new Property("_Diffuse_Blur_0"),
                        new Property("_Diffuse_Noise_Amt_0"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Diffuse_Tint_1"), 
                        new Property("_Diffuse_Band_1"),
                        new Property("_Diffuse_Blur_1"),
                        new Property("_Diffuse_Noise_Amt_1"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Diffuse_Tint_2"), 
                        new Property("_Diffuse_Band_2"),
                        new Property("_Diffuse_Blur_2"),
                        new Property("_Diffuse_Noise_Amt_2"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Diffuse_Border"), 
                        new Property("_Diffuse_Border_Blur"),
                        new Property("_Diffuse_Boarder_Tint"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("USE_FILM_GRAIN"), 
                        new PropertyGroup("USE_FILM_GRAIN", new List<PropertyGrouping>(){
                            new Property("_Noise_Grain_Opacity"),
                            new Property("_Noise_Grain_Density"),
                            new Property("_Noise_Grain_Anim")
                            }),
                        new Property("DIFFUSE_AFFECTED_BY_SHADOW"), 
                    }),
                }
            );

            flat_shade_group = new PropertyGroup(
                new List<PropertyGrouping>(){
                        new Property("_Flat_Diffuse_Tint"), 
                }
            );

        }

        protected override void DrawContent(MilkySSAOGUI gui, MaterialEditor materialEditor) { 
            // TODO: This should be controlled by a keyword selection
            if (gui.KeyWordEnabled(prop_group.toggle_name)) {
                prop_group.Draw(gui, materialEditor); 
            } else {
                flat_shade_group.Draw(gui, materialEditor);
            }
        }
    }
}


#endif