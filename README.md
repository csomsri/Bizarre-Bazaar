# Bizarre Bazaar

## Summary

Bizarre Bazaar is a first-person game set in the fictional city of San Davistan. Players work as supermarket employees, responsible for helping customers, catching shoplifters, and maintaining a good relationship with their boss. Players must manage their time and resources to keep the store profitable and avoid getting fired.

## Project Resources

- [Web-playable version](https://fatedsilky.itch.io/bizzare-bazzar)
- [Official Gameplay Trailer](https://youtu.be/oEpEHQ2hs8g)
- [Press Kit](PressKit/readme.md)
- [Project Proposal](https://docs.google.com/document/d/1ZGOA7WqOnM00kLB2W8CK70zk6eW1_mD6IOL7pF2ZcvU/edit?usp=sharing)

## Gameplay Explanation

The player's objective is to complete their shifts while keeping
the supermarket operational and maintaining their boss's trust.


### Controls

| Key / Input | Action |
|---|---|
| W / Up Arrow | Move forward |
| S / Down Arrow | Move backward |
| A / Left Arrow | Move left |
| D / Right Arrow | Move right |
| Mouse Movement | Look around |
| Shift | Sprint |
| E | Interact with objects and customers |
| F | Confront customers |
| G | Drop held item |
| I | Toggle inventory |
| T | Toggle restocking tasks |
| Left Mouse Button | Shoot |
| R | Reload weapon |
| Mouse Wheel | Cycle inventory and weapon slots |
| 1–5 | Select inventory slot |
| 6 | Select weapon |
| Space | Skip cutscene |
| Esc | Release mouse cursor |


### Gameplay Features

- **Customer Management:** Assist customers and process their purchases.
- **Restocking:** Refill empty shelves and maintain product inventory.
- **Shoplifting Detection:** Observe suspicious customers and identify thieves.
- **Confrontations:** Deal with shoplifters and dangerous customers.
- **Store Management:** Maintain store profitability.
- **Boss Trust:** Keep your boss satisfied with your performance.
- **Power Outages:** Restore electricity using the circuit breaker.
- **Stamina Management:** Manage your stamina when sprinting.
- **Day Progression:** Complete daily shifts and survive increasingly difficult encounters.

### Gameplay Strategy

Players should balance serving customers, restocking shelves,
and monitoring suspicious activity. During power outages,
prioritize restoring electricity and avoid remaining in dangerous
areas for extended periods.

### Who Comes Into the Store?

- **Customers** want to find the items on their shopping list, pay at the register, and head out. You scan their items and keep the line moving.
- **Shoplifters** want to get out without paying. If you confront one, they might go back to the register or get aggressive.
- **Robbers** can turn checkout into a deadly situation. A sale may cost you, your life.
- **Cops** patrol the store and respond to trouble. They can step in when they see a criminal fighting or warn you to put your weapon away. Watch out for yourself as well.

### How a Customer Visit Works

![Flowchart showing how NPCs enter, shop, check out, and leave](/evidence/NPC_Behavior_Diagram_Simple.png)

### How the Shift Ends

Make it through all five night shifts to win. Each night, you have to keep the store running while dealing with customers, shoplifters, and the occasional robbery. If your health reaches zero or you lose all of your boss's trust, your shift can end early.

Whatever happens to you, the store is always hiring.
![Flowchart showing how shifts progress and what triggers each ending](/evidence/Cutscene.png)

## Running the Project

1. Download or clone the project repository.
2. Open Godot Engine.
3. Import the project by selecting project.godot.
4. Open the project in the Godot editor.
5. Press F5 to run the game.

## External Code, Ideas, and Structure

### Diner Godot

- Author: Perseus24
- Source: https://github.com/Perseus24/diner-godot
- Code License: MIT
- Usage: Cash register model and adapted checkout code,
  modified to integrate with Bizarre Bazaar's customer
  and checkout systems.

### Stamina Mechanic

- Source: https://forum.godotengine.org/t/help-with-stamina-mechanic/140082
- Usage: Reference for implementing and modifying the
  player's sprinting, stamina depletion, and recovery mechanics.

## Team Member Contributions
### Narrative and Cutscenes (Sasa Antunovic)
- [Project document](docs/project_doc_sasa.md)
- [Competency claims](docs/competency-claims-sasa.md)
- [Credits](docs/credits_sasa.md)

### Game Logic and Playtesting (Gerardo Barriga)
- [Project document](docs/project_doc-Gerardo.md)
- [Competency claims](docs/competency-claims-Gerardo.md)


### NPC and Animation (Chotrawit Benko)

- [Project document](docs/project_doc_chotrawit_benko.md)
- [Competency claims](docs/competency-claims-chotrawit-benko.md)


### Game Logic and Game Feel (Hugo Alvarado)

- [Project document](docs/project_doc_hugo_alvarado.md)
- [Competency Claims](docs/Hugo_Competency_Claims.md)


### UI/Interactions and Tutorial (Adaluz Henriquez Zetino)

- [Project document](docs/project_doc_adaluz_henriquez_zentino.md)
- [Competency Claims](docs/competency-claims-Adaluz.md)


### Level Design and Audio (Samarjeet Singh Ahuja)

- [Project document](docs/project-doc-samarjeet.md)
- [Competency claims](docs/competency_claims_samarjeet.md)

## Asset Credits

### Environment and Buildings

- [Modular Roads](https://atomicrealm.itch.io/modular-roads) by Atomic Realm
- [Low Poly Skies Free](https://heyheythere.itch.io/low-poly-skies-free) by heyheythere — [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- [Parking Lot](https://www.cgtrader.com/free-3d-models/exterior/street-exterior/parking-lot-c5dd343d-993a-4877-89d6-a3938b601828) by kamranasad7
- [KayKit: City Builder Bits](https://kaylousberg.itch.io/city-builder-bits) by Kay Lousberg

### Furniture and Props

- [KayKit: Furniture Bits](https://kaylousberg.itch.io/furniture-bits) by Kay Lousberg
- [KayKit: Holiday Bits](https://kaylousberg.itch.io/holiday-bits) by Kay Lousberg
- [Cozy Campsite & Crafting Kit](https://wu9777.itch.io/cozy-campsite-crafting-kit-28-glb-fbx-assets-blender-source) by Wu9777
- [Low Poly Camping & Survival Pack](https://ggiedrius.itch.io/lowpoly-camping-survival-pack) by GGiedrius
- [Wallet](https://sketchfab.com/3d-models/wallet-ccfcc4ae6efa44a2ba34c4c479be7daf) by apleesee — CC BY
- [Circuit Breaker Box](https://sketchfab.com/3d-models/circuit-breaker-box-1561d33821564c929773d0c4dd5fb6d2) by jorddblend — CC BY
- [Cash Register](https://github.com/Perseus24/diner-godot) — sourced from Diner Godot by Perseus24

### Characters and Animations

- [Ultimate Modular Men Pack](https://quaternius.com/packs/ultimatemodularcharacters.html) by Quaternius

### Weapons

- [LowPoly Weapons Assets Pack](https://rich46.itch.io/lowpoly-weapon-pack) by Rich46

### Vehicles

- [PSX Style Cars](https://ggbot.itch.io/psx-style-cars) by GGBotNet

### Music and Sound Effects

- [Suspense Tension Trailer 2](https://pixabay.com/music/suspense-suspense-tension-trailer-2-345353/) by DELOSound — Official gameplay trailer music
- **After Hours – E Piano** by GiggsJr (via Looperman) — Store ambience music
- **STORE DOORBELL SOUND EFFECT (HD)** by All-round Sounds — Sliding door sound
- [Empty Gun Shot](https://pixabay.com/sound-effects/search/empty%20gun%20shot/) — Out-of-ammo sound effect
- [USAS-12 Sound Effect](https://pixabay.com/sound-effects/search/sovetsky_rastov72-usas-12-sound-effect-353937/) by Sovetsky_Rastov72 — Shotgun sound effect
- [M1 Garand Rifle](https://pixabay.com/sound-effects/search/freesound_community-m1-garand-rifle-80192/) by freesound_community — Assault rifle sound effect
- [Pistol Shot](https://pixabay.com/sound-effects/search/pistol%20shot/) — Pistol sound effect
- **Power Outage Sequence Audio** — Five Nights at Freddy's by Scott Cawthon, featuring the Toreador March by Georges Bizet

### Trailer 
**Hugo Alvarado**

###  Flow charts
**Chotrawit Benko**

Pixabay assets are subject to the [Pixabay Content License](https://pixabay.com/service/license-summary/).
