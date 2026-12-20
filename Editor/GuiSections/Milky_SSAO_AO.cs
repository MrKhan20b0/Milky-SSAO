#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOAO : MilkySection
    {
        public MilkySSAOAO() {
            title = "Ambient Occlusion";

            prop_group = new PropertyGroup(
                "USE_AO",
                new List<PropertyGrouping>(){
                    new Property("_AO_Color"),

                    new Property("USE_BAKED_AO"),
                    new PropertyGroup("USE_BAKED_AO", new List<PropertyGrouping>(){
                        new Property("_Baked_AO_Map"), 
                        new Property("_Baked_AO_Intensity")}
                    ),

                    new Property("USE_SSAO"),
                    new PropertyGroup("USE_SSAO", new List<PropertyGrouping>(){
                        new Property("_SSAO_Intensity"), 
                        new Property("_Kernel_Samples"), 
                        new Property("_Normal_Map_Depth_Str"), 
                        new Property("_KernelRadius"), 
                        new Property("_Bias"), 
                        new Property("_SSAO_Drive"), 
                        new Property("_Glow"), 
                        new Property("_Noise_Bias"), 
                        new Property("_Noise_Amount"),
                        new Property("SSAO_STATIC_NOISE")
                        },
                        MilkySSAORendering.SSAOTransprencyWarning
                    )
                    
                }
            );
        }
    }
}


#endif