#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOSpecular : MilkySSAOSection
    {
        public MilkySSAOSpecular() {

            title = "PBR Metallic & Specular";

            prop_group = new PropertyGroup(
                "USE_PBR_SPECULAR",
                new List<PropertyGrouping>(){

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_MetallicMap"), 
                        new Property("_Metallic"),
                    }),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("USE_GEOMETRIC_ROUGHNESS"),
                        new Property("_RoughnessMap"),
                        new Property("_Roughness"), 
                        new Property("INVERT_ROUGHNESS"),
                    }),

                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_Specular_Str"),
                        new Property("_Specular_Tint"),
                    })
                }
            ).DontDrawToggle();
        }
    }
}


#endif