#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;

namespace Equanimity
{
    public class MilkySSAOLighting : MilkySection
    {
        public MilkySSAOLighting() 
        {
            title = "Lighting";

            prop_group = new PropertyGroup(
                new List<PropertyGrouping>(){
                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Min_Luminance"), 
                        new Property("_Max_Luminance"),

                        }
                    ),
                
                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Ambient_Factor"),
                        }
                    ),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("USE_VRC_LIGHT_VOLUMES"),
                        new PropertyGroup("USE_VRC_LIGHT_VOLUMES", new List<PropertyGrouping>(){
                            new Property("VRC_LIGHT_VOLUMES_VERTEX"),
                        })
                        }
                    )
                }
            );
        }
    }
}


#endif