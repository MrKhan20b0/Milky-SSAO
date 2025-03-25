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
        // static private string anio_toggle = "USE_ANISO";
        // static private List<List<string>> use_aniso_props = new List<List<string>>() {
        //     new List<string>() {
        //         "_Anisio_Rotation_0"
        //     },

        //     new List<string>() {
        //         "_Anisio_Band_0" ,
        //         "_Anisio_Range_0",
        //     },

        //     new List<string>() {
        //         "_Anisio_Band_1",
        //         "_Anisio_Range_1",
        //     },

        //     new List<string>() {
        //         "_Anisio_Tint_0",
        //         "_Anisio_Tint_1",
        //     },

        //     new List<string>() {
        //         "_Anisio_Amt"
        //     },
        // };

        static private PropertyGroup prop_group = new PropertyGroup(
            "USE_ANISO",
            new List<PropertyGrouping>(){

                new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Rotation_0")}),

                new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Band_0"), new Property("_Anisio_Range_0")}),

                new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Band_1"), new Property("_Anisio_Range_1")}),

                new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Tint_0"), new Property("_Anisio_Tint_1")}),

                new PropertyGroup(new List<PropertyGrouping>(){new Property("_Anisio_Amt")})
            }
        );

        new public static void Draw(MilkySSAOGUI gui, MaterialEditor materialEditor, MaterialProperty[] properties)
        {
            prop_group.Draw(gui, materialEditor);
        }
    }
}


#endif