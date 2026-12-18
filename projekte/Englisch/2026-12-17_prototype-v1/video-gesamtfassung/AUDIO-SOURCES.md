# Prototype V‑1 · Music and sound sources

Companion to the film's on-screen credits. This inventory documents the sources used in the overnight full-film edit. **“Not recorded” means no license terms or individually named creator were documented in the production material consulted.** It does not establish a right to reuse or redistribute any asset. The group’s existing permission to use their voices for this film is separate from rights in music or effects.

## Original score

All three tracks were composed and synthesized for *Prototype V‑1* with AI assistance, without external samples, music libraries or paid sound generation. Production notes document intended use for this film and its edits and screenings; no separate public or stock license is stated. The editable note and synthesis source is `render_score.py` in the overnight score package.

| Track | Asset | Scene |
| --- | --- | --- |
| The Space Between Words | `03-space-between-words.flac` | 3, De Lacey and the reading montage |
| Last Step | `03-last-step.flac` | 3, a brief low motif after V‑1 stands up |
| Cold Return | `04-cold-return.flac` | 4, low laboratory drone; stops before the ending |

## In-house sound and retained audio

| Scene | Title / description | Source and credit | License record |
| --- | --- | --- | --- |
| 1 | Laboratory ambience, `labor.wav` | Existing production audio, `video-szene1-revision/public/geraeusche/labor.wav`. Individual creator not recorded. | Not recorded |
| 1 | Boot/UI and keyboard, switch latch, key contacts, bench/chair movement, sleeve, palm contact, stumble, footsteps and door | Existing in-film audio retained/adjusted by the production; `video-szene1-revision/tools/mix_scene1_revision.py` shows the named cues and reuses a short original keyboard slice. Separate source files/individual credit not recorded. | Not recorded |
| 1 | V‑1's breaths and the Assistant's “oof” (`S1-X1`, `S1-X2`) | Existing character takes retained/edited by the production; noted separately here because they are character performances, not stock effects. | Separate terms not recorded |
| 2 | Exterior/air bed, door and footsteps, cloth movement, phone contacts, shove and body fall | Original local Foley synthesized inside the production mixer (`video-szene2/tools/mix_scene2.py`); no individual contributor or external sample title is recorded there. | No separate license recorded |
| 2 → 3 | Park pre-lap, lit air/leaves and two distant birdlike phrases (`Park-vor-dem-Schnitt.wav`) | Original production synth cue; created with `park_pre_lap.py`. No sampled wildlife or stock sounds. | No separate license recorded |
| 3 | The Park: Objects and Grass (`S3-Objekte-und-Gras.flac`): paper bag, shoulder cloth, soft grass impact, phone on grass | Original production Foley, one stereo stem synthesized by `make_park_foley.py`. No external samples. The original delivery had only the cast dialogue. | No separate license recorded |
| 4 | Victor's ragged breath, alignment revision | Edit of existing `ragged_breath_gasp.mp3`. The retained `s4-36-breath-delta.flac` is a mix correction, not a separately generated effect. | Same undocumented terms as the source |

## Scene 4: generated effects

Source for all 24 files below: project-generated with **ElevenLabs Sound Effects**; files are under `video-szene4/public/audio/sfx/` on the `prototype-v1/szene-4-v2` branch. [Asset manifest](https://github.com/misinierijon4-debug/Schularbeit/blob/prototype-v1/szene-4-v2/projekte/Englisch/2026-12-17_prototype-v1/video-szene4/public/audio/sfx/sfx-manifest.json) (blob `76f72bceba31bf7970758f3e662a0a30048f133e`), [generator](https://github.com/misinierijon4-debug/Schularbeit/blob/prototype-v1/szene-4-v2/projekte/Englisch/2026-12-17_prototype-v1/video-szene4/tools/generate_sfx_elevenlabs.py) and [actual mixer](https://github.com/misinierijon4-debug/Schularbeit/blob/prototype-v1/szene-4-v2/projekte/Englisch/2026-12-17_prototype-v1/video-szene4/tools/mix_s4.py) agree. **Individual creator credit, service plan and usage-license terms: not recorded** in the project manifest. The in-film wording “licensed” does not establish what license applies; for a rights statement attach the actual record or use the factual description “generated with ElevenLabs Sound Effects.”

| Title (descriptive) | Source file |
| --- | --- |
| Laboratory room tone | `lab_room_tone.mp3` |
| Terminal key clicks | `terminal_keyclicks.mp3` |
| Book slams onto desk | `book_slam_desk.mp3` |
| Contract paper rustle | `paper_rustle_turn.mp3` |
| Slow footfalls on the laboratory floor | `footsteps_lab_slow.mp3` |
| Phone grabbed from a hand | `phone_grab.mp3` |
| Phone placed on desk | `phone_place_desk.mp3` |
| V‑2 boot hum | `v2_boot_hum.mp3` |
| V‑2 LED heartbeat | `v2_led_pulse.mp3` |
| Cable grip and rubber rustle | `cable_touch_rustle.mp3` |
| Cable pulled and spark | `cable_rip_spark.mp3` |
| V‑2 loses power | `v2_power_drop.mp3` |
| Shove into the chair and creak | `chair_shove_creak.mp3` |
| Jacket removed | `jacket_strip_cloth.mp3` |
| Lapels brushed | `lapel_brush.mp3` |
| Ragged breath and gasp | `ragged_breath_gasp.mp3` |
| Laptop lifted | `laptop_lift.mp3` |
| Enter key confirmation | `enter_key_confirm.mp3` |
| Power outage and electrical decay | `power_outage_blackout.mp3` |
| Distant city sirens | `distant_city_sirens.mp3` |
| Two runners' footfalls | `footsteps_run_escape.mp3` |
| Laboratory door sliding open | `lab_door_open.mp3` |
| Laboratory door slamming shut | `lab_door_slam.mp3` |
| Laptop lid closing | `laptop_lid_close.mp3` |
