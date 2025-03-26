#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOMatCap : MilkySSAOSection
    {

        public MilkySSAOMatCap()  {

            title = "MatCap";

            prop_group = new PropertyGroup(
                "USE_MATCAP",
                new List<PropertyGrouping>(){
                    new PropertyGroup(new List<PropertyGrouping>(){
                        new Property("_MatCap_Tint"), 
                        new Property("_MatCapMap"),
                        new Property("_MatCapMask"),
                        }
                    )}
            ).DontDrawToggle();
        }
    }
}


#endif