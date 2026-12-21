# Alejandro Herrera: graphics, simulation and engine projects

I'm a producer turned graphics and simulation engineer, with 9+ years in games at Turn 10 Studios and Microsoft. I'm now earning an M.S. in Computer Science at DigiPen Institute of Technology (expected December 2027).

This page shows what I've built, in video and plain descriptions. There is nothing to install or run.

**Projects**

- [Real-time ray tracing in Vulkan](#real-time-ray-tracing-in-vulkan): path tracing, temporal accumulation and denoising on the GPU
- [Three-body problem](#three-body-problem): interactive 3D gravity simulation
- [Real-time OpenGL renderer](#real-time-opengl-renderer): shadows, reflections and image-based lighting
- [2D game engine in C++](#2d-game-engine-in-c): from an empty game loop to two playable games, Omega and Asteroids

---

## Real-time ray tracing in Vulkan

![The San Miguel courtyard scene rendered in real time with a GPU path tracer](media/rtrt/hero.gif)

A real-time path tracer built on Vulkan's hardware ray tracing pipeline. Each frame traces light paths through the scene on the GPU, then reuses earlier frames and filters out noise to produce a clean image. The demo renders the San Miguel scene at over 100 FPS on an RTX 4080 SUPER.

**What I implemented**
- **Monte Carlo path tracing:** light paths that bounce through the scene, averaging random samples to estimate indirect lighting
- **Explicit light connection:** a direct ray toward a light at each bounce, so lit areas converge much faster
- **Temporal history accumulation with reprojection:** each pixel is matched to where it was last frame, so samples keep adding up while the camera moves
- **À-Trous wavelet denoiser:** a multi-pass edge-aware filter that smooths noise while keeping geometry and texture edges sharp

<!-- TODO: challenge paragraph, to be supplied by Alejandro -->

**Built with:** C++, Vulkan (ray tracing pipeline), GLSL

**Course:** CS-599 Vulkan and Real Time Ray Tracing, Dr. Gary Herron, DigiPen Institute of Technology. The course supplied the rtrtFramework starter framework.

**Scene:** San Miguel, modelled by and copyright Guillermo M. Leal Llaguno ([evvisual.com](http://www.evvisual.com/)). 2017 version improved by Morgan McGuire, Guedis Cardenas and Michael Mara at Williams College and Nicholas Hull at NVIDIA, with permission from Mr. Llaguno. From the [McGuire Computer Graphics Archive](http://casual-effects.com/data), used for educational purposes with attribution.

🎬 **[Full video](media/rtrt/demo.mp4)**

**Next steps (as of December 2026)**
- **Glossy and mirror reflections:** the path tracer currently samples a diffuse (cosine-weighted) BRDF only, so water and polished surfaces render matte. Next is a microfacet (GGX) specular BRDF.
- **Stable frames without accumulation:** fix a frame-to-frame brightness flicker that appears when accumulation is turned off.
- **Dynamic lighting:** a movable sun and sky, to show the renderer under changing light.
- **Advanced Graphics:** continuing this work in Advanced Graphics next semester.

---

## Three-body problem

<!-- MEDIA: temporary hero, replace when the new recording is ready -->
![Three bodies trace a figure-eight orbit, a thruster kicks one off course, and two of them collide](media/threebody/demo.gif)

An interactive 3D simulation of three masses pulling on each other through gravity. The problem has no general closed-form solution, so the motion is computed numerically. You can drag bodies and velocity arrows to set up a run, change the masses, and fire thrusters while it plays.

**What I implemented**
- Equations of motion derived from the Lagrangian, then rewritten as 18 first-order equations
- A velocity Verlet integrator with a fixed step of 0.0005, plus RK4 for comparison
- Collision checks after every step, and thruster impulses that land exactly on their scheduled time
- Live readouts of energy, energy drift, momentum and angular momentum
- Five starting setups, including the figure-eight orbit, the Lagrange triangle and the Pythagorean 3-4-5 problem

**Challenge: knowing the answer is right.** With no exact solution to compare against, I tested what physics says must hold. Over three loops of the figure-eight, Verlet's relative energy error rises and falls within each orbit but stays below 2 × 10⁻⁷ and doesn't drift. That is because the integrator is symplectic: it preserves the geometric structure of the motion, so energy errors stay bounded instead of building up. Total momentum stays at rounding level, and the bodies return to within 3 × 10⁻⁵ of where they started.

**Known limit: close passes.** Gravity spikes as bodies nearly touch, and a fixed step loses accuracy there. The energy error reaches about 5 × 10⁻⁴ just before the demo's collision. Adaptive time steps would be the next improvement.

**Built with:** JavaScript, Three.js (rendering only)

**Course:** PHY-500 Advanced Physics, Ben Davis, DigiPen Institute of Technology

🎬 **[Full video](media/threebody/demo.mp4)**

---

## Real-time OpenGL renderer

![A reflective teapot on a wooden box casts a shadow across a stone floor in an outdoor scene lit by an HDR sky](media/opengl/hero.gif)

A multi-pass renderer that lights an outdoor scene from a high dynamic range (HDR) photo of a real sky. A reflective teapot sits at the center of the scene, and a shadow-mapped light casts real-time shadows across the floor and terrain. Every frame takes four passes: one for shadows, two for reflections and one for the final image.

**What I implemented**
- **Shadows:** shadow mapping with a 2048 × 2048 floating-point depth map
- **Reflections:** dual-paraboloid maps, which capture the full surroundings in two 1024 × 1024 images, redrawn every frame
- **Image-based lighting:** diffuse light from an irradiance map and mirror-direction highlights from the HDR sky
- **Materials:** a microfacet-style BRDF with Fresnel, textures and normal mapping
- **Final image:** tone mapping, exposure control and gamma correction

**Challenge: shadow acne.** My first shadows covered lit surfaces in dark speckles, because each surface was compared against its own stored depth. I added the two fixes the assignment called for, a depth offset and front-face culling, with a menu to compare them. Culling cleaned up solid objects but not the floor or grass, which have no back side. The offset fixed those. Feedback pointed out that at 0.1 it left a gap between walls and their shadows. Testing smaller values brought it down to 0.006, which closed the gap and left only a few light dots along shadow edges.

**Built with:** C++, OpenGL, GLSL

**Course:** CS-541 Advanced Computer Graphics, Dr. Gary Herron, DigiPen Institute of Technology. The course supplied the starter framework (window, base scene and geometry, shader and render-target helper classes), textures, and HDR skies with precomputed irradiance maps.

🎬 **[Full video](media/opengl/demo.mp4)**

---

## 2D game engine in C++

<!-- MEDIA: replace with media/engine/hero.gif -->
<!-- MEDIA placeholder: hero GIF, Omega arena gameplay -->

A component-based 2D engine built over a semester, ending in two playable games. The more advanced one, Omega, is an arena shooter where ships, shots and asteroids bounce off the walls. It builds on the first, an Asteroids-style shooter with growing waves, scoring and screen wrap.

**What I implemented**
- The game loop, scene switching, and vector and matrix math
- Game objects assembled from parts (transform, sprite, physics, behavior, collider) and loaded from JSON files
- State machines for ship, bullet and asteroid behavior
- Sprite animation, on-screen text, and score and wave tracking
- Circle and line collision. Wall checks test an object's whole path each frame, so fast shots can't slip through thin walls, and they repeat after each bounce to handle corners
- A three-second ship destruction sequence of sparks, a fade to white and a final flash

**Built with:** C++, DigiPen's DGL graphics library, JSON

**Course:** CS-529 Fundamentals of Game Development, Mark Seminatore, DigiPen Institute of Technology. The course supplied the graphics library, class interfaces with step-by-step implementation notes, some starter code, and art and data files.

<!-- MEDIA: add link to media/engine/demo.mp4 -->
<!-- MEDIA placeholder: full video -->

---

Source code available on request where course policy allows.
