#!/usr/bin/env bash
# Best-effort download of individually listed CC0 GLB candidates.
# Failed external downloads are reported, but do not block an otherwise valid APK.
set -u
ROOT="assets/3d/models"
DOWNLOADED=0
FAILED=0

download_glb() {
  local url="$1"
  local destination="$2"
  mkdir -p "$(dirname "$destination")"
  if curl --fail --location --silent --show-error --retry 2 --connect-timeout 15 --max-time 90 "$url" -o "$destination"; then
    local magic
    magic="$(head -c 4 "$destination" 2>/dev/null || true)"
    if [ -s "$destination" ] && [ "$magic" = "glTF" ]; then
      DOWNLOADED=$((DOWNLOADED + 1))
      echo "ASSET_OK $destination ($(wc -c < "$destination") bytes)"
      return 0
    fi
  fi
  rm -f "$destination"
  FAILED=$((FAILED + 1))
  echo "::warning::Asset unavailable or not a valid GLB: $destination"
  return 0
}

# Household appliances and furniture
download_glb "https://cdn.mint.gg/owned-artifacts/d1d3217efc8735f9a2af1183b753145da02687d98370f3b348793dca1dc645bc" "$ROOT/household/beige_three_seat_sofa.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/f800cbc2562e1074002cf6b9417d50d5eea37018c56906f6aefcb0bda2b5fe55" "$ROOT/household/bedroom_wardrobe.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/08adfa55c5f9cf187c79363650b2926d99171ac67db098797f094a1e1a5071e7" "$ROOT/household/black_microwave_oven.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/9c8821aaac4fce2028342a7f929d7a0edb5d2efaebbff282e20385349480cde5" "$ROOT/household/built_in_dishwasher.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/024ac43cd65e665c0460aa5103d3595dacc3bd1ac22ad43349c02a81911c03df" "$ROOT/household/air_fryer.glb"

# Digital devices
download_glb "https://cdn.mint.gg/owned-artifacts/c518199457892fb72669b4d09e6f72cbb579d3cec97dff3c363deb8ef4bee726" "$ROOT/digital/modern_smartphone.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/188226c3a40fc67383d62d455b7d9f16bf4e7ce29eb33a73b939f0c980787ea0" "$ROOT/digital/convertible_laptop.glb"

# Clothing and accessories (shop display/inventory candidates, not rigged wearables)
download_glb "https://cdn.mint.gg/owned-artifacts/ac2ea84f3d36465e55b03bedbbb40d619b7b39b6077f999c9845125dde430896" "$ROOT/clothing/baggy_wide_leg_jeans.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/7f86af6cff068af6c23392a37f00fba30d45b76a6e0d612e030e4db993d6fc93" "$ROOT/clothing/black_dress_shirt.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/bac3ebd2bb08232fcc740ff5fde443282c1f6ab851382e2b0edaf74c7298e809" "$ROOT/clothing/aviator_sunglasses.glb"

# Civilian NPC source meshes. These two are static and need rigging/animation
# before they can be used as walking, animated citizens.
download_glb "https://cdn.mint.gg/owned-artifacts/bf64c366db4903d8e9fdb46ba7e50030e5322bedcc2dcd9a17e53017cbec9251" "$ROOT/npcs/casual_civilian_static.glb"
download_glb "https://cdn.mint.gg/owned-artifacts/2055fa02e0845d7f9103343baff14aa97913f54314dbc3d37681f0aec5581bf1" "$ROOT/npcs/apose_civilian_static.glb"

echo "LIFE_CITY_ASSET_DOWNLOADS downloaded=$DOWNLOADED failed=$FAILED"
if [ "$DOWNLOADED" -eq 0 ]; then
  echo "::warning::No Mint GLB downloads succeeded in this runner; the APK will still build without these optional models."
fi
