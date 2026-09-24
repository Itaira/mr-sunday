# Free 3D Asset Libraries and Free Human/Character Creators for a Commercial Godot 4.7 Indie Horror Game (state as of Sept 2026)

Research note on method: WebFetch was blocked by the sandbox egress proxy for almost every primary domain (polyhaven.com, fab.com, support.fab.com, dev.epicgames.com, reallusion.com, daz3d.com, sketchfab.com, cgchannel.com, digitalproduction.com, wikipedia). All findings below come from search-engine result snippets of the listed URLs, many of which are official pages (metahuman.com, unrealengine.com, Adobe HelpX, makehumancommunity.org, blenderkit.com, vroid.com, docs.ambientcg.com, kenney.nl, quaternius.com). Snippets can drop context, so exact license wording should be re-checked on the live pages before shipping.

## Q1. Asset libraries: license, quality level, relevance to the asset list, formats

### Takeaway
For a commercial Godot game, the clean, attribution-free CC0 sources are Poly Haven (photoscanned/realistic props, HDRIs and textures), ambientCG (textures), Kenney and Quaternius (stylized low-poly), and Smithsonian Open Access (scanned museum objects). Sketchfab is the biggest pool of realistic free models, but each model has its own license (use the CC0/CC-BY filters and check every one). Sketchfab now belongs to KitBash (Aug 2026). Fab/Megascans content under the Fab Standard License can be used in any engine, including Godot. However, most of Megascans stopped being free in 2025, and only some Megascans/Megaplants content is still free. BlenderKit, CGTrader and TurboSquid free models are "royalty-free" licenses: commercial use in a game is allowed, but you can't redistribute the files, and there are editorial/branding gotchas.

### Cited Findings

**Poly Haven (models / HDRIs / textures)**
- All Poly Haven assets are CC0: "use them for absolutely any purpose without restrictions". Models are scanned and hand-modelled props with PBR textures, available as .blend, FBX, glTF and USD — [Poly Haven (search snippet)](https://polyhaven.com/); [3dxdev summary](https://3dxdev.com/assets/poly-haven-free-cc0-hdris-textures-models/)
- The model library has category pages for furniture, props and industrial props (36 categories in total, "hundreds" of models). I could not get an exact 2025/2026 count — [Poly Haven Furniture](https://polyhaven.com/models/furniture); [Poly Haven Props](https://polyhaven.com/models/props); [Poly Haven Models](https://polyhaven.com/models)

**ambientCG**
- CC0: "copy, modify, distribute and perform the assets, even for commercial purposes, all without asking permission" — [ambientCG License docs](https://docs.ambientcg.com/license/)

**Kenney**
- All game assets on Kenney's asset pages are CC0. Commercial use is allowed with no attribution, permission or donation required, and edits/remixes are allowed — [Kenney Support](https://kenney.nl/support); [Kenney on X, 2025](https://x.com/KenneyNL/status/1939336549684183078)
- The style is simple, clean low-poly/cartoon ("game-ready 2D and 3D assets") — [Godot Forum thread on Kenney assets](https://forum.godotengine.org/t/kenneys-assets-free-and-creative-commons-cc0/36658)

**Quaternius**
- Packs are CC0. About 60–70% of packs are completely free, in OBJ, FBX and glTF formats with .blend sources, and are implemented for Unreal, Unity (URP) and Godot — [Quaternius](https://quaternius.com/)
- Relevant packs: Ultimate Nature Pack (animated and textured nature models) — [Quaternius Ultimate Nature](https://quaternius.com/packs/ultimatenature.html). Universal Animation Library (120+ animations on a universal humanoid rig, retarget-ready for Godot) and Library 2 (adds zombie locomotion among others) — [Quaternius UAL](https://quaternius.com/packs/universalanimationlibrary.html); [UAL2](https://quaternius.com/packs/universalanimationlibrary2.html); [Godot Asset Store listing](https://store.godotengine.org/asset/quaternius/universal-animation-library/)

**Sketchfab (CC0 / CC-BY filters, glTF download)**
- Sketchfab offers glTF as the standard export for every downloadable model and auto-converts uploads to glTF. Any downloadable CC-BY model can therefore be taken as glTF — [Sketchfab glTF feature page](https://sketchfab.com/features/gltf)
- Example free rigged dogs under CC Attribution: "Rigged Low Poly Dog" and "Cartoon Dog Rigged". Both are stylized, not realistic — [Rigged Low Poly Dog](https://sketchfab.com/3d-models/rigged-low-poly-dog-ca1c08f1422442e598006b029990c380); [Cartoon Dog Rigged](https://sketchfab.com/3d-models/cartoon-dog-rigged-2408c57500c04617a2e9be7f78ba2315)
- Status change: the Sketchfab Store closed on 22 Oct 2024 and paid sales moved to Fab. Sketchfab said it would keep supporting its download/viewer/data APIs — [Sketchfab blog: what you need to know now that Fab's live](https://sketchfab.com/blogs/community/sketchfab-update-what-you-need-to-know-now-that-fabs-live/); [Fabbaloo](https://www.fabbaloo.com/news/epic-games-phases-out-sketchfab-in-2025-launches-unified-fab-marketplace)
- **New in 2026:** KitBash (owner of KitBash3D and Greyscalegorilla) bought Sketchfab and ArtStation from Epic, announced 10–12 Aug 2026. The stated position is "no changes to how creators and enterprise customers access or use Sketchfab"; models, embeds and workflows continue as today — [Epic Games news](https://www.epicgames.com/site/news/kitbash-acquires-artstation-and-sketchfab); [Sketchfab blog](https://sketchfab.com/blogs/community/kitbash-acquires-sketchfab-and-artstation/); [Digital Production](https://digitalproduction.com/2026/08/12/kitbash-buys-artstation-and-sketchfab/)
- The Smithsonian has an official Sketchfab account — [Smithsonian on Sketchfab](https://sketchfab.com/Smithsonian)

**Fab (Epic) / Quixel Megascans**
- Fab launched in Oct 2024 and merged the UE Marketplace, Sketchfab Store, Quixel and ArtStation Marketplace. It sells content "for use across Unreal Engine, Unity 3D, UEFN and other digital content creation tools" — [Unreal Engine blog: Fab launches](https://www.unrealengine.com/en-US/blog/fab-epics-new-unified-content-marketplace-launches-today)
- Fab Standard License tiers: Personal (buyer earned ≤ US$100k gross revenue in the last 12 months) and Professional (> $100k). Both tiers grant the same scope of rights. Epic is phasing out the UE Marketplace license, so new products can't be published under it — [Fab docs: Licenses and Pricing](https://dev.epicgames.com/documentation/en-us/fab/licenses-and-pricing-in-fab); [Fab support: Licenses and Pricing](https://support.fab.com/s/article/license-and-pricing?language=en_US)
- Megascans under the Fab Standard License could be used "in all engines and tools", including commercially, and were free until the end of 2024 — [CG Channel, Oct 2024](https://www.cgchannel.com/2024/10/epic-games-has-made-megascans-free-to-all-but-only-until-the-end-of-2024/); [Fab Megascans free page](https://www.fab.com/megascans-free)
- **Changed in 2025:** Megascans became paid on Fab, though "some content continues to be offered for free". Assets claimed for free during 2024 stay in the user's library. On that last point, the transition FAQ is cited in results, but I could not read it directly — [Quixel to Fab Transition FAQs](https://support.fab.com/s/article/Fab-Transition-FAQs?language=en_US); [CG Channel](https://www.cgchannel.com/2024/10/epic-games-has-made-megascans-free-to-all-but-only-until-the-end-of-2024/)
- Free Megaplants (Quixel's realistic vegetation, e.g. Baltic Pine saplings) are "free to use under the Fab Standard License". However, they are Nanite-oriented and built for UE's Procedural Vegetation Editor — [Quixel news: latest Megascans and free Megaplants](https://quixel.com/news/discover-the-latest-quixel-megascans-and-free-megaplants); [Quixel on Fab](https://quixel.com/news/quixel-on-fab-new-megascans-and-megaplants)
- Epic forum discussion of the limited-time free assets (the "free for the month" type) asks whether they come with a Personal or Professional license — [Epic forum](https://forums.unrealengine.com/t/fab-limited-time-free-assets-licences-personal-or-professional/2305601). Older free UE Marketplace assets moved to the Standard license on Fab — [Epic forum](https://forums.unrealengine.com/t/all-free-assets-including-ue-ones-are-now-standard-license-on-fab-meaning-no-commercial-use/2080626)

**Smithsonian Open Access 3D**
- Released in Feb 2020 under CC0. It has 2,000+ 3D models (glTF and OBJ), mostly scans of collection objects (sculptures, natural-history specimens, the Apollo 11 capsule) — [CG Channel 2020](https://www.cgchannel.com/2020/03/get-2000-free-3d-models-from-the-smithsonian-collection/); [Smithsonian 3D Open Access Highlights](https://3d.si.edu/collections/openaccesshighlights); [Smithsonian Open Access Remix](https://www.si.edu/openaccess/remix)

**BlenderKit (free tier)**
- It uses two licenses, Royalty Free and CC0. Both allow commercial use and selling "higher-level derivative works". Games may be sold "if [models] can't be extracted by the users in an easy way". The RF license forbids reselling the models, even modified — [BlenderKit Licensing FAQ](https://www.blenderkit.com/docs/licenses/licensing-faq/)
- As of Sept 2025: 17,000+ free models, 26,000 free materials and 2,000 free HDRIs usable commercially (48,000+ free assets in total). Assets are .blend inside Blender via the add-on — [CG Channel, Sept 2025](https://www.cgchannel.com/2025/09/get-over-48000-free-3d-models-materials-and-hdris-from-blenderkit/)

**TurboSquid / CGTrader free models**
- TurboSquid Royalty Free license: games (console, PC, mobile, VR/AR) are allowed for all RF products unless the product is marked Editorial — [TurboSquid RF License FAQ](https://www.turbosquid.com/help/en/articles/9937423-royalty-free-license-faq); [TurboSquid blog](https://blog.turbosquid.com/royalty-free-license/)
- CGTrader RF: commercial use in an "Incorporated Product" (game, film…) with no royalties. Redistributing the model outside the product is prohibited. Models with logos or brands tend to be editorial-only. The same artist's model can be Editorial on CGTrader but RF on TurboSquid — [CGTrader forum](https://www.cgtrader.com/forum/general-discussions/can-we-use-royalty-free-models-for-commercial-use); [CGTrader forum on differing licenses](https://www.cgtrader.com/forum/selling-buying-3d-models/different-license-here-vs-turbosquid); [CGTrader forum on free models](https://www.cgtrader.com/forum/technical-q-a/downloading-free-royalty-free-models-can-i-use-them-for-personal-use-and-then-make-a-devlog-youtube-video-showing-my-game-project-with-those-models-in-it)

**OpenGameArt / itch.io / aggregators**
- Quaternius packs are mirrored on OpenGameArt, itch.io and Poly Pizza — [OpenGameArt UAL](https://opengameart.org/content/universal-animation-library); [Poly Pizza Animated Animal Pack](https://poly.pizza/bundle/Animated-Animal-Pack-ILAPXeUYiS)
- A 2026 roundup lists 20+ free asset sources — [Cinevva: Where to find free game assets in 2026](https://app.cinevva.com/guides/game-assets-guide); CC0 aggregator list — [awesome-cc0 on GitHub](https://github.com/madjin/awesome-cc0)
- Explainer on CC0 vs CC-BY vs royalty-free — [Cinevva: Game asset licenses explained](https://app.cinevva.com/guides/game-asset-licenses)

### Inferences
- **Quality tiers:** Poly Haven, Megascans/Megaplants and Smithsonian are photoreal (scan-based). Most free Sketchfab, BlenderKit and TurboSquid/CGTrader models vary widely, from amateur to pro. Kenney and Quaternius are clearly stylized low-poly and would clash with a photoreal horror look unless the whole game adopts a low-poly/PS1-style aesthetic. For that aesthetic they are a very good fit.
- **Coverage of the asset list (inferred from catalog categories, not confirmed item by item):**
  - Poly Haven's furniture/props categories are the most likely CC0 source for realistic chairs, tables, lamps, a clock, a stove and a kettle.
  - Megaplants plus Quaternius nature cover conifers, in realistic and stylized styles respectively.
  - Sketchfab is the most likely source for niche items: rowboat with oars, airline seats, 1970s kitchen appliances, well, castle, a realistic rigged dog. Each must be checked for CC0 vs CC-BY vs CC-BY-NC. NC is not usable commercially, and CC-BY needs credits.
  - Smithsonian could yield authentic period objects such as lamps or tools, but it is a museum catalog and not game-optimized (high-poly scans).
- **Effort to get to .glb:**
  - Poly Haven, Quaternius, Kenney, Smithsonian and Sketchfab all offer glTF directly, so the effort is minimal: drag into Godot, which imports .glb/.gltf natively.
  - BlenderKit: open in Blender, then File > Export glTF (low effort).
  - Megaplants/Megascans are UE/Nanite-oriented. Expect to download FBX/source files through Fab or Bridge, then decimate or build LODs in Blender and remap materials. This is moderate to high effort, and Nanite-density meshes are far too heavy for Godot without reduction.
  - TurboSquid/CGTrader are often FBX/OBJ/MAX and need a Blender round-trip plus material fixes (moderate effort).
- Megascans' 2025 paywall plus the Sketchfab ownership change mean that free availability on these platforms can shift. Download and archive the source files and keep license screenshots/URLs for every asset used.

### Gaps
- I could not read the Fab Standard License EULA text directly (fab.com blocked). It could not be confirmed whether "limited-time free" monthly Fab assets always carry the Standard License (usable in Godot) or whether some remain UE-only. Some legacy Fab listings are still labelled with UE-only terms, so check each listing's license tab.
- No reliable count of what Megascans content is still free in 2026 (beyond Megaplants).
- No item-level verification that Poly Haven or Sketchfab has CC0 rowboats, airline seats, 1970s kitchen sets, trapdoors, wells or a realistic dog. This needs manual searches on each site.
- OpenGameArt and itch.io license terms vary per upload (CC0, CC-BY, CC-BY-SA, GPL, custom). No site-wide rule was researched.
- It is unclear whether KitBash will change Sketchfab's free-download or licensing policy after Aug 2026. Only the "no changes" statement is available.

## Q2. Rigged/animated characters and animals (Quaternius, Mixamo, Kenney, Sketchfab)

### Takeaway
The only free, license-clean sources of rigged, animated humans and animals are Mixamo (royalty-free, realistic-ish but dated characters, plus a big animation library; alive in 2026 but unmaintained) and Quaternius (CC0 but stylized). Reallusion ActorCore free characters and motions carry a "mass distribution license" condition for games. Realistic rigged dogs are rare for free and mostly come from per-model Sketchfab CC-BY listings.

### Cited Findings
- **Mixamo:** Adobe's FAQ says characters and animations are "available for free, with no licensing or royalty fees, for unlimited commercial or non commercial use", with no credit required — [Adobe Mixamo FAQ](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html)
- Restriction: you can ship Mixamo content inside a finished game but not repackage raw character/animation files as an asset pack or template — [LicenseOrg Mixamo guide](https://www.licenseorg.com/guide/3d-assets/mixamo); [Adobe community thread](https://community.adobe.com/t5/mixamo-discussions/mixamo-characters-for-commercial-games/td-p/11815020)
- **Status 2026:** Mixamo is still up and free with an Adobe account, with no shutdown announced as of Sept 2026. However, it "hasn't been updated in years", had a multi-day outage in June 2025 with more reported since, and support has called it no longer supported. It is best treated as a legacy tool (secondary source) — [Cinevva: Mixamo to Blender 2026](https://app.cinevva.com/guides/mixamo-to-blender-2026); [Cinevva: Free animations & auto-rigging 2026](https://app.cinevva.com/guides/free-character-animations-rigging)
- **Quaternius Ultimate Animated Animal Pack:** 12 animals, each with 12+ animations, in FBX/OBJ/glTF/Blend, CC0 — [Quaternius](https://quaternius.com/packs/ultimateanimatedanimals.html). There are also LowPoly Animated Animals (6 animals, CC0) and a Farm Animal Pack — [itch.io](https://quaternius.itch.io/lowpoly-animated-animals); [Quaternius Farm Animal](https://quaternius.com/packs/farmanimal.html). I did not confirm whether a dog is in the Ultimate pack.
- **Quaternius humans:** Ultimate Animated Character Pack, Universal Base Characters, and the Universal Animation Library 1 & 2 (120+ animations, humanoid rig compatible with Godot) — [Ultimate Animated Character Pack](https://quaternius.com/packs/ultimatedanimatedcharacter.html); [Universal Base Characters](https://quaternius.com/packs/universalbasecharacters.html); [UAL](https://quaternius.com/packs/universalanimationlibrary.html)
- **Reallusion ActorCore:** it has free rigged characters and mocap moves in FBX with Unity/Unreal presets, plus monthly freebies. But "anyone aiming to use the data in games or interactive applications is required to apply to Reallusion for a mass distribution licence" — [CG Channel 2022](https://www.cgchannel.com/2022/01/download-28-free-mocap-moves-from-actorcore/); [ActorCore EULA](https://actorcore.reallusion.com/eula); [Reallusion Content License Policy](https://www.reallusion.com/license/content.html)
- **AccuRig 2.0 (July 2025):** a free auto-rigger that makes a body and finger rig and exports FBX/USD for Blender, game engines and so on. It needs a free ActorCore account — [CG Channel, July 2025](https://www.cgchannel.com/2025/07/rig-and-animate-3d-characters-for-free-with-accurig-2-0/); [AccuRig page](https://actorcore.reallusion.com/auto-rig/accurig)
- **Sketchfab rigged dogs:** the free CC-BY rigged dogs found are low-poly or cartoon — [Rigged Low Poly Dog](https://sketchfab.com/3d-models/rigged-low-poly-dog-ca1c08f1422442e598006b029990c380); [Cartoon Dog Rigged](https://sketchfab.com/3d-models/cartoon-dog-rigged-2408c57500c04617a2e9be7f78ba2315)
- Rigged human example on Sketchfab (CC, free): "Human Models Set – Male/Female (Rigged)" — [Sketchfab](https://sketchfab.com/3d-models/human-models-set-malefemale-rigged-7311fcfdc03e4234900eeced42a1e669)

### Inferences
- **Mixamo route to Godot:** upload a mesh (e.g. from MPFB) → auto-rig → download FBX with animations → Godot 4 imports FBX natively (ufbx), or you convert to .glb in Blender. Moderate effort, and the usual gotchas are bone naming and root motion. Mixamo's bundled stock characters are generic, dated-looking and recognizable.
- Because AccuRig's own-mesh output is your own mesh plus a generated rig, it is probably not "ActorCore content" needing the mass-distribution license. That is unconfirmed; check the AccuRig EULA.
- For the faceless robed man and the hooded traveler, a custom MPFB/sculpted mesh rigged via Mixamo or AccuRig, or Blender Rigify, is more plausible than finding a stock match. Robes and hoods are cloth that auto-riggers handle poorly, so expect weight-painting work.
- Quaternius animals and people are CC0 and drop straight into Godot (glTF), but their stylization only fits a stylized or PS1-style horror look.

### Gaps
- No confirmed free, realistic, rigged and animated dog under CC0. Candidates would need manual Sketchfab search (filter: downloadable + CC0/CC-BY + "rigged dog").
- Kenney has animated character kits, but I did not verify them. They are very cartoony, so not relevant for realism.
- Exact ActorCore mass-distribution license cost/process and whether free monthly items are excluded were not verified (reallusion.com blocked).

## Q3. Free character creators: licenses and 2025–2026 status

### Takeaway
**MakeHuman/MPFB2** is the one truly free, commercially clean realistic human generator: output and core assets are CC0, but many community clothes and hair packs are CC-BY and need credit. **MetaHuman** became usable in any engine, including Godot, with UE 5.6 (June 2025). It is free for creators under $1M revenue with no royalty outside Unreal. It is the most realistic option, but export and conversion to Godot is heavy work. **VRoid** is free and commercial, but anime-only. **Character Creator 4/5** trial output cannot be used commercially, so a paid license is needed. **Daz** content needs a paid (~$50) Interactive License per product for games. **Ready Player Me** shut down on 31 Jan 2026.

### Cited Findings

**MakeHuman 1.x / MPFB2**
- MPFB2 code is GPLv3, and its bundled assets are CC0 1.0 — [MPFB2 LICENSE.md](https://github.com/makehumancommunity/mpfb2/blob/master/LICENSE.md)
- Models made with MPFB can be used in closed-source commercial games, and exported models are CC0 — [MakeHuman FAQ: use in closed source](https://static.makehumancommunity.org/mpfb/faq/use_in_closed_source.html); [MakeHuman FAQ: Is it really free?](https://static.makehumancommunity.org/mpfb/faq/is_it_really_free.html); [MakeHuman License page](https://static.makehumancommunity.org/about/license.html)
- Core system assets (base hair, eyes, eyebrows, etc.) are CC0. Many asset packs of clothes and hair from third-party authors (culturalibre, Elvaerwyn, punkduck, JALdMIC) are CC-BY, so attribution is required. Using a third-party asset under another license is the user's responsibility — [Asset Packs FAQ](https://static.makehumancommunity.org/assets/assetpacks/faq.html); [Asset Packs list](https://static.makehumancommunity.org/assets/assetpacks.html); [MakeHuman system assets pack](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html)
- MPFB 2 was highlighted in March 2025 as an open-source Blender character-generation add-on — [CG Channel, Mar 2025](https://www.cgchannel.com/2025/03/check-out-open-source-blender-character-generation-plugin-mpfb-2/)

**Unreal MetaHuman (changed June 2025)**
- With UE 5.6 / MetaHuman 5.6 (June 2025, MetaHuman left Early Access), "new licensing options in the UE EULA enable MetaHumans to be used with any engine or creative software" — [UE 5.6 release post](https://www.unrealengine.com/news/unreal-engine-5-6-is-now-available); [MetaHuman 5.6 news](https://www.metahuman.com/news/metahuman-leaves-early-access-with-a-feature-packed-new-release); [MetaHuman licensing page](https://www.metahuman.com/license)
- MetaHumans can be used in Unity, Godot, Blender, Houdini, Maya and others. MetaHuman comes under the standard UE license and is free for anyone under US$1M revenue. The 5% Unreal royalty does not apply when MetaHumans are used in non-Unreal games. MetaHumans and clothing can also be sold on marketplaces such as Fab — [CG Channel, June 2025](https://www.cgchannel.com/2025/06/you-can-now-sell-metahumans-or-use-them-in-unity-or-godot/); [Digital Production, June 2025](https://digitalproduction.com/2025/06/05/metahumans-graduate-ready-for-unity-godot-and-the-fab-cash-register/); [Renderu](https://renderu.com/en/news/post/26778)
- Digital Production says studios over $1M need a ~$1,850/seat/year license (UE seat) — [Digital Production](https://digitalproduction.com/2025/06/05/metahumans-graduate-ready-for-unity-godot-and-the-fab-cash-register/)
- The separate older MetaHuman Creator EULA still exists for pre-5.6 use — [MetaHuman Creator EULA](https://www.unrealengine.com/eula/mhc); forum thread on the changes — [Epic forum](https://forums.unrealengine.com/t/licensing-changes-to-metahumans/2547356)
- Practical caveat: the export workflow works, but rig setup, material conversion and animation compatibility usually need an extra technical-art pass — [Game-Ace blog](https://game-ace.com/blog/how-metahuman-changes-game-character-development/)

**Character Creator 4 / 5 (Reallusion)**
- The 30-day free trial has export restrictions and no commercial use — [G2 pricing summary](https://www.g2.com/products/character-creator/pricing)
- With a paid license, "Original Character Creations" may be sold and used in games, XR and so on. CC5 Standard perpetual starts around US$299 — [Reallusion CC5 pricing](https://www.reallusion.com/plan-and-pricing/individual/perpetual/character-creator-5-3101); [Reallusion Content License Policy](https://www.reallusion.com/license/content.html); [Reallusion Software EULA](https://www.reallusion.com/Content/EULA/AP/EULA_AP.htm)

**Daz Studio (free app, paid content licensing)**
- Using Daz store 3D content inside a game (real-time 3D in the engine) requires an Interactive License. Pre-rendered 2D sprites/images only need the standard license. Not every product offers an Interactive License; the vendor chooses — [Daz Interactive License info](https://www.daz3d.com/interactive-license-info); [Daz Licenses](https://www.daz3d.com/daz-licenses)
- Interactive licenses cost about $50 each as of 2025 (formerly often $5–$20 on sale). The old "Game Developer License" was dropped years ago in favour of per-product interactive licenses. A forum thread titled "The sudden death of interactive licenses" exists, but I could not read it; search summaries indicate interactive licenses are still sold — [Daz forum: Daz Interactive License](https://www.daz3d.com/forums/discussion/665356/daz-interactive-license); [Daz forum: sudden death of interactive licenses](https://www.daz3d.com/forums/discussion/560361/the-sudden-death-of-interactive-licenses); [Daz forum: game dev license](https://www.daz3d.com/forums/discussion/229511/hello-everyone-inquiring-about-a-game-dev-license)

**VRoid Studio**
- Models made with VRoid Studio (stable) can be used commercially, including in commercial video games, unless a specific asset has special terms. You may not build an app that generates or outputs avatars from VRoid-created meshes/textures without a separate pixiv license — [VRoid Studio Guidelines](https://vroid.com/en/studio/guidelines); [VRoid FAQ](https://vroid.pixiv.help/hc/en-us/articles/4405813333657-Can-I-use-the-models-created-with-VRoid-Studio-Stable-Ver-for-commercial-purposes)

**Ready Player Me (shut down)**
- Netflix acquired Ready Player Me in December 2025. The avatar creator, PlayerZero and developer APIs went offline on 31 Jan 2026. GLBs already exported still work as files, but hosted avatars and the API do not — [TechCrunch, Dec 2025](https://techcrunch.com/2025/12/19/netflix-acquires-gaming-avatar-maker-ready-player-me/?rand=8808); [Variety](https://variety.com/2025/digital/news/netflix-acquires-ready-player-me-games-avatar-creation-1236612915/); [Avatar SDK blog, Jan 2026](https://avatarsdk.com/blog/2026/01/15/switch-from-ready-player-me-to-avatar-sdk-fast-familiar-production-ready/); [Ryan Schultz](https://ryanschultz.com/2025/12/22/metaverse-bombshell-netflix-acquires-ready-player-me-what-does-this-mean-for-metaverse-platforms-using-ready-player-me-avatars/)

### Inferences
- **Realism ranking:** MetaHuman (photoreal) > Character Creator (near-photoreal, paid) > Daz Genesis (photoreal but licensing is costly) > MPFB2 (semi-realistic, "plasticky" unless skin textures are improved) > VRoid (anime).
- **Best free fit for a solo Godot dev:** MPFB2 in Blender. It makes the old man, the woman at the stove, the flight attendant and the passenger, with a built-in rig or a Mixamo/Rigify rig, then glTF export. Low to moderate effort, and it is legally the cleanest (CC0 output; only credit CC-BY clothing authors).
- **MetaHuman is legally viable for Godot since June 2025,** but the pipeline is heavy. The steps: create in UE 5.6+ → export FBX/DNA (or via the MetaHuman DCC/Maya/Blender route) → rebuild skin, hair (strand grooms don't transfer, so hair cards are needed) and the eye shaders in Godot → handle high-poly LODs and a complex face rig. Expect high effort. A disproportionately realistic MetaHuman may also clash with simpler environment art.
- Faceless/robed/hooded characters are stylized enough that a hand-modelled or sculpted mesh, possibly over an MPFB base, is probably simpler than any creator.

### Gaps
- I could not confirm whether MetaHuman's "any engine" permission requires the character to be created or edited through UE 5.6+ tooling, nor any requirement around attribution or Epic account terms. Read the [MetaHuman licensing page](https://www.metahuman.com/license) directly.
- Whether Character Creator offers any free "Lite" or free-export tier in 2026: none found.
- Whether Daz's free Genesis 9 base figure itself ships with a free interactive license: not verified.
- Direct confirmation of Reallusion's mass-distribution license terms/pricing: blocked.

## Q4. Which options fit a "no stock assets" rule vs which are stock

### Takeaway
Tools that generate your own characters (MPFB2, MetaHuman, VRoid, and CC4/5 if paid) give original, owned-output characters and fit a "no stock assets" rule best. Auto-riggers (Mixamo, AccuRig) only add rigs to your own meshes. Libraries (Poly Haven, Quaternius, Kenney, Sketchfab, Megascans, BlenderKit, TurboSquid/CGTrader, Smithsonian) are stock by definition. The mocap animations from Mixamo, Quaternius UAL and ActorCore are stock motions.

### Cited Findings
- MPFB/MakeHuman exports are licensed CC0 and usable in closed games, which is consistent with treating output as your own work — [MakeHuman FAQ](https://static.makehumancommunity.org/mpfb/faq/use_in_closed_source.html)
- Character Creator paid license: "Original Character Creations" may be sold and distributed commercially — [Reallusion Content License Policy](https://www.reallusion.com/license/content.html)
- MetaHumans made by the user can be sold on marketplaces and used in any engine (post-June 2025) — [CG Channel](https://www.cgchannel.com/2025/06/you-can-now-sell-metahumans-or-use-them-in-unity-or-godot/)
- VRoid models are user-created, with commercial use allowed — [VRoid Guidelines](https://vroid.com/en/studio/guidelines)
- Mixamo's stock characters and animations are pre-made library content, and redistribution as raw files is prohibited — [LicenseOrg Mixamo guide](https://www.licenseorg.com/guide/3d-assets/mixamo)
- CC0 textures and HDRIs from Poly Haven and ambientCG are raw materials rather than finished models — [ambientCG License](https://docs.ambientcg.com/license/)

### Inferences
- A pragmatic interpretation of "no stock assets": allow CC0 textures, HDRIs and foliage/ground materials as raw materials, plus generator outputs, but model the hero props yourself. Hero props are the stove, bed, table, lamp, clock, trapdoor, boat, gate and airline seats. A 1970s kitchen or airline seats from Sketchfab would be recognizable stock and are also where free licensing is least certain.
- Quaternius and Kenney assets are widely used in indie games, so players would recognize them as stock. Poly Haven scans are less recognizable but still widely used.
- Stock mocap such as Mixamo animations is common even in "no stock" productions. Decide explicitly whether the rule covers animation.

### Gaps
- There is no industry-standard definition of "no stock assets". This classification is a judgement call, not a sourced fact.
