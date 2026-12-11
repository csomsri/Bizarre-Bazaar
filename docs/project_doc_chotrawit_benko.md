## NPC and Animation (Chotrawit Benko)

Github User: csomsri

### Overview

My main role in Bizarre Bazaar was NPCs. I worked on the regular customers, petty thieves, criminals, and cops. I wanted them to share the same basic behavior where it made sense, like entering the store and moving through it, while still letting each type do its own thing. I also worked on the systems the NPCs use to shop, pay, and drop loot. To which was also used as game logic as a whole.

### NPC System Architecture

I made all different types of NPCs inherit from the same **Customer** class, where a state machine handles the standard behavior. It keeps track of what the NPC is doing, like walking into the store, browsing, going to checkout, or leaving. I split parts like routing and checkout into their own scripts so one file did not have to handle the whole visit. I also kept inventory, wallets, loot, and resource management separate so I could add different types of customers without having to change all of the shared behavior.

For cops and criminals, I made a **Gunner** class that defines the shared fight sequence and the conditions for starting it. Cops and criminals use that same sequence and add their own rules. This let me change how a fight works in one place while still giving cops things like warnings and the ability to react to criminals.

[Customer behavior](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/characters/npcs/customer.gd)

[Customer refactor](https://github.com/csomsri/Bizarre-Bazaar/commit/b190b455d713b9aa7e8ebbfbff4c84fb0e4d680a)

[Shared fight logic](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/characters/npcs/gunner.gd)

### NPC Behaviors

#### Regular Customers

A regular customer comes in with a shopping list, walks through the aisles to find items, and goes to checkout after browsing. The player scans the items and the customer pays from their wallet. Once the sale goes through, the customer leaves.

#### Petty Thieves

A Petty Thief will shop as if they are a regular customer, but as soon as they are done shopping, they will try to leave without paying. Players should confront them and after the confrontation the thiefs will either be complacent and go back in the store to checkout or fight the player.

Once in a fight sequence the player must get them below a threshold of health to which afterwards the thiefs will try to run back to the car, where the players must stop them, or they will go back inside to pay.

#### Criminals and Cops

Criminals and Cops were extended from the same base class: **Gunner**. This class inherits from the **Customer** class but as an addition, they will have a fight sequence. Once entered the fight sequence both Cops and Criminals will point their RayCast at you and fight. 

The difference between a Cop and a Criminal is that the Criminal will activate fight sequence on checkout, otherwise they will just act like a regular customer unless you had already provoke them by shooing. Whereas a regular customemr would run away.

A Cop will activate the fight sequence if it notices a Petty Thief or a Criminal in front of them, the player having their gun out for 3 times, the player killed a customer in front of them, or the player shoots them. Otherwise they go the pre-defined Walkways and does not shop.

[Petty thief behavior](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/characters/npcs/petty_thief.gd) 

[Cop and criminal behavior changes](https://github.com/csomsri/Bizarre-Bazaar/commit/d3557d066898b4bc0169d67a9042506b69248473)

### Spawning, Routing, and Leaving

I used Godot's Marker3D to set where NPCs can spawn, this was easily connected using Samar's traffic manager where the NPCs' spawn point will be the Marker3D created by a parkedcar. 

Once a customer leaves their car they will stay a bit to lock their car, then follow the route that goes from the front of store then inside of the store.

Depending on a random chance, these NPCS will either go the reverse route or the normal route. But once it had chosen via NPCSpawner they will go towards that predefined walk ways and only breaking off if nearby and Aisle that the shopping list has created for the NPCs. After browing and item the NPCs will go back to the WalkWays and continue for other items or checkout.

If they are a regular customer they will join the checkout line that is made up of NPCs queueing behind each other, leaving a Marker3D when lining up.

One problem I worked on was that a customer could walk back outside when following the reverse route. I kept the first three waypoints in order and reversed only the shopping part of the route. I also changed where repeat laps start so the customer could keep shopping without going through the entrance again.

![NPC behavior flowchart](../evidence/NPC_Behavior_Diagram_Simple.png)

[NPC spawner](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/characters/npcs/npc_spawner.gd) 

[Reverse route fix](https://github.com/csomsri/Bizarre-Bazaar/commit/ca93685257bdcbe57039734c87a1213e6eea4ee6)

### Animation Sub-role

I did not make any animations but called already made animations through NPC Behavior scripts such as **customer.gd** where if the customer has a velocity higher than a threshold they will do the running animation.

The script looks at how fast the NPC is moving along the ground. It plays **Idle** when the NPC is stopped, **Walk** when it is moving below the run threshold, and **Run** when it reaches that threshold. I also made it so this movement logic waits while the customer is playing the shelf-reaching animation. That keeps the idle or walking animation from interrupting the reach.

[Animation playback in customer.gd](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/characters/npcs/customer.gd#L591) 

[NPC animation integration commit](https://github.com/csomsri/Bizarre-Bazaar/commit/364b5130b065902409ed1376ebae78fcae71ba7f)

### Systems Supporting the NPCs
I ended up creating some of the game-logic aspects as that was needed for NPCs to work smoothly and development to be quick. 
- **Shelves, aisle routes, and store manager:** I used these to give customers places to look for products and to keep track of store stock.
- **Inventory, wallet, and resource manager:** I split these up so items, money, and character resources each have a place to be handled. The customer can use its wallet to pay while the checkout line tracks the current sale and scanned items.
- **Customer loots:** I added pickups so the player can collect items and wallet money dropped by NPCs.

[Store manager](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/store/stock/store_manager.gd) · [Checkout line](https://github.com/csomsri/Bizarre-Bazaar/blob/main/scripts/characters/npcs/checkout_line.gd) · [Wallet and loot changes](https://github.com/csomsri/Bizarre-Bazaar/commit/86b0ac919fa81058e69ceb42494ba4cef6b64be1)

### Testing and Iteration

- **Routing** — After watching NPC Behaviors, I would notice that customers would either get stuck at the door the most or transition from on aisle to the other therefore I made it so they have to work a certain path (which is the walkways) and made walking more efficient.
- **NPC behavior** — One time I tested when a petty thief would run and they would go back inside the store, run out and despawn immediately instead of the car. Which I had to fix interatively
- **Animation** — The Police model already came with a gun model but no sound, but the other gunner class, the criminal didn't. Therefore I would have to go in, fix the gun position and add sound.

### Contribution Statement Summary
For all NPC behaviors other than Samar's head turning, was made by me. Systems that NPCs use such as wallet, inventory, resource management, store manager, shelf, aisles, aisles routes, etc was also part of my contributions.
