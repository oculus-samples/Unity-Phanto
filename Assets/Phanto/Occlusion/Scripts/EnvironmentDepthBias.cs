// Copyright (c) Meta Platforms, Inc. and affiliates.

using Meta.XR.Samples;
using UnityEngine;

namespace Phanto
{
    [MetaCodeSample("Phanto")]
    internal sealed class EnvironmentDepthBias : MonoBehaviour
    {
        private static readonly int s_depthBiasId = Shader.PropertyToID("_EnvironmentDepthBias");

        [SerializeField] private float _depthBias;
        [SerializeField] private bool _includeChildren;

        private void Awake()
        {
            if (_includeChildren)
            {
                foreach (var target in GetComponentsInChildren<Renderer>())
                {
                    Apply(target);
                }
            }
            else if (TryGetComponent<Renderer>(out var target))
            {
                Apply(target);
            }
        }

        private void Apply(Renderer target)
        {
            foreach (var material in target.materials)
            {
                if (material != null && material.HasProperty(s_depthBiasId))
                {
                    material.SetFloat(s_depthBiasId, _depthBias);
                }
            }
        }
    }
}
