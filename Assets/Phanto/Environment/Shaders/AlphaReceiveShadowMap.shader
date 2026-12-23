// technique based on "Custom Shadow Mapping in Unity"
// https://shahriyarshahrabi.medium.com/custom-shadow-mapping-in-unity-c42a81e1bbf8

Shader "MR/AlphaReceiveShadowMap"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _ShadowAlpha ("Shadow Alpha", float) = 0.5
        _ShadowColor ("Shadow Color", Color) = (0.5,0.5,0.5)
        _BaseColor ("Base Color", Color) = (0,0,0)
        _EnvironmentDepthBias("Depth Bias", float) = 0.06
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque"
            "Queue"="Geometry-1500"
            "IgnoreProjector"="True"
            "PreviewType"="Plane"
        }
        LOD 200
        Cull Back

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

        CBUFFER_START(UnityPerMaterial)
            float4 _MainTex_ST;
            float _ShadowAlpha;
            float4 _ShadowColor;
            float4 _BaseColor;
            float _EnvironmentDepthBias;
        CBUFFER_END
        ENDHLSL

        // Intentionally use two forward draw tags; the scene mesh reserves depth before blending shadows.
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
            #include "../../Shaders/PhantoCameraDepth.hlsl"
            ENDHLSL
        }

        Pass
        {
            Name "ReceiveShadow"
            Tags { "LightMode"="UniversalForward" }
            ZWrite Off
            ZTest LEqual
            ColorMask RGBA
            Blend SrcAlpha OneMinusSrcAlpha

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex ReceiveShadowVertex
            #pragma fragment ReceiveShadowFragment
            #pragma multi_compile_instancing
            #pragma multi_compile_fragment _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_fragment _ HARD_OCCLUSION SOFT_OCCLUSION
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
            #include "Packages/com.meta.xr.sdk.core/Shaders/EnvironmentDepth/URP/EnvironmentOcclusionURP.hlsl"

            struct Attributes
            {
                float3 positionOS : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
                UNITY_VERTEX_OUTPUT_STEREO
            };

            Varyings ReceiveShadowVertex(Attributes input)
            {
                Varyings output = (Varyings)0;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
                output.positionCS = TransformObjectToHClip(input.positionOS);
                output.positionWS = TransformObjectToWorld(input.positionOS);
                return output;
            }

            float4 ReceiveShadowFragment(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

                half shadow = 0.0h;
            #if defined(MAIN_LIGHT_CALCULATE_SHADOWS)
                float4 shadowCoord = TransformWorldToShadowCoord(input.positionWS);
                shadow = 1.0h - MainLightShadow(shadowCoord, input.positionWS, half4(1, 1, 1, 1), half4(0, 0, 0, 0));
            #endif
                float4 color;
                color.rgb = lerp(_BaseColor.rgb, _ShadowColor.rgb, shadow);
                color.a = shadow * _ShadowAlpha;
            #if defined(HARD_OCCLUSION) || defined(SOFT_OCCLUSION)
                if (color.a > 0.000001)
                {
                    float visibility = META_DEPTH_GET_OCCLUSION_VALUE_WORLDPOS(input.positionWS, _EnvironmentDepthBias);
                    color.a *= visibility;
                }
            #endif
                return color;
            }
            ENDHLSL
        }
    }
    FallBack Off
}
