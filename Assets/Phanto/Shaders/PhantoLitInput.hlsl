#ifndef PHANTO_LIT_INPUT_INCLUDED
#define PHANTO_LIT_INPUT_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

CBUFFER_START(UnityPerMaterial)
    float4 _MainTex_ST;
    half4 _Color;
    half4 _RimColor;
    half _Glossiness;
#if defined(PHANTO_CRYSTAL)
    float4 _BumpMap_ST;
    float4 _EmissionMap_ST;
    half _Metallic;
    half _RimPower;
#else
    float4 _EmissiveTex_ST;
    float4 _RimTex_ST;
    half _Alpha;
    half _RimIntensity;
#endif
#if defined(PHANTO_ENVIRONMENT_OCCLUSION)
    float _EnvironmentDepthBias;
#endif
CBUFFER_END

#endif
