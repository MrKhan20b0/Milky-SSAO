#if UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using System;
using System.Reflection;


namespace Equanimity
{
    static class MilkyOptimizer
    {
        // TODO: Take a look at IVRCSDKPreprocessAvatarCallback
        static void BakeUniforms()
        {
            /*
                - FIRST: TEST WITH DEFINE !!!!!

                - Find which properties should be baked. Texture props are not baked!
                - In the future, animated props should not be baked

                - Find location of uniforms with <UNIFORMS>.
                - Regex match to find uniform type and names.
                - Look up prop value set in material and create define.
                
                - Take unchanged lines from original shader and mix/replace with new defines

                ! Similarly do the same for the properties section of the shader file.
            */
        }

    }
}
#endif