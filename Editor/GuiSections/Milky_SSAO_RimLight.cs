#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;

namespace Equanimity
{
    public class MilkySSAORimLight : MilkySection
    {
        public MilkySSAORimLight() 
        {
            title = "Rim Lighting";

            prop_group = new PropertyGroup(
            "USE_RIM_LIGHT",
            new List<PropertyGrouping>(){
              
                    new Property("_Rim_Light_Mode"),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Rim_Light_Tint"), 
                        new Property("_Rim_Light_Shadow_Tint"),
                        new Property("_Rim_Light_Shadow_Blur"),
                    }),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Rim_Light_Band"),
                        new Property("_Rim_Light_Blur"),
                    }),

                    new Property("_Rim_Light_Intensity"),
                    }
            );
        }
    }
}


#endif