#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOGlitter : MilkySSAOSection
    {
        public MilkySSAOGlitter() {

            title = "Glitter";

            prop_group = new PropertyGroup(
                "USE_GLITTER",
                new List<PropertyGrouping>(){

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Glitter_Mask"), 
                        new Property("_GLITTER_SHAPE"),
                        new Property("_Glitter_Density"),
                        new Property("_Glitter_Aspect"),

                        new Property("_Glitter_Rotation"), 
                        new Property("_Glitter_Rotation_Jitter"),
                        new Property("_Glitter_Offset"),
                        new Property("_Glitter_Size_Jitter"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Glitter_Anim_Speed"), 
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Glitter_Glow_Size"), 
                        new Property("_Glitter_Glow_Amt"),
                        new Property("_Glitter_Glow_Anim"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Glitter_Tint"), 
                        new Property("_Glitter_Glow_Tint"),
                        new Property("_Glitter_view_angle_influence"),

                        new Property("_Glitter_Dir_Light_Influence"), 
                        new Property("_Glitter_Specular_Power"),
                        new Property("_Glitter_Brightness"),
                        }
                    ),
                }
            ).DontDrawToggle();
        }
    }
}


#endif