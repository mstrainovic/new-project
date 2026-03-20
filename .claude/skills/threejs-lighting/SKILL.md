---
name: threejs-lighting
description: Three.js lighting - light types, shadows, environment lighting. Use when adding lights, configuring shadows, setting up IBL, or optimizing lighting performance.
---

# Three.js Lighting

## Quick Start

```javascript
import * as THREE from "three";

// Ambient + directional is the most common setup
const ambientLight = new THREE.AmbientLight(0xffffff, 0.5);
scene.add(ambientLight);

const dirLight = new THREE.DirectionalLight(0xffffff, 1.0);
dirLight.position.set(5, 10, 5);
scene.add(dirLight);
```

## Light Types

### AmbientLight

Illuminates all objects equally from all directions. No shadows.

```javascript
const ambient = new THREE.AmbientLight(
  0xffffff, // color
  0.5,      // intensity
);
scene.add(ambient);
```

### DirectionalLight

Simulates sunlight - parallel rays from a direction. Supports shadows.

```javascript
const dirLight = new THREE.DirectionalLight(0xffffff, 1.0);
dirLight.position.set(5, 10, 5); // position determines direction
dirLight.target.position.set(0, 0, 0); // default: origin
scene.add(dirLight);
scene.add(dirLight.target); // must add target to scene

// Shadow setup
dirLight.castShadow = true;
dirLight.shadow.mapSize.width = 2048;
dirLight.shadow.mapSize.height = 2048;
dirLight.shadow.camera.near = 0.5;
dirLight.shadow.camera.far = 50;
dirLight.shadow.camera.left = -10;
dirLight.shadow.camera.right = 10;
dirLight.shadow.camera.top = 10;
dirLight.shadow.camera.bottom = -10;
dirLight.shadow.bias = -0.001; // reduce shadow acne

// Visualize shadow camera
const helper = new THREE.CameraHelper(dirLight.shadow.camera);
scene.add(helper);
```

### PointLight

Light emanating from a single point in all directions.

```javascript
const pointLight = new THREE.PointLight(
  0xff8800, // color
  1.0,      // intensity
  10,       // distance (0 = infinite)
  2,        // decay (physically correct = 2)
);
pointLight.position.set(0, 5, 0);
scene.add(pointLight);

// Shadow setup
pointLight.castShadow = true;
pointLight.shadow.mapSize.width = 1024;
pointLight.shadow.mapSize.height = 1024;
pointLight.shadow.camera.near = 0.1;
pointLight.shadow.camera.far = 20;

// Helper
const helper = new THREE.PointLightHelper(pointLight, 0.5);
scene.add(helper);
```

### SpotLight

Cone-shaped light from a point, like a flashlight or stage spotlight.

```javascript
const spotLight = new THREE.SpotLight(
  0xffffff, // color
  1.0,      // intensity
  20,       // distance
  Math.PI / 6, // angle (cone half-angle, max PI/2)
  0.3,      // penumbra (0-1, softness of edge)
  2,        // decay
);
spotLight.position.set(0, 10, 0);
spotLight.target.position.set(0, 0, 0);
scene.add(spotLight);
scene.add(spotLight.target);

// Shadow setup
spotLight.castShadow = true;
spotLight.shadow.mapSize.width = 1024;
spotLight.shadow.mapSize.height = 1024;
spotLight.shadow.camera.near = 0.5;
spotLight.shadow.camera.far = 30;
spotLight.shadow.focus = 1; // shadow focus (0-1)

// Helper
const helper = new THREE.SpotLightHelper(spotLight);
scene.add(helper);
```

### HemisphereLight

Sky/ground gradient light, good for outdoor scenes. No shadows.

```javascript
const hemiLight = new THREE.HemisphereLight(
  0x87ceeb, // sky color (top)
  0x8b7355, // ground color (bottom)
  0.6,      // intensity
);
scene.add(hemiLight);

// Helper
const helper = new THREE.HemisphereLightHelper(hemiLight, 1);
scene.add(helper);
```

### RectAreaLight

Rectangular light source (fluorescent panel, window light). No shadows.

```javascript
import { RectAreaLightHelper } from "three/examples/jsm/helpers/RectAreaLightHelper.js";
import { RectAreaLightUniformsLib } from "three/examples/jsm/lights/RectAreaLightUniformsLib.js";

// Must initialize before use
RectAreaLightUniformsLib.init();

const rectLight = new THREE.RectAreaLight(
  0xffffff, // color
  5,        // intensity
  4,        // width
  2,        // height
);
rectLight.position.set(0, 5, -5);
rectLight.lookAt(0, 0, 0);
scene.add(rectLight);

// Only works with MeshStandardMaterial and MeshPhysicalMaterial
const helper = new RectAreaLightHelper(rectLight);
scene.add(helper);
```

## Shadows

### Renderer Setup

```javascript
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap; // default: PCFShadowMap

// Shadow map types:
// THREE.BasicShadowMap       - fast, no filtering
// THREE.PCFShadowMap         - default, percentage closer filtering
// THREE.PCFSoftShadowMap     - softer edges (recommended)
// THREE.VSMShadowMap         - variance shadow map, soft but has artifacts
```

### Object Shadow Settings

```javascript
// Cast shadows (for lights and geometry)
mesh.castShadow = true;

// Receive shadows (show shadows on surface)
mesh.receiveShadow = true;

// Ground plane should receive but not cast
ground.receiveShadow = true;
ground.castShadow = false;
```

### Shadow Quality Tuning

```javascript
// Higher resolution = sharper shadows
dirLight.shadow.mapSize.set(4096, 4096);

// Adjust shadow camera frustum tightly around scene
dirLight.shadow.camera.left = -20;
dirLight.shadow.camera.right = 20;
dirLight.shadow.camera.top = 20;
dirLight.shadow.camera.bottom = -20;
dirLight.shadow.camera.near = 1;
dirLight.shadow.camera.far = 100;

// Fix shadow acne (self-shadowing artifacts)
dirLight.shadow.bias = -0.0005;
dirLight.shadow.normalBias = 0.02;

// Radius for PCFSoftShadowMap
dirLight.shadow.radius = 4;
```

## Environment Lighting (IBL)

Image-based lighting provides realistic reflections and ambient light.

### Using PMREMGenerator

```javascript
import { RGBELoader } from "three/examples/jsm/loaders/RGBELoader.js";

const pmremGenerator = new THREE.PMREMGenerator(renderer);
pmremGenerator.compileEquirectangularShader();

const rgbeLoader = new RGBELoader();
rgbeLoader.load("env.hdr", (texture) => {
  const envMap = pmremGenerator.fromEquirectangular(texture).texture;

  scene.environment = envMap; // PBR lighting for all materials
  scene.background = envMap;  // visible background

  texture.dispose();
  pmremGenerator.dispose();
});
```

### CubeCamera (Dynamic Reflections)

```javascript
const cubeRenderTarget = new THREE.WebGLCubeRenderTarget(256, {
  format: THREE.RGBFormat,
  generateMipmaps: true,
  minFilter: THREE.LinearMipmapLinearFilter,
});

const cubeCamera = new THREE.CubeCamera(0.1, 100, cubeRenderTarget);
scene.add(cubeCamera);

const material = new THREE.MeshStandardMaterial({
  envMap: cubeRenderTarget.texture,
  metalness: 1,
  roughness: 0,
});

// Update each frame for dynamic reflections
function animate() {
  cubeCamera.update(renderer, scene);
  renderer.render(scene, camera);
}
```

### Environment from CubeTexture

```javascript
const cubeLoader = new THREE.CubeTextureLoader();
const envMap = cubeLoader.load([
  "px.jpg", "nx.jpg",
  "py.jpg", "ny.jpg",
  "pz.jpg", "nz.jpg",
]);

scene.environment = envMap;
scene.background = envMap;
```

## LightProbe

Captures lighting from a cubemap for efficient indirect lighting.

```javascript
import { LightProbeGenerator } from "three/examples/jsm/lights/LightProbeGenerator.js";

const lightProbe = new THREE.LightProbe();
scene.add(lightProbe);

// Generate from environment map
cubeLoader.load(urls, (cubeTexture) => {
  scene.background = cubeTexture;
  lightProbe.copy(LightProbeGenerator.fromCubeTexture(cubeTexture));
});
```

## Common Lighting Setups

### Three-Point Lighting (Studio)

```javascript
// Key light - main light source
const keyLight = new THREE.DirectionalLight(0xffffff, 1.0);
keyLight.position.set(5, 5, 5);
scene.add(keyLight);

// Fill light - soften shadows from key
const fillLight = new THREE.DirectionalLight(0x8888ff, 0.3);
fillLight.position.set(-5, 0, 5);
scene.add(fillLight);

// Back/rim light - separate subject from background
const backLight = new THREE.DirectionalLight(0xffffff, 0.5);
backLight.position.set(0, 5, -5);
scene.add(backLight);

// Low ambient to prevent total darkness
const ambient = new THREE.AmbientLight(0xffffff, 0.1);
scene.add(ambient);
```

### Outdoor Scene

```javascript
// Sunlight
const sun = new THREE.DirectionalLight(0xfff5e0, 2.0);
sun.position.set(50, 80, 30);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.camera.left = -50;
sun.shadow.camera.right = 50;
sun.shadow.camera.top = 50;
sun.shadow.camera.bottom = -50;
scene.add(sun);

// Sky/ground color simulation
const hemi = new THREE.HemisphereLight(0x87ceeb, 0x8b7355, 0.8);
scene.add(hemi);
```

### Indoor Scene

```javascript
// Ambient to simulate bounced light
const ambient = new THREE.AmbientLight(0xfff8e7, 0.3);
scene.add(ambient);

// Ceiling lights
const positions = [[-3, 3, -3], [3, 3, -3], [-3, 3, 3], [3, 3, 3]];
positions.forEach(([x, y, z]) => {
  const light = new THREE.PointLight(0xfff8e7, 1.0, 8, 2);
  light.position.set(x, y, z);
  light.castShadow = true;
  scene.add(light);
});
```

## Performance Tips

1. **Limit shadow-casting lights**: Each shadow light = expensive render pass
2. **Use baked shadows**: For static scenes, bake shadows into textures
3. **Reduce shadow map size**: 512 or 1024 often sufficient for small scenes
4. **AmbientLight + DirectionalLight**: Cheapest effective combination
5. **Disable shadows on small/distant objects**: `mesh.castShadow = false`
6. **Use HemisphereLight instead of AmbientLight**: More realistic, same cost
7. **PMREMGenerator once**: Generate env maps at load, not every frame
8. **Layer-based culling**: Use `light.layers` to exclude objects

## Light Helpers

```javascript
// Show light position and direction
const dirHelper = new THREE.DirectionalLightHelper(dirLight, 1);
const pointHelper = new THREE.PointLightHelper(pointLight, 0.5);
const spotHelper = new THREE.SpotLightHelper(spotLight);
const hemiHelper = new THREE.HemisphereLightHelper(hemiLight, 1);

scene.add(dirHelper, pointHelper, spotHelper, hemiHelper);

// Update spot/directional helpers after moving target
spotHelper.update();
```

## See Also

- `threejs-fundamentals` - Scene and renderer setup
- `threejs-materials` - PBR materials that respond to lighting
- `threejs-textures` - Environment maps and light maps
