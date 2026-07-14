# NexFaculty Theme And Color Guide

This document defines the NexFaculty visual theme so it can be reused in another Flutter project. The source of truth is:

- `lib/nexfaculty/theme/app_colors.dart`
- `lib/nexfaculty/theme/app_theme.dart`

Do not use raw `Colors.*` or `Color(0x...)` values in UI files. Add new values to `AppColors` first, then reference them from widgets or theme configuration.

## Theme Setup

Use `NexFacultyTheme.light` as the application theme.

```dart
MaterialApp.router(
  theme: NexFacultyTheme.light,
  routerConfig: router,
);
```

The theme currently sets:

| Theme Area | Token | Purpose |
| --- | --- | --- |
| `ColorScheme.primary` | `AppColors.blue` | Main brand actions and primary UI |
| `ColorScheme.secondary` | `AppColors.gold` | Accent, progress, highlights |
| `ColorScheme.error` | `AppColors.red` | Error states |
| `ColorScheme.surface` | `AppColors.surface` | App surfaces and cards |
| `scaffoldBackgroundColor` | `AppColors.surface` | Default page background |
| `textTheme` | Google Font `Inter` | Default typography |
| App bar background | `AppColors.surface` | Clean white app bar |
| App bar foreground | `AppColors.navy` | Dark brand text/icons |
| Dividers | `AppColors.border` | Soft separators |
| Text field fill | `AppColors.fieldFill` | Input background |
| Text field border | `AppColors.border` | Default input border |
| Focused text field border | `AppColors.blue` | Active input border |
| Error text field border | `AppColors.red` | Invalid input border |
| Elevated buttons | `AppColors.blue` + `AppColors.white` | Primary CTAs |
| Progress indicators | `AppColors.gold` | Loading/progress accent |

## Core Brand Tokens

| Token | Hex | Use |
| --- | --- | --- |
| `navy` | `#081028` | Splash/loading background, dark brand areas |
| `navyDark` | `#071330` | Deep navy text or panels |
| `navySelected` | `#0B1D45` | Selected dark navigation state |
| `navyInk` | `#111827` | Dark readable text alternative |
| `navySoft` | `#1C1F2E` | Secondary dark panels |
| `blue` | `#142B6F` | Primary brand blue, main CTAs, focus borders |
| `blueHover` | `#2344A3` | Hover/gradient partner for primary blue |
| `blueDeep` | `#004499` | Deep blue action state |
| `bluePrimary` | `#0066CC` | Standard link/action blue |
| `blueBright` | `#3B82F6` | Secondary bright blue, status cards, tracking UI |
| `blueBrightDark` | `#2563EB` | Darker bright-blue state |
| `blueAccent` | `#4B7BFF` | Accent icons and feature highlights |
| `blueLink` | `#1A73E8` | Link-like text |
| `blueDark` | `#1D4ED8` | Strong blue accent |
| `gold` | `#F4B942` | Main gold accent, progress, hero highlights |
| `amber` | `#FFC107` | Warning/accent chips, splash progress |
| `amberDark` | `#FFB300` | Hover state for amber links |
| `goldDark` | `#D4880A` | Strong gold text/icons |
| `goldSoft` | `#FFF4DD` | Soft gold backgrounds |
| `goldTint` | `#FFF8EB` | Very soft gold surfaces |

## Semantic Status Tokens

| Token | Hex | Use |
| --- | --- | --- |
| `green` | `#22C55E` | Success, approved, completed, valid state |
| `greenDark` | `#15803D` | Strong success text/icons |
| `green50` | `#F0FDF4` | Success panel background |
| `green200` | `#BBF7D0` | Success panel border |
| `greenSoft` | `#E7F8EC` | Soft success chips/cards |
| `greenSurface` | `#F7F9F7` | Final preview success page surface |
| `greenHeader` | `#E2EBE5` | Final preview header |
| `greenPanel` | `#F3F7F5` | Final preview content panel |
| `greenInk` | `#1E2E24` | Dark green heading text |
| `greenText` | `#1A2A20` | Green themed body text |
| `greenButton` | `#2E4D3B` | Final preview action button foreground |
| `red` | `#EF4444` | Error, rejected, destructive actions |
| `redDark` | `#B91C1C` | Strong error state |
| `redAccent` | `#FF5252` | Snackbars and urgent inline actions |
| `rejectedOverlay` | `#70C21818` | Rejected image/area overlay |
| `orange` | `#F59E0B` | Pending/warning and math/category accents |
| `orangeSoft` | `#FFF7ED` | Soft warning background |
| `success` | `#2ECC71` | Generic success semantic token |
| `info` | `#4A90E2` | Generic info semantic token |
| `warning` | `#F59E0B` | Generic warning semantic token |
| `danger` | `#EF4444` | Generic danger semantic token |

## Neutral And Surface Tokens

| Token | Hex | Use |
| --- | --- | --- |
| `textPrimary` | `#111827` | Primary body/headline text |
| `textSecondary` | `#5E6472` | Secondary text |
| `bodyText` | `#1C1F2E` | Dense dashboard body text |
| `gray50` | `#F9FAFB` | Light input fill |
| `gray100` | `#F3F4F6` | Muted sections and empty states |
| `gray200` | `#E5E7EB` | Borders, disabled fill |
| `gray300` | `#D1D5DB` | Stronger borders |
| `gray400` | `#9CA3AF` | Placeholder and inactive icons |
| `gray500` | `#6B7280` | Muted labels |
| `gray600` | `#4B5563` | Secondary readable text |
| `gray700` | `#374151` | Strong secondary text |
| `background` / `bg` | `#F5F6FA` | App background for dashboard/list pages |
| `backgroundAlt` | `#F5F7FB` | Alternate app background |
| `surface` | `#FFFFFF` | Cards, app bars, default scaffold |
| `surfaceSubtle` | `#FBFDFF` | Hovered white cards |
| `surfaceMobile` | `#EFEEEE` | Mobile auth form background |
| `surfaceMuted` | `#FAFBFC` | Subtle containers |
| `fieldFill` | `#FAFBFC` | Text fields |
| `disabledFill` | `#E5E7EB` | Disabled fields/buttons |
| `border` | `#E5E7EB` | Standard border |
| `borderStrong` | `#D1D5DB` | Strong border |
| `panelBorder` | `#EAEAEA` | Auth/feature card borders |
| `shadow` | `#0D000000` | Soft card shadow |
| `overlay` | `#80000000` | Modal/dim overlay |

## Utility Tokens

| Token | Hex | Use |
| --- | --- | --- |
| `black` | `#000000` | Icons/text that require true black |
| `black87` | `#DD000000` | High-emphasis black text |
| `black54` | `#8A000000` | Medium-emphasis black text |
| `black26` | `#42000000` | Low-emphasis black borders/dividers |
| `white` | `#FFFFFF` | Text/icons on dark or colored surfaces |
| `white70` | `#B3FFFFFF` | Medium-emphasis white text |
| `white54` | `#8AFFFFFF` | Muted white text |
| `white38` | `#62FFFFFF` | Disabled/inactive white text |
| `white24` | `#3DFFFFFF` | Subtle white borders/backgrounds |
| `transparent` | `#00000000` | Transparent backgrounds and Material surface tint |

## Soft Accent Tokens

| Token | Hex | Use |
| --- | --- | --- |
| `softBlue` | `#E8EEFF` | Blue feature icon background |
| `blueBright50` | `#EFF6FF` | Light blue notice/chip background |
| `blueBright100` | `#DBEAFE` | Light blue border |
| `blueBright700` | `#1D4ED8` | Light blue icon text |
| `blueBright900` | `#1E3A8A` | Strong text on light blue |
| `softPurple` / `purpleSoft` | `#F1EBFF` | Purple feature/icon background |
| `purple` | `#8B5CF6` | Solution tags, purple accents |
| `accentPurple` | `#7C5CFC` | Strong purple feature icon |
| `softGreen` | `#E7F8EC` | Green feature/icon background |
| `softGreenAlt` | `#E8F8EC` | Alternate soft green background |
| `softYellow` | `#FFF4DD` | Yellow/gold soft background |
| `softAmber` | `#FFF8EB` | Amber soft background |
| `bannerBg` | `#FFFBF2` | Dashboard alert/banner background |
| `uploadGoldSurface` | `#FDF7E8` | Upload flow gold surface |
| `bannerBorder` | `#F0E6D3` | Dashboard alert/banner border |
| `hintBg` | `#EEF2FF` | Hint callout background |
| `hintBorder` | `#C7D2FE` | Hint callout border |
| `hintText` | `#4338CA` | Hint callout text |
| `hintIcon` | `#6366F1` | Hint callout icon |
| `indigo` | `#6366F1` | Physics/subject accent |
| `indigoSoft` | `#818CF8` | Soft indigo illustrations |
| `indigoTint` | `#F0F1FF` | Light indigo background |
| `teal` | `#14B8A6` | Chemistry/subject accent |
| `brown` | `#795548` | History/subject accent |
| `blueGrey` | `#607D8B` | Geography/subject accent |

## Third-Party Brand Tokens

| Token | Hex | Use |
| --- | --- | --- |
| `googleBlue` | `#4285F4` | Google auth button/accent |
| `googleText` | `#202124` | Google-style dialog title |
| `googleBody` | `#3C4043` | Google-style dialog body text |
| `microsoftBlue` | `#00A4EF` | Microsoft auth button/accent |

## Workflow-Specific Color Rules

| UI Area | Preferred Tokens |
| --- | --- |
| App shell and top bars | `surface`, `navy`, `border`, `transparent` |
| Splash/loading page | `navy` background, `amber` progress indicator |
| Primary buttons | `blue` background, `white` text, `blueHover` for gradient/hover |
| Secondary/outlined buttons | `blue` border/text or `gray300` border with `gray600` text |
| Disabled buttons | `gray300` background, `gray500` text |
| Text fields | `fieldFill`, `gray50`, `border`, `gray300`, `blue`, `red` |
| Card surfaces | `surface`, `surfaceSubtle`, `surfaceMuted`, `panelBorder`, `shadow` |
| Auth mobile surfaces | `surfaceMobile` |
| Primary text | `textPrimary`, `bodyText`, `navyInk` |
| Secondary text | `textSecondary`, `gray500`, `gray600`, `gray700` |
| Success/approved/completed | `green`, `greenDark`, `green50`, `green200`, `greenSoft` |
| Error/rejected/destructive | `red`, `redDark`, `redAccent`, `danger` |
| Pending/warning | `orange`, `warning`, `orangeSoft`, `amber` |
| Informational callouts | `blueBright50`, `blueBright100`, `blueBright700`, `blueBright900` |
| Dashboard hints | `hintBg`, `hintBorder`, `hintText`, `hintIcon` |
| Upload/final-preview green surfaces | `greenSurface`, `greenHeader`, `greenPanel`, `greenInk`, `greenButton` |
| Modal barriers | `black54` or `overlay` |

## Tag And Subject Color Rules

Use the helper methods from `AppColors` instead of repeating conditional color logic.

### Metadata Tags

| Tag Type | Token |
| --- | --- |
| `optionArea*` | `orange` |
| `questionArea` | `red` |
| `correctAnswerArea` | `green` |
| `numericalAnswerArea` | `green` |
| `solutionArea` | `purple` |
| `ignoreArea` | `gray500` |
| Fallback | `blue` |

### Subjects

| Subject Match | Token |
| --- | --- |
| Math | `orange` |
| Physics | `indigo` |
| Chemistry | `teal` |
| Biology | `green` |
| English | `purple` |
| Computer / Code | `blueBright` |
| History | `brown` |
| Geography | `blueGrey` |
| Economics / Business | `amber` |
| Fallback | `blue` |

## Migration Checklist For Another Flutter Project

1. Copy `app_colors.dart` into the other project theme folder.
2. Copy `app_theme.dart` and update imports to match the target project path.
3. Ensure `google_fonts` is available in `pubspec.yaml`.
4. Apply the theme in `MaterialApp` or `MaterialApp.router`.
5. Replace direct usages of `Colors.*` and `Color(0x...)` in UI files with `AppColors.*`.
6. Keep literal `Color(0x...)` only inside `app_colors.dart`.
7. For old imports, optionally create a compatibility export:

```dart
export '../theme/app_colors.dart';
```

8. Run this audit command after migration:

```sh
rg -n "\\bColors\\.|\\bColor\\(0x" lib -g '!**/app_colors.dart'
```

The command should return no UI color usages outside `app_colors.dart`.

## Adding New Colors

Before adding a new token, check whether an existing semantic token fits. If a new token is needed:

1. Add it to `AppColors`.
2. Name it by purpose or family, not by one screen only, unless it is truly workflow-specific.
3. Add the usage to this document.
4. Replace all direct widget usage with the new token.

Good examples:

- `fieldFill`
- `bannerBorder`
- `greenSurface`
- `blueBright100`

Avoid:

- `myColor`
- `buttonColor2`
- Raw `Colors.grey`
- Raw `Color(0xFF...)` inside widgets
