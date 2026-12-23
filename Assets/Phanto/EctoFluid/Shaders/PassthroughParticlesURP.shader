Shader "Phanto/Passthrough Particles"
{
    Properties
    {
        [MainTexture] _BaseMap ("Base Map", 2D) = "white" {}
        [MainColor] _BaseColor ("Base Color", Color) = (1, 1, 1, 1)
        _BaseColorAddSubDiff ("Particle Color Add/Sub/Difference", Vector) = (0, 0, 0, 0)
        [Toggle(_EMISSION)] _EmissionEnabled ("Emission", Float) = 0
        [HDR] _EmissionColor ("Emission Color", Color) = (0, 0, 0, 1)
        _EmissionMap ("Emission Map", 2D) = "white" {}
        [Toggle(_FLIPBOOKBLENDING_ON)] _FlipbookBlending ("Flipbook Blending", Float) = 0
        [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Cull", Float) = 2
        [HideInInspector] _Surface ("Surface", Float) = 1
        _EnvironmentDepthBias ("Environment Depth Bias", Float) = 0
    }

    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" "IgnoreProjector"="True" }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode"="UniversalForward" }
            Blend SrcAlpha OneMinusSrcAlpha
            ColorMask RGB
            ZWrite Off
            Cull [_Cull]

            HLSLPROGRAM
            #pragma target 3.5
            #pragma never_use_dxc
            #pragma vertex vertParticleUnlit
            #pragma fragment fragParticleUnlit
            #pragma shader_feature_local _FLIPBOOKBLENDING_ON
            #pragma shader_feature_local_fragment _EMISSION
            #pragma shader_feature_local_fragment _COLORADDSUBDIFF_ON
            #pragma multi_compile_fog
            #pragma multi_compile_instancing
            #pragma instancing_options procedural:ParticleInstancingSetup
            #pragma multi_compile _ HARD_OCCLUSION SOFT_OCCLUSION

            #define _SURFACE_TYPE_TRANSPARENT 1
            #include "Packages/com.meta.xr.depthapi.urp/Shaders/StandardShaders/ParticlesUnlitInput.hlsl"
            #include "Packages/com.meta.xr.depthapi.urp/Shaders/StandardShaders/ParticlesUnlitForwardPass.hlsl"
            ENDHLSL
        }
    }

    FallBack Off
}
