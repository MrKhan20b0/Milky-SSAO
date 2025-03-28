#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOMatCap : MilkySection
    {

        public MilkySSAOMatCap()  {

            title = "MatCap";


            prop_group = new PropertyGroup(
                new List<PropertyGrouping>(){
                    new Property("USE_MATCAP"),
                    new PropertyGroup("USE_MATCAP", new List<PropertyGrouping>(){
                        new Property("_MatCap_Tint"), 
                        new Property("_MatCapMap"),
                        new Property("_MatCapMask"),
                        new Property("_MatCap_Replace"),
                        new Property("_MatCap_Multiply"),
                        new Property("_MatCap_Add"),
                        }),

                    new Property("USE_MATCAP_1"),
                    new PropertyGroup("USE_MATCAP_1", new List<PropertyGrouping>(){
                        new Property("_MatCap_Tint_1"), 
                        new Property("_MatCapMap_1"),
                        new Property("_MatCapMask_1"),
                        new Property("_MatCap_Replace_1"),
                        new Property("_MatCap_Multiply_1"),
                        new Property("_MatCap_Add_1"),
                        }
                    ),
            });
        }
    }
}


#endif