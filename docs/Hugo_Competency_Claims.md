## Hugo Alvarado

### Competency Claim: Engine Usage — Mastered

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Shelf, product scense, NPC rendering, and web optimization

#### Claim

One of the problems I had identified through some earlier testing was that some of the objects were too hardware dependent and had a lot of vertices, nodes, and large audio structures. My goal was to analyze each scene and figure out what could be modified so that it can require less meshes, less resources and make the game run smoother for the web version.

#### Technical Approach

I would focus on reusable scenes as I knew that if I had to change something later on it could become an issue if something was not optimized correctly. I made sure to keep items together and keep them from being individuals in case I had to move the items around and required that type of set up somewhere else too. I would combine objects on the shelf into rows and columns and have them combined to allow ease of movement of each shelf as well. The reusable scenes would account for shelves, products, and any other item the player could have interaction with. It would also allow me to organize the file system into a more readable format.

#### Development and Iteration

I chose this solution because our game requires optimizations to allow any form of computer the ability to run the game and have fun in a way that does not limit them. This would involve me setting some of the textures to lower resolutions, getting rid of objects that were not relevant to the game and making sure that code would be optimized in a way where it would make sure not to keep on calling for updates for each individual NPC. One of the things I would notice was one of the subviewports that I added to the NPCs would continue calling itself to update and with 15+ npcs at once it would render the gameplay to be unplayable. At some point I would see a few things such as node count, static memory, and processing time to be extremely high, I would focus on fixing this to have an improvement of 25 to 90 % reduction allowing the game to run smoother.

I ended up focusing on adding scenes to our Terrain scene. It would contain all our shelves and items that the player could interact with. I would focus on making sure that these scenes were reusable more than once. I would focus on the rendering optimization of the game to allow for the players to have a smoother experience in the itchio version. I would also learn about how multimesh works to help make our scenes more accessible to the open gl frame work. I would work on this idea with Samar to have it work for our project. One of the things I would be working on is a script called product gd. The goal of this script was to work with a json file of product item. We would use this file to link objects to their value system and location. This allowed for ease of access to the other programmers to create their changes and

#### Testing and Evaluation

as mentioned we saw Node count have 28,915 nodes where after the optimization it had 10,265, this would introduce a reduction of about 60%, Static memory allocation went from 447.1 MiB, to 333.7 MiB, a reduction of 25%. Peak Static Memory 533 MiB 363.4 MiB which shows a reduction 30 % and our processing time which was 19ms to 1.44 ms 92.2%

#### Your Contribution

I would focus on the creation and organization of the shelf and product scenes and integrating in their designated areas, I would also focus on looking for areas of optimization and organization of the tree.

**AI Assistance**

I would use AI to help me understand Godot’s performance optimization features, I would use it to help create graphs of the performance measurements, and help me troubleshoot some implementation issues that were occurring. I would then evaluate the web builds to see if they were effective.

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/e7864b0](https://github.com/csomsri/Bizarre-Bazaar/commit/e7864b0)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/c472ac3](https://github.com/csomsri/Bizarre-Bazaar/commit/c472ac3)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/73bc3de](https://github.com/csomsri/Bizarre-Bazaar/commit/73bc3de)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/d51088a](https://github.com/csomsri/Bizarre-Bazaar/commit/d51088a)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/a396fd7](https://github.com/csomsri/Bizarre-Bazaar/commit/a396fd7)

### Competency Claim: Debugging and Testing — Mastered

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Web export, scene dependencies, resource monitoring

#### Claim

Another problem Identified was that some of the items, and web version of the game were not working as intended. I would create a few print statements to help identify some of these issues and would resolve any dependency errors that were happening.

#### Technical Approach

I chose this solution because as mentioned before the WebAssembly only allowed for anything less than 2GB for its memory.

```text
Cannot enlarge memory, requested 3133386752 bytes,
limit 2147483648 bytes.
```

#### Development and Iteration

it would continue crashing so I would go through each scene and test each one individually to determine its monitor processes in Godots features. It also allowed me to see what sort of resources it was using from my computer. In some of these errors that were hard to diagnose, I would use the terminal using “find”to help identify where in the project were all those resources being used for. Some other commits were “du” for the resource sizes and grep to find any dependencies. It would allow me to in one case determine that there was an audio file that was about 15MB. It would create a stack overflow that would not let me access the game. Using Ctrl-Shift-J It would also allow me to notice that openGL was not a fan of some of the case sensitive names were not being accepted making it so that the game was not being compiled at all. Overall using terminal commands and developing tools allowed me to investigate dependencies, resources sizes and so much more. In some cases going to a previous commit helped me determine any issues that occurred.

#### Testing and Evaluation

I would test scenes and compare desktop to browser behavior. I would continue to try and export the game at each fix to check if the web version loaded and ran smoothly.

#### Your Contribution

**AI usage:**

I would use AI to help me determine how to correctly use the commands and help me identify what the limits where so I can identify possible solutions

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/0dcb72b](https://github.com/csomsri/Bizarre-Bazaar/commit/0dcb72b)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/286c574](https://github.com/csomsri/Bizarre-Bazaar/commit/286c574)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/5de33ac](https://github.com/csomsri/Bizarre-Bazaar/commit/5de33ac)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/05afb7c](https://github.com/csomsri/Bizarre-Bazaar/commit/05afb7c)

### Competency Claim: Game Systems — Mastered

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Product and shelf inventory, player stamina, checkout

#### Claim

One problem that I was aware that could require more time if not done properly was the product and shelf inventory system. I would do a [product.gd](http://product.gd)1 that would allow that information to be collected from the JSON. It would allow those products to have their names, prices, quantities, and any identifiers. Doing this I would also develop the shelf inventory and capacity to make sure that the shelves could not be overstocked and shelves were able to work with my items. I was able to reuse most of the work other teammates had created and It allowed me to extend that to our GUI people so they could add item animation to the players hand. I would have created one of the first item pickups just so they could have a general idea on how it worked. It would also allow me to remove entire items from shelves if the shelf was empty. Once I plugged everything into the store management system and the shelf management system. We had working items to sell. So in switching the inventory state of the player and that of the shelf it would connect multiple rules.I decided to choose a JSON, because if all the individual items were able to be found in one place we could decrease the workload of adding more on ready variables and have preventive measures there as to avoid overstocking. It would allow for the player inventory to also be updated while also switching shelf inventory.  It was also a way to make sure that any implementation I made did not conflict with those of my teammates and allow them to add their own modification .

#### Technical Approach

Another Item that was added was a sprinting and stamina system. This was modified from a forum that I had encountered. It allowed me to allow the player different types of movements and feel more interacted with the environment and also require them to wait for their stamina regeneration if depleted. The recovery delay was set to take 2.5 seconds from when they ran out nad it would take about 15 stamina for exhaustion to go away if stamina was depleted. This would allow for different running and walking speeds.

[help with stamina mechanic!! - Help - Godot Forum](https://forum.godotengine.org/t/help-with-stamina-mechanic/140082)

I would also add a cash registry system that was modified from another Godot user. It allowed me to upscale the previous HUD that was made and make it feel more smoother to the game. It would take a scanning animation by using tween to make the item look as if it were scanned. This would required two marker 3D’s to tell the object to go from one area to the other. This also required a modification to the previous [customer.gd](http://customer.gd) that existed, modifying it to have a list for the items, a check out system to interact with one item at a time and have it all in working order with our project. The way this would work is once the customer approaches the counter, they will give a list of items that they got, and the code would process each item individually.

[https://github.com/Perseus24/diner-godot](https://github.com/Perseus24/diner-godot) ‘

#### Testing and Evaluation

I would test pickup the items on a shelf, and also trying to run out of staminda to see if we recover, I would then also scan items with NPC’s to determine if the idea worked.

#### Your Contribution

**AI Usage:**

Used AI to help me fix any issues with my logic and also figure out how to combine scripts. I had it help me determine how to parse the data and find any issues with my shelf inventory if needed and understand how to modify the previous development. Used it to help test my work.

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/d51088a](https://github.com/csomsri/Bizarre-Bazaar/commit/d51088a)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/a396fd7](https://github.com/csomsri/Bizarre-Bazaar/commit/a396fd7)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/4d8dda0](https://github.com/csomsri/Bizarre-Bazaar/commit/4d8dda0)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/f6bac45](https://github.com/csomsri/Bizarre-Bazaar/commit/f6bac45)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/3e9ccaa](https://github.com/csomsri/Bizarre-Bazaar/commit/3e9ccaa)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/3a292c3](https://github.com/csomsri/Bizarre-Bazaar/commit/3a292c3)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/574fb3e](https://github.com/csomsri/Bizarre-Bazaar/commit/574fb3e)

### Competency Claim: System Interrelations — Mastered

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Product data, shelf inventory, StoreManager, player inventory, checkout, HUD, stamina

#### Claim

I would store product data in a Json which would allow the product script to identify their respective items, Doing this would allow for the shelf management system to manage the quantities of that item as well as have a capacity limit, Connecting those shelves to the store manager would allow us to manage the stock of the items, It would also allow for the player to be able to pick up and restock items as a later time.

#### Technical Approach

As mentioned i would have the Product Json -> [Product.gd](http://product.gd) -> shelf inventory -> store_manager -> player inventory and hud.

One of the things I would do is modify the cash register as mentioned previously from someones old project. I would focus on creating a list that would allow the checkout system to take things by order and make sure that we are only taking the order of one customer at a time.  Using a tween and a Marker 3D would allow us to do a scanning animation and show all changes in the HUD.

As mentioned previously, I would do a player stamina that would have a minimum and maximum stamina variable that would cause the player to have a depleted stamina after running some time, It would change the FOV to show the player running and make it so that the player thinks they are running faster than they actually were.

#### Development and Iteration

Some of these systems were created from my teammate chotrawait. My goal was to continue expanding his work to allow for the project to also avoid duplicating any work as not make it cumbersome. This allowed for the identification of the items to be uniform and not require extra work. In doing it this way it also allows us to see if items are missing on the nodes and allow us to merge them in less than a minute.

#### Testing and Evaluation

Some of the things that happened when making the shelf empty was making it so that the shelf does not allow you to pick up any more items by having a code to block it. If the shelf reaches capacity we no longer allowed for any items to be placed back onto the shelf by having that part of JSON “shelf_capacity”.

#### Your Contribution

**AI usage:**

Used AI to help identify any issues in logic/code and would use it to help understand how to connect the different scripts and identify any use cases that I would be able to apply it to. I also used it to help test any changes in Godot and make sure there were no overlapping effects.

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/4d8dda0](https://github.com/csomsri/Bizarre-Bazaar/commit/4d8dda0)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/d51088a](https://github.com/csomsri/Bizarre-Bazaar/commit/d51088a)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/a396fd7](https://github.com/csomsri/Bizarre-Bazaar/commit/a396fd7)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/f6bac45](https://github.com/csomsri/Bizarre-Bazaar/commit/f6bac45)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/3a292c3](https://github.com/csomsri/Bizarre-Bazaar/commit/3a292c3)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/574fb3e](https://github.com/csomsri/Bizarre-Bazaar/commit/574fb3e)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/7188317](https://github.com/csomsri/Bizarre-Bazaar/commit/7188317)

### Competency Claim: Interaction Design — Developed

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Checkout, camera feedback, product pickup

#### Claim

One of the things I noticed with the register system was that It was just seeing the items that were listed on top of the NPC and it did not feel interactive at all. I wanted to make sure it felt like an actual super market interaction and decided to add a cash register and animate the products being scanned to allow the player to feel as if they are doing something for the game. It allowed them to have visual feedback to determine what is happening. I noticed that without the FOV change, it did not give too much visual feedback so i got some inspiration from minecraft by adding the fov changer. I made it change gradually.

#### Technical Approach

I would also make it so that if the shelves were empty it would show if you had picked up the last item. It made sure that the players could see consequences, If the items were gone you had to restock as they currently go to the stock room if dropped.

#### Your Contribution

**AI Usage:**

I used AI to help trouble shoot any transition and changes to the HUd, I would modify this to what would work best for our project.

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/574fb3e](https://github.com/csomsri/Bizarre-Bazaar/commit/574fb3e)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/7188317](https://github.com/csomsri/Bizarre-Bazaar/commit/7188317)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/3a292c3](https://github.com/csomsri/Bizarre-Bazaar/commit/3a292c3)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/3e9ccaa](https://github.com/csomsri/Bizarre-Bazaar/commit/3e9ccaa)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/6aa6922](https://github.com/csomsri/Bizarre-Bazaar/commit/6aa6922)

### Competency Claim: Evaluation and Iteration — Mastered

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Supermarket layout, lighting, collisions, web performance

#### Claim

The problem with this one was that we were lacking optimization so we had to go through a few iterations of the supermarket layout, wether it was scenery, roads, shelfs, and other items. It required being modified to make our game run smoother. Using the reusable scenes I had made allowed the changes to happen easier rather than editing one item at a time. I had to also go ahead and look at shelf collisions and store lighting to make sure that the layouts worked to what we needed.

#### Development and Iteration

The reason for changed to original layout was that our first iteration of the store was 4x larger than what we currently have, It was becoming a lot of work for one person so it was easier to scale back the shelves and make sure it was still optimized for the webplayer. Doing this we would make it so that the player was able to see as much as possible due to us no longer having security cameras or mirrors to analyze the development of the games / seeing what the NPCS were doing. This also made it so that my teammates would have to scale their work around the store but had to make sure to keep a similar idea as to not impact their work. Using the scenes i had created previously it allowed for my team to make the changes necessary at a reasonable time. I had to also place some lights in a way to make sure the whole store was illuminated and not too bright in only a certain area.

#### Testing and Evaluation

As mentioned before I had to go through this by evaluation performance to reach a base line that was reasonable for the web player. This involved the monitors, commands, and working with a teammate to use the multimesh rendering in our game. This allowed us to reduce unneeded resources, and optimize our game to have something to present through the web

#### Your Contribution

**AI Usage:**

I used AI to help me optimize performance and identify what possible issues could be. I would then test and add some modifications myself to make this game possible in the web player.

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/0a95d04](https://github.com/csomsri/Bizarre-Bazaar/commit/0a95d04)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/6937f5f](https://github.com/csomsri/Bizarre-Bazaar/commit/6937f5f)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/32ce71d](https://github.com/csomsri/Bizarre-Bazaar/commit/32ce71d)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/32795aa](https://github.com/csomsri/Bizarre-Bazaar/commit/32795aa)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/1148014](https://github.com/csomsri/Bizarre-Bazaar/commit/1148014)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/e5c5e65](https://github.com/csomsri/Bizarre-Bazaar/commit/e5c5e65)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/40e99c5](https://github.com/csomsri/Bizarre-Bazaar/commit/40e99c5)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/2d9cbc9](https://github.com/csomsri/Bizarre-Bazaar/commit/2d9cbc9)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/d6bf5ba](https://github.com/csomsri/Bizarre-Bazaar/commit/d6bf5ba)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/c472ac3](https://github.com/csomsri/Bizarre-Bazaar/commit/c472ac3)

### Competency Claim: Versioning and Team Development — Developed

**GitHub Username:** hugoaalvarado

**Relevant Game System(s):** Git branches, scene integration, web export

#### Claim

I would create back up branches of items before making serious modifications to the game that would make it unrenderable if something went wrong. In some cases when the webplayer did not work I would test previous commits to identify where the issue was coming from and also would merge any optimization so that my teammates would have access to it. Identifying any merge conflicts that occurred also helped the development of the project.

#### Development and Iteration

Just recently I had a fix for some code but my teammate also patched that exact error, I was able to synchronize our fixes and make sure the new version compiled well.

#### Your Contribution

AI usage: I used Ai to help me understand git commands, resolve merge conflict and identify differences between my work and my teammates when happing overlap[[s. This was done to insure I did not remove any work done by my teammates.

#### Supporting Evidence

- [https://github.com/csomsri/Bizarre-Bazaar/commit/b2ecee0](https://github.com/csomsri/Bizarre-Bazaar/commit/b2ecee0)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/d6afe41](https://github.com/csomsri/Bizarre-Bazaar/commit/d6afe41)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/2987890](https://github.com/csomsri/Bizarre-Bazaar/commit/2987890)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/5de33ac](https://github.com/csomsri/Bizarre-Bazaar/commit/5de33ac)
- [https://github.com/csomsri/Bizarre-Bazaar/commit/05afb7c](https://github.com/csomsri/Bizarre-Bazaar/commit/05afb7c)
