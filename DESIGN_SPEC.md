# Trazo: Design Specification

> Extracted from the design mockups provided by the student. This is the source of truth for all UI implementation.

## 1. Color Palette

| Token | Hex | Usage |
|-------|-----|-------|
| Primary Green | `#2E7D32` | Buttons, active nav, headers, links |
| Primary Green Light | `#4CAF50` | Icons, chips, progress indicators |
| Primary Green Dark | `#1B5E20` | Emphasized text, pressed states |
| Background | `#FAFAFA` | Main scaffold background |
| Surface | `#FFFFFF` | Card backgrounds |
| Surface Variant | `#F1F8E9` | Highlighted cards (monthly spending stat) |
| Accent Green | `#E8F5E9` | Chip bg (unselected), icon circle bg |
| Text Primary | `#1A1A1A` | Main body text |
| Text Secondary | `#757575` | Subtitles, captions |
| Text On Primary | `#FFFFFF` | Text on green buttons |
| Border / Divider | `#E0E0E0` | Input borders, dividers |
| Error / Delete | `#D32F2F` | Delete button, error states |
| Warning / Upcoming | `#FF9800` | "Upcoming" bill badge |
| Income | `#4CAF50` | Income indicator |
| Expense | `#E53935` | Expense indicator |

## 2. Typography

| Style | Size | Weight | Color | Usage |
|-------|------|--------|-------|-------|
| Heading Large | 24sp | Bold | Primary | Screen titles |
| Heading Medium | 20sp | Bold | Primary | Section titles |
| Title Large | 18sp | Semi-bold | Primary | Card titles |
| Title Medium | 16sp | Semi-bold | Primary | List tile titles |
| Body Large | 16sp | Regular | Primary | Body text |
| Body Medium | 14sp | Regular | Secondary | Descriptions |
| Body Small | 12sp | Regular | Secondary | Captions, dates |
| Label Large | 14sp | Medium | Green | Action labels |
| Amount Display | 28sp | Bold | Primary | Large amounts |

- Headings: Google Fonts **Poppins**
- Body: System default (Roboto / SF)

## 3. Component Specifications

### 3.1 Buttons

| Variant | Height | Radius | Background | Text |
|---------|--------|--------|------------|------|
| Primary | 52 | 26 (pill) | `#2E7D32` | White, 16sp bold |
| Secondary | 52 | 26 | Transparent, border 1.5 `#2E7D32` | `#2E7D32`, 16sp bold |
| Danger | 52 | 26 | `#D32F2F` | White, 16sp bold |
| Text | auto | 0 | None | `#2E7D32`, 14sp medium |

### 3.2 Transaction List Tile
- White card, radius 12, elevation 0–1
- Row: `[CircleAvatar(40, bg #E8F5E9, icon green)] [Column(title bold 14sp, subtitle grey 12sp)] [Column(amount bold 14sp right-aligned, date grey 12sp)]`

### 3.3 Bill Card
- Same as transaction tile with optional orange "Upcoming" chip (`#FF9800`)

### 3.4 Category / Filter Chip
- Pill radius 20
- Selected: bg `#2E7D32`, text white
- Unselected: bg `#E8F5E9`, text `#2E7D32`, border `#2E7D32`

### 3.5 Input Field
- Outlined, radius 12, border `#E0E0E0`, focused `#2E7D32`
- Floating label, 14sp
- Optional currency prefix

### 3.6 Search Bar
- Rounded 24, bg `#F5F5F5`, search icon prefix, 14sp

### 3.7 Stat Card
- Rounded 16, bg `#F1F8E9`, padding 16
- Label (small grey) + Value (large bold)

### 3.8 PIN Pad
- 4 dot indicators (12×12 circles, filled = green, unfilled = grey border)
- 3×4 grid of circular buttons (56×56, bg `#F5F5F5`)

### 3.9 Bottom Navigation
- 4 tabs: Home, Activity, Bills, Insights
- Selected: `#2E7D32`, unselected: `#757575`, bg white

### 3.10 Section Header
- Row: title 16sp semi-bold ... "View All >" green 14sp

### 3.11 Confidence Banner
- Low: amber bg with warning icon
- High: green bg with check icon

## 4. Screens (14)

| # | Screen | Route | Nav Tab |
|---|--------|-------|---------|
| 01 | Splash / Welcome | `/splash` | — |
| 02 | Onboarding | `/onboarding` | — |
| 03 | Google Sign-In | `/sign-in` | — |
| 04 | PIN / Biometric Unlock | `/pin-lock` | — |
| 05 | Dashboard | `/home/dashboard` | Home |
| 06 | Transaction History | `/home/transactions` | Activity |
| 07 | Import Screenshot | `/import` | — |
| 08 | OCR Processing | `/ocr-processing` | — |
| 09 | Review & Edit | `/review` | — |
| 10 | Transaction Details | `/transaction/:id` | — |
| 11 | Insights | `/home/insights` | Insights |
| 12 | Bills List | `/home/bills` | Bills |
| 13 | Add Bill | `/add-bill` | — |
| 14 | Settings & Security | `/settings` | — |

## 5. Spacing Scale

| Token | Value |
|-------|-------|
| xs | 4 |
| sm | 8 |
| md | 12 |
| lg | 16 |
| xl | 20 |
| xxl | 24 |
| xxxl | 32 |

## 6. Border Radius Scale

| Token | Value |
|-------|-------|
| Small | 8 |
| Medium | 12 |
| Large | 16 |
| XL | 20 |
| Pill | 26 |
| Full | 100 |

## 7. Dark Mode

Dark mode adapts the light palette:
- Scaffold bg: `#121212`
- Surface: `#1E1E1E`
- Surface variant: `#1B3A1B`
- Text primary: `#E0E0E0`
- Text secondary: `#9E9E9E`
- Primary green remains `#2E7D32` but slightly lightened to `#43A047` for better contrast
- Borders: `#333333`
- Keep accent and status colors the same
