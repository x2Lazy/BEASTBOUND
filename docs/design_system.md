# Design System · v0.412

## Sources and status
Figma file https://www.figma.com/design/1gxan6Y1pi9uPYaw6G3L2w was created. The Starter MCP limit interrupted the first write and the browser required sign-in. The local Figma plugin in design/manifest.json targets a blank page. Import that development plugin in desktop Figma, run once, then inspect the board and 27 screen studies. Do not treat those layout studies as final approved screens. The SVGs in design/figma_exports are original 48 px paths on a 24-unit grid shared with the plugin source. They have no third-party artwork or tool marks. They are source equivalents, pending actual Figma export and visual review. The runtime draws their line segments locally. No ForgeGUI art is requested by the new screens.

## Tokens and layout
Ink #0B1F26, raised #153640, paper #F4F4E8, subdued #BBD3CD, action #FFD178, warning #FF897D. Below are calculated sRGB text contrast ratios.
- #F4F4E8 on #0B1F26 — 15.31 to 1
- #F4F4E8 on #153640 — 11.60 to 1
- #BBD3CD on #0B1F26 — 10.75 to 1
- #BBD3CD on #153640 — 8.15 to 1
- #FFD178 on #0B1F26 — 11.83 to 1
- #FFD178 on #153640 — 8.96 to 1
- #FF897D on #0B1F26 — 7.37 to 1
- #FF897D on #153640 — 5.59 to 1

The Figma plugin targets Montserrat Bold (SIL OFL 1.1). New runtime screens use Roblox Builder Sans Bold via Enum.Font in experience only. No font files are redistributed. Existing HUD uses Roblox's built-in Gotham aliases. Title 72, heading 42, body 21, secondary 18, caption 16 px maxima. Use an 8 px design grid with 16 px label gutters. Title panel cap 600 × 712 px, portrait 94% × 77%, landscape 48% × 88%. Use CoreUISafeInsets. Runtime nine-slice uses a 64 px mask with a 16 px perimeter at 0.75 scale, corner radius 12 px. Fallback UICorner is 12 px. Shadow and glow opacity 0. Primary fill gold with ink text. Secondary raised with paper text. Hover and focus animate a 3 px paper outline over 120 ms. Press moves label down 5% over 80 ms. Panel opens at 96% and reaches 100% over 200 ms. All use quadratic out. Still UI skips those tweens and camera drift. Loading disables entry until the first full roster arrives.

## Ownership and checks
UIController owns the overlay, selection and preview motion. Home, Credits, Pause, Results and Settings mount through it. InterfaceTheme owns colors. P or gamepad Y toggles the live menu. Play and Continue are mutually exclusive according to the roster. A retry requests Summon from the server. No new save slot, difficulty selector or server freeze. Controls and mix values are session local. Skill cues can be captioned. Existing Main, Filigree, Skytrail and Atlas still need full decomposition and migration of older animations and panel styles. Verify directional navigation, readability at every breakpoint, touch target sizes and gamepad focus before release. Check the real server result strings when changing combat text.

## Game UI v2 extension
Selected fill #28636B. Success #83E3B1, warning #FFD178, danger #FF897D. Rarity labels Common #BBD3CD, Uncommon #83E3B1, Rare #80CFFF, Epic #C6ACFF, Legendary #FFD178, Mythic #FF93CD. Spell out rarity for color-independent access. Controls are on surface level one, focus stroke level two, modal level three at display order 25. Preserve 8 px row gutters. A 0.12 rad/s camera cycle spans ±6 studs in the intro, with no horizontal drift under Still UI. The preview starts at (10,19,62) targeting (−12,11,−32). On exit restore the original camera type and transform and disconnect both animation loops. All assets are original geometry. Montserrat OFL source https://github.com/google/fonts/blob/main/ofl/montserrat/OFL.txt. The local file defines 15 component families with six examples per family. The cloud editor blocked writes. Run the development plugin only once on an empty page and confirm all image and typography exports manually before approval. See Figma to Roblox UI - Pipeline and Handoff in the vault.
