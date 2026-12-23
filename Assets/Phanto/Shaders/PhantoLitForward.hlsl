#ifndef PHANTO_LIT_FORWARD_INCLUDED
#define PHANTO_LIT_FORWARD_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

#if defined(PHANTO_ENVIRONMENT_OCCLUSION)
#include "Packages/com.meta.xr.sdk.core/Shaders/EnvironmentDepth/URP/EnvironmentOcclusionURP.hlsl"
#endif

TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
#if defined(PHANTO_CRYSTAL)
TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
TEXTURE2D(_EmissionMap); SAMPLER(sampler_EmissionMap);
#else
TEXTURE2D(_EmissiveTex); SAMPLER(sampler_EmissiveTex);
TEXTURE2D(_RimTex); SAMPLER(sampler_RimTex);
#endif

struct PhantoLitAttributes
{
    float3 positionOS : POSITION;
    float3 normalOS : NORMAL;
#if defined(PHANTO_CRYSTAL)
    float4 tangentOS : TANGENT;
#endif
    float2 uv : TEXCOORD0;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct PhantoLitVaryings
{
    float4 positionCS : SV_POSITION;
    float2 uv : TEXCOORD0;
    float3 positionWS : TEXCOORD1;
    float3 normalWS : TEXCOORD2;
#if defined(PHANTO_CRYSTAL)
    half4 tangentWS : TEXCOORD3;
#endif
    UNITY_VERTEX_INPUT_INSTANCE_ID
    UNITY_VERTEX_OUTPUT_STEREO
};

PhantoLitVaryings PhantoLitVertex(PhantoLitAttributes input)
{
    PhantoLitVaryings output = (PhantoLitVaryings)0;
    UNITY_SETUP_INSTANCE_ID(input);
    UNITY_TRANSFER_INSTANCE_ID(input, output);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

    output.positionCS = TransformObjectToHClip(input.positionOS);
    output.positionWS = TransformObjectToWorld(input.positionOS);
    output.normalWS = TransformObjectToWorldNormal(input.normalOS);
    output.uv = input.uv;
#if defined(PHANTO_CRYSTAL)
    output.tangentWS = half4(TransformObjectToWorldDir(input.tangentOS.xyz),
                            input.tangentOS.w * GetOddNegativeScale());
#endif
    return output;
}

half4 PhantoLitFragment(PhantoLitVaryings input) : SV_Target
{
    UNITY_SETUP_INSTANCE_ID(input);
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

    InputData lighting = (InputData)0;
    lighting.positionWS = input.positionWS;
    lighting.positionCS = input.positionCS;
    lighting.viewDirectionWS = GetWorldSpaceNormalizeViewDir(input.positionWS);
    lighting.normalWS = NormalizeNormalPerPixel(input.normalWS);
#if defined(MAIN_LIGHT_CALCULATE_SHADOWS)
    lighting.shadowCoord = TransformWorldToShadowCoord(input.positionWS);
#endif
    lighting.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

    half4 albedo = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, TRANSFORM_TEX(input.uv, _MainTex)) * _Color;
    SurfaceData surface = (SurfaceData)0;
    surface.albedo = albedo.rgb;
    surface.smoothness = _Glossiness;
    surface.occlusion = 1.0h;
    surface.normalTS = half3(0.0h, 0.0h, 1.0h);

    // The original rim uses the geometric normal, before applying the crystal normal map.
    half rim = 1.0h - saturate(dot(lighting.viewDirectionWS, lighting.normalWS));
#if defined(PHANTO_CRYSTAL)
    surface.metallic = _Metallic;
    surface.alpha = albedo.a;
    surface.emission = _RimColor.rgb * pow(rim, _RimPower)
        + SAMPLE_TEXTURE2D(_EmissionMap, sampler_EmissionMap, TRANSFORM_TEX(input.uv, _EmissionMap)).rgb;
    surface.normalTS = UnpackNormal(SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, TRANSFORM_TEX(input.uv, _BumpMap)));
    float3 bitangentWS = cross(input.normalWS, input.tangentWS.xyz) * input.tangentWS.w;
    lighting.tangentToWorld = half3x3(input.tangentWS.xyz, bitangentWS, input.normalWS);
    lighting.normalWS = NormalizeNormalPerPixel(TransformTangentToWorld(surface.normalTS, lighting.tangentToWorld));
#else
    surface.alpha = _Alpha * albedo.a;
    surface.emission = SAMPLE_TEXTURE2D(_EmissiveTex, sampler_EmissiveTex, TRANSFORM_TEX(input.uv, _EmissiveTex)).rgb
        + _RimColor.rgb * SAMPLE_TEXTURE2D(_RimTex, sampler_RimTex, TRANSFORM_TEX(input.uv, _RimTex)).rgb
        * smoothstep(0.0h, 1.0h, rim * _RimIntensity);
#endif

    lighting.bakedGI = SampleSHPixel(half3(0.0h, 0.0h, 0.0h), lighting.normalWS);
    half4 color = UniversalFragmentPBR(lighting, surface);
#if !defined(PHANTO_CRYSTAL)
    // URP premultiplies diffuse in its BRDF; Built-in Standard also retains reflectivity in output alpha.
    half oneMinusReflectivity = OneMinusReflectivityMetallic(surface.metallic);
    color.a = (1.0h - oneMinusReflectivity) + surface.alpha * oneMinusReflectivity;
#elif !defined(PHANTO_ENVIRONMENT_OCCLUSION)
    color.a = 1.0h;
#endif
#if defined(PHANTO_ENVIRONMENT_OCCLUSION)
    // Core scales RGBA in place; it does not clip or suppress depth writes.
    META_DEPTH_OCCLUDE_OUTPUT_PREMULTIPLY_WORLDPOS(input.positionWS, color, _EnvironmentDepthBias);
#endif
    return color;
}

#endif
