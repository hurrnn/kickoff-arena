---
name: Apex Futsal Kinetic
colors:
  surface: '#0b1326'
  surface-dim: '#0b1326'
  surface-bright: '#31394d'
  surface-container-lowest: '#060e20'
  surface-container-low: '#131b2e'
  surface-container: '#171f33'
  surface-container-high: '#222a3d'
  surface-container-highest: '#2d3449'
  on-surface: '#dae2fd'
  on-surface-variant: '#bbcabf'
  inverse-surface: '#dae2fd'
  inverse-on-surface: '#283044'
  outline: '#86948a'
  outline-variant: '#3c4a42'
  surface-tint: '#4edea3'
  primary: '#4edea3'
  on-primary: '#003824'
  primary-container: '#10b981'
  on-primary-container: '#00422b'
  inverse-primary: '#006c49'
  secondary: '#94de2d'
  on-secondary: '#1f3700'
  secondary-container: '#7ac100'
  on-secondary-container: '#2c4900'
  tertiary: '#68dba9'
  on-tertiary: '#003825'
  tertiary-container: '#3eb686'
  on-tertiary-container: '#00422c'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#6ffbbe'
  primary-fixed-dim: '#4edea3'
  on-primary-fixed: '#002113'
  on-primary-fixed-variant: '#005236'
  secondary-fixed: '#acf847'
  secondary-fixed-dim: '#91db2a'
  on-secondary-fixed: '#102000'
  on-secondary-fixed-variant: '#304f00'
  tertiary-fixed: '#85f8c4'
  tertiary-fixed-dim: '#68dba9'
  on-tertiary-fixed: '#002114'
  on-tertiary-fixed-variant: '#005137'
  background: '#0b1326'
  on-background: '#dae2fd'
  surface-variant: '#2d3449'
typography:
  display-hero:
    fontFamily: Space Grotesk
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.03em
  headline-lg:
    fontFamily: Space Grotesk
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Space Grotesk
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 30px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Space Grotesk
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Space Grotesk
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Space Grotesk
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
    letterSpacing: 0.02em
  label-md:
    fontFamily: Space Grotesk
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.04em
  label-caps:
    fontFamily: Space Grotesk
    fontSize: 10px
    fontWeight: '700'
    lineHeight: 12px
    letterSpacing: 0.08em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style
The design system drives a mobile-first futsal booking and match organizing platform. The brand personality is electric, athletic, highly structured, and momentum-driven. It bridges fast-paced urban street football with modern athletic apparel aesthetics. 

The aesthetic is High-Contrast Athletic Minimal with tactile sport tech accents. It features dense information architecture paired with breathable tap zones, dark charcoal slate backdrops, precision pitch lines, and high-visibility neon kinetic accents. The interface evokes the atmosphere of floodlit night arenas, fast pivots, and competitive energy.

## Colors
The palette balances nocturnal stadium vibes with laser-sharp navigation cues:

- **Primary (`#10B981`) & Pitch Deep (`#059669`)**: Symbolize artificial turf, precision match slots, confirmed reservations, and primary action drivers.
- **Secondary Neon Lime (`#84CC16`)**: Reserved for live status indicators, fast-break notifications, "Instant Book" flags, and active scoreboards. Used selectively to avoid visual exhaustion.
- **Slate Surfaces (`#0F172A` as base canvas, `#1E293B` as card tier, `#334155` for tactical borders)**: Anchors content, eliminates glare during nighttime mobile use, and allows pitch graphics to radiate.
- **Sport Crisp Neutral (`#F8FAFC`)**: High-legibility text, primary numerical statistics, and high-priority icon fills.
- **Subdued Slate (`#94A3B8`)**: Secondary information such as court specs, timestamps, and pricing intervals.

## Typography
The system deploys **Space Grotesk** across headlines, stat counters, match timers, and UI labels to inject a technical, street-ready athletic edge. **Plus Jakarta Sans** provides humanist clarity and neutral weight for body text, descriptions, facility rules, and booking breakdowns.

- Numerical figures (slot times, court numbers, prices) always leverage `Space Grotesk` with tabular figures where applicable to align match schedules cleanly.
- `label-caps` is styled with uppercase transformations for status tags like "LIVE", "VIP PITCH", "FIBA/FIFA APPROVED", and "RESERVED".

## Layout & Spacing
A fluid 4-column mobile grid system (expanding to 8 columns on tablet and 12 columns on desktop) with a strict base 4px spatial rhythm:

- **Mobile Viewport (up to 640px)**: 16px screen margins (`margin`), 16px column gutters (`gutter`). Interactive pitch cards, day selectors, and horizontal slot scrollers span fluidly.
- **Tablet / Large Mobile (641px - 1024px)**: 24px margins, 16px gutters, locking max content width to 680px for standard booking workflows to maintain one-handed mobile ergonomic ranges.
- **Desktop Dashboard (1025px+)**: 32px margins, 24px gutters, max layout container of 1200px centered.
- **Touch Ergonomics**: All actionable booking selectors enforce a minimum 48px hit target with a 8px minimum physical clearance between concurrent time-slot chips.

## Elevation & Depth
Depth mimics physical synthetic turf courts illuminated by overhead floodlights using dark tonal stratification and directional luminous borders:

- **Tier 0 (Pitch Floor / Background)**: Pure `#0F172A`. Serves as the canvas.
- **Tier 1 (Court & Schedule Panels)**: Layered with `#1E293B`, framed with a 1px boundary of `#334155` to resemble court boundary striping.
- **Tier 2 (Modals, Overlays, Floating Slot Selectors)**: Surface `#1E293B` elevated with an ambient shadow: `0 12px 32px -4px rgba(0, 0, 0, 0.6)`. Outlines glow subtly using `rgba(16, 185, 129, 0.25)`.
- **Active State Highlights**: Selected match slots break out using a dual perimeter: an inner border in `#10B981` and a soft ambient glow of `0 0 16px rgba(16, 185, 129, 0.3)`.

## Shapes
A roundedness level of 2 (`0.5rem` / 8px for standard components, `1rem` / 16px for cards and containers, `1.5rem` / 24px for modular modals) maintains modern aerodynamic athletic shapes while retaining crisp visual alignment. Small badges and round action buttons leverage full pill configurations (`rounded-full`) to contrast against structured card blocks.

## Components

### Buttons
- **Primary Athletic CTA**: Filled with Pitch Green (`#10B981`), text in dark slate (`#0F172A`), typography `label-lg`, height 52px, radius `0.5rem`. Subtle hover/press scale reduction to 0.98 for responsive physical feedback.
- **Neon Accent Action**: Background Neon Lime (`#84CC16`), text `#0F172A`, reserved exclusively for urgent checkout ("Book This Pitch Now") or real-time actions.
- **Secondary Ghost**: 1px border `#334155`, text `#F8FAFC`, background `rgba(30, 41, 59, 0.5)`, height 48px.

### Badges & Slot Chips
- **Time Slot Chips**: `#1E293B` background, border 1px solid `#334155`. Available slots show time in `Space Grotesk` with crisp green pricing tags. Selected slots transition to solid `#10B981` with black text. Booked slots render at 40% opacity with slashed-diagonal subtle hatch pattern.
- **Sport Badges**: Pill-shaped (`rounded-full`), padded `0.25rem 0.75rem`, styling `label-caps`. Turf type, Indoor/Outdoor, and 5v5/7v7 tags use dark background with 1px border matched to badge category (e.g., `#84CC16` outline for "FAST TURF").

### Cards (Pitch & Venue)
- Dark slate `#1E293B` container with 16px radius (`rounded-lg`), 1px outline in `#334155`. 
- Incorporates high-contrast aspect ratio media header (16:9), live badge pinned top-right, followed by court title, star rating, surface material, and bottom booking bar showing hourly base rate alongside a high-contrast mini CTA.

### Input Fields & Search Bars
- Background `#1E293B` inset with 1px solid `#334155`, focus state triggers a border color transition to `#10B981` with zero interior glow to maintain clean line fidelity. Text is `#F8FAFC` with placeholder text in `#64748B`. Touch targets set strictly at 50px height.

### Interactive Pitch Diagram (Domain-Specific)
- Vectorized mini pitch schematic rendered on `#0B1120` canvas with `#334155` pitch lines (penalty area, center circle). Interactive position spots utilize circular pulse nodes: available spots glow in `#10B981`, team captains marked in `#84CC16`.