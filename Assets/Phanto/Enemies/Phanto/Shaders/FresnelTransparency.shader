Shader "Phanto/FresnelTransparency"
{
    Properties
    {
        _Color ("Color", Color) = (1,1,1,1)
        _Alpha ("Base Alpha", Range(0,1)) = 1.0
        _MainTex ("Albedo (RGB)", 2D) = "white" {}
        _Glossiness ("Smoothness", Range(0,1)) = 0.5
        _EmissiveTex("Emission Map", 2D) = "black" {}
        _RimColor("Rimlight Color", Color) = (1,1,1,1)
        _RimTex("Rimlight Texture", 2D) = "white" {}
        _RimIntensity("Rimlight Intensity", Range(0.0, 2.0)) = 0.0
        _EnvironmentDepthBias ("Environment Depth Bias", Float) = 0.0
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
        LOD 200
        Cull Back

        HLSLINCLUDE
        #define PHANTO_ENVIRONMENT_OCCLUSION 1
        #include "../../../Shaders/PhantoLitInput.hlsl"
        ENDHLSL

        // Intentionally use two forward draw tags; the depth draw must precede the color draw.
        Pass
        {
            Name "CameraDepth"
            Tags { "LightMode"="SRPDefaultUnlit" }
            ZWrite On
            ZTest LEqual
            ColorMask 0

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex PhantoDepthVertex
            #pragma fragment PhantoDepthFragment
            #pragma multi_compile_instancing
            #include "../../../Shaders/PhantoCameraDepth.hlsl"
            ENDHLSL
        }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode"="UniversalForward" }
            ZWrite Off
            ZTest LEqual
            Blend One OneMinusSrcAlpha

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex PhantoLitVertex
            #pragma fragment PhantoLitFragment
            #pragma multi_compile_instancing
            #pragma multi_compile_fragment _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_fragment _ _ADDITIONAL_LIGHTS
            #pragma multi_compile_fragment _ HARD_OCCLUSION SOFT_OCCLUSION
            #define _SURFACE_TYPE_TRANSPARENT 1
            #define _ALPHAPREMULTIPLY_ON 1
            #include "../../../Shaders/PhantoLitForward.hlsl"
            ENDHLSL
        }

        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode"="ShadowCaster" }
            ZWrite On
            ZTest LEqual
            ColorMask 0

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex ShadowPassVertex
            #pragma fragment ShadowPassFragment
            #pragma multi_compile_instancing
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #include "Packages/com.unity.render-pipelines.universal/Shaders/ShadowCasterPass.hlsl"
            ENDHLSL
        }
    }
    FallBack Off
}
