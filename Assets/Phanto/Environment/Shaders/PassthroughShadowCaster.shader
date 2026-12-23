Shader "MR/PassthroughShadowCaster"
{
    Properties
    {
        [ToggleOff] _ZWrite ("ZWrite", Int) = 1.0
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry-1500" }
        LOD 200
        Cull Back

        Pass
        {
            Name "CameraDepth"
            Tags { "LightMode"="SRPDefaultUnlit" }
            ZWrite [_ZWrite]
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
