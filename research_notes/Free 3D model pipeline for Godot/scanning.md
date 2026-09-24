# Phone-based photogrammetry / 3D scanning for game-ready props (state as of Sept 2026)

> Method note: vendor pages (realityscan.com, poly.cam, kiriengine.app, cgchannel.com) were **blocked by the network proxy** for direct fetching in this session, so most facts below come from search-result snippets of those pages and of third-party reviews. GitHub was fetchable. Anything that came only from a third-party/competitor blog is flagged. Pricing and free-tier terms change often, so re-check the official pricing pages before relying on them.

## 1. Apps and free tiers (2025–2026): which export textured GLB/OBJ for free, and licensing

### Takeaway
The strongest fully free, commercially usable path is **Epic RealityScan Mobile (capture + GLB/OBJ export, free including commercial use)** and/or **RealityScan 2.x desktop (formerly RealityCapture; free under US$1M annual gross revenue)**. **KIRI Engine**'s free tier also has unlimited scans and exports as of March 2026, but its game-useful extras (quad retopology, PBR, featureless/shiny scanning) are Pro-only. **Polycam**'s free tier is limited (reportedly GLTF/GLB export only, with photo caps). **Scaniverse** is free and exports meshes and splats, but third-party sources say commercial-use rights need a paid Plus/Pro tier, which is a licensing risk for a shipped game.

### Cited Findings
**Epic RealityScan Mobile (iOS/Android)**
- RealityScan Mobile 1.9 is the latest version of the free mobile app, released in August 2026. It is free, including for commercial use — [RealityScan](https://www.realityscan.com/); [Google Play listing](https://play.google.com/store/apps/details?id=com.epicgames.realityscan&hl=en)
- Since v1.5 (June 2024) you can crop scans on the phone and download the model straight to the device as **OBJ or GLB**, with no Sketchfab round-trip — [CG Channel, RealityScan 1.5](https://www.cgchannel.com/2024/06/realityscan-1-5-saves-3d-models-directly-to-your-phone/); [RealityScan Mobile page](https://www.realityscan.com/mobile)
- v1.7 shipped alongside RealityScan 2.0 in June 2025, and v1.8 in November 2025 — [CG Channel 2.0 + Mobile 1.7](https://www.cgchannel.com/2025/06/epic-games-releases-realityscan-2-0-and-realityscan-mobile-1-7/); [CG Channel Mobile 1.8](https://www.cgchannel.com/2025/11/epic-games-releases-realityscan-mobile-1-8/) (details of 1.8 not retrieved; the page was blocked)
- By default the mobile EULA lets Epic use your scan data to train products and services. You can opt out in the app settings — [search summary of realityscan.com/license and third-party pages](https://www.realityscan.com/license) (**flag:** from a snippet, not verified on the page)

**RealityScan 2.x desktop (formerly RealityCapture)**
- Rebranded from RealityCapture to RealityScan 2.0 in June 2025 — [RealityScan 2.0 news](https://www.realityscan.com/news/realityscan-20-new-release-brings-powerful-new-features-to-a-rebranded-realitycapture); [Digital Production](https://digitalproduction.com/2025/06/17/realityscan-2-0-epic-gives-realitycapture-a-new-name-and-new-tricks/)
- Free for students, educators, and individuals/companies with **annual gross revenue below US$1M**. Above that it costs **US$1,250 per seat per year** — [RealityScan license](https://www.realityscan.com/license); [3dtoolwiki](https://3dtoolwiki.com/tools/realityscan)
- Exports include Wavefront OBJ and binary glTF (.glb), among others, plus LOD export — [RealityScan Help: Model Export](https://rshelp.capturingreality.com/en-US/tools/export.htm); [LOD Export](https://rshelp.capturingreality.com/en-US/tools/lodexport.htm)
- 2.0 added **AI masking**: a trained segmentation model removes backgrounds automatically — [RealityScan 2.0 news](https://www.realityscan.com/news/realityscan-20-new-release-brings-powerful-new-features-to-a-rebranded-realitycapture)
- Built-in simplification, unwrap options, and **texture reprojection**, which bakes detail from the high-poly mesh into **normal and displacement maps** on a simplified mesh — [RealityScan Help: Texture Reprojection](https://rshelp.capturingreality.com/en-US/tools/reprojection.htm); [RealityScan 2.0 news](https://www.realityscan.com/news/realityscan-20-new-release-brings-powerful-new-features-to-a-rebranded-realitycapture)
- Hardware: needs a dedicated NVIDIA GPU (CUDA), or, since **2.2 (June 2026)**, an AMD RDNA3/RDNA4 GPU **on Windows only**. Linux AMD support is "coming later" — [CG Channel 2.2](https://www.cgchannel.com/2026/06/epic-games-releases-realityscan-2-2-with-amd-gpu-support/); [Peter Falkingham blog](https://peterfalkingham.com/2026/06/25/realityscan-2-2-finally-brings-amd-gpu-support-to-windows/); [Digital Production](https://digitalproduction.com/2026/06/26/realityscan-2-2-widens-gpu-support/)
- 2.1 was released in November 2025 — [CG Channel 2.1](https://www.cgchannel.com/2025/11/epic-games-releases-realityscan-2-1/); [Epic docs 2.1](https://dev.epicgames.com/documentation/realityscan/realityscan-2-1)

**KIRI Engine**
- In March 2026 KIRI removed the export limit: "PhotoScan now has unlimited scans and unlimited exports" on the free plan — [KIRI Engine on X](https://x.com/KIRI_Engine_App/status/2033822490393514277); [KIRI FAQ: Is KIRI free](https://www.kiriengine.app/faq/is-kiri-engine-free)
- KIRI 4.0 (September 2025) had already dropped mobile scan limits — [Digital Production](https://digitalproduction.com/2025/09/13/faster-wider-cleaner-kiri-engine-4-0-drops-mobile-scan-limits/); [All3DP](https://all3dp.com/4/kiri-engines-free-4-0-update-gives-you-unlimited-photogrammetry-exports/)
- The Basic (free) plan allows **up to 150 photos per Photo Scan project** and has no watermark — [KIRI pricing](https://www.kiriengine.app/pricing); [KIRI Basic vs Pro](https://www.kiriengine.app/blog/kiri-engine-basic-vs-pro) (via search snippet)
- **Pro-only** features: Featureless Object Scan (for shiny, transparent, or single-colour objects, using Neural Surface Reconstruction), 3D Gaussian Splatting and 3DGS-to-mesh, **PBR material generation**, **quad-mesh retopology**, auto-rig, and AI-enhanced LiDAR — [KIRI Basic vs Pro FAQ](https://www.kiriengine.app/faq/basic-vs-pro-differences); [Featureless Object Scan](https://www.kiriengine.app/features/featureless-object-scan)

**Polycam**
- There is a free plan. Paid plans start around US$30/month per user (Basic), and Business costs about US$400/year — [Polycam pricing](https://poly.cam/pricing); [SkyeBrowse review](https://www.skyebrowse.com/news/posts/polycam-review)
- Free users can export **only GLTF/GLB**. OBJ, FBX, STL, point clouds, and floorplans need a paid plan — [Polycam Help: export file types](https://learn.poly.cam/hc/en-us/articles/27756102599572-What-File-Types-Can-Polycam-Export) (via snippet)
- The free plan reportedly allows **150 images per capture** vs 2,000 on paid plans. Third-party sites disagree on the capture count ("180 captures" vs "150") — [raitly](https://raitly.com/tool/polycam); [usethisai](https://usethisai.com/tool/polycam/) (**flag:** conflicting third-party numbers)
- Free and paid users can use scans commercially under the ToS, but free scans are publicly viewable by anyone with the link — [SkyeBrowse review](https://www.skyebrowse.com/news/posts/polycam-review) (**flag:** from a competitor's blog)

**Scaniverse (Niantic Spatial)**
- Processing happens entirely on the device, with free, unlimited Gaussian splatting — [Scaniverse support](https://dev.scaniverse.com/support); [Niantic Scaniverse 4](https://nianticlabs.com/news/scaniverse4)
- Exports: meshes as OBJ, FBX, **GLB**, USDZ, STL, PLY, and LAS; splats as PLY or SPZ — [radiancefields.com](https://radiancefields.com/platforms/scaniverse); [App Store](https://apps.apple.com/us/app/scaniverse-lidar-3d-scanner/id1541433223?uo=4)
- In 2026 new **Plus (US$20/month)** and **Pro (US$50/month)** tiers added credit-based cloud processing and, reportedly, "**commercial usage rights**". The free tier is described as "for personal scanning and testing" — [SkyeBrowse: Polycam vs Scaniverse](https://www.skyebrowse.com/news/posts/polycam-vs-scaniverse); [Niantic Spatial blog on annual plans](https://www.nianticspatial.com/en/blog/scaniverse-annual); [Scaniverse FAQ](https://www.nianticspatial.com/faq/scaniverse) (**flag:** the commercial-rights restriction comes from a competitor blog snippet. Check the Scaniverse ToS before using free-tier output in a commercial game)

**Luma AI**
- The Luma 3D Capture iOS app is still listed and got updates in January 2026. It exports NeRFs and Gaussian splats (PLY) and claims mesh export for "game assets" to Blender, Unity, and other tools — [App Store](https://apps.apple.com/us/app/luma-3d-capture/id1615849914); [3dgsviewers guide](https://www.3dgsviewers.com/learn/guide/luma-ai)

**Meshroom / AliceVision (open source, desktop)**
- **Meshroom 2025.1.0 was released on 18 August 2025** for Windows and Linux. It adds 24 pipeline templates and a plugin architecture. MeshroomHub extensions add Gaussian splatting and monocular depth. It also adds experimental LiDAR (E57/PLY) meshing — [GitHub release](https://github.com/alicevision/Meshroom/releases/tag/v2025.1.0); [Digital Production](https://digitalproduction.com/2025/08/20/meshroom-2025-1-templates-plugins-and-photometric-stereo/)

### Inferences
- For a solo developer earning under $1M, the best-value route is **phone capture (photos) → RealityScan 2.x desktop** (free, AI masking, simplify, reprojection/normal bake, GLB/OBJ export). RealityScan Mobile alone is the quickest route, but it gives less control over polycount and bakes.
- Epic's EULA default (training on scan data) and Scaniverse's reported non-commercial free tier are the licensing items to check. Neither seems to transfer ownership of the scan; the question is usage rights. The "no stock/generated assets" rule is met with any of these tools, because the source images are the developer's own. Note that KIRI's "AI PBR generation" arguably blurs the "generated" line.
- If there is no NVIDIA GPU, or no AMD RDNA3+ GPU on Windows, RealityScan desktop is unavailable. The fallback is Meshroom (which needs CUDA for its dense stage, based on earlier knowledge that was not re-verified here) or the mobile apps' cloud processing.

### Gaps
- Could not open the RealityScan license page to confirm the exact output-ownership wording or the mobile opt-out.
- Could not confirm Polycam's current monthly capture cap or whether free GLB exports are downscaled.
- No 2026 source on whether the free Luma app still exports meshes (vs splats only) or on its commercial terms.
- **COLMAP** was not researched in this session, and neither were KIRI's open-source components (e.g., its 3DGS Blender add-on).

## 2. iPhone LiDAR vs photogrammetry vs Gaussian splats

### Takeaway
Use **photogrammetry (photo mode)** for props: bread, bag, chair, stove, rocks, logs, bark. LiDAR is fast but soft and inaccurate on small, complex objects, and suits rooms or large layout reference. Gaussian splats look best but are not meshes, so they are a poor fit for a web-exported Godot game.

### Cited Findings
- For small, complex objects scanned with iPad LiDAR, **up to 50% of points were unaligned** with reference models, far more than with photogrammetric models — [PMC: iPad LiDAR accuracy vs photogrammetry](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9657006/)
- On iPhone 13 Pro, photogrammetric photo mode was the most accurate (systematic error 0.007 m, R² = 0.99) in a tree/cylinder field study — [PMC: iPhone 13 Pro hazelnut trees](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12473222/)
- Polycam's own guidance: photogrammetry "often wins on small objects, textures and organic shapes where LiDAR mesh can look soft". LiDAR is best for rooms and floorplans — [Polycam blog: LiDAR vs photogrammetry](https://poly.cam/blog/lidar-vs-photogrammetry-which-3d-scanning-method-is-right-for-you)
- In one small-architectural-object study, Polycam (LiDAR) averaged 42.58% error vs 10.36% for Scaniverse — [ScienceDirect comparative study 2025](https://www.sciencedirect.com/science/article/pii/S1877050925026742) (via snippet)

### Inferences
- Small and medium props (bread, bag, rocks, logs, chair, stove): photogrammetry with 50–150+ photos.
- Bark and ground surfaces: capture a flat patch with photogrammetry and bake it to a tileable texture (a common practice; no source retrieved in this session).
- Rooms and large items (gate or fence runs, house interior): LiDAR or photogrammetry is fine as **reference or blockout geometry**. Final assets would be modular pieces (one fence post plus one panel) scanned by photogrammetry.
- Splats: good for look-dev or reference only (see section 4).

### Gaps
- No 2025–2026 head-to-head of Android phones (no LiDAR) vs iPhone for prop photogrammetry.

## 3. Post-processing for games: decimation, baking, delighting, sizes

### Takeaway
Raw scans are multi-million-triangle meshes with lighting baked into the texture. The game-ready steps are: **clean/crop → decimate or retopologise to a low poly → UV → bake normal (+ AO) from the high poly → delight the albedo → downsize textures → export GLB with compressed textures**. RealityScan desktop automates simplify and bake. KIRI automates quad retopo and PBR in Pro only. Delighting is mostly manual or requires a separate free tool.

### Cited Findings
- RealityScan desktop: simplify and smooth tools; texture reprojection bakes high-poly detail into normal/displacement maps on a simplified model; configurable unwrap and texture count/resolution; LOD export — [RealityScan 2.0 news](https://www.realityscan.com/news/realityscan-20-new-release-brings-powerful-new-features-to-a-rebranded-realitycapture); [Texture Reprojection help](https://rshelp.capturingreality.com/en-US/tools/reprojection.htm); [Coloring/Texturing settings](https://rshelp.capturingreality.com/en-US/tools/texturing_part2.htm)
- Blender baking: use Cycles (Eevee can't bake), "Selected to Active" from high to low, and adjust the cage/extrusion if artifacts appear. The low poly can come from the Decimate modifier, manual retopo, or retopo tools — [it-s.com guide](https://it-s.com/how-to-bake-normal-maps-in-blender-for-game-assets/); [KIRI: Photogrammetry to Blender](https://www.kiriengine.app/blog/photogrammetry-to-blender-workflow)
- Delighting removes baked-in environment lighting to produce a neutral albedo — [KIRI photogrammetry workflow guide](https://www.kiriengine.app/blog/photogrammetry-workflow-guide); [Unity Photogrammetry Workflow PDF](https://unity3d.com/files/solutions/photogrammetry/Unity-Photogrammetry-Workflow_2017-07_v2.pdf)
- **Agisoft De-Lighter** is a free standalone tool (2019) that removes cast shadows and AO from photogrammetry textures using rough brush strokes marking lit and shadowed areas. It is optimised for 8-bit JPEG textures — [CG Channel](https://www.cgchannel.com/2019/07/download-free-texture-de-lighting-tool-agisoft-de-lighter/); [Agisoft helpdesk workflow](https://www.agisoft.com/index.php?id=71). Unity Labs also released a free de-lighting tool in 2017 — [CG Channel](https://www.cgchannel.com/2017/07/download-unity-labs-free-texture-de-lighting-tool/)
- An AI-based delighting approach (DiffusionLight) for photogrammetry was discussed on ArtStation — [ArtStation blog](https://www.artstation.com/blogs/jurandm/AggVj/ai-magic-delighting-in-photogrammetry-with-diffusionlight) (note: AI-based, may conflict with the project's "no generated assets" spirit)
- KIRI Pro offers quad-mesh retopology and PBR generation. The free tier does not — [KIRI Basic vs Pro FAQ](https://www.kiriengine.app/faq/basic-vs-pro-differences)
- Web texture size: glTF's **KHR_texture_basisu (KTX2/Basis Universal)** keeps textures compressed in GPU memory and transcodes to ETC2 on web and BC on desktop. One example shrank textures from 180 MB to 28.5 MB with little visible difference. **glTF-Transform** can apply it — [Khronos KHR_texture_basisu](https://github.com/KhronosGroup/glTF/blob/main/extensions/2.0/Khronos/KHR_texture_basisu/README.md); [glTF Transform](https://gltf-transform.dev/); [Babylon forum example](https://forum.babylonjs.com/t/optimize-gltf-models-on-the-web-and-perform-ktx2-compression/59701)
- Godot support for KHR_texture_basisu on glTF import was an open proposal (#5873), and so was compressing embedded glTF textures as BasisU on import (#4271) — [godot-proposals #5873](https://github.com/godotengine/godot-proposals/issues/5873); [#4271](https://github.com/godotengine/godot-proposals/issues/4271) (**flag:** current status in Godot 4.5–4.7 not verified)

### Inferences
- A suggested free pipeline:
  1. Take photos on the phone.
  2. Build the mesh in RealityScan 2.x desktop: align, AI mask, high-detail mesh, simplify to the target, unwrap, reproject color and normal, export GLB/OBJ. Alternatively, export from RealityScan Mobile or KIRI free and bake in Blender.
  3. Fix normals and pivot/scale in Blender, and optionally delight with Agisoft De-Lighter.
  4. Export GLB. Godot re-imports embedded textures with its own VRAM compression settings, so source PNG/JPG size mainly affects repo and download size.
- Polycount and texture targets for a web build (general practice, not sourced in this session): small props (bread, bag) roughly 500–3k triangles with 512–1024 px textures; furniture and stove roughly 3k–15k triangles with 1024–2048 px textures; rocks and logs 1–5k triangles with 1k textures plus a normal map. Keep each GLB at a few MB or less.
- Instant Meshes and MeshLab were not re-verified in this session, but they are long-standing free options (quad remesh and quadric decimation respectively). Blender's Decimate modifier plus a Cycles bake covers most needs without them.

### Gaps
- No authoritative 2025–2026 source found for web-specific Godot polycount or texture budgets.
- Whether Godot 4.7 imports KTX2/Basis textures in GLB was not confirmed.

## 4. Gaussian splatting in Godot 4 vs converting to meshes

### Takeaway
Godot splat plugins exist and are active (GDGS is MIT-licensed, Godot 4.3+, with a Raster backend that runs on the Compatibility renderer), but splats have no collision and no dynamic lighting (bar experimental relighting), and they run tens to hundreds of MB. Web-export support is undocumented. **For a performant web game, convert to meshes and don't ship splats.**

### Cited Findings
- **GDGS (ReconWorldLab)**: requires Godot 4.3+. It has two backends: a tile-based **Compute** backend (Forward+ with compute) and a **Raster** backend that works on **Forward+, Mobile and Compatibility**, with MSAA, VR, and depth-tested occlusion. It reads .ply, .compressed.ply, .splat, .sog v2, **.glb with KHR_gaussian_splatting**, and .usdz. MIT licence. Relighting adds about 4.7% frame time per light. The showcase renders about 6 million Gaussians. **Web export is not mentioned** in the README — [GitHub ReconWorldLab/godot-gaussian-splatting](https://github.com/ReconWorldLab/godot-gaussian-splatting); [Godot Asset Library #5076](https://godotengine.org/asset-library/asset/5076)
- Other implementations: 2Retr0/GodotGaussianSplatting (compute-based rasterizer via RenderingDevice) and haztro/godot-gaussian-splatting — [2Retr0](https://github.com/2Retr0/GodotGaussianSplatting); [haztro](https://github.com/haztro/godot-gaussian-splatting); [GameFromScratch](https://gamefromscratch.com/gaussian-splats-in-godot/)
- Stated limitations: no built-in collision, no dynamic lighting interaction, large files (tens to hundreds of MB), and slow import of big files — [KIRI blog: 3DGS in Godot](https://www.kiriengine.app/blog/3d-gaussian-splatting-in-godot-workflows); ["Godossian Splats… and why you might not want to"](https://daily.dev/posts/godossian-splats-gaussian-splats-in-godot-and-why-you-might-not-want-to--nimcfkvjs)
- Standalone WebGL/WebGPU splat renderers exist outside Godot — [antimatter15/splat](https://github.com/antimatter15/splat); [kishimisu WebGL](https://github.com/kishimisu/Gaussian-Splatting-WebGL)

### Inferences
- Godot's web export uses the Compatibility (WebGL2) renderer. This is known Godot behaviour, not re-sourced here. That rules out compute-based splat backends on web. GDGS's Raster backend could theoretically run there, but splat sorting and memory costs for millions of Gaussians on WebGL2 are likely prohibitive, and it is untested.
- Splat-to-mesh (KIRI Pro "3DGS to Mesh", Meshroom plugins) adds nothing over direct photogrammetry for opaque props. It may help with featureless objects.

### Gaps
- No report found of GDGS or any Godot splat plugin running in a Godot web export.

## 5. Scanning tips and objects that scan badly

### Takeaway
Shoot in **flat, diffuse light** (overcast or shade), with heavy overlap all around the object, a plain background or turntable, and an object that stays still. Shiny, transparent, thin, and uniform-colour objects fail: oil-lamp glass, a clock-face cover, and polished stove chrome are bad candidates. Either matte-spray them, model those parts by hand, or use KIRI Pro's Featureless mode.

### Cited Findings
- Shoot on an overcast day or in shade, never in direct sun. Diffuse lights and polarising filters minimise specular reflections — [3DScanStore blog](https://www.3dscanstore.com/blog/3d-scanning-reflective-objects); [Vlad Erium, Medium](https://madpro.medium.com/reflectance-2dffdb4052cf)
- For reflective objects, dull the surface with matte spray, powder, or cloth. Vanishing scanning sprays (e.g., AESUB Blue) evaporate without residue — [3DMakerpro tips](https://store.3dmakerpro.com/blogs/school/7-tips-for-scanning-reflective-objects); [Kemperle](https://kemperleindustries.com/scanning-reflective-and-transparent-objects/)
- A plain, dark backdrop, a turntable, or a tripod helps isolate the object. An automatic turntable improves results — [LinkedIn advice article](https://www.linkedin.com/advice/1/what-best-practices-scanning-reflective-transparent) (**flag:** low-authority source)
- "Featureless" objects (shiny, reflective, transparent, translucent, single-colour — glass, bottles) break normal photogrammetry. KIRI's NSR-based Featureless Object Scan targets them, but it is Pro-only — [KIRI Featureless explainer](https://www.kiriengine.app/blog/explained/featureless-object-scan)
- Photogrammetry needs "50+ images" on static, well-textured subjects — [3dmag phone scanning guide](https://www.3dmag.com/3d-wikipedia/phone-3d-scanning-lidar-iphone-3d-apps-guide/)
- RealityScan 2.0's AI masking removes the need to mask backgrounds by hand, which makes turntable shoots practical — [RealityScan 2.0 news](https://www.realityscan.com/news/realityscan-20-new-release-brings-powerful-new-features-to-a-rebranded-realitycapture)

### Inferences
- Likely easy: rocks, logs, bark, bread (matte and well-textured), a fabric bag, and a wooden chair or gate.
- Harder:
  - Stove: may be shiny enamel or chrome, so spray, cross-polarise, or accept manual cleanup.
  - Thin chair legs and fence slats: may come out broken or merged. Scan one slat or post and duplicate it.
  - Oil-lamp glass and clock face: model by hand and use a Godot glass material. Scan only the metal and wood parts.
- Scale: phone photogrammetry is unscaled. Include a known-size object or measure one dimension, then scale in Blender or RealityScan. Blender/Godot use 1 unit = 1 m.
- Bread on a turntable: rotating the object against a static background confuses alignment unless the background is plain or masked. Flip the object and do a second pass to capture the underside.

### Gaps
- No sourced guidance on typical photo counts per object size, or on phone camera settings (locking exposure and focus).

## 6. Time per asset and achievable quality (indie examples 2024–2026)

### Takeaway
Expect **about half a day to a full day per production-ready prop** at first (capture 10–30 min, processing from minutes to hours, cleanup/retopo/bake/delight the rest). This drops with practice and with RealityScan's automated simplify and reproject steps. Quality from a modern phone is good enough for hero-level props when captured well.

### Cited Findings
- A 2026 indie guide estimates **half a day to a full day per production-ready phone-scanned asset**, and says a phone plus free RealityCapture/RealityScan has put real-world capture into indie pipelines — [StraySpark: Photogrammetry for Indie Open Worlds 2026](https://www.strayspark.studio/blog/photogrammetry-indie-open-worlds-2026) (**flag:** a studio blog of unknown authority)
- One artist's first game-ready photogrammetry asset (old phone camera + Meshroom) took just over a day in total, of which about 2 hours was in Meshroom — [Emil Bachvarov, ArtStation](https://emil-bachvarov.artstation.com/blog/XG79/game-ready-asset-using-photogrammetry)
- Photogrammetry can reach roughly 0.1 mm accuracy on static, well-textured subjects, but needs many images and long processing — [3dmag phone scanning guide](https://www.3dmag.com/3d-wikipedia/phone-3d-scanning-lidar-iphone-3d-apps-guide/) (**flag:** generic claim, likely camera-dependent)

### Inferences
- For about 10–20 home props, budget roughly 1–3 weeks part-time including learning. Batch-capturing everything in one overcast session, then processing in bulk, saves time.
- Mixing scanned assets with hand-modelled ones can look inconsistent. Delighting and a consistent texel density help.

### Gaps
- No concrete Godot-specific indie devlog (2024–2026) with per-asset timings or web-build polycounts was found.
