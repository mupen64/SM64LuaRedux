## [Unreleased]

TBD

## [7.0.0] - 2026-10-20

This release adds crazy ghost-related features, map file loading support, and even improves the accuracy of computed angles!

You can now record and playback ghosts (and object ghosts!) from the new Ghost tab. Huge thanks to [Xander](https://github.com/MikeXander) and [Frame](https://github.com/FramePerfection) for their mountains of work on this!

Even if you don't need the new functionality, your TASes will automatically become faster just by updating :P

### ✨ Features

- Added a Ghost tab with playback and recording functionality.
- Added support for loading addresses from `.map` files.
- Added Dustless Walk, which adjusts joystick magnitude to prevent walking dust particles.
- Added tooltips to many UI elements.
- Added more actions for changing settings on the fly.
- Added configurable light/dark style switching.
- Added UI animations.
- Added a HAU angle formatting option.
- Improved Speedkick to choose better angles.
- Improved UI color consistency across themes.
- Made the settings view into one unified scrolling page.

### 🐞 Bugfixes

- Fixed malformed presets preventing startup
- Fixed .99 sometimes crossing the speed-drag threshold.
- Fixed arctan value labels overflowing their available space.
- Fixed the semantic workflow help text not wrapping.

## [6.1.0] - 2026-07-31

This release integrates sm64-viz into SM64 Lua Redux and improves the documentation with some nice screenshots.

Thanks to @hugou74130 for the great contributions!

### ✨ Features

- Integrate sm64-viz (#106)

### 📚 Documentation

- Add some screenshots (#123)

## [6.0.0] - 2026-07-11

This release revamps a big part of the Semantic Workflow and fixes tons of bugs.

Thanks to new contributor @hugou74130 for massively pushing this project forward and @FramePerfection for continued great design and implementation work!

### ⚡ Performance

- Use `d2d.set_target_fps` for throttling during ff (#88)

### ✨ Features

- **SemanticWorkflow** Add loops (#114)
- **SemanticWorkflow** Use ultra fast forward mode for a cleaner viewing experience (#111)
- **SemanticWorkflow** Add an option to duplicate sheets (#74)
- **SemanticWorkflow** Use more and better icons (#94)
- **SemanticWorkflow** Better automatic sheet names (#78)
- **SemanticWorkflow** Match joystick gui to TAS tab (#71)
- **Locale** Add French locale (#72)
- **SemanticWorkflow** Base sheets (#53)

### 🐞 Bugfixes

- Poor text color contrast in dark mode (#107)
- **Presets** Memory source not updating when changing preset (#104)
- **Presets** Change preset index application method (#102)
- **SemanticWorkflow** Localized tab text not updating (#95)
- **SemanticWorkflow** Crash when renaming sheets (#96)
- **Memory** Incoherent or flickering values shown at certain times (#80)
- **VarWatch** Better speed efficiency fraction representation (#70)
- **SemanticWorkflow** Reject invalid file system characters in sheet names (#75)
- **SemanticWorkflow** Saving new projects now shows a save file dialog instead of an open file dialog (#76)
- **Ghost** Recording not working on non-US game versions (#67)

### 📚 Documentation

- Update doc naming scheme (#121)

## [5.3.1] - 2026-02-22

This release updates to the latest version of ugui and adds a few convenience features.

### ✨ Features

- 'lock hotkeys when control is active' option (#63)
- **Actions** Parameterize set angle/mag actions (#59)

## [5.3.0] - 2026-02-03

This release contains some nice QoL features and a visual rework of the tools page, as well as some pretty important bugfixes.

### ✨ Features

- **VarWatch** Always show speed efficiency fraction (#58)
- **TAS** Hide atan inverse button when atan disabled (#57)
- **Tools** Better tool organization (#56)

### 🐞 Bugfixes

- Hotkeys being locked too eagerly
- Preset context menu not reacting to interactions

## [5.2.1] - 2026-01-29

This release fixes some focus-related issues.

### 🐞 Bugfixes

- Various focus-related issues
- Hotkeys triggering while keyboard focus is taken

## [5.2.0] - 2026-01-27

This release implements Kieran's TAS page redesign and fixes some bugs related to the wallkicker and swimming modules.

Thanks to Kieran for the awesome contribution! 🤗

### ✨ Features

- New TAS page design (#52)

### 🐞 Bugfixes

- Wallkicker processor setting A button to invalid state
- Swimming processor setting swim button to invalid state

## [5.1.4] - 2025-11-11

Summary

This release updates SM64 Lua Redux to use the latest version of [ugui](https://github.com/mupen64/ugui), fixing a focus-related bug.

## [5.1.3] - 2025-11-10

This release updates SM64 Lua Redux to use the latest version of [ugui](https://github.com/mupen64/ugui), fixing a bug causing numberboxes to not work.

## [5.1.2] - 2025-10-30

This release updates SM64 Lua Redux to use the latest version of [ugui](https://github.com/mupen64/ugui).

There should be no noticeable changes in functionality, so please report regressions if there are any.

## [5.1.1] - 2025-10-22

This release fixes a critical bug which causes extreme slowdown.

### 🐞 Bugfixes

- Preset constantly being re-applied

## [5.1.0] - 2025-10-14

This release adds infinite presets, changes the fast-forward skipping behaviour to be specified in FPS, and improves the input overlay.

### ✨ Features

- Infinite presets (#47)
- Specify fast-forward skipping in FPS
- **MiniVisualizer** Use raised frame sprite for joystick and action panel

### 🐞 Bugfixes

- **MiniVisualizer** Start button inputs not being recognized

## [5.0.1] - 2025-10-14

This release fixes a bug with presets not being applied correctly.

### 🐞 Bugfixes

- Incorrect preset application

## [5.0.0] - 2025-09-13

This release introduces integration with the Mupen64 Action API and cleans up the UI.

### ✨ Features

- Make enabling manual mode on joystick interaction optional
- Disallow setting manual mode in TAS view
- Action API integration (#43)
- **Settings** More tooltips in settings
- **Lookahead** Remove Lookahead in favor of semantic workflow
- **Timer2** Remove Timer2 tab due to supersession by sm64-viz
- **Grind** Remove auto-grind in favor of semantic workflow

### 📚 Documentation

- **Ghost** Document Ghost.update
- Fix wrong style mentioned in Customization.md
- Add Semantic Workflow stub which points to the in-script docs, update Settings.md
- Update Customization.md
- Add Experiments.md, remove Tools.md
- Move docs into main source tree, update to latest version

## [4.0.0] - 2025-07-09

This release brings with it a new and incredibly powerful approach to TASing: the Semantic Workflow.

Thanks to @FramePerfection for designing and implementing the Semantic Workflow feature! 

Watch [Frame's Semantic Workflow tutorial](https://youtu.be/h5SwIaGlbIA) or use the help button in the Semantic Workflow tab for guidance surrounding the feature.

<img width="1300" height="814" alt="image" src="https://github.com/user-attachments/assets/21b9e889-462f-4cea-93fa-2f1c1d65bf5e" />

### ✨ Features

- Semantic Workflow (#33)

### ⚡ Performance

- **Styles** Lower style manager memory usage

### 🐞 Bugfixes

- **Timer2** Start button not reacting to inputs (#39)
- **Hotkeys** Repeat hotkeys being triggered when main window is unfocused

## [3.1.0] - 2025-03-16

This update revamps the settings and preset UI, while adding some small things here and there and fixing lots of bugs.

![image](https://github.com/user-attachments/assets/28396169-7f63-4e17-b296-33a6aa05df4a)

### Features
- Dumping: Add movie start frame and movie path to dumps
- Hotkeys: Add ignore hotkey presses when control is focused setting
- Hotkeys: Add navbar visibility toggle hotkey
- Hotkeys: Add spdkick hotkey
- Hotkeys: Angle down/up hotkeys
- Hotkeys: Auto-repeating hotkeys
- Lib: Update and adapt to latest ugui, ugui-ext, and BreitbandGraphics
- Locale: Localization support
- MovedDist: Allow splitting moved distance into individual axes
- Notifications: Add on-screen notifications
- Presets: Add option to disable TAS state persistence
- Presets: Automatic cross-version preset fixing
- Settings: Add hotkey settings
- Settings: Add labels and tooltips to settings options
- Styles: InputDirection style
- Styles: Themed arrow icons
- Swimming: Auto-swim when holding objects
- Themes: Add Windows 11 Dark theme
- Themes: Add menu styling
- VarWatch: Add yaw_vel and pitch_vel
- VarWatch: Fraction Spd Efficiency formatting
- WorldVisualizer: Draw line between start and current position
- WorldVisualizer: Visualize moved dist start position

### Changes
- Experiments: Rename "Experiments" tab to "Tools"
- Experiments: Restructure UI into labeled sections, rename some buttons and improve interactions
- Formatter: Display large percentages as ∞%
- Hotkeys: Change spdkick into toggle_spdkick (thanks to ChouxZi3)
- Hotkeys: Ignore hotkeys while there is an active control
- Hotkeys: Make angle down/up hotkeys wrap at angle limits
- Hotkeys: Make angle up/down hotkeys snap to multiple of 16
- Memory: Optimize memory reading
- PianoRoll/JoystickGui: Use arrow icons for arrows
- PianoRoll: Show info text when no sheets are available or selected
- Presets: Add interim hack which allows persisting the movement mode
- Presets: Purge references to non-existent hotkeys in autofixed presets
- Presets: Serialize TASState contents with hack
- RNG: Merge RNG tab wiht Tools tab
- RNG: Move RNG to Experiments tab
- Settings: Change default style to Windows 11 V2
- Settings: Rename VarWatch tab to Varwatch
- Tabs: Move Tools tab after Settings tab
- VarWatch: Fix unnecessary performance hog at high core speed
- VarWatch: Show 0/4 when spd efficiency is under 0.01
- Views/TAS: Make joystick snap to 8,8
- Views/TAS: Use arrow icons for arrows
- Views/Timer2: Use arrow icons for arrows
- Views/Tools: Use arrow icons for arrows
- Views/VarWatchSettings: Move VarWatch-related settings into VarWatch tab
- Views/VarWatchSettings: Use arrow icons for arrows
- Views/VisualSettings: Use ugui tooltips
- WorldVisualizer: Rename "Object Visualizer" to "World Visualizer"

### Bugfixes
- Drawing: Drawing scale inaccuracy
- Drawing: grid() not respecting offset stack
- Engine: Speed efficiency 0 when it shouldn't be
- Hotkeys: Angle down hotkey wrapping around to 65536 instead of 65535
- Hotkeys: Unbound hotkeys being activated at every key press
- Main: Menu clashing with statusbar
- Memory: Incorrect previous values
- Memory: Memory values being delayed by 1 frame during lag sections
- PianoRoll: 1-row gap at the bottom
- PianoRoll: Crash due to negative size spinner
- PianoRoll: Joystick tips not being scaled down
- Presets: TAS State not being saved when script is stopped
- RNG: RNG override not working on non-US versions
- Styles: InputDirection style having incorrect button sources
- TAS: Joystick value text being invisible
- Timer: Automatic/Manual toggle not working as expected
- Views/HotkeySettings: Hotkey confirm text overlapping buttons

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/3.0.0...3.1.0

## [3.1.0-rc2] - 2025-03-03

> [!WARNING]
> This update is a release candidate and may not be on-par with the final release's quality.

### Features
- Dumping: Add movie start frame and movie path to dumps
- Hotkeys: Add ignore hotkey presses when control is focused setting
- Hotkeys: Add spdkick hotkey
- Hotkeys: Angle down/up hotkeys
- Hotkeys: Auto-repeating hotkeys
- Lib: Update and adapt to latest ugui, ugui-ext, and BreitbandGraphics
- MovedDist: Allow splitting moved distance into individual axes
- Notifications: Add on-screen notifications
- Presets: Automatic cross-version preset fixing
- Settings: Add hotkey settings
- Settings: Add labels and tooltips to settings options
- Styles: Themed arrow icons
- Themes: Add Windows 11 Dark theme
- Themes: Add menu styling
- VarWatch: Add yaw_vel and pitch_vel
- VarWatch: Fraction Spd Efficiency formatting
- WorldVisualizer: Draw line between start and current position
- WorldVisualizer: Visualize moved dist start position

### Changes
- Experiments: Rename "Experiments" tab to "Tools"
- Experiments: Restructure UI into labeled sections, rename some buttons and improve interactions
- Hotkeys: Change spdkick into toggle_spdkick (thanks to ChouxZi3)
- Hotkeys: Ignore hotkeys while there is an active control
- Hotkeys: Make angle down/up hotkeys wrap at angle limits
- Hotkeys: Make angle up/down hotkeys snap to multiple of 16
- Memory: Optimize memory reading
- PianoRoll/JoystickGui: Use arrow icons for arrows
- PianoRoll: Show info text when no sheets are available or selected
- Presets: Add interim hack which allows persisting the movement mode
- Presets: Purge references to non-existent hotkeys in autofixed presets
- Presets: Serialize TASState contents with hack
- RNG: Merge RNG tab wiht Tools tab
- RNG: Move RNG to Experiments tab
- Settings: Change default style to Windows 11 V2
- Settings: Rename VarWatch tab to Varwatch
- Tabs: Move Tools tab after Settings tab
- VarWatch: Fix unnecessary performance hog at high core speed
- VarWatch: Show 0/4 when spd efficiency is under 0.01
- Views/TAS: Use arrow icons for arrows
- Views/Timer2: Use arrow icons for arrows
- Views/Tools: Use arrow icons for arrows
- Views/VarWatchSettings: Move VarWatch-related settings into VarWatch tab
- Views/VarWatchSettings: Use arrow icons for arrows
- Views/VisualSettings: Use ugui tooltips
- WorldVisualizer: Rename "Object Visualizer" to "World Visualizer"

### Bugfixes
- Drawing: Drawing scale inaccuracy
- Engine: Speed efficiency 0 when it shouldn't be
- Hotkeys: Angle down hotkey wrapping around to 65536 instead of 65535
- Hotkeys: Unbound hotkeys being activated at every key press
- Main: Menu clashing with statusbar
- PianoRoll: 1-row gap at the bottom
- PianoRoll: Crash due to negative size spinner
- PianoRoll: Joystick tips not being scaled down
- TAS: Joystick value text being invisible
- Views/HotkeySettings: Hotkey confirm text overlapping buttons

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/3.1.0-rc1...3.1.0-rc2

## [3.1.0-rc1] - 2025-01-19

> [!WARNING]
> This update is a release candidate and may not be on-par with the final release's quality.

![grafik](https://github.com/user-attachments/assets/ca99a594-1c04-49ee-a324-ce7822cef4e6)

This update revamps the settings and preset UI, while adding some small things here and there and fixing lots of bugs.

### Features
- Dumping: Add movie start frame and movie path to dumps
- Hotkeys: Angle down/up hotkeys
- Hotkeys: Auto-repeating hotkeys
- Lib: Update and adapt to latest ugui, ugui-ext, and BreitbandGraphics
- MovedDist: Allow splitting moved distance into individual axes
- Notifications: Add on-screen notifications
- Settings: Add hotkey settings
- Settings: Add labels and tooltips to settings options
- Styles: Themed arrow icons
- Themes: Add Windows 11 Dark theme
- Themes: Add menu styling
- VarWatch: Add yaw_vel and pitch_vel
- WorldVisualizer: Visualize moved dist start position

### Changes
- Experiments: Rename "Experiments" tab to "Tools"
- Experiments: Restructure UI into labeled sections, rename some buttons and improve interactions
- Hotkeys: Ignore hotkeys while there is an active control
- Hotkeys: Make angle down/up hotkeys wrap at angle limits
- Hotkeys: Make angle up/down hotkeys snap to multiple of 16
- Memory: Optimize memory reading
- PianoRoll: Show info text when no sheets are available or selected
- RNG: Merge RNG tab wiht Tools tab
- RNG: Move RNG to Experiments tab
- Settings: Change default style to Windows 11 V2
- Settings: Rename VarWatch tab to Varwatch
- Tabs: Move Tools tab after Settings tab
- WorldVisualizer: Rename "Object Visualizer" to "World Visualizer"

### Bugfixes
- Drawing: Drawing scale inaccuracy
- Engine: Speed efficiency 0 when it shouldn't be
- Hotkeys: Angle down hotkey wrapping around to 65536 instead of 65535
- Hotkeys: Unbound hotkeys being activated at every key press
- Main: Menu clashing with statusbar
- PianoRoll: 1-row gap at the bottom
- PianoRoll: Crash due to negative size spinner
- PianoRoll: Joystick tips not being scaled down
- TAS: Joystick value text being invisible 

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/3.0.0...3.1.0-rc1

## [3.0.0] - 2024-11-07

This update introduces the piano roll (courtesy of @FramePerfection), a new settings experience, and many bugfixes.

## What's Changed
* Use correct pitch variable by @crackhex in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/24
* Add play mode and timestop variables, pitch and yaw vel, and correct variables for other versions by @crackhex in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/25
* Add piano roll by @FramePerfection in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/23

## New Contributors
* @crackhex made their first contribution in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/24
* @FramePerfection made their first contribution in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/23

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/2.0.1...3.0.0

## [2.0.1] - 2024-06-14

## [2.0.0] - 2024-03-29

### Noteworthy Changes
- Arctan improvements by @sm64expert 
- Full Japan, Shindou and Europe support by @sm64expert 
- Add Windows 11 v2 style
- Support 1.1.7+
- Fix processor step priority issues
- Fix numpad input in numberboxes
- Move C buttons to right side in timer tab
- Improve autodetect default settings

### What's Changed
* Arctan and .99 fix, support for Japan,Shindou and Europe by @sm64expert in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/16

### New Contributors
* @sm64expert made their first contribution in https://github.com/Mupen64-Rewrite/SM64LuaRedux/pull/16

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/1.9.0...2.0.0

## [1.9.0] - 2024-02-11

### Noteworthy Changes

- Added address switcher (Only USA and JP built in)
- Restructured input processing

## [1.8.1] - 2024-02-01

Hotfix for mag circle-related bugs

## [1.8.0] - 2024-01-29

### Noteworthy Changes

- Presets now persist across restarts
- Added hotkeys
- Add "wallkicker" (automatic firsties)
- Improved settings page layout

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/1.7.0...1.8.0

![grafik](https://github.com/Mupen64-Rewrite/SM64LuaRedux/assets/48759429/90b572db-9ae9-4afb-934b-929d7403e8a6)

## [1.7.0] - 2024-01-08

### Noteworthy changes

- Many bugfixes
- New themes
- Styling improvements
- 1.1.7 compatibility

![grafik](https://github.com/Mupen64-Rewrite/SM64LuaRedux/assets/48759429/ea4ce00b-8cc0-4a58-867b-f77ef67a3990)

## [1.6.0] - 2023-12-01

## [1.5.0] - 2023-11-18

**Full Changelog**: https://github.com/Mupen64-Rewrite/SM64LuaRedux/compare/1.4.0...1.5.0

## [1.4.0] - 2023-11-12

## [1.3.0] - 2023-10-28

![grafik](https://github.com/Mupen64-Rewrite/SM64LuaRedux/assets/48759429/c900d866-2bb2-41b6-864a-d6d4f20b5218)

## [1.2.0] - 2023-10-23

![grafik](https://github.com/Mupen64-Rewrite/SM64LuaRedux/assets/48759429/2ad04367-844f-4c0b-a890-fa1aece75e03)

## [1.1.0] - 2023-10-18

### What's new?

- [Fix Windows 10 dark listboxes having incorrect background color](https://github.com/Mupen64-Rewrite/SM64LuaRedux/commit/c45196954dadfcfaa4f567a549c815481a78e0c6)
- [Clean up unused code, refactor movement mode selection](https://github.com/Mupen64-Rewrite/SM64LuaRedux/commit/63763458663504d37281e49a2f1bd00e67ee67c6)
- [Refactor input handling, fix combobox list layering](https://github.com/Aurumaker72/mupen-lua-ugui/commit/f5980b47d32fd8518e2c9e04b0b921d0cc9df693)
- [Make more fields internal, refactor styler and renderer DI, simplify combobox list dropdown](https://github.com/Aurumaker72/mupen-lua-ugui/commit/12e2e14d87b02539e24f5e79f995bac2adb9afb1)
- [Add hittesting ignoring for topmost controls](https://github.com/Aurumaker72/mupen-lua-ugui/commit/ff90d0062529c27ec82268aa921586f3aed9c2e7)
- [Fix topmost controls obeying ignored hittest regions](https://github.com/Aurumaker72/mupen-lua-ugui/commit/abbf25c83c58cd45763ca9b2fc990e9a8d32e66f)

![grafik](https://github.com/Mupen64-Rewrite/SM64LuaRedux/assets/48759429/65d31b8b-953a-4b7f-9f27-df3aa4732900)

## [1.0.0] - 2023-10-17

![grafik](https://github.com/Mupen64-Rewrite/SM64LuaRedux/assets/48759429/7550d469-13c0-4b5e-867f-4a64cd078595)
