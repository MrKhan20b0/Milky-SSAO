#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using UnityEngine.Rendering;
using System;


namespace Equanimity
{
    public class MilkySSAOAniso : MilkySSAOSection
    {
        public MilkySSAOAniso()
        {
            title = "Anisotropic Specular";

            prop_group = new PropertyGroup(
                "USE_ANISO",
                new List<PropertyGrouping>(){

                    new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Rotation_0")}),

                    new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Band_0"), new Property("_Anisio_Range_0")}),

                    new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Band_1"), new Property("_Anisio_Range_1")}),

                    new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Tint_0"), new Property("_Anisio_Tint_1")}),

                    new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Amt")})
                }
            ).DontDrawToggle();
        }
    }
}


#endif