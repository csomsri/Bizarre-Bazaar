## Game Systems

**Level of the Claim**  
Mastery

**Where can we examine your work?**  
Git Commit ID:
- ca93685257bdcbe57039734c87a1213e6eea4ee6  
- 86b0ac919fa81058e69ceb42494ba4cef6b64be1

**What did you do, and why does it demonstrate this competency at the level you're claiming?**  
I designed the customer behavioral system where they would enter the store, walk around a set walkpoints and stray away from the path if nearby a shelf that has the item they have in order to shop. I also added that these customers would take a reverse path in order to make it seem more vibrant and life-like, adding other things such as delays for what each ustomer does allows for that also. In order to do the reverse I had to make sure that once they enter the store, some other nodes that is involved with entering the store is not used again. Then at checkout these customers would wait in line. If it is a thief, they would run away instead of waiting and if its a criminal they would wait and rob you. While in line, if customers wait too long without being checked on, they will just leave normally. Then on top of that I made cop class that would help the player but also be against them if the player does not act right.

I think I deserve a mastery because of not only the sheer detail and extensiveness of the behaviors of the NPCs but also the fact that I often had to in and interatively change certain parts such as pathing for NPCs not to get stuck.

Then on top of creating the behaviors for said NPCs, in order to make it possible I often needed other parts of the game logic which includes resouce management, store management, inventor, loot, etc.

I would often see routes feeling too uniform or too tight and would have to go back and revise routes in order to make them feel more vibrant which makes my decisions of the behavior more purposeful.

I also made a flow chart of the NPC behavioral systems.


**What was your individual contribution?**  
I made all NPC Logic and Behaviors, some game logic such as resource management, customer checkout and loot handling. 

**What assistance did you receive?**  
I was given help for animations by my teammates and some bug fixes, noteabily Samar. Then I used LLMs (ChatGPT) in order to help with code fixes and creation for some as I made everything in a high level (making the class and methods myself) but needed to get some gaps filled.

Also Samar made the car spawning which I connected with the NPC Spawn.


## Design Patterns

**Level of the Claim**  
Mastery

**Where can we examine your work?**  
Git Commit IDs:

- b190b455d713b9aa7e8ebbfbff4c84fb0e4d680a  
- db551b0a3facb097c142b9abac4bdfdc0cdc2ff6

**What did you do, and why does it demonstrate this competency at the level you're claiming?**  
I made all the NPCs inherit from the same Customer class. That class uses a state machine to handle the standard behavior, like entering the store, shopping, checking out, and leaving. I kept loot, inventory, and resource management in separate classes so I could make different types of customers without having to change everything. I also split up customer commands like routing and checkout so one file did not have to handle the whole routine.

For cops and criminals, I made a Gunner class that handles when a fight starts and what happens during it. Both cops and criminals use that same fight sequence, but they have their own rules. For example, cops can warn the player or start a fight with a criminal. This made it easier to change how fights work in one place while still giving each NPC its own behavior.

For spawning and leaving, I used Godot markers to set where NPCs show up and where they go. I used those markers in the routing code so a customer could walk from a parked car to the store and go back to the car when they were done. That made it easier to move those points around in the scene without rewriting the route logic.


**What was your individual contribution?**  
Customer State Machine, Customer Commands, Customer Classes, all NPC's logic

**What assistance did you receive?**  
I used LLMs (ChatGPT) in order to help with code fixes and filling in some gaps.


## System Interrelations

**Level of the Claim**  
Mastery

**What project or work is this claim based on?**  
Bizarre Bazaar, our ECS 179 supermarket game built in Godot. This claim covers how store stock, customer behavior, checkout, and loot interact during a shift.

**Where can we examine your work?**  
Git Commit IDs:

- 76f0fb7  
- fe09d08  
- 0420ad4  
- b190b455d713b9aa7e8ebbfbff4c84fb0e4d680a  
- 86b0ac919fa81058e69ceb42494ba4cef6b64be1

**What did you do, and why does it demonstrate this competency at the level you're claiming?**  
I connected the systems that handle items, customers, and money. Customers use their shopping lists to figure out what they need, and the aisles and shelves give them places to look for those items. The state machine controls when they browse, finish shopping, and go to checkout. At the register, the player scans the items and the customer pays from their wallet. I also made it so the player can pick up dropped items and wallets when an NPC dies. This gave items and money another way to move between NPCs and the player.

The inventory and wallet system allowed me to easier track current customer sales, therefore it was easier to update if the player lost money or they just left the store without grabbing anything.

Then I found it very useful to be able to create a class and branch off behaviors such as criminals being a customer that robs, versus a petty theif just runs away.

I was responsible for the usage of JSONs within our game in order to make it easier for systems inter relations.

**What was your individual contribution?**  
I built the inventory, wallet, loot, store manager, resource manager, shelf, and aisle classes. I also implemented NPC shopping behavior and worked on the handoffs between customers, the checkout queue, wallet payment, and loot pickup.

**What assistance did you receive?**  
I used LLMs to help assist with some coding process, relations designing was all me, just some parts such as debugging.

The grocery json was all AI generated.


## Debugging and Testing

**Level of the Claim**  
Developed

**Where can we examine your work?**  
ca93685257bdcbe57039734c87a1213e6eea4ee6  
3df712aa5ab67a008ca273c1b37366e4d4fab76a

**What did you do, and why does it demonstrate this competency at the level you're claiming?**  
As NPC Behaviors got bigger and bigger, the need for checking current states and making sure everything works was needed. I tracked if customers get stuck, which items are available for the shopping list, what customers want which item on spawn and more via the debug output log.

**What was your individual contribution?**  
I was responsible for NPC behaviors which includings shopping lists.

**What assistance did you receive?**  
I used LLMs to help assist with some coding process, relations designing was all me, just some parts such as debugging.


## Engine Usage

**Level of the Claim**  
Mastery

**Where can we examine your work?** 

Git Commit ID:

3df712aa5ab67a008ca273c1b37366e4d4fab76a  
5e962be

**What did you do, and why does it demonstrate this competency at the level you're claiming?**  
In order to separate the terrain and NPC logic and not have the already overpopulated scene be too much I made all my markers and aisles markers in that scene. 

After the store was found to be too big and often felt like it took too much of the game loading, we had to do shrink it and that forced me to move around the aisles. 

Then in order to make it so that customers are able to move around store I made a navigation mesh that baked based on groups, which was store_nav that grouped the terrain together. Originally I did it by just making a surface mesh but found the NPC to be often be stuck. By using terrain it made it easier to do navigations.

**What was your individual contribution?**  
I edited the NPC marker scene and aisle layout and updated the customer movement and recovery code that uses those destinations.

**What assistance did you receive?**  
I received helped from Hugo.

## Code Standards

**Level of the Claim**  
Mastery

**Where can we examine your work?**  
Git Commit ID:

- c914da90cfa834e181d6b98c929c30d5f109d24e

**What did you do, and why does it demonstrate this competency at the level you're claiming?**  
I made sure files such as customer.gd did not get overpopulated with code thus adding the command folder. Then I also moved the state logic towards custome state machine and lastly add personalities via CustomerPersonalities. All NPC related code sources and all the files that I have touched I made sure to be within GDScript's reccomended coding style.

After I was done with the features I went and cleaned up the code in order to not make a file way too long or too messy.

**What was your individual contribution?**  
Customer Commands, and Customer Personalities, and all NPC code should be up to standards.

**What assistance did you receive?**  
GDScript coding standards, and also some LLMs usage such as when it notice I did a function parameter listing bad.