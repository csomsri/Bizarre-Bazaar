# Competency Claims (Gerardo Barriga)

## Competency Claim: Engine Usage Developed

### Claim
I used Godot's physics ray queries for shooting, Area3D zones for proximity, signals for communication, MultiMeshInstance3D for stock visuals, Label3D for in-world text, and Control nodes plus FileAccess and JSON for a data-driven shop. When implementations changed (per-gun ammo prices, stock-scaled visuals, a weapon slot), I modified these pieces and diagnosed the engine-level problems before sending it out with the rest of the team.

### Technical Approach
- **Shooting:** [Gun](scripts/Weapons%20Script/weapon.gd)._cast_ray builds a PhysicsRayQueryParameters3D from the camera, excludes the player/gun's body, and applies random spread (if the weapon is a shotgun). Hitscan gives instant feedback and avoids simulating projectiles.
- **Stock visuals:** Each product stack sets MultiMesh.visible_instance_count to ceili(quantity * max_models / shelf_capacity), so a shelf holding 30 items will show the 84 models actually placed on it to look full. 
- **World text:** Each shelf creates a billboarded Label3D and shows it only inside menu_range, using a squared-distance check. 
- **Shop:** The menu is built in code (CanvasLayer, CenterContainer, PanelContainer, Button) from two JSON files read with FileAccess and JSON.parse_string. Bought weapons are instantiated with PackedScene.instantiate() in front of the player.
- **Camera monitor:** Camera3D.make_current() switches views, and each camera's yaw is clamped around its starting angle. 
- **Alternatives considered:** Rigid-body bullets (more physics cost, tunneling) and one Node3D per stacked item (more nodes) were rejected mainly due to computational and memory cost.

### Development and Iteration
- Passing an untyped [get_rid()] literal to shoot(exclude: Array[RID]) failed with a typed-array error. I fixed it by building a typed Array[RID] first.
- Exported arrays saved in a scene override the script defaults, and a rifle ID of m16 in my ammo list did not match the JSON ID m14, so its ammo was missing from the shop. I fixed the ID in the script and the Inspector.
- Stack visuals first showed every model until the shelf was empty, which meant our max stock of 30 made each shelf look almost empty since each one had somewhere between 70–112 models on them. I changed them to scale with the stock ratio.

### Testing and Evaluation
- I played through buying each item, firing, reloading, and restocking, watching the Output panel for errors and adding print statements in functions when things weren't going as expected.
- **Known limits:** The MultiMesh must contain at least max_amount instances, otherwise a stack looks full before the shelf is. In order for a new weapon to be added, it needs all fields in the JSON; otherwise, the game will eventually crash when using it.

### Your Contribution
- Claude wrote the first draft of MultiMesh scaling and shop UI code. I put them in their respective scripts, examined what they did, and fixed any errors and edge cases that came up during playtesting.
- **Engine functionality used:** Physics ray queries, Area3D, signals, MultiMesh, Label3D, Control nodes, FileAccess, JSON, PackedScene.
- **Teammates' code I built on:** player.gd, gameplay_hud.gd, store_manager.gd, product.gd, shelf.gd, and inventory.gd are all files my team made that I modified to connect the systems and interactions mentioned above.

### Supporting Evidence
- [Gun raycast and reload code](scripts/Weapons%20Script/weapon.gd)
- [Product stock scaling](scripts/item_pickup/product.gd)
- [Shop menu built from JSON](black_market.gd)

---

## Competency Claim: Design Patterns Developed

### Claim
I used Godot signals to keep game systems separate, inheritance with overridable variables for weapons and NPC types, and data-driven factories that build shop items and weapons from JSON.

### Technical Approach
- **Observer:** Shelf.stock_changed is observed by product visuals, prompts, and the HUD restock list. StoreManager.boss_trust_change is observed by the HUD trust bar. [Gun](scripts/Weapons%20Script/weapon.gd) signals (fired, reload_started, current_ammo) drive sound, muzzle flash, and ammo display. The shop emits purchase_made. Emitters know nothing about their listeners.
- **Inheritance with hooks:** Weapon.gd owns most functionality like shooting, reloading, and pickup; each weapon subclass only sets its stats. Customer subclasses override confrontation() and use report_death() and report_exit(), so thieves and criminals change trust outcomes without editing the base class.
- **Data-driven factory:** _add_ammo_items creates one ammo entry per gun from the weapons JSON and a price list. _spawn_weapon builds a gun from its scene.
- **Alternatives rejected:** Having shelves call the HUD directly (tight coupling), and having each gun implement its own functionality in every weapon script (duplication).

### Development and Iteration
- Pickup and drop logic started in each weapon script. I moved it into the [Gun](scripts/Weapons%20Script/weapon.gd) base class as more functions were introduced since each weapon needed the same functionality. In the end, rifle, shotgun, and pistol only set stats.
- Shelf and product both owned interaction menus, and shelf was originally in charge of restocking items. I moved input/restocking to the product and left the shelf as a display only.
- Boss trust started as a value in the HUD. I moved it into StoreManager with a signal so game rules do not live in UI code.
- The camera system originally came with 4 cameras the player would have and was later changed to only store which cameras the player was allowed to use after cameras needed to be bought from the market before being used.

### Testing and Evaluation
- Added the HUD trust display without changing the Customer code.
- Restocking was originally very pixel-placement dependent since the product entity covered most of the shelf's bounding box and the shelf held the restocking function, so it was moved inside product.
- Each weapon uses hardcoded variables that match the JSON rather than reading directly from the JSON since it is simpler. If any stats change, no crashes occur, though the two files would not agree on the value.
- **Known limit:** Several signal connections are made in _ready(), so scene load order matters.

### Your Contribution
- Made the weapon.gd class and the different gun classes that inherit from it via only setting variables.
- Later modified weapon.gd and player.gd when we wanted to change how gun ammo works.
- Originally Adaluz implemented restocking functionality, and I later updated it and moved it to a different script to better align where it should go. At the same time, I worked on displaying shelf info when the player is nearby and put it in place of the original restocking code.
- **Teammates' code:** shelf.gd and product.gd were not originally made by me.

### Supporting Evidence
- [Gun Base Class](scripts/Weapons%20Script/weapon.gd)
- [Shop item factory functions](black_market.gd)

---

## Competency Claim: Debugging and Testing Developed

### Claim
I investigated failures with targeted logging and stack traces rather than guessing where they came from, along with multiple debug print statements added to inspect the internals of the process while running the game.

### Technical Approach
**Method:** Reproduce, add a temporary print of the values that matter, read the result, change one thing, retest.

| Symptom | Evidence | Cause | Fix |
| :--- | :--- | :--- | :--- |
| Taking an item put it straight back on the shelf | Reading the input handler | An inverted condition (not event.is_action_pressed(...)) ran restock on every other input | Removed the not |
| R did not restock | Print: distance: 6.0 (range 5.0), carrying: 0 | Out of range, and not carrying the item | Raised the range; tested while carrying |
| Killing thieves cost 15 trust | Print: identity: Outstanding_Citizen, is_thief: false | Thief flag was never set on those NPCs | Used the game's own counted_as_caught and legal_kill, evaluated when the node is removed |
| Shop crash: key 'pistol' | Error text plus the code path | Compared kind to "upgrades" instead of "upgrade", so weapons read _stock | Fixed the comparison |
| M14 ammo missing | Printed ammo_weapon_ids against JSON IDs | m16 in the list, m14 in the JSON | Matched the IDs |
| Shoot call error | Error text | Untyped array passed to Array[RID] | Built a typed array |
| Camera purchase crash | Out of bounds get index '0' and add_camera on Nil | Unassigned Inspector slots (Cams For Sale, Monitor) | Assigned them in the Inspector |

### Development and Iteration
- For every error that crashed the game, I read the stack traces to see what crashed and what called it, then added print statements along the call path to trace the flow of values and verify they moved as planned.
- For immediate crashes from type mismatches or invalid arguments, the fixes were straightforward.
- I would not push until all functionality I added worked without an instant crash, so teammates wouldn't run into errors they might mistake for their own or have to untangle my logic.

### Testing and Evaluation
- Manual test checklists per feature: buy, fire, reload at partial magazine, reload with 0 reserve, restock a full shelf, kill a thief, kill an innocent.
- **Limits:** No automated tests yet. All test cases were scenarios I came up with (e.g., reloading with no ammo, restocking and dropping an item at the same time, trying to shoot while in the camera system) or bugs my team encountered.

### Your Contribution
- I ran the game, reproduced each problem, and reported the output. Claude helped interpret errors to identify their type (invalid type match, unsupported operation, invalid instance), and I worked on backtracking where the wrong value or inappropriate functionality came from.

### Supporting Evidence
- Most debug prints were deleted or commented out to keep the Output panel clean for teammates. Most commits work without crashing, and any errors or test cases brought up by the team were resolved in the following commit alongside its main feature.

---

## Competency Claim: Game Systems Developed

### Claim
Implemented rule-and-state systems that create gameplay: capped shelf stock with take and restock rules, a JSON-driven shop economy with limited and unlimited goods, a gun with cooldown, magazine, reload, and reserve ammo, and a boss trust score driven by player actions.

### Technical Approach
- **Shelf stock:** shelf_items and items_on_shelf with add_item and take_item refuse over-capacity or under-stock changes. Restocking moves min(carried, space).
- **Shop economy:** Items come from JSON. Weapons and ammo are unlimited, while mirrors and cameras use the JSON quantity. Ammo is one magazine per purchase at a per-gun price (ammo_prices matched to ammo_weapon_ids).
- **Weapons:** Fire-rate cooldown, magazine, a cancellable reload, reserve ammo per weapon ID, partial reloads that take only what the reserve holds, and no reload at 0 reserve. Shotgun JSON damage is split across pellets.
- **Boss trust:** +1 for killing a thief, -15 for killing an innocent, -10 for a thief who leaves unconfronted, clamped to 0–100. Reaching 0 fires the player and triggers game over.

### Development and Iteration
- Weapons initially had a stock count; I removed it so only limited upgrades have stock.
- Reloading initially refilled the magazine for free; I added reserve ammo and shop ammo purchases.
- Shotgun pellets counted as separate hits; I added a hit debounce for thief surrender chance (later changed to be HP-based rather than per-hit).
- During the showcase, many players ignored cashier responsibilities and preferred shooting everyone in the store, so boss_trust is heavily penalized for killing innocents and recovers slowly to encourage more passive play.

### Testing and Evaluation
- **Edge cases checked:** Full shelf, empty shelf, partial reserve reload, zero reserve, buying with too little money, selling out of a limited upgrade, going below 0 or above 100 trust.
- **Notable details:** Ammo has no reserve cap (stored as an int in a dictionary, so it won't cause memory issues). Buying a new gun gives no reserve ammo—only the shots in a full magazine.

### Your Contribution
- I specified rules such as unlimited weapons, limited upgrades, per-gun ammo prices, and trust values, collaborated with my team to decide what felt fair/strict/fun, and implemented them.

### Supporting Evidence
- [Reload function](scripts/Weapons%20Script/weapon.gd)
- [Reserve ammo handling in player](scripts/characters/player/player.gd)
- [Shelf](scripts/store/shelves/shelf.gd) and [Restock](scripts/item_pickup/product.gd) functionality

---

## Competency Claim: System Interrelations Developed

### Claim
I traced how gameplay systems depend on each other and handled the consequences when they interact, including conflicts between systems that share inputs or state.

### Technical Approach
- **Economy to combat:** Shop purchase -> player money -> reserve ammo -> gun reload -> HUD ammo. Buying ammo directly changes whether R can reload.
- **Stock chain:** Shelf stock changes update product visuals, interaction prompts, and the HUD restock list, while customers take from the same stock.
- **Consequence chain:** Killing an NPC reports to StoreManager, which updates trust and the HUD. A criminal who starts a robbery sets legal_kill, so killing them does not trigger the innocent penalty.
- **Weapon slot:** HUD input sets the player's weapon_selected, which controls gun visibility, firing, reloading, dropping, and the controls tooltip.
- **Conflicts found and resolved:**
  - R is used for both reload and shelf restock.
  - Drop is shared by held items and guns, so only the selected one drops.
  - The shelf and its products each showed a take-item/restock menu, so the product now owns the input.

### Development and Iteration
- The trust penalty first treated all deaths as innocent. Tracing which systems track thieves led to the existing counted_as_caught flag and legal_kill in separate files, which I integrated so kills apply the right trust outcome.
- Shotgun pellets caused multiple hits per blast, which would have rolled surrender chances repeatedly. I added a debounce so one blast only rolled once (later replaced with a coinflip when HP drops below 30%).
- The player needs enough money to buy ammo; otherwise, an insufficient-funds message appears, and trying to reload with no reserve ammo plays a blank trigger sound so the player knows they are out of ammo.

### Testing and Evaluation
- Tested kill and exit cases for each NPC type while watching the trust bar.
- Restocking shelves removes items from inventory, places them on the shelf, and updates the stock display above the shelf.
- In the shop, the player loses the correct amount of money and receives the clicked item properly.
- **Limit:** Some interactions still depend on keys shared between systems.

### Your Contribution
- Claude helped me find hidden dependencies, such as the legal_kill variable in a file I hadn't seen yet, and explained how it affected the logic I was implementing.
- I identified the conflicts during play and decided the rules for all outcomes.
- Customer, HUD, and ShiftMgr are teammates' systems that my code hooks into.

### Supporting Evidence
- [Customer class communicating](scripts/characters/npcs/customer.gd)
- [Reporting to StoreManager](scripts/store/stock/store_manager.gd)
- [Weapon slot selection code](scripts/UI/gameplay_hud.gd)

---

## Competency Claim: Interaction Design Developed

### Claim
I made interactions legible and responsive. Menus show only actions that are valid right now, stock is visible in the world, purchases give clear feedback, and the gun has sound and a muzzle flash.

### Technical Approach
- **Contextual popup:** The stack popup lists [E] - Take One only when the shelf has stock and [R] - Restock Shelf only when the player carries the item and the shelf is not full.
- **In-world information:** Shelf labels show item and count, turn red at low stock and green when well stocked, and only appear near the player. Stack models shrink as stock drops so the player can estimate whether restocking is needed.
- **Shop feedback:** Per-item tooltips, disabled buttons when out of stock, a message line for success and insufficient money, and a live money total.
- **Gun feedback:** Shot sound, reload sound, out-of-ammo sound, and a randomized muzzle flash.
- **Weapon slot:** The weapon controls tooltip and gun only appear while the weapon slot is selected.

### Development and Iteration
- For shelves, two popups appeared depending on where the crosshair landed. One for the shelf menu and one for the product menu despite doing the same thing. I split them so one handles prompt commands and the other displays items in stock.
- The HUD put an E prefix in front of every prompt, which was wrong for R. I updated prompt text starting with a bracketed key to skip the prefix.
- During playtesting, the gun had a dedicated inventory slot that wasn't accessed, leaving the player holding the gun out while also holding another item. I added a proper 6th inventory slot exclusively for weapons and hid all weapon actions/prompts when not selected.
- Guns originally only had a firing sound, so before NPCs were finished, the team requested a muzzle flash to make shots visible and confirm hits once NPCs were added. Later, when limited ammo was introduced, I added an out-of-ammo sound so the player knows why they can't shoot or reload.

### Testing and Evaluation
- Checked each prompt state and any conflict with overlapping keybinds (R for reload and restock).
- All weapon sounds play at the proper time by waiting for their signals to emit.
- World HUDs display properly and have billboarding enabled so they face the player's camera for readability.

### Your Contribution
- Claude helped with most of the UI/HUD implementations by drafting the label code. I decided the wording, thresholds, and which actions to show after seeing how to make them visible and interactable.
- The HUD base is a teammate's file that I made minor adjustments to and built on.

### Supporting Evidence
- [Stock label code](scripts/store/shelves/shelf.gd)
- [Gun emits signals for sounds](scripts/Weapons%20Script/weapon.gd)
