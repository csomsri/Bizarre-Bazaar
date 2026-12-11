# Competency Claims (Sasa Antunovic)

## Competency Claim 1
- **Competency:** Design Patterns
- **Level:** Mastery
- **Evidence:** [cs_cmd.gd](../scripts/cutscene/cs_cmd.gd), [cs_runner.gd](../scripts/cutscene/cs_runner.gd), [cs_ctx.gd](../scripts/cutscene/cs_ctx.gd), [cs_mgr.gd](../scripts/cutscene/cs_mgr.gd), [commands/](../scripts/cutscene/commands/), [shift_mgr.gd](../scripts/shift_mgr.gd), [Win VIDEO](../evidence/win_cutscene.mp4), [Arrested VIDEO](../evidence/arrested_cutscene.mp4), [skip VIDEO](../evidence/skip_cutscene.mp4)
- **Explanation:**
  - We needed 7 cutscenes (title, intro, shift change, and four endings), and a lot of them do the same things: move the camera, fade, use the clock, ring the phone, show dialogue. They also need resources from the game at runtime, like the night's stats or what time you died, and they had to be skippable. If I wrote each cutscene as its own script, I'd be copying the same camera and fade code everywhere.
  - In HW1, commands returned ‘active’ or ‘done’ states which were checked each frame. For cutscenes I made an execute function that the runner just awaits, so a command can wait on whatever it needs, like a tween, a timer, or a signal like the clock's press_finished. I also added ‘skip’ function (triggered on pressing ‘SPACE’). Skipping can't just stop the cutscene, because then the player could end up hidden, locked, or facing the wrong way. So every command knows how to jump to its end state, and when you skip, the runner calls ‘skip’ on everything that's left. In the [skip VIDEO](../evidence/skip_cutscene.mp4), I skip the intro halfway through, and the game still ends up in the right state as the player is visible, facing the store, with control and the HUD back. A cutscene ends up being just a list, e.g. the shift change is 23 commands. When I added the arrested ending at the very end, I didn't need any new commands. It was a new list, two props, a camera shot, and one small script for the police lights ([Arrested VIDEO](../evidence/arrested_cutscene.mp4)).
  - Commands never search the scene tree themselves; rather CutsceneManager builds one CutsceneContext with the camera, shots, props, paths, UI and stats, and commands only use that. This paid off when a teammate resized the whole store and all my shots ended up in the wrong spots which i fixed by just moving the markers, and no command code changed. It also made commands easy to reuse. I wrote TurnCameraCommand for the win ending, and later reused it to fix the intro and shift change, where players were left facing the time clock.
  - The cutscenes are triggered by ShiftMgr signals such as shift_ended plays the shift change, game_ended the win, and game_lost(reason) the matching losing ending. Gameplay code just calls something like ShiftMgr.lose_game("arrested") and never touches cutscene code, which made it easy to hand off hooking up the triggers to a teammate. time_changed has a few separate listeners (the wall clock, the day/night cycle, the HUD), so in the time-lapse I only move the time and everything updates. I connected bound methods instead of lambdas, so the connections get cleaned up when the scene reloads after an ending.
  - ShiftMgr and GameSettings are autoloaded, since there's one night clock and one settings file that lots of systems need. Autoloaded resources persist on reloading scene, so i added ShiftMgr.reset() so a new game doesn't start with the old game's state.
- **Bugs discovered:**
  - Space is both jump and skip, and the runner's skip flag never got reset. So jumping during gameplay made the next cutscene skip itself. I fixed it by resetting the flag at the start of each cutscene and only accepting skips while one is running.
  - MusicCommand skip function was hardcoded to the title music. Once I reused it for the win song and the police siren, skipping those endings would've started the title song. Fixed it to use the command's own sound name.
  - A teammate changed the sliding door to check for NPCs every frame and close itself, so my OpenDoorCommand got undone one frame later. Instead of fighting the door every frame, I added a held_open flag to the door. The cutscene sets it, and the door skips its check while it's on.
- **Alternative I considered:**
  - Like in HW1, Godot's AnimationPlayer can do cutscenes as tracks on a timeline. That's nicer for exact timing and previewing in the editor. But our cutscenes depend on stuff that changes at runtime (stats, time of death, which ending), wait on things with no fixed length (clock presses, dialogue), and need a clean skip. Command lists handle all of that, and the commands get reused across cutscenes, where AnimationPlayer tracks are tied to one scene.
- **Testing:**
  - I added debug keys to trigger every ending and the end of a shift directly (J win, L died, O fired, U arrested, K end shift), and tested each one playing all the way through and skipped halfway. I also tried the weird cases:
    - two endings triggering at once, fixed via a guard that makes only the first one play
    - an unknown ending reason logs an error instead of crashing
    - a missing prop or sound logs which command failed, and the cutscene keeps going
    - fog volumes that a teammate removed, so i added null check (would have added them back, but not enough time)
- **Limitations:**
  - Commands run one at a time, so anything that has to happen at the same time needs to be a non-blocking command, like PlaySoundCommand.
  - The cutscenes are written in code, so someone who doesn't code can't really edit them.
  - Error handling isn't fully consistent, evident in MoveCameraCommand crashing on a missing shot, while the others just log an error and keep going.
  - An unknown ending reason logs an error but leaves the HUD hidden.

## Competency Claim 2
- **Competency:** Code Standards and Review
- **Level:** Developed
- **Evidence:** [commands/](../scripts/cutscene/commands/), [cs_mgr.gd](../scripts/cutscene/cs_mgr.gd), [cutscene_settings.json](../json/cutscene_settings.json), [music_cmd.gd](../scripts/cutscene/commands/music_cmd.gd), PRs #1–#5, [Intro VIDEO](../evidence/intro_cutscene.mp4)
- **Explanation:**
  - To keep code and files readable all 26 commands look the same, so anyone on the team can open one and get it. Each one has its own file (all ending in _cmd.gd), a class name ending in Command, typed params with defaults, and the same execute and skip functions. When something breaks, the error says which command it was, like ‘[SetVisibleCommand] prop not found: Phone’. Each cutscene in CutsceneManager script, is just one list, so you can read it top to bottom like a script, and all the timing numbers live in one JSON file instead of being scattered around the code.
- **Feedback I received:**
  - During the game festival people kept trying to press the clock-in machine after the intro and the shift change, because both cutscenes left them staring at it. So I made the camera turn toward the store before giving control back ([Intro VIDEO](../evidence/intro_cutscene.mp4)).
  - my teammates said players wouldn't know they can skip cutscenes, and suggested a "Press SPACE to skip" hint. I didn't get to it, but I would've added it, since otherwise there's no way for players to know skip is even there.
- **Checking my own code:**
  - Before submitting, I went through my code like I was reviewing someone else's and caught that skip function for MusicCommand always used the title music. That broke once I reused it for the win song and the siren, so I fixed it to use its own sound.
- During development, everything I built through feature branches and 5 PRs. I merged main into my branch first, so I fixed conflicts on my side and main never broke.
- **Limitations:**
  - we never made a team style guide, so the code is consistent mostly within my own stuff. There's also some cleanup I didn't get to, like old TODOs and StubCommand, which is really just a wait and should be renamed.

## Competency Claim 3
- **Competency:** Versioning and Team Development
- **Level:** Developed
- **Evidence:** PRs [#1](https://github.com/csomsri/Bizarre-Bazaar/pull/1), [#2](https://github.com/csomsri/Bizarre-Bazaar/pull/2), [#3](https://github.com/csomsri/Bizarre-Bazaar/pull/3), [#4](https://github.com/csomsri/Bizarre-Bazaar/pull/4), [#5](https://github.com/csomsri/Bizarre-Bazaar/pull/5), [.gitignore](../.gitignore)
- **Explanation:**
  - During development I never worked on main branch directly. Every feature got its own branch and went in through a PR. I always merged main into my branch first and fixed conflicts there, so main never broke for anyone.
  - Before building a cutscene, I'd post a rough mockup in Discord so the team could see what I was planning. After building it, I'd send a video of it and ask for feedback. One piece of feedback was to make the boss a phone, like in Five Nights at Freddy's. Before that the boss was just a placeholder, so I added the phone, and it ended up shaping the boss's whole character in the story.
  - Most of the conflicts between my branch and main were in files everyone touches. In project.godot a teammate and I added input actions at the same time, so I kept both. In the main scene, my cop and police car and a teammate's floating eyes landed in the same spot, so I kept both, since dropping either would've broken the scene.
  - I did a push where I accidentally committed a 143 MB video and GitHub rejected it. I made a backup branch, undid the commit and added all .avi ending files to .gitignore and recommitted without losing anything.
  - Towards the end of the project teammates' changes caused few bugs in the cutscenes such as the store resize moving my shots, the door started closing itself every frame, and the light manager used the same debug key as my arrested ending. Instead of undoing their stuff, I worked around it and told them what I changed.
- **Limitations:** we had no rule like "the main scene has to run before you merge", so teammates' changes sometimes broke my cutscenes and I only found out later. I think it would have been better practice to establish how we merged our changes, nonetheless this was a valuable experience on issues you run in without a established CI/CD workflow.
