# LIFE CITY 3D Asset Sources

This file records individually checked public-domain GLB candidates for the Android-first Godot project.

## License and import baseline

- Mint catalog assets listed below are marked **CC0 1.0 Universal** on their individual pages. The catalog states that the GLBs include embedded materials/textures and may be used commercially without attribution.
- GLB (glTF 2.0) is the intended import format for Godot 4.
- Source assets are **not yet copied into this repository**. The links below point to the original publishers' download files.
- Before shipping, inspect each imported model in Godot, add collision only where needed, generate LODs, reduce texture sizes for Android, and test on the target phone.

## Starter prop pack

| Asset | Intended use | Source page | Direct GLB |
|---|---|---|---|
| Modern Smartphone | Phone shop / player phone prop | https://mint.gg/free-3d-models/modern-smartphone | https://cdn.mint.gg/owned-artifacts/c518199457892fb72669b4d09e6f72cbb579d3cec97dff3c363deb8ef4bee726 |
| 2-in-1 Convertible Laptop | Electronics shop / office | https://mint.gg/free-3d-models/2-in-1-convertible-laptop | https://cdn.mint.gg/owned-artifacts/188226c3a40fc67383d62d455b7d9f16bf4e7ce29eb33a73b939f0c980787ea0 |
| Beige Three-Seat Sofa | House interiors | https://mint.gg/free-3d-models/beige-three-seat-sofa | https://cdn.mint.gg/owned-artifacts/d1d3217efc8735f9a2af1183b753145da02687d98370f3b348793dca1dc645bc |
| Bedroom Wardrobe | House interiors / furniture shop | https://mint.gg/free-3d-models/bedroom-wardrobe | https://cdn.mint.gg/owned-artifacts/f800cbc2562e1074002cf6b9417d50d5eea37018c56906f6aefcb0bda2b5fe55 |
| Black Microwave Oven | Kitchen appliance shop | https://mint.gg/free-3d-models/black-microwave-oven | https://cdn.mint.gg/owned-artifacts/08adfa55c5f9cf187c79363650b2926d99171ac67db098797f094a1e1a5071e7 |
| Built-In Dishwasher | Kitchen appliance shop | https://mint.gg/free-3d-models/built-in-dishwasher | https://cdn.mint.gg/owned-artifacts/9c8821aaac4fce2028342a7f929d7a0edb5d2efaebbff282e20385349480cde5 |
| Air Fryer | Kitchen appliance shop | https://mint.gg/free-3d-models/air-fryer | https://cdn.mint.gg/owned-artifacts/024ac43cd65e665c0460aa5103d3595dacc3bd1ac22ad43349c02a81911c03df |
| Baggy Wide Leg Jeans | Clothing shop / inventory prop | https://mint.gg/free-3d-models/baggy-wide-leg-jeans | https://cdn.mint.gg/owned-artifacts/ac2ea84f3d36465e55b03bedbbb40d619b7b39b6077f999c9845125dde430896 |
| Black Dress Shirt | Clothing shop / inventory prop | https://mint.gg/free-3d-models/black-dress-shirt | https://cdn.mint.gg/owned-artifacts/7f86af6cff068af6c23392a37f00fba30d45b76a6e0d612e030e4db993d6fc93 |
| Aviator Sunglasses | Clothing/accessory shop | https://mint.gg/free-3d-models/aviator-sunglasses | https://cdn.mint.gg/owned-artifacts/bac3ebd2bb08232fcc740ff5fde443282c1f6ab851382e2b0edaf74c7298e809 |

## NPC candidates

| Asset | Status | Source page / download |
|---|---|---|
| Chinese Man in Casual Clothes | Static mesh, 18,708 triangles, 1.34 MB; **no skeleton or animation**. Suitable as a temporary static NPC or rigging source, not a walking NPC as-is. | https://mint.gg/free-3d-models/chinese-man-in-casual-clothes · https://cdn.mint.gg/owned-artifacts/bf64c366db4903d8e9fdb46ba7e50030e5322bedcc2dcd9a17e53017cbec9251 |
| A-Pose Male Character | Static mesh, 19,554 triangles, 1.36 MB; **no skeleton or animation**. Needs rigging before use as an animated NPC. | https://mint.gg/free-3d-models/a-pose-male-character · https://cdn.mint.gg/owned-artifacts/2055fa02e0845d7f9103343baff14aa97913f54314dbc3d37681f0aec5581bf1 |
| Man in T-Shirt and Jeans (rigged version) | Rigged GLB with walk/run clips, but about 13 MB and the source model is 371,758 triangles. **Do not import unchanged into the Android build**; optimize and test first. | https://grab3d.com/models/characters/man-in-t-shirt/ · https://grab3d.com/dl/man-in-t-shirt-rigged/man-in-t-shirt-rigged.glb |

## Important integration notes

- Mint clothing models are standalone props, not fitted to a humanoid skeleton. They are useful for shop displays and inventory previews; character wearables need fitting/weighting before they can be equipped.
- The two Mint human models are static meshes. They do not provide walking, idle, or interaction animations.
- The Grab3D civilian is the rigged candidate, but its polygon count and file size are too high for direct use on the target Android device. It needs a reduced mobile version and on-device testing.
- These entries are source references only. No GLB binary has been committed to the repository yet.
