#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;

namespace Equanimity
{
    public class MilkySSAOEmission : MilkySSAOSection
    {
        public MilkySSAOEmission() 
        {
            title = "Emission";

            prop_group = new PropertyGroup(
            "USE_EMISION",
            new List<PropertyGrouping>(){
                new PropertyGroup(new List<PropertyGrouping>(){
                    new Property("_Emmission_Tint"), 
                    new Property("_EmissionMap"),
                    new Property("_EmissionMask"),
                    }
                )}
            ).DontDrawToggle();
        }
    }
}


#endif