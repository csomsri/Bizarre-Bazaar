### Gameplay logic and Playtesting (Gerardo Barriga)

### Overview
Throughout the game there are many task an ordinary store employee has to do in order to not get reprimanded by their boss. Obviously there is checking the customers out when they come up to pay, making sure the shelves are stocked with products, ..restoring the power at the breaker when it fails,  ...defending the store from thieves and armed robber, ...... and of course making sure we are a good employee so our boss doesn't fire us. Since the boss was so caring each stated task has one or multiple ways it can be dealt with to ensure you have a smooth night and are able to come back to work with us the next day.

## Game Logic
I built the core gameplay systems around three main patterns, **(Godot signals)** to keep systems decoupled, **inheritance with overridable stats/hooks** for weapons and NPCs, and **data-driven JSON factories** for the shop and economy.

- **[Weapon base class](scripts/Weapons%20Script/weapon.gd):** Owns shared combat behavior including hitscan raycasting (_cast_ray), fire-rate cooldowns, magazine tracking, cancellable reloads, reserve ammo, pickup, and drop. Subclasses (pistol, rifle, shotgun) only define their respective stats.
- **[Black Market](black_market.gd):** Builds the shop UI in code (CanvasLayer, CenterContainer, PanelContainer, Button) from two JSON files loaded via FileAccess and JSON.parse_string. Factory functions (_add_ammo_items, _spawn_weapon) generate per-gun ammo entries and instantiate purchased weapons via PackedScene.instantiate().
- **[Camera Monitor](scripts/player_store/camera_moniter.gd):** An Area3D station that detects when the player is in range (body_entered/body_exited), switches the active view via Camera3D.make_current(), and manages per-camera yaw panning (_base_y, _pan_offset), zooming, and camera cycling (wrapi). New cameras purchased from the Black Market are registered dynamically via add_camera().
- **[Product](scripts/item_pickup/product.gd) & [Shelf](scripts/store/shelves/shelf.gd)** Splits display from interaction. shelf.gd tracks stock bounds (shelf_items, items_on_shelf) and renders a billboarded Label3D within menu_range; product.gd owns player take/restock input and scales MultiMeshInstance3D visuals to match the shelf's fill ratio.
- **[Store Manager](scripts/store/stock/store_manager.gd)**:(mostly not mine) Owns the boss_trust score and emits boss_trust_change so gameplay rules stay out of UI code. Customer subclasses report deaths and escapes into it without modifying the base Customer class.
- **Signal Layer:** Systems communicate without direct references—Shelf.stock_changed updates visuals, prompts, and the HUD restock list; Gun signals (fired, reload_started, current_ammo) drive audio, muzzle flash, and ammo UI; the shop emits purchase_made.

---

## Core Gameplay Systems

### Weapons & Combat
Shooting uses hitscan PhysicsRayQueryParameters3D queries cast from the camera (excluding the player and gun bodies) for instant feedback without rigid-body tunneling or projectile physics cost. Shotguns apply random spread and split their JSON damage across pellets. Guns track fire-rate cooldown, magazine count, cancellable reloads, and per-weapon reserve ammo. Partial reloads pull only what remains in reserve, and attempting to reload with 0 reserve plays a blank trigger sound. Weapons live in a dedicated 6th inventory slot (weapon_selected) that controls gun visibility, firing, reloading, dropping, and the controls tooltip.



### Shelf Stock & Restocking
Each shelf enforces capacity limits through add_item and take_item, moving min(carried, space) when restocking. Because each shelf holds 70–112 placed models for a max stock of 30, product.gd scales MultiMesh.visible_instance_count using ceili(quantity * max_models / shelf_capacity) so stock visibly shrinks as items are taken. A billboarded Label3D appears only when the player is within menu_range (checked via squared distance) and shifts from green to red at low stock. Contextual prompts show [E] - Take One only when stock exists and [R] - Restock Shelf only when the player carries the matching item and the shelf is not full.


### Black Market Economy
Shop inventory is driven by JSON. Weapons and ammo have unlimited stock, while upgrades (mirrors and security cameras) use the JSON stock limit and disable their buttons once sold out. Buying a weapon grants one full magazine with 0 reserve ammo; ammo is sold one magazine at a time at per-gun prices. The UI provides per-item tooltips, live money updates, and status messages for successful purchases or insufficient funds.


### Security Camera Monitor
Handled by Cam_moniter (extending Area3D), the monitor detects when the player steps within interaction range and lets them enter or exit using the interact input. Entering freezes player movement (set_controls_enabled(false)), hides the player body (set_body_visible(false)), and switches the active view using Camera3D.make_current(). While active, the player can cycle cameras with W/S (wrapping via wrapi), zoom in/out (scroll wheel), and pan left/right with A/D—with each camera's yaw clamped around its starting angle (max_pan) and saved in _pan_offset when switching feeds. Rather than granting all cameras at the start, the monitor tracks only the cameras unlocked through the Black Market, adding them at runtime through add_camera(). Upon being unlocked they are then visible inside the store and now accessible from the monitor next to the register.


### Boss Trust & Consequence Loop
StoreManager clamps boss_trust between 0 and 100 with +1 for stopping a thief, -15 for killing an innocent, -10 for a thief escaping unconfronted. Reaching 0 triggers the Fired ending. NPC deaths evaluate counted_as_caught and legal_kill set when a criminal initiates a robbery so justified kills do not apply the innocent penalty. 


## Systems Supporting Game Logic

- **[Weapon Scripts](scripts/Weapons%20Script/weapon.gd):** Base hitscan, reload, reserve ammo, and pickup/drop logic inherited by pistol, rifle, and shotgun subclasses.
- **[Camera Monitor](scripts/player_store/camera_moniter.gd]:** Proximity-based Area3D camera terminal handling camera switching, clamped yaw panning, zoom forwarding, player control/visibility toggling, and runtime camera unlocking via add_camera().
- **[Product](scripts/item_pickup/product.gd) & [Shelf](scripts/store/shelves/shelf.gd):** Capped inventory operations, MultiMesh stock scaling, squared-distance Label3D visibility, and contextual [E]/[R] prompts.
- **[Black Market](black_market.gd) + JSON data:** Procedural UI generation, JSON parsing, purchase validation, and weapon/ammo factories.
- **[Player](scripts/characters/player/player.gd) & [Gameplay_hud](scripts/UI/gameplay_hud.gd)**:(mostly not mine) Handles the 6th weapon slot (weapon_selected), resolves shared inputs (R for reload vs. restock, drop for held item vs. gun), and routes interaction raycasts.
- **[Gameplay_hud](scripts/UI/gameplay_hud.gd)**:(mostly not mine) Listens to boss_trust_change, stock_changed, and weapon signals; skips the default E prompt prefix whenever prompt text starts with a bracketed key (e.g., [R]).

---

## Playtesting & Iteration

### Testing Methodology
Every feature was tested with a manual checklist before pushing—buying items with and without enough money, selling out upgrades, firing, reloading at partial and 0 reserve, restocking full/empty shelves, dropping items mid-restock, firing while in the camera monitor, and testing kill/escape outcomes for each NPC type. When issues appeared, I followed a loop of: reproduce -> read stack trace / log key values -> change one thing -> retest, removing temporary prints before committing so teammates had a clean Output panel.

### Design Changes Driven by Playtesting
- **Boss trust rebalancing (Showcase feedback):** During the showcase, once players found out there was no penalty for killing innocent people, most players went straight to shooting everyone in sight and taking their wallets since money was the only metric that was being tracked at the time. The harsh trust decrease penalty along with a gameover at 0 trust is to defer player from a "run-n-gun" play-style and bring focus back to being a cashier and observant of any potential criminals.
- **Dedicated 6th weapon slot:** Playtesting revealed players were holding a gun while simultaneously carrying and using store items. Adding a dedicated weapon slot hid all weapon visuals, actions, and tooltips whenever another slot was active while also making it easier to see.
- **Shelf vs. Product interaction split:** Restocking originally lived on the shelf, which caused overlapping popups and pixel-sensitive aiming because the product collider covered most of the shelf. Moving input/restocking into product.gd left shelf.gd as a clean display.
- **Ammo economy & weapon feedback:** Reloads initially refilled magazines for free and weapons had limited stock. Switching to unlimited weapons, limited upgrades, and paid reserve ammo tied combat directly into the store economy as a second reason to deter people from shooting everyone in sight and making the player have to attend to the customers in the store. Team playtesting also drove adding a randomized muzzle flash (to confirm shots before NPCs were finished) and an out-of-ammo sound.
- **Shotgun surrender fix:** Because shotgun pellets registered as separate hits, one blast rolled thief surrender chances multiple times. I added a hit debounce, which was later simplified to a coinflip when HP drops below 30%.

### Notable Bugs Caught & Fixed

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| Taking an item immediately put it back on the shelf | Inverted condition (not event.is_action_pressed(...)) triggered restock on unrelated inputs | Removed not from the input check |
| R failed to restock | Player was at distance: 6.0 (outside 5.0 range) and carrying 0 items | Increased interaction range and verified carried-item state |
| Killing thieves still cost 15 trust | is_thief was never set on those NPCs | Evaluated counted_as_caught and legal_kill on node exit |
| Shop crashed on key 'pistol' | Checked kind == "upgrades" instead of "upgrade", causing weapons to look up _stock | Fixed the string comparison |
| M14 ammo missing from shop | Exported ammo_weapon_ids listed m16 instead of JSON ID m14 (scene override) | Matched IDs in both script and Inspector |
| shoot() threw a typed-array error | Passed untyped [get_rid()] literal to Array[RID] parameter | Built a typed Array[RID] before calling shoot() |
| Buying a camera crashed (Nil / index 0) | Unassigned Cams For Sale and Monitor Inspector exports | Assigned the references in the scene |

### Known Limitations
- **No automated tests yet:** Coverage currently relies on manual feature checklists and team bug reports.
- **Scene load order:** Several signal connections happen in _ready(), so node order in the scene tree matters.
- **Data invariants:** Adding a new weapon requires all fields to exist in JSON (and hardcoded weapon stats must stay in sync with JSON), and each product MultiMesh must have at least max_amount instances.
- **Shared keybinds:** Some actions (such as R for reload and restock) still share keys across systems depending on context.
