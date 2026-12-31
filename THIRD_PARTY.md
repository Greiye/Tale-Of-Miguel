# Third-party code and assets

Based on COGITO 1.2.0 by Phazorknight (Philip Drobar) and contributors, commit
`676be6dd6f412c87b391b51593bc4bb356571630` from https://codeberg.org/Phazorknight/Cogito.
Sources for the credits below: COGITO's wiki page "Credits, Contributors, License" and the notes shipped with
its assets, read on 2026-12-28. The licences of the numbered freesound files were also checked on freesound.org.

## Code

| Part | Author | Licence | Licence file |
|---|---|---|---|
| COGITO 1.2.0 | Phazorknight + contributors | MIT | `LICENSE` |
| Dialogue Manager 4.3.0 | Nathan Hoad + contributors | MIT | `addons/dialogue_manager/LICENSE` |
| Input Helper | Nathan Hoad | MIT | `addons/input_helper/LICENSE` |
| Quick Audio | Bryce Dixon | MIT | `addons/quick_audio/LICENSE` |
| Review schedule in `game/learning/`, ported from [MikeStudyApp](https://github.com/Greiye/MikeStudyApp) commit `7786aa8` | Mike (Greiye) | Mike's own code | - |
| Godot State Charts | Jan Thomä | MIT | `addons/godot_state_charts/LICENSE` |

COGITO also credits these adapted sources: Like475 (First Person Controller Advanced), SavoVuksan (EasyMenus),
elvisish (GodotStairs), shomykohai (quest system), thelastflapjack and Hexadots (lockpicking), ueshita (floatable body).

Keep `LICENSE` and the add-on licence files with any copy of the game you give out.

## Assets in the active project

| Asset | Author | Licence |
|---|---|---|
| `Assets/Audio/Kenney`, `Assets/Models/Kenney`, input icons, crosshairs, prototype textures | Kenney (kenney.nl) | CC0 |
| `524306_bertsz_flame_ignite.ogg` | Bertsz, freesound.org/s/524306 | CC0 |
| `537275__laughingfish78__dirt-sliding.ogg` | Laughingfish78, freesound.org/s/537275 | CC0 |
| `666290_ekrcoaster_water_hot_surface_short.ogg` | Ekrcoaster, freesound.org/s/666290 | CC0 |
| Footsteps: dirt, grass | HenKonen, freesound.org 682127 and 682128 | CC0 |
| Footsteps: stone | xmike80x, freesound.org 706207 | CC0 |
| Footsteps: wood | SpliceSound, freesound.org 150444 | CC0 |
| `game/atmos/sound`: directions made with SADIE Subject_002 head responses, as shipped with [Resonance Audio](https://github.com/resonance-audio/resonance-audio). Changed: a new sound was run through them (`tools/sound/make_bearing_clips.py`) | University of York (SADIE), Google | Apache 2.0, `game/atmos/sound/SADIE_LICENSE.txt` |
| `game/art/own/page_turn.wav` | Mike's own ArtheriaCompendium | - |
| Montserrat font | The Montserrat Project Authors | SIL OFL 1.1, `Assets/Fonts/Montserrat/OFL.txt` |
| `game/gothic/fonts/CascadiaMono.ttf`, release v2407.24, unchanged | Microsoft, github.com/microsoft/cascadia-code | SIL Open Font License 1.1, `CascadiaMono_LICENSE.txt` beside it |
| `game/gothic/fonts/Lato-Regular.ttf`, `Lato-Bold.ttf`, unchanged | Lukasz Dziedzic, github.com/google/fonts | SIL Open Font License 1.1, `Lato_LICENSE.txt` beside it |
| `game/gothic`, all frames, buttons, bars and the menu's sky | Made for this project | Drawn by code, no pictures taken from elsewhere |
| Other COGITO icons, sounds and models | Philip Drobar or COGITO contributors | MIT, per COGITO's credits |

`vending_machine_sfx.ogg` has no credit of its own. It falls under COGITO's general "all other assets are MIT" line.

## Removed or replaced for licence reasons

- `641848_newlocknew_fireburn.ogg` (FIREBurn_Fireplace by newlocknew): CC BY-NC 4.0, non-commercial. Removed.
  Burning objects are silent until you set `audio_burning` in `Components/Properties/CogitoProperties.tscn`.
- `freepik_flag_us.png`, `freepik_flag_de.png`: Freepik art without a stated licence. Replaced by plain flags drawn for this project.
- `squidge316_sliding-door_*.ogg`: no licence stated in COGITO's credits. Removed with the demo sliding door.
