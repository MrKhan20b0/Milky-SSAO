# Milky-SSAO
A stylized shader with screen space ambient occlusion (SSAO) for Unity.

This project was primarily made to explore realtime ambient occlusion rendering, but other features have been added to make the shader more applicable for others.

In genral, SSAO is a post processing effect, however, this implementation is not. It was created to be used without the need of any C# scripting.

<p align="center">
<img src="./Showcase/Showcase_2k.png" alt="NH-01 Rendering" width="512"/>
</p>

# Installation
[See releases](https://github.com/MrKhan20b0/Milky-SSAO/releases)

### 📦 Unity package
* Drag the unziped contents of `equa.nimity.milky.zip` into your projects packages directory.

### 📦 Unity package manager
* In Unity, go to Window > Package manager.
* Select the plus (+), and select install from disk.
* Select the package.json file from the unziped contents of `equa.nimity.milky.zip`

### 📦 VCC
* [Install through VCC](https://equanimity20b0.github.io/vpm-listing/)

# Usage
When selecting a shader in a material inspector window; the shader will be accessible at `_equanimity/Milky_SSAO`.

# features
* [Multilayer Diffuse Shading](#multilayer-diffuse-shading)
* [Screen Space Ambient Occlusion](#screen-space-ambient-occlusion)
* [Baked Ambient Occlusion](#baked-ambient-occlusion)
* [PBR Metallic, Reflective, and Specular Rendering](#pbr-metallic-reflective-and-specular-rendering)
* [Anisotropic Specular Rendering](#anisotropic-specular-rendering)
* [Mat Cap](#mat-cap)
* [Emission](#emission)

## Multilayer Diffuse Shading
<p align="middle">
  <img src="./Showcase/All.png" width="300" />
  <img src="./Showcase/No Diffuse.png" width="300" /> 
</p>

### Parameters
#### `Tint` 
* Determines color/tint of each band
#### `Band`
* Determines the start location of the band relative to the light direction
#### `Blur`
* Determines how sharp or soft the band's boundary is

## Screen Space Ambient Occlusion
<p align="middle">
  <img src="./Showcase/All.png" width="300" />
  <img src="./Showcase/no AO.png" width="300" /> 
</p>

> [!IMPORTANT]
> SSAO requires the camera's depth texture to be enabled.
> This may be done through [scripting](https://docs.unity3d.com/Manual/SL-CameraDepthTexture.html), or ensuring that a directional light is in the scene.
> If using this shader in VRC, a directional light prefab is available at `Packages > equa.nimity.milky > Prefabs`. Place this on your avi.

> [!CAUTION]
> Having SSAO enabled is performance heavy. Older hardware can struggle with this enabled. 
> Performance is linked to the number of samples used; see below for more info.

### Parameters
#### `Color`
* Determines color/tint of occluded areas.
#### `Intensity`
* Determines strength of occluded shading.
#### `Samples`
* Determines the number of screen space samples to take in order to determine if a fragment is occluded or not. SSAO is performance heavy, so smaller samples will lead to better performance, but a poorer result visually.
#### `Normal Map AO Strength`
* Will fake AO by using the normal map as if it were a height map.
#### `AO Radius`
* Determines the distance, or range, of the occluded areas.
#### `AO Threshold`
* Offsets the required occlusion amount in order for a fragment to be considered occluded .
#### `AO Drive / Blur`
* Determines how sharp or soft the occluded boundary will be.
#### `Depth Glow`
* A lackluster range check to prevent AO shading glow.
#### `Noise Amount`
* Controls how noisy the AO regions will be.
#### `Noise Bias`
* Noise amount controls both randomizing sampling and adding noise to the occluded area. This parameter controls how much the added noise should be added. randomizing sampling is not affected.

## Baked Ambient Occlusion
Baked ambient occlusion may be used alongside SSAO.
### `Parameters`
#### `Color` 
* Determines color/tint of occluded areas.
#### `AO Map` 
* Baked AO Map
#### `AO Map Intensity`
* Determines the influence of the AO Map

## PBR Metallic, Reflective, and Specular Rendering
<p align="middle">
  <img src="./Showcase/All.png" width="300" />
  <img src="./Showcase/No Metallics.png" width="300" /> 
</p>

#### `Metallic Map`
* Texture denoting how metallic the material should be
#### `Smoothness Map`
* Texture denoting how smooth the material should be
#### `Use geometric smoothness`
* The normal map is used to determine the materials smoothness
#### `Invert Smoothness`
* Will treat the smoothness map, or geometric smoothess if enabled, as roughness instead.
#### `Metallic`
* Determines how metallic the material should be.
#### `Smoothness`
* Determines how smooth the material should be.
#### `Specular Str`
* Controls how strong reflections and specular lighting should appear on the material.
#### `Specular Tint`
* Controls the tint of the light reflected.

## Anisotropic Specular Rendering
<p align="middle">
  <img src="./Showcase/All.png" width="300" />
  <img src="./Showcase/No Anisio.png" width="300" /> 
</p>

#### `Aniso Rotation`
* Determines the orientation of the aniso specular lighting.
#### `Aniso Band`
* Determines the location of the 1st or 2nd specular band.
#### `Aniso Range`
* Determines the size, or breadth, of the specular band.
#### `Aniso Tint`
* Determines the color of the 1st or 2nd specular band.

## Mat Cap
<p align="middle">
  <img src="./Showcase/All.png" width="300" />
  <img src="./Showcase/Mat Caps.png" width="300" /> 
</p>

#### `Mat Cap`
* Mat cap texture to be used.
#### `Mat Cap Mask`
* Controls which portions of the mesh should have the mat cap applied to.

## Emission

#### `Tint`
* Controls the color of the emission.
#### `Emission Map`
* Controls the color of the emission with a texture.
#### `Emission Mask`
* Controls which portions of the mesh should have the emission applied to.

# References
[Learn OpenGL Screen Space Ambient Occlusion](https://learnopengl.com/Advanced-Lighting/SSAO)

[Learn OpenGL Physical Based Rendering](https://learnopengl.com/PBR/Lighting)

[An Efficient Depth Linearization Method For Oblique View Frustums by Alexander V. Popov](https://jcgt.org/published/0005/04/03/paper.pdf)

[Kajiya Kay Hair Rendering](https://zhuanlan.zhihu.com/p/363829203)

[Advanced VR Rendering by Alex Vlachos](https://youtu.be/JO7G38_pxU4?si=qQ14Q_5pUAS6RAmg&t=2921)

# License
[MIT](./LICENSE)
