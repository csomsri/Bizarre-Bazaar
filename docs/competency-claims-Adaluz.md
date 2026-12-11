
# ECS 179: Final Project (Bizarre Bazaar) Competency Claims 
**Student:** Adaluz Henriquez Zetino  
**GitHub User:** ahenrizet001  
**Main Role:** UI and Interaction  
**Sub-Role:** Tutorial and Player Onboarding  

## **1. Design Patterns (Developed)**

**Claim:**
I used reusable structures and patterns when developing the UI and connecting it to the game's existing systems. This helped keep features organized and made it easier to update information without putting everything into one script.

**Technical Approach:**
I used signals to communicate changes between gameplay systems and the UI. For example, the player's money signal updates the HUD when the player's money changes. I also organized larger UI features into separate scenes and scripts, such as the pause menu and tutorial panel. For the tutorial, I used an array of dictionaries to store the page information and a reusable function to display each page.

**Development and Iteration:**
As I added features, I kept related functionality in their own scripts and scenes. I also adjusted signal connections and node references when integrating the UI with existing gameplay systems.

**Testing and Evaluation:**
I tested the UI features in-game to make sure signals updated the correct information and that separate UI components worked properly. When something did not work, I checked the relevant references and connections and tested the changes.

**Your Contribution:**
I implemented and organized the UI scenes and scripts for my role, including the HUD, pause menu, and tutorial panel. I also connected UI elements to existing gameplay systems.

**Supporting Evidence:**
- [Player Money to HUD](https://github.com/csomsri/Bizarre-Bazaar/commit/596ea41dffc44b8b7cebc932c6568b937c02e8cc) 
- [Tutorial Pages](https://github.com/csomsri/Bizarre-Bazaar/commit/b235cd0e1a490bd9f1b065f67d253e1ee9142a97) 
- [Pause Menu](https://github.com/csomsri/Bizarre-Bazaar/commit/5a66e98f118f0f806352f3e69b1ad09820346c60)
- [gameplay_hud.gd](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/UI/gameplay_hud.gd)
- [gameplay_hud.tcsn](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scenes/UI/GameplayHUD.tscn) 


## **2. Code Standards and Review (Developed)**

**Claim:**
I maintained and organized the code for the UI and player input features while working within an existing team project. I focused on keeping related functionality organized and making sure my additions fit into the project's existing structure.

**Technical Approach:**
I separated UI features into their own scenes and scripts instead of putting all their functionality into one script. I used clear node references and signals to connect UI elements to gameplay systems. I also reused existing constants and project resources when possible, such as the HUD's font and color definitions in the store funds display.

**Development and Iteration:**
As I developed new features, I updated scripts and scene references to fit the existing project. I made changes when integrating features caused issues and kept the functionality related to each UI component in its appropriate script.

**Testing and Evaluation:**
I checked my changes in Godot and tested them in-game. When something did not work, I reviewed the relevant scripts, node paths, and signal connections to find the problem before making changes.

**Your Contribution:**
I was responsible for organizing and maintaining the scripts and scenes related to my UI and player input responsibilities. I integrated these features into the team's existing project structure.

**Supporting Evidence:**
- [UI Scripts Folder](https://github.com/csomsri/Bizarre-Bazaar/tree/main/scripts/UI) 
- [UI Scene Folder](https://github.com/csomsri/Bizarre-Bazaar/tree/main/scenes/UI) 

## **3. Game Systems (Mastered)**

**Claim:**
I worked with multiple connected game systems and made sure they communicated the correct information to the player. I had to understand how different systems stored and updated information so I could connect them to the UI and make sure everything worked together during gameplay.

**Technical Approach:**
I connected UI elements to gameplay data using signals and node references. For example, the player's money signal updates the money displayed in the HUD, while the Store Wallet's balance signal updates the store funds display at the register.

I also worked with the inventory and restocking systems to display selected items, quantities, and available stock. This required understanding how the inventory, shelves, and backroom stock were connected.

**Development and Iteration:**
I worked through issues involving different gameplay scripts and their connections to the UI. For example, I had to fix an item ID mismatch that prevented the correct item from being recognized by the restocking system. I also adjusted signal connections and node references to make sure displayed values reflected the actual gameplay data.

**Testing and Evaluation:**
I tested the connections in-game to make sure information updated when the underlying gameplay values changed. I checked that player money updated in the HUD, store funds updated at the register, and inventory information displayed correctly during restocking.

**Your Contribution:**
My main responsibility was UI and player input, but I had to understand and work with existing gameplay systems to implement those features. I connected the player money, store funds, inventory, and restocking information to the player-facing UI.

**Supporting Evidence:**
- [Player Money to HUD](https://github.com/csomsri/Bizarre-Bazaar/commit/596ea41dffc44b8b7cebc932c6568b937c02e8cc)
- [Add Money Function](https://github.com/csomsri/Bizarre-Bazaar/commit/2d44d8f4db3837c69dfe6eaaade2ad8fbbb43a17) 
- [Store Funds Display](https://github.com/csomsri/Bizarre-Bazaar/commit/29bf6ba17af26287c9b0f0b3a00f9795508002be) 
- [Implementing UI with Team Scripts for Restock](https://github.com/csomsri/Bizarre-Bazaar/commit/4cc39f9166274431d9404abf04abbec725ff2a1a) 


## **4. Interaction Design (Mastered)**

**Claim:**
I designed and implemented UI features that help players understand the game, interact with its systems, and receive feedback during gameplay. I considered what information players needed and how to present it clearly without making the screen difficult to read.

**Technical Approach:**
I created and worked on the gameplay HUD to display important information such as player money, health, Boss Trust, and thieves caught. I also worked on the inventory hotbar, interaction prompts, pause menu, and tutorial.

I made design choices to keep the UI readable and easy to use. For example, I displayed item names above the hotbar slots so longer names would not change the size of the slots. I also made the tutorial accessible through the pause menu so players could review the instructions when they needed them.

**Development and Iteration:**
I adjusted the UI throughout development based on how it behaved during gameplay. I worked on hotbar selection and item displays, fixed interaction prompts so they appeared and disappeared at the appropriate times, and adjusted pause menu behavior so the player could use the buttons with a visible cursor.

I also created a four-page tutorial covering the player's role, restocking, watching for thieves, and Boss Trust.

**Testing and Evaluation:**
I tested the UI in-game to make sure information was readable and controls behaved as expected. I checked that the hotbar reflected the selected item, interaction prompts responded to the player's position and view, and the pause menu released and recaptured the mouse correctly.

I also tested the tutorial to make sure its pages advanced correctly and that finishing it closed the tutorial without closing the pause menu.

**Your Contribution:**
I was responsible for the UI and player input portions of the project, as well as the tutorial and player onboarding feature. I implemented these features and connected them to the existing gameplay systems.

**Supporting Evidence:**
- [Tutorial Pages](https://github.com/csomsri/Bizarre-Bazaar/commit/b235cd0e1a490bd9f1b065f67d253e1ee9142a97) 
- [Pause Menu](https://github.com/csomsri/Bizarre-Bazaar/commit/5a66e98f118f0f806352f3e69b1ad09820346c60)
- [gameplay_hud.gd](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/UI/gameplay_hud.gd)
- [Crosshair Hidden in Pause Menu](https://github.com/csomsri/Bizarre-Bazaar/commit/dad738fddb2014ba70f7689b08b3c89d4571c009) 
- [Interaction Prompt Hidden in Pause](https://github.com/csomsri/Bizarre-Bazaar/commit/cb7cb9121b3bb250a0be79409aa902064de85d5c) 
- [Hotbar Scene](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scenes/UI/hot_bar.tscn)

## **5. Engine Usage (Mastered)**

**Claim:**
I used Godot's scene system, nodes, signals, and input features to build the UI features for the game. I worked with the existing project structure and used different engine features to make these systems function during gameplay.

**Technical Approach:**
I used nodes such as CanvasLayer, Control, Label, Button, and container nodes to build the UI. I created separate scenes for the pause menu and tutorial panel and connected UI elements to gameplay scripts using signals and node references.

I also used Godot's process modes to allow the pause menu to receive input while the game was paused. I handled mouse visibility and capture so the player could interact with the pause menu and return to gameplay afterward.

**Development and Iteration:**
I built the UI features within the existing scene hierarchy and adjusted scene references and scripts as I integrated them. I worked through issues involving node paths, UI visibility, input behavior, and how UI elements interacted with the paused game.

For example, I had to adjust the pause menu's behavior so the cursor became visible when the game was paused and was captured again when resuming.

**Testing and Evaluation:**
I ran the project in Godot and tested the features in-game. When something did not behave as expected, I checked the scene tree, node references, signals, and input settings, made changes, and tested again.

I also tested the tutorial panel and pause menu together to make sure they worked correctly within the existing scene hierarchy.

**Your Contribution:**
I implemented the UI scenes, scripts, and input behavior for my assigned role and integrated them into the team's Godot project.

**Supporting Evidence:**
- [Player Money to HUD](https://github.com/csomsri/Bizarre-Bazaar/commit/596ea41dffc44b8b7cebc932c6568b937c02e8cc) 
- [Tutorial Pages](https://github.com/csomsri/Bizarre-Bazaar/commit/b235cd0e1a490bd9f1b065f67d253e1ee9142a97) 
- [Pause Menu](https://github.com/csomsri/Bizarre-Bazaar/commit/5a66e98f118f0f806352f3e69b1ad09820346c60)
- [gameplay_hud.gd](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/UI/gameplay_hud.gd)
- [gameplay_hud.tcsn](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scenes/UI/GameplayHUD.tscn) 
- [Interaction Prompt Hidden in Pause](https://github.com/csomsri/Bizarre-Bazaar/commit/cb7cb9121b3bb250a0be79409aa902064de85d5c) 

- [Pause Menu Tutorial](https://youtu.be/JEQR4ALlwVU?si=UyfnrjMD7wDs7-2y) 


