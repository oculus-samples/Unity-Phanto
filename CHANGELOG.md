# Changelog

All notable changes to this project will be documented in this file.

## 12/16/2026

### Update

- Update to Unity 6000.3.13f1 (Unity 6.3 LTS)
- Update to Meta XR SDK v210 (Core, Interaction, MR Utility Kit, Haptics) and Meta XR Audio SDK v209
- The Android manifest no longer declares eye tracking as required (the project doesn't use it)
- Meta XR Core SDK 210 setting **Use Forward Head Pose** is on (its default)
- Remove the obsolete Interaction SDK `PhysicsGrabbable` from the Polterblast nozzle (no behavior change)
- Retry loading the room when MR Utility Kit's scene discovery fails
- Pin the Meta Tutorial Framework to 1.0.7, update the Depth API package and the Unity packages (Unity OpenXR: Meta 2.3.1)
- Add the Unity Pipeline package (Editor automation through the Unity CLI) and remove the Linux toolchain package (deprecated in Unity 6000.3)
- Update AppVersion to 0.3.3

## 12/16/2025

### Update

- Update to SDKs v83
- Update AppVersion to 0.3.2
