## Narrative and Cutscenes (Sasa Antunovic)

### Overview

Bizarre Bazaar follows one employee's late-night shifts at a market in San Davistan. The story is told almost entirely through cutscenes that come at the start or the end of gameplay. You show up 30 minutes late on your first night, and the boss, speaking through the phone (inspired by 5 Nights at Freddy's), already doesn't trust you. Each night ends with you clocking out and a receipt summarizing the night. The game ends in one of four ways: you win if you survive four nights, you die, you get fired, or you get arrested. Every ending, good or bad, finishes with the title "We are always hiring", which is the running joke of the game: you are replaceable, and the absurdity of the store continues with or without you. I chose dark comedy over horror because the gameplay is about a bizarre store, and the endings should feel like a punchline.

### Cutscene System Architecture

I built the cutscenes with the Command pattern (similar to HW1), where each cutscene is an ordered list of small reusable commands, and a runner plays them one after another.

- **CutsceneCommand:** the base class with two commands, execute(ctx) for standard execution and timing of a command, and skip(ctx), which skips to the command's end state
- **CutsceneRunner:** awaits each command's execute, unless the skip input is pressed, in which case the cutscene ends immediately with its end state, while gameplay continues as normal.
- **CutsceneContext:** a single object holding all resources a command might need, including the camera and named camera shots, props, paths, the cutscene UI layer, the clock, the day/night cycle, the light manager, and the night's stats. Commands never look up nodes in the scene tree themselves.
- **CutsceneManager:** main class which builds the context, holds the command list for each cutscene, and connects to the ShiftMgr signals (shift_ended, game_ended…) to decide which cutscene to play. It also toggles visibility of the gameplay UI accordingly.
- **cutscene_settings.json:** a single place to tune timing values (bar slide, fade, title hold…) live in JSON and are loaded through the GameSettings

### Cutscenes

#### Title Screen
The game opens on a black title screen with the Bizarre Bazaar logo and store items floating and spinning around it. The tagline flickers like it's losing connection, and the title song (made with Suno) fades in. When you press Play, the title fades out, and the game begins.

[Title Screen Cutscene](../evidence/title_cutscene.mp4)

#### Intro
The camera glides up to the store's front doors, matching the player's perspective. The doors open while the phone rings inside. It then walks toward the phone (the boss), who is annoyed that you're late for your first shift. The player clocks in, the camera turns away from the clock toward the store, and the gameplay begins. The intro sets up the boss's angry persona and introduces ‘Boss trust’ as a core game mechanic.

[Intro Cutscene](../evidence/intro_cutscene.mp4)

#### Shift change
The player clocks out, and the clock prints a receipt with the night's stats (boss trust, balance…). The screen fades to a time-lapse of the day passing from the store's perspective, using the day/night cycle and a blended sky shader I wrote. After the title screen, the game restarts with the player clocking back in.

[Shift Change Cutscene](../evidence/shift_change_cutscene.mp4)

#### Win ending
On the final morning, the player clocks out as the clock blinks ‘YOU WON’ at 6:30 AM, and the win song starts. The receipt starts printing, which then glitches into the game's credits. As you walk out, you see the new employee, 30 minutes late to their first shift, with the boss's phone ringing during the screen blackout.

[Win Cutscene](../evidence/win_cutscene.mp4)

#### Died ending
The camera drops and mimics what a person falling to the ground would see, accompanied by a thud and blood splatter on the screen. A heartbeat plays with a red radial gradient on the screen, along with your death time and a receipt joke.

[Dead Cutscene](../evidence/dead_cutscene.mp4)

#### Fired ending
The camera cuts to a phone ringing. When you pick up, the boss fires you, reaffirming his assumption that you were never going to be a good employee. The lights go out one by one, and the screen title says ‘Fired’, accompanied by the time you were fired and another receipt joke.

[Fired Cutscene](../evidence/fired_cutscene.mp4)

#### Arrested
The screen fades to a cop standing at the store entrance with the police car parked right outside, while red and blue lights flash across the screen and a muffled siren plays from outside. The cop orders you to put your hands up and reads you your rights. Unlike the other endings, the ‘Arrested’ title appears over the scene with the lights still flashing, along with the time you were arrested and another receipt joke, before fading to black.

[Arrested Cutscene](../evidence/arrested_cutscene.mp4)

All endings finish on a black card that says "We are always hiring", then the game reloads to the title screen with a fresh state.

### Systems Supporting the Cutscenes

**Shift Manager (shift_mgr.gd)**
Runs the night clock and emits time_changed, which the wall clock, the day/night cycle and the HUD listen to. It also emits the other game signals (shift_ended, game_ended, game_lost(reason)) that trigger the cutscenes, so gameplay code never calls cutscene code directly.

**Game Settings (game_settings.gd)**
Loads all timing values from one JSON file at startup and makes them available to every script through a getter function.

**Day/Night Cycle (day_night_cycle.gd, sky_blend.gdshader)**
Moves the sun and changes its brightness and color with the in-game time. A small sky shader blends between two sky textures, so the time-lapse fades smoothly instead of swapping skies (initial implementation).

**Wall Clock and Receipt (clock.gd)**
Shows the time, executes animation of the IN/OUT button presses, and prints the end-of-shift receipt. At the end of the win, the receipt glitches into the credits.

**Dialogue Box (dialogue_box.gd)**
Types out each line with a typing sound and waits for the player to press E before moving on.

**Phone (phone.gd)**
Rings and shakes the phone handset in a loop until it's picked up, with a clank sound on answering

**Title Screen (title_items.gd, tagline_flicker.gd)**
Store items spin and bob out of sync around the logo, and the tagline flickers at random like a failing neon sign.

**Blood Effect (blood.gd)**
Draws the blood drops in code, so they look different on every death.

**Police Lights (police_lights.gd)**
Alternates the screen tint between red and blue while it's faded in, like a police car's lights.

### Commands

| Command | What it does |
| --- | --- |
| `LockPlayerCommand` | Turns player input on or off. |
| `SetPlayerVisibleCommand` | Hides or shows the player model and gun. |
| `MovePlayerCommand` | Teleports the player to a marker. |
| `MoveCameraCommand` | Cuts to a camera shot, or back to the player. |
| `TurnCameraCommand` | Rotates the camera by a set number of degrees. |
| `FollowPathCommand` | Moves the camera along a path, with an optional walking bob. |
| `CameraFallCommand` | Drops and tilts the camera to the floor (died ending). |
| `CinemaBarsCommand` | Slides the black bars in or out. |
| `FadeCommand` | Fades the screen to or from black. |
| `FadeUICommand` | Fades a UI element in or out. |
| `SetUITextCommand` | Changes a UI label's text, e.g. the time of death. |
| `TitleCommand` | Shows a title card like "NIGHT 2". |
| `DialogueCommand` | Shows a line of dialogue and waits for the player. |
| `ClockPressCommand` | Presses IN or OUT on the time clock. |
| `ClockBlinkCommand` | Makes the clock display blink between texts. |
| `PrintReceiptCommand` | Prints the end-of-night receipt, or the credits glitch in the win. |
| `TimeLapseCommand` | Fast-forwards the day/night cycle. |
| `SetTimeCommand` | Sets the time of day instantly. |
| `FadeFogCommand` | Fades the fog in or out. |
| `OpenDoorCommand` | Opens or closes the front doors. |
| `PhoneCommand` | Starts or stops the phone ringing. |
| `SetVisibleCommand` | Shows or hides a prop, e.g. the new employee. |
| `LightsOutCommand` | Turns the store lights off one by one (fired ending). |
| `MusicCommand` | Plays, stops or muffles music and long sounds (title song, win song, police siren)|
| `PlaySoundCommand` | Plays a sound effect without pausing the cutscene. |
| `StubCommand` | Waits for a set time between beats. |
