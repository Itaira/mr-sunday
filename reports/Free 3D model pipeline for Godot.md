# One paid AI month fills every slot

The fastest route in September 2026 from empty slots to professional-looking, rigged and animated models in Mr Sunday costs about **US$20–40 and a few weekends**. It has four legs. First, style-locked concept images go through **one paid month of an image-to-3D service (Meshy Pro or Tripo Pro)**, which remeshes, auto-rigs and exports every character, the dog and most props as GLB. Second, free **Mixamo** and CC0 **Quaternius Universal Animation Library** clips supply idle, walk and chair sitting, and free **Rokoko Vision/Create** clips supply the odd motions (rowing, stirring, warming hands). Third, **Godot's built-in BoneMap + SkeletonProfileHumanoid retargeting** lets one animation library drive every human. Fourth, a few targeted Blender sessions cover robe weights, dog sit/lie and loop seams.

That route breaks the project's current rule twice. AI meshes are "generated", and Mixamo/Quaternius/CC0-library assets are "stock". The rule-compliant alternative costs nothing: MPFB2 bodies, AccuRig, your own filmed mocap, phone photogrammetry and hand modelling. It takes **weeks of Blender work**, roughly half a day to a day per scanned prop.

Two findings from the repository matter as much as the tools. A dropped-in `.glb` **does not animate today**: `prop.gd` instantiates it and never touches an AnimationPlayer. It also silently disables the rowing code, which needs the procedural `Figure`. And the art bible still asks for "low-poly forms, flat shading, one roughness … no normal maps". Choose the target look before generating anything, because consistent style across mixed sources comes from the concept images, not the 3D tool.

Nearly every vendor fact below (prices, free-tier limits, licence terms) comes from **search-result snippets**, because vendor sites were blocked during research. Treat them as "verify on the live page". The Godot facts were read from the engine and docs source on GitHub and are firmer.

## The rule decides the route before any tool does

The project forbids "stock or generated assets" in `HANDOFF.md`, `docs/main.md` and `docs/art-direction.md`, and the art direction adds "No texture packs, no normal maps". Every professional-quality route is either stock, generated or labour-heavy, so the useful question is which parts of the rule you are willing to relax. The table sorts each route by what it violates. The "stock" and "generated" labels are a judgement call; there is no industry definition of "no stock assets".

| Route | Rule status | Realistic quality ceiling | Cash cost | Blender load |
|---|---|---|---|---|
| Paid image-to-3D (Meshy/Tripo Pro) + auto-rig | **Generated** | Good props; NPC-grade characters, weakest on faces and hands (irrelevant for faceless figures) | ~$20/month | Low: cleanup, weight fixes |
| Open-weight image-to-3D (TRELLIS.2, Step1X-3D) | **Generated** | Similar geometry, no rigging | $0 with a 12–24 GB NVIDIA GPU | Medium: rig and retopo yourself |
| CC0 libraries (Poly Haven, Quaternius, Kenney, ambientCG) | **Stock** | Photoreal scans (Poly Haven) or stylized low-poly (Quaternius/Kenney) | $0 | Minimal |
| Per-model libraries (Sketchfab CC0/CC-BY, BlenderKit, TurboSquid free) | **Stock** | Anything from amateur to pro | $0 | Low to medium |
| Mixamo characters/animations, Quaternius UAL | **Stock motion** | Solid mocap for idle, walk, sit | $0 | Low: loop and root fixes |
| Mixamo/AccuRig/Meshy auto-riggers used on your own mesh | **Tool** (compliant) | Adequate; robes need weight fixes | $0 | Low |
| Rokoko Vision filming yourself | **Tool + own performance** (compliant) | Usable for seated, upper-body motion after cleanup | $0 (free tier) | Medium: jitter, loop |
| Rokoko Create text-to-motion | **Generated** motion | Unverified for prop-based motions | $0 for 5 clips/month | Medium |
| MPFB2 body + hand-modelled clothes | Parametric tool, own output (compliant) | Semi-realistic; "plasticky" without skin work | $0 | **High** |
| Phone photogrammetry (RealityScan) | Own capture (compliant) | Hero-level props when shot well | $0 under $1M revenue | **High**: ½–1 day per prop |

There are three workable positions.

**(a) Full override.** Allow AI meshes and stock animation. This is the recommended pipeline below.

**(b) Partial override.** Allow generated meshes but forbid stock libraries. Allow tools and your own performance for motion. Treat CC0 textures and HDRIs as raw materials, not assets. This keeps the game's objects original to it, and only the dog's sit/lie and the loops need hand work.

**(c) Strict.** Only compliant rows, which is the second pipeline below.

Position (b) is the one to consider hardest. Players recognise Quaternius and Kenney assets, and Mixamo's stock characters are recognisable too. Nobody recognises a mesh generated from your own concept sheet. Stock mocap, meanwhile, is common even in productions that ban stock art, so decide explicitly whether the rule covers animation.

Two legal facts sit under the override. In the US, **"prompts alone do not provide sufficient human control"** to make you an author. Human-authored inputs perceptible in the output, and human selection, arrangement or modification, can be protected ([USCO Part 2 report](https://copyright.gov/ai/Copyright-and-Artificial-Intelligence-Part-2-Copyrightability-Report.pdf)). Feeding the generator **your own drawings rather than AI concept images** therefore adds authorship, and it also respects the bible's ban on generated images. On Steam, AI-generated content "consumed by players", including 3D models, must be disclosed. The **January 16, 2026** update exempted only behind-the-scenes efficiency tools ([PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)). A claim that a June 2026 Steam update blocks releases without per-asset AI tags was not corroborated and should be ignored. itch.io's policy was not researched.

The look also has to be settled. The bible's "simple shapes, hard shadows … no normal maps" is not the enemy of "professional-looking". Silhouette-driven stylized models at 1–8k triangles with painted albedo are what polished indie horror usually ships. They are also the cheapest thing to keep coherent across AI, library and scanned sources, and the easiest to keep fast in WebGL2. The report assumes that target: stylized-realistic forms, painted albedo, normal maps optional on desktop and dropped on web. The same pipeline reaches photoreal props with scans or Poly Haven, but photoreal humans then need MetaHuman or Character Creator, both heavy (see pitfalls).

## Recommended pipeline: generate, borrow motion, retarget in Godot

This is position (a). A solo developer can fill all ~45 slots with it in roughly **3–5 weekends**. That figure is my estimate from the per-step times below; no source measured it. Steps 1–6 happen once per asset. Steps 7–10 happen once per project and are then reused.

| # | Step | Tool | Cost | Time per asset (estimate) | Licence to verify |
|---|---|---|---|---|---|
| 1 | Concept sheet: front view, plain background, A/T-pose for figures, same palette and style prompt for every asset | Your own sketches/paintovers (compliant with the bible), or an image model | $0 | 10–30 min | If an image model is used: its commercial terms, plus the bible's "no generated images" |
| 2 | Image-to-3D (multi-view if you have side/back views) | **Meshy 6/7 (Pro)** or **Tripo v3/P1 (Pro)** | ~$20 for one month ([Tripo $19.90, snippet](https://www.tripo3d.ai/blog/ai-3d-commercial-use-license); Meshy Pro price unverified) | 2–10 min generation, several attempts | Paid-plan ownership; private models stay downloadable after downgrade ([Meshy, snippet](https://help.meshy.ai/en/articles/10421033-why-can-t-i-download-my-model)) |
| 3 | Remesh to target (quads for anything rigged) | Meshy Remesh (`target_polycount` 100–300k) or Tripo Smart Mesh (500–25k quads) | included | 2–5 min | — |
| 4 | Auto-rig: humanoid or quadruped | Meshy (includes a "Quadruped Dog" type) or Tripo; fallback **AccuRig 2** (free, local, humanoid) or Mixamo | included / $0 | < 1 min + 15–60 min checking | AccuRig EULA for games (unverified) |
| 5 | Apply built-in presets (idle, walk) and export **GLB** | Meshy (500–600+ presets, 0 credits reported) | included | 5 min | — |
| 6 | Blender pass: delete baked lighting from albedo if present, merge materials, 1k/512 textures, apply transforms, origin at feet, fix robe weights, name parts (`oar_l`, `oar_r`) | Blender | $0 | props 10–30 min; figures 1–3 h | — |
| 7 | Stock clips for idle, walk, chair-sit, stand-to-sit | **Mixamo** ("Without Skin", 30 fps, In Place) and **Quaternius UAL 1+2** (CC0, 250+ clips, includes sitting) | $0 | 1 evening for the whole set | Mixamo FAQ: royalty-free, no raw-file redistribution |
| 8 | Odd clips: row, stir, warm hands, sit on ground | **Rokoko Vision** (free single camera, 15 s clips; film yourself) or **Rokoko Create** (5 free text-to-motion clips/month); retarget to the Mixamo skeleton in Rokoko Studio | $0 | 1–2 h per clip including cleanup | Rokoko free-tier commercial terms (**not confirmed**) |
| 9 | Hand-keyed holds: dog sit and lie, hands clasped, loop seams | Blender (or Godot's animation editor for simple holds) | $0 | 30–90 min per clip | — |
| 10 | Import: one shared BoneMap, animation libraries, post-import script per slot family | Godot 4.7 | $0 | 1 day once, then minutes per asset | — |

### Generator choice: Meshy first, Tripo second, open weights as the free fallback

Meshy wins for this cast because it rigs humanoids *and* quadrupeds in about 30 seconds. It recommends quad-remesh before rigging and ships a large free-to-apply motion library exported as rigged FBX/GLB ([Meshy rigging docs](https://docs.meshy.ai/en/webapp/guides/3d-model/rigging); [Meshy Animate docs](https://docs.meshy.ai/en/webapp/guides/animate)). Meshy 7 (August 2026) and 7.1 (September 2026) raise geometric detail, but **only Pro and above can download Meshy 7 models** ([Neural4D summary](https://blog.neural4d.com/comparisons/meshy-7-release-date-and-alternative/)). Meshy's own benchmark claims it leads on image-to-3D alignment; that is a vendor benchmark ([Meshy blog](https://www.meshy.ai/blog/meshy-7-image-to-3d-geometry-alignment)).

The free plan is not a real option. Free outputs are **CC BY 4.0**, so commercial use is allowed with credit to Meshy, but free users get **10 downloads a month of Meshy 6 Lite models only** ([Meshy Help: commercial use](https://help.meshy.ai/en/articles/9992001-can-i-use-my-generated-assets-for-commercial-projects); [Meshy Help: Free plan](https://help.meshy.ai/en/articles/15696428-what-is-included-on-the-free-plan)). Tripo's rigging is comparable, but it has **no motion library** ([StraySpark 2026, snippet](https://www.strayspark.studio/blog/ai-auto-rigging-showdown-2026-tripo-meshy-cascadeur-mixamo)). Its free tier is unsafe: the Terms say **Tripo retains all rights to free users' outputs**, contradicting the "CC BY 4.0" label on its pricing page ([Tripo Terms](https://www.tripo3d.ai/terms); [Tripo Help](https://www.tripo3d.ai/help/privacy-policy/can-i-use-models-commercially)).

The practical plan is to do all concept work first, then buy **one Pro month** and batch every generation, remesh, rig and download inside it. If more time is needed, buy a second month; don't trickle free credits.

If you would rather pay nothing and have an NVIDIA GPU, **TRELLIS.2** (MIT) is the cleanest free generator. The official README asks for ≥24 GB VRAM; third-party guides report 12 GB at 512 resolution ([GitHub TRELLIS.2](https://github.com/microsoft/TRELLIS.2)). Run it through ComfyUI's native nodes, which were reportedly written to avoid the non-commercial nvdiffrast dependency ([Comfy blog](https://blog.comfy.org/p/trellis2-and-pixal3d-are-now-native)). Step1X-3D (Apache 2.0) is the alternative ([GitHub](https://github.com/stepfun-ai/Step1X-3D)).

**Hunyuan3D 2.x open weights are not licensed at all in the EU, UK or South Korea** ([Hunyuan3D-2.1 LICENSE](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1/blob/main/LICENSE)). Check your jurisdiction before touching them. Open models have no rigging, so the free route adds AccuRig or Mixamo for humans and Blender Rigify for the dog.

Services to strike from the list: **CSM Cube (shut down 5 January 2026)** ([snippet via tasarim.ai](https://tasarim.ai/en/discover/ai-3d-modeling/csm-ai)), Luma Genie (sidelined), and **Ready Player Me (offline since 31 January 2026)** ([TechCrunch](https://techcrunch.com/2025/12/19/netflix-acquires-gaming-avatar-maker-ready-player-me/?rand=8808)).

### Why faceless, robed figures suit generation, and where they bite

AI generators are weakest on **faces, hands and detailed anatomy** ([Wavect 2026](https://wavect.io/blog/ai-3d-model-generators-game-development-2026/)). Mr Sunday's cast has no faces, and robes and hoods hide most anatomy, so the cast plays to the tools' strengths.

The bite is rigging. Robes hide the legs, and auto-riggers infer the skeleton from silhouette. Expect the Guide's robe and the traveler's coat to need **weight painting in Blender** so the hem swings with the thighs instead of tearing. The existing procedural `Figure` already has a special robe rule for exactly this. Mitigate it in the concept: draw the figure in A-pose with a visible gap between the legs under the robe, and keep the hat, lantern and backpack as **separate objects** parented to head, hand and chest bones, not fused into the body mesh.

Also check every output for hallucinated facial features on the Guide's skull and the hooded woman. The bible says figures "must never get a face". Prompt "smooth featureless", then inspect and paint out anything the generator adds.

The other recurring defect is **lighting baked into the albedo**, which makes an object look sunlit in a dark scene ([3DAI Studio guide](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/can-ai-generate-game-ready-3d-models)). In a game lit by a moon, a cold-blue lantern and a fire, baked highlights are glaring. Generate with PBR on (Meshy 6 outputs separate metallic, roughness and normal maps: [Meshy API](https://docs.meshy.ai/en/api/image-to-3d)), and flatten or repaint albedo shading in Blender where it survives. Never judge a model by its thumbnail. A beautiful render can be "a soup of 500,000 disconnected triangles" ([3DAI Studio](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/can-ai-generate-game-ready-3d-models)).

### Motion comes from three places, stitched by one skeleton profile

**Mixamo** still works and is free in September 2026. Its terms allow royalty-free use of characters and animations in commercial games, including on your own non-Mixamo models, but forbid redistributing the raw files as a pack ([Adobe Mixamo FAQ](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html); [Adobe community licensing FAQ](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775)). It is also **unmaintained, with a June 2025 outage and further outage threads since**, so download every clip you need now and archive the FBX files ([Cinevva 2026](https://app.cinevva.com/guides/free-character-animations-rigging); [Adobe Community](https://community.adobe.com/questions-696/mixamo-is-down-24-september-2025-589891)). Mixamo has confirmed "Sitting Idle" and stand-to-sit/sit-to-stand clips ([Epic forum](https://forums.unrealengine.com/t/mixamo-characters-are-moving-forward-after-playing-stand-to-sit-animation/223691)). Whether it has rowing, stirring, ground-sitting or hands-clasped clips is **unverified**, so search mixamo.com for "row", "paddle", "stir", "cook", "sitting", "ground", "kneel" and "waiting" before recording anything.

**Quaternius UAL 1 and 2** add 250+ CC0 clips on a retarget-ready humanoid rig, including sitting, and are on the official Godot Asset Store ([UAL](https://quaternius.itch.io/universal-animation-library); [Godot Asset Store](https://store.godotengine.org/asset/quaternius/universal-animation-library/)).

For the motions no library has, **Rokoko** is the free, commercially promising option. Vision gives free single-camera recordings up to 15 seconds with FBX export ([Rokoko Vision](https://www.rokoko.com/products/vision)). Create (April 2026) gives 5 free text-to-motion clips a month ([CG Channel](https://www.cgchannel.com/2026/04/rokoko-create-generates-full-body-animations-for-free/)). Both retarget exports to the **Mixamo skeleton**, which slots straight into the same Godot BoneMap. Seated rowing and stirring are upper-body, no-locomotion motions, the easiest case for single-camera mocap. Film side-on with a broom as the oar and a pot for stirring.

Hand-to-prop contact will not be exact. That is fine, because the game already pins hands procedurally: `Figure.row()` puts the rower's hands on the oar handles with two-bone IK. For imported rigs, Godot 4.6 added **TwoBoneIK3D and siblings on SkeletonModifier3D** ([Godot 4.6 release, snippet](https://godotengine.org/releases/4.6/)), so the same "hands follow the oars" trick can sit on top of a mocap clip.

Avoid these for shipped motion. **DeepMotion and QuickMagic free tiers are explicitly non-commercial** ([DeepMotion pricing](https://www.deepmotion.com/pricing-animate3d); [QuickMagic pricing](https://www.quickmagic.ai/Pricing)). **Radical shut down on 6 July 2026** ([CG Channel](https://www.cgchannel.com/2026/04/autodesk-acquires-core-tech-of-ai-motion-capture-firm-radical/)). The GVHMR/WHAM research pipelines output **non-commercial SMPL** bodies ([SMPL licence](https://smpl.is.tue.mpg.de/modellicense.html)). **Cascadeur Free cannot export FBX and forbids commercial use**; Indie (about €12/month, under $100k revenue) is the cheap paid fix if you want its AutoPosing for the hug-the-knees pose ([Cascadeur FAQ](https://cascadeur.com/help/faq); [Cascadeur plans](https://cascadeur.com/plans)).

## The strict-rule pipeline costs nothing but weeks

If the rule stands, every object must be authored or captured by you, and tools may help. This route is fully compliant and $0, and it will look professional only as far as your modelling holds up. Budget it in **weeks**, not weekends.

| # | Step | Tool | Cost | Time per asset (estimate) | Licence to verify |
|---|---|---|---|---|---|
| 1 | Human bases for the old man, the woman at the stove, the attendant and the passenger | **MPFB2** in Blender; export CC0, closed-source commercial use allowed ([MakeHuman FAQ](https://static.makehumancommunity.org/mpfb/faq/use_in_closed_source.html)) | $0 | 1–2 h each for body and proportions | Use only CC0 **system** clothes and hair; many community packs are **CC-BY** ([Asset Packs FAQ](https://static.makehumancommunity.org/assets/assetpacks/faq.html)) |
| 2 | Clothing, robe, hood, hat, skull head, backpack, lantern | Blender modelling/sculpting over the MPFB base | $0 | 4–12 h per figure | — |
| 3 | Rig | MPFB's built-in game rig, **AccuRig 2** (free, body + fingers, local) or the Mixamo auto-rigger (a tool: compliant) | $0 | 30 min + weight fixes | AccuRig export needs a free ActorCore account ([CG Channel](https://www.cgchannel.com/2025/07/rig-and-animate-3d-characters-for-free-with-accurig-2-0/)) |
| 4 | Motion | Film yourself with **Rokoko Vision** for every clip (walk, idle and the odd ones); hand-key the holds | $0 | 1–3 h per clip | Rokoko free-tier commercial terms |
| 5 | Dog | Model a low-poly dog; Blender Rigify quadruped meta-rig, export deform bones only; hand-key stand, walk, sit, lie | $0 | 2–4 days in total | — |
| 6 | Props that exist in the world (bread, bag, chair, rocks, logs, bark, stove parts) | Phone photos → **RealityScan 2.x desktop** (free under $1M revenue; AI masking, simplify, normal reprojection, GLB export) | $0 | **½–1 day per prop at first** ([StraySpark, low-authority](https://www.strayspark.studio/blog/photogrammetry-indie-open-worlds-2026)) | RealityScan EULA; opt out of scan-data training in the mobile app (snippet) |
| 7 | Everything else (cabin, boat, gate, well, castle, plane interior, kitchen, trees) | Blender modelling from primitives, with your own photos as textures | $0 | 2–8 h per prop; 1–3 days per interior | — |

RealityScan 2.x desktop needs an **NVIDIA CUDA GPU, or an AMD RDNA3/4 GPU on Windows since 2.2**. Linux AMD support is "coming later" ([CG Channel](https://www.cgchannel.com/2026/06/epic-games-releases-realityscan-2-2-with-amd-gpu-support/)). Without one, use RealityScan Mobile (free, exports GLB/OBJ on the phone: [CG Channel](https://www.cgchannel.com/2024/06/realityscan-1-5-saves-3d-models-directly-to-your-phone/)) or KIRI Engine, whose free tier has had unlimited exports since March 2026 but keeps quad retopology and PBR as Pro-only ([KIRI FAQ](https://www.kiriengine.app/faq/basic-vs-pro-differences)). Scaniverse's free tier is reportedly personal-use only, per a competitor's blog; check before shipping ([SkyeBrowse](https://www.skyebrowse.com/news/posts/polycam-vs-scaniverse)). **Use photogrammetry, not LiDAR, for props**: iPad LiDAR left up to 50% of points unaligned on small complex objects ([PMC study](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9657006/)). Gaussian splats are a dead end for the web build, with no collision, no dynamic lighting and tens to hundreds of MB per asset ([KIRI blog](https://www.kiriengine.app/blog/3d-gaussian-splatting-in-godot-workflows)).

Several things scan badly. Glass (the oil-lamp chimney, the clock face), chrome, enamel and thin slats all fail. Model those parts by hand, and scan one slat or post and duplicate it ([KIRI Featureless explainer](https://www.kiriengine.app/blog/explained/featureless-object-scan)). Scans also carry baked lighting. **Agisoft De-Lighter** is free and removes it with rough brush strokes ([CG Channel](https://www.cgchannel.com/2019/07/download-free-texture-de-lighting-tool-agisoft-de-lighter/)). The bible's "no normal maps" means reprojected normal detail is used only on desktop, if at all.

The honest trade-off: the strict route delivers compliance and full authorship. It does not deliver the "minimise Blender" goal. MPFB2 humans look semi-realistic and plasticky without skin work. MetaHuman is licensable in Godot since June 2025, free under $1M revenue, and counts as your own creation, but it is photoreal and technically heavy to convert (hair cards, shaders, face rig) ([CG Channel](https://www.cgchannel.com/2025/06/you-can-now-sell-metahumans-or-use-them-in-unity-or-godot/)). It suits neither faceless figures nor a WebGL2 budget.

## Per-asset plan for every slot

Slot names, sizes and the repeated-mesh rule come from `docs/models.md`. Triangle targets are starting points for both builds and are derived in the budget section below. "Rec." is the recommended (override) route; "Strict" is the compliant route.

### Characters

| Slot | Brief | Rec. route | Strict route | Target tris / texture | Watch for |
|---|---|---|---|---|---|
| `guide` | Robed man, oversized smooth skull head, wide hat; 1.85 m | Own sketch → Meshy image-to-3D → quad remesh → humanoid rig; **hat as a separate mesh** on the head bone | MPFB2 male base, sculpted skull, modelled robe and hat, AccuRig | 6–8k / 1k | Robe weights; no face on the skull; big head throws off auto-rig limb detection, so check the neck bone |
| `old_man` | Old man sitting on the floor; 1.3 m slot; `still` | Meshy humanoid **generated in A-pose, not sitting**; pose via clip | MPFB2 elderly male | 4–6k / 1k | Generating him already seated gives an unriggable pose. Rig in A-pose, then play `sit_ground` |
| `traveler` | Hooded woman, backpack, cold-blue lantern, warming hands by a fire | Meshy humanoid; backpack on the chest bone, lantern on the hand bone as separate meshes; the lantern slot supplies the light | MPFB2 female + modelled coat, hood and pack | 6–8k / 1k | Hood hides the head, so check the head/neck bone placement |
| `her` | Woman at a stove, seen from behind, stirring | Meshy humanoid; the back view matters most, so give the generator a back-view concept | MPFB2 female, modelled dress | 4–6k / 1k | Only seen from behind: spend texture on hair and back |
| `attendant` | Flight attendant, hands clasped | Meshy humanoid, uniform | MPFB2 female, modelled uniform | 4–6k / 1k | Hands visible: fingers need a clean rig or a mitten pose |
| `passenger` | Seated airline passenger; `still` | Meshy humanoid in A-pose + `sit` clip | MPFB2 base | 3–5k / 512 | Rows of seats may be dense; one passenger only |
| `dog` | Dog: stand, walk, sit, lie, plus `look_back` in code | Meshy quadruped ("Quadruped Dog") rig + walk/idle presets; hand-key sit, lie, look_back in Blender on the same rig | Modelled dog + Rigify quadruped | 3–5k / 1k | Meshy's quadruped preset list is **unverified** for sit/lie; fewer presets than for humanoids ([Meshy tutorial](https://www.meshy.ai/tutorials/character-auto-rigging-workflow)) |

For a CC0 fallback dog, the Quaternius Ultimate Animated Animal Pack has a **Shiba Inu and a Husky with 12+ animations each** ([Quaternius](https://quaternius.com/packs/ultimateanimatedanimals.html); [Poly Pizza Shiba](https://poly.pizza/m/y4wdQpg767)). They are stylized and will clash with generated humans. The Sketchfab "Low-Poly Animated Dog" lists sitting and sit-down clips but no lie, and its licence was not seen ([Sketchfab](https://sketchfab.com/3d-models/low-poly-animated-dog-05d51ba4e27043bab498b085d64195a3)).

### Animations

Clip names must match the motion names the game already uses, from `Figure.motions()` in `scenes/world/workshop/figure.gd`: humans use `idle, walk, sit, sit_ground, row, stir, warm, clasp`; the dog uses `stand, walk, sit, lie, look_back`. A clip named `row` in the GLB is then what the adapter described in the Godot section plays when the game asks for `row`.

| Clip | Who uses it | Rec. source | Strict source | Notes |
|---|---|---|---|---|
| `idle` | guide, others | Mixamo idle or UAL idle (Meshy preset as fallback) | Rokoko Vision of yourself, 15 s loop | Loop seam fix |
| `walk` | guide, traveler, attendant | Mixamo walk "In Place" or UAL walk | Rokoko Vision (treadmill-style in place) | In-place clip + code-driven movement is simpler than root motion |
| `sit` (chair) | passenger | Mixamo "Sitting Idle" (confirmed to exist) or UAL sitting | Rokoko Vision seated | Set `seat_height` to match the chair; Mixamo stand-to-sit drifts forward |
| `sit_ground` | old man | Search Mixamo "sitting"/"ground"; else Rokoko Vision or Create; else hand-key a hold + breathing | Rokoko Vision on the floor, or hand-key | Legs-crossed or knees-up pose; `still` holds the first frame |
| `warm` | traveler | Rokoko Create prompt ("sitting on the ground, warming hands at a fire") or Vision | Rokoko Vision | Hands forward toward the fire; add a slight rub |
| `row` | guide | Rokoko Vision (seated, broom as oar) or Create; **IK pins hands to `oar_l`/`oar_r`** | Rokoko Vision | Stroke period is 2.6 s in code; resample to match or drive by time |
| `stir` | her | Rokoko Vision/Create; IK the right hand to the spoon | Rokoko Vision | Period 1.8 s in code |
| `clasp` | attendant | Mixamo standing idle with hands in front (unverified), or hand-key: idle with arm bones overridden | Hand-key | Holding pose + breathing is 30 min of keying |
| dog `stand`, `walk` | dog | Meshy quadruped presets | Hand-key on Rigify | Walk period 0.6 s in code |
| dog `sit`, `lie`, `look_back` | dog | **Hand-key in Blender on the shipped rig** | Hand-key | Static holds with a short transition; cheap to author |

### Environment and props

| Slot(s) | Rec. route | Strict route | Target tris / texture | Notes |
|---|---|---|---|---|
| `tree_a`–`tree_d`, `dead_tree` | Meshy/Tripo low-poly conifers from four distinct silhouette sketches (spire, squat, snag, leaner), `target_polycount` ≈1.5k; or Quaternius nature (CC0, stylized; conifers not verified) | Blender: trunk cylinder + stacked cone crowns, hand-painted | **≤2k** (project rule, MultiMesh) / 512 | Alpha-scissor leaf cards only if needed; `smoke.gd` asserts the four stay distinct |
| `stump`, `log`, `fern`, `rock_a`–`rock_c` | AI generation; rocks and logs also via Poly Haven (CC0 scans) | **Scan** rocks, logs and bark with RealityScan | 200–1.5k / 512 | Scatter by the hundred; keep tiny |
| `cabin` | **Not a single generation**: generators produce closed solids, but the cabin needs an enterable interior. AI-generate modular pieces (log-wall segment, gable, porch post, window frame) and assemble in Blender, with CC0 ambientCG wood textures ([ambientCG licence](https://docs.ambientcg.com/license/)) | Blender modular log kit + your own bark/wood photos | 5–10k total / 1–2k atlas | My inference, not a sourced fact: check any generated building for a hollow interior |
| `door`, `door_locked`, `window`, `hatch` | AI generation (plank door, iron ring) | Blender (boxes + bevels) | 300–1k / 512 | Door origin at the hinge side per the slot notes |
| `stove`, `bed`, `table`, `chair`, `shelf` | Poly Haven CC0 furniture where a match exists (not verified per item), else AI generation | Scan the chair and table if you own period ones; model the rest | 1–4k / 1k | Stove enamel and chrome scan badly |
| `lamp`, `clock` | AI generation or Poly Haven | Model: glass chimney and clock face by hand | 500–1.5k / 512 | Glass as a Godot material, not a texture |
| `photo_wall`, `boarding_pass`, `belt_sign` | Quads with your own art; no generation needed | Same | < 100 | Already quads |
| `boat` | AI-generate the hull; **model or detach the oars as separate nodes named `oar_l` and `oar_r`, origin at the oarlock** (code sets them at ±0.74, 0.71, 1.25 and reads the handle 0.55 m inboard) | Blender hull from a lofted curve | 2–4k / 1k | Without those node names the rowing code silently does nothing |
| `lantern`, `bag`, `bread`, `sandwich`, `plate`, `jacket`, `hat` | AI generation; bread and bag also scan well | **Scan** bread, bag, hat, jacket | 300–2k / 512 | Small props: scans shine here |
| `fire` | AI-generate the log ring and stones; the flame stays a light plus particles | Scan logs | 500–1k / 512 | — |
| `well`, `gate`, `signpost` | AI generation (stone well, wooden gate with a lintel sign) | Model the gate from beams; scan one stone | 1–3k / 1k | The gate needs "HEAVEN" readable: paint it in the texture or use a Label3D |
| `castle_far` | AI generation from a silhouette sketch at a very low polycount; it is an unlit black silhouette | Blender boxes and cones | ≤1k / none | Silhouette only: no texture, unlit |
| `plane_cabin`, `seat` | AI-generate the **seat** (instanced in rows); build the fuselage shell as a modular kit (floor, bins, window strip) | Blender modular shell | seat 1–2k / 512; shell 3–6k | Same closed-solid problem as the cabin |
| `kitchen`, `kitchen_table`, `kitchen_chair` | Kitchen shell as a Blender kit (walls, counter, window); 1970s appliances by AI generation from period reference; table and chairs from generation or Poly Haven | Blender kit + scanned props | shell 2–4k; props 1–3k / 1k | Period-accurate 1970s items: Sketchfab CC0/CC-BY search is the other option (unverified per item) |

Sketchfab remains the biggest pool for niche items like rowboats, airline seats and wells. It is now owned by **KitBash (August 2026)**, which says nothing changes for users ([Epic Games news](https://www.epicgames.com/site/news/kitbash-acquires-artstation-and-sketchfab)). Every model carries its own licence: CC-BY needs credits, NC is unusable commercially, and every downloadable model is available as glTF ([Sketchfab glTF](https://sketchfab.com/features/gltf)). **Megascans stopped being free in 2025**; free Megaplants are Nanite-density and heavy to convert ([CG Channel](https://www.cgchannel.com/2024/10/epic-games-has-made-megascans-free-to-all-but-only-until-the-end-of-2024/); [Quixel news](https://quixel.com/news/discover-the-latest-quixel-megascans-and-free-megaplants)).

## Godot 4.7: import once, retarget everything, respect WebGL2

The Godot facts in this section were read from the `godot` and `godot-docs` repositories on GitHub (`master`, 4.8-dev). Nothing suggests the cited behaviour changed after 4.4, but a diff against the 4.7-stable tag was not possible.

### Three code facts in this repository change the "no code change" promise

First, **`Prop._load_model()` just instantiates the GLB**. A rigged file's AnimationPlayer never plays. And because `figure` stays null when a GLB fills a figure slot, **`Figure.row()` returns early**, which stops the oars as well as the rower. Static props truly need no code. Animated figures need a one-time adapter, a small `AnimatedModel` that does four things:

1. Find the GLB's AnimationPlayer.
2. Expose the same `play(motion, still)` API as `Figure`.
3. Step the player manually at the world's 15 Hz (`Step.world_t`) so imported clips keep the island's "animated, not simulated" cadence.
4. Hand `ik` targets to TwoBoneIK3D nodes for rowing and stirring.

Second, blocking props get **`create_trimesh_collision()` on every mesh** (`_collide_trimesh`). That was fine for placeholder boxes, but it turns a 4k-triangle generated stove into a 4k-triangle collider. The docs advise "a few primitive collision shapes instead of triangle mesh or convex shapes" ([Node type customization](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.rst)). Author a `-colonly` box child in each GLB and make `_collide_trimesh` skip meshes when a StaticBody already exists.

Third, `forest.gd` builds **one MultiMeshInstance3D per tree variant for the whole island**. LOD picks one level per MultiMesh from the AABB point closest to the camera, and a MultiMesh's instances cannot be culled individually ([Mesh LOD](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/mesh_lod.rst)). The player always stands inside that AABB, so the whole forest renders at LOD0 and nothing is culled. Chunk it into roughly 32–64 m cells before adding detailed trees. The trunk colliders are already primitive cylinders, which is correct.

### Import settings per slot family

GLB is the format the docs mark **"(recommended)"**. FBX from Mixamo or AccuRig imports natively through ufbx by default since 4.3, but converting to GLB keeps one pipeline ([Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)).

Keep models under `res://assets/models/`. The `user://` path through `GLTFDocument` skips every ResourceImporterScene step: no LODs, no retargeting, no texture compression ([Runtime loading](https://github.com/godotengine/godot-docs/blob/master/tutorials/io/runtime_file_loading_and_saving.rst)).

Export from Blender with **Backface Culling enabled**; otherwise materials import with culling disabled, which costs performance. With blend shapes, export deformation bones only ([Available 3D formats](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst)).

| Setting (Import dock / Advanced) | Props and furniture | Trees and ground cover | Humans | Dog |
|---|---|---|---|---|
| Embedded Texture Handling | **Extract Textures** (per-texture control) | Extract | Extract | Extract |
| Texture Compress mode / Size Limit | VRAM Compressed; 1024 | VRAM Compressed; 512 | VRAM Compressed; 1024 | VRAM Compressed; 1024 |
| `meshes/generate_lods` | On | On (useful only once the forest is chunked) | On, but **inspect** (can glitch skinned meshes) | On, inspect |
| `meshes/create_shadow_meshes` | On | On | On | On |
| `meshes/light_baking` | Static Lightmaps for cabin, kitchen and plane shells | Disabled | Dynamic | Dynamic |
| Retarget > `bone_map` | — | — | **Shared BoneMap, SkeletonProfileHumanoid** | **Empty** (keep own rests) |
| `animation/fps`, trimming, remove immutable tracks | — | — | 30, on, on | 30, on, on |
| Collision | `-colonly` / `-convcolonly` boxes authored in Blender | Code cylinders (existing) | Capsule (existing) | Capsule |
| Import Script | Post-import script per family: set `cast_shadow`, `visibility_range_end`, loop flags | same | same | same |

Sources: option keys from [resource_importer_scene.cpp](https://github.com/godotengine/godot/blob/master/editor/import/3d/resource_importer_scene.cpp); behaviour from [Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst). Name suffixes (`-col`, `-colonly`, `-convcolonly`, `-occ`, `-noimp`, `loop` on animation names) are applied on import ([Node type customization](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.rst)). `.import` files are plain text, so one tuned file per family can be copied as a template.

### Retargeting: one BoneMap per rig family, all clips shared

Godot needs rests as well as names to match: "you can't share animations between multiple Skeletons just by using the same bone names" ([Retargeting 3D skeletons](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)). The workflow:

1. Open each character GLB in **Advanced Import Settings** and select its Skeleton3D.
2. Create a BoneMap with **SkeletonProfileHumanoid**. Auto-mapping pattern-matches names, including Mixamo's `mixamorig:` prefix.
3. Save the BoneMap as a `.tres` per rig family: Meshy, Mixamo/Rokoko, MPFB/AccuRig.
4. Import every animation-only file (Mixamo "Without Skin", Rokoko FBX, UAL) in **Animation Library** mode with the same BoneMap and all **Remove Tracks** options on. With Unimportant Positions off, "the animation may change the body shape unpredictably".
5. Add the libraries to each character's AnimationPlayer.

The Rest Fixer defaults are right for most rigs: `retarget_method` = **Overwrite Axis**, `normalize_position_tracks` on (prevents foot sliding across characters of different heights). Turn on **Fix Silhouette** for A-pose rigs (AccuRig, MPFB and likely Meshy); T-pose Mixamo rigs don't need it. If Overwrite Axis mangles a model, 4.4's **Use Retarget Modifier** keeps the original rests and retargets at runtime through RetargetModifier3D ([post_import_plugin_skeleton_rest_fixer.cpp](https://github.com/godotengine/godot/blob/master/editor/import/3d/post_import_plugin_skeleton_rest_fixer.cpp); [RetargetModifier3D](https://github.com/godotengine/godot/blob/master/doc/classes/RetargetModifier3D.xml)).

Mixamo has no root bone, only Hips, so use **in-place clips and move figures in code** rather than root motion. That matches how the game already places its figures.

Two community shortcuts help. **MixaBridge** (4.4+) automates BoneMap creation and per-clip loop/in-place settings for Mixamo ([GitHub](https://github.com/uzairdeveloper223/mixabridge)). A ready-made **Mixamo BoneMap.tres** also exists, with the warning "DO NOT ASSUME it's mapped properly because you see green dots" ([Godot4-OpenAnimationLibraries](https://github.com/catprisbrey/Godot4-OpenAnimationLibraries)). Verify both against 4.7.

The dog gets no BoneMap, because Godot ships only a humanoid profile. Keep the dog's own skeleton and author every dog clip on that same rig, embedded in its GLB. A custom SkeletonProfile is only worth building if several dog rigs must share clips.

### Web budgets: no instancing, no occlusion culling, cheap skinning is not a given

The web build runs **only on Compatibility (WebGL 2)** ([Exporting for the Web](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_web.rst)). Six constraints follow, and all shape asset decisions:

1. **Automatic instancing exists only in Forward+**, so repeated meshes must be MultiMeshes ([Optimizing 3D performance](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/optimizing_3d_performance.rst)).
2. **Occlusion culling is compiled out of web templates**, because `module_raycast_enabled` is false ([detect.py](https://github.com/godotengine/godot/blob/master/platform/web/detect.py)). Hide the island when inside the cabin by toggling room roots or visibility ranges.
3. **Mesh LODs work in Compatibility**; the GLES3 driver uploads per-LOD index buffers ([mesh_storage.cpp](https://github.com/godotengine/godot/blob/master/drivers/gles3/storage/mesh_storage.cpp)).
4. Visibility ranges work on MultiMeshInstance3D. Fade Mode **Disabled** is fastest, since the fading modes force transparency ([Visibility ranges](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/visibility_ranges.rst)).
5. Compatibility allows **8 omni/spot lights per mesh**, and shadowed lights are multi-pass. There is no SSAO, volumetric fog or SSS, but baked lightmaps render ([Renderers](https://github.com/godotengine/godot-docs/blob/master/tutorials/rendering/renderers.rst)). The bible's "light SSAO" is desktop-only.
6. Skinning "can be very expensive on some platforms". Lower polycounts for animated models, limit how many are on screen, and slow or stop animation when a figure is off-screen ([Optimizing 3D performance](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/optimizing_3d_performance.rst)). Use **4 bone influences**, the setting compatible with all renderers ([Import configuration](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst)).

For textures, turn on VRAM compression **for both Desktop (S3TC) and Mobile (ETC2)** in the web export preset if phones matter. That gives a bigger but more compatible export. Otherwise use **Basis Universal** for large textures: a smaller file, lower quality, slow to compress. Compatibility always treats High Quality (BPTC/ASTC) as off. Keep every texture ≤4096, via Size Limit ([Importing images](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_images.rst)).

Do **not** pre-compress GLBs with KTX2, Draco or meshopt through gltf-transform. Godot support for `KHR_texture_basisu` on import was an open proposal, and 4.7 status is unverified ([godot-proposals #5873](https://github.com/godotengine/godot-proposals/issues/5873)). Let Godot's importer compress. Serve `.wasm` and `.pck` gzipped or Brotli: itch.io does not compress on the fly ([Exporting for the Web](https://github.com/godotengine/godot-docs/blob/master/tutorials/export/exporting_for_web.rst)).

| Budget | Desktop (Forward+) | Web (Compatibility) | Source quality |
|---|---|---|---|
| Hero/NPC character | 5–15k tris | 3–8k tris | Third-party guide: "halve for web" ([best-games.io](https://best-games.io/blog/godot-web-export-optimization-guide)); Meshy: 5–15k for real-time web (snippet) |
| Props | 200–3k | 100–1.5k | Same third-party guide |
| Trees in MultiMesh | ≤2k each | ≤2k LOD0, impostor or billboard far LOD | Project rule (`docs/models.md`) |
| Textures | 1–2k | 512–1k | Inference |
| Draw calls / visible tris | — | ~300–500 / 1–2M (desktop browser); ~100–200 / 200–500k (mobile) | **Unverified rule of thumb**, no official numbers; profile |
| Download | — | ideally ≤50–100 MB compressed | Unverified rule of thumb |

For the forest, use chunked MultiMeshes, two or three import LODs per species, a far impostor chunk swapped in by visibility range (the **godot-imposter** add-on bakes these: [GitHub](https://github.com/zhangjt93/godot-imposter)), alpha-scissor rather than alpha-blend foliage, and no shadows on far chunks. ProtonScatter and Spatial Gardener both scatter into MultiMesh-style chunks. Their 4.7 compatibility is unverified ([ProtonScatter](https://github.com/HungryProton/scatter); [Spatial Gardener](https://github.com/dreadpon/godot_spatial_gardener)).

## Pitfalls that cost days, and the checklist that catches them

Most wasted time falls into four traps.

**Licence drift.** Megascans went paid, Sketchfab changed owners, Ready Player Me, CSM and Radical shut down, and Mixamo keeps going down. Archive every source file with a screenshot of its licence page on the day you download it.

**Pose baking.** A figure generated in its final pose (the seated old man, the crouching traveler) cannot be rigged cleanly. Generate in A-pose and pose with clips.

**Hidden mixed-licence components.** MPFB community clothes are often CC-BY. The TRELLIS reference code pulls in non-commercial nvdiffrast. Hunyuan excludes whole territories. Daz content needs a roughly $50 per-product Interactive Licence for real-time use ([Daz](https://www.daz3d.com/interactive-license-info)). A Character Creator trial cannot be used commercially ([G2](https://www.g2.com/products/character-creator/pricing)). Reallusion ActorCore motions need a **mass-distribution licence for games** ([ActorCore EULA](https://actorcore.reallusion.com/eula)).

**Importer surprises.** Mixamo FBX arrives in centimetres (practitioner lore, unverified under ufbx; fix with Root Scale if a model imports 100× off). Mixamo stand-to-sit clips drift forward because root motion is baked into Hips. Auto-generated LODs can break skinned meshes. And animated GLBs sit frozen until the adapter exists.

| # | Check | How | Pass condition |
|---|---|---|---|
| 1 | Licence recorded | `assets/models/LICENSES.md` row per file: source URL, licence, date, screenshot path, credit line | Every GLB has a row; CC-BY credits appear in the game's credits |
| 2 | Vendor terms re-read live | Meshy paid-plan ownership, Mixamo FAQ, Rokoko free-tier ToS, AccuRig EULA, RealityScan EULA | All snippet-sourced terms confirmed on the live page |
| 3 | AI disclosure | Steam content survey, if shipping there | AI-generated models declared |
| 4 | Faceless | Inspect every figure in the Godot preview under raking light | No eyes, mouth or nose relief anywhere |
| 5 | Scale and origin | Import next to the placeholder; compare with the size column in `docs/models.md` | Within ~10%; feet on the ground plane; faces −Z |
| 6 | Topology | Blender statistics; Godot mesh inspector | Tris within budget; no disconnected triangle soup; manifold enough for shadows |
| 7 | Albedo | View in an unlit shader | No baked highlights or cast shadows in the base colour |
| 8 | Culling | Material cull mode after import | Back-face culling on (except cloth that needs two sides) |
| 9 | Rig | Play every clip on the imported model | No candy-wrapper forearms, no robe tearing, no floating (Hips height) |
| 10 | BoneMap | Advanced Import > Retarget | No magenta/red bones; profile names after Rename Bones |
| 11 | Clip names | AnimationPlayer list | Exactly `idle, walk, sit, sit_ground, row, stir, warm, clasp` / `stand, walk, sit, lie, look_back`; loops flagged |
| 12 | Named parts | Scene tree of `boat.glb` | `oar_l` and `oar_r` exist, origin at the oarlock |
| 13 | Collision | Visible Collision Shapes debug view | Primitive or convex colliders; no trimesh on detailed props |
| 14 | LOD sanity | Walk away from each rigged model | No popping holes at LOD transitions; LODs disabled per mesh where broken |
| 15 | Web profile | Export web, open in Chrome (click the canvas first; serve `.pck` with no-store) and in the Monitors panel | Target frame rate on a mid laptop; draw calls and VRAM within the rows above |
| 16 | Download size | Compressed `.pck` + `.wasm` | Within the chosen budget; textures VRAM-compressed, not raw |

## Conclusion

The bottleneck for a solo developer in 2026 is no longer making meshes. A $20 month turns drawings into rigged GLBs in minutes. What remains is **motion**, and specifically the four motions nobody sells: rowing, stirring, warming hands and a dog lying down. Those are also the motions that carry Mr Sunday's mood. So the smartest Blender hours go into ten short animations and robe weights, not modelling. The game's existing procedural IK (hands on oars, spoon in pot) turns out to be an asset rather than something to throw away, because it can sit on top of imperfect mocap.

The rule question is sharper than "stock or not". Generated meshes from your own drawings are unrecognisable, carry your authorship, and fit the bible's silhouette-first look. Stock libraries are the part players would actually notice. Relax the rule for generated meshes and your own performance while keeping stock libraries out (position b), and you keep most of the rule's intent at a fraction of the strict route's cost. Whichever you choose, build the `AnimatedModel` adapter, the collider fix and the forest chunking first: without them, even perfect models will not move, will collide expensively, or will tank the web build.
