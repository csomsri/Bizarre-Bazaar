# **Project Documentation — Samarjeet Singh Ahuja**

**Main Role:** Level Design

**Sub Role:** Audio Design

## **Level Design and Environment**

My main contribution to Bizarre Bazaar was designing and developing the environment. I wanted the store to feel like an ordinary convenience store while also having the ability to transition into a horror environment.

I modeled the main store structure, shelves, and restocking boxes in Blender and imported them into Godot. I assigned different materials to the walls, ceiling, floor, and exterior surfaces in Blender so that their textures could be changed independently in Godot.

I also worked on the initial interior layout, parking lot, surrounding roads, environmental lighting, and placement of assets throughout the map.

## **Interactive Doors**

I created three reusable door implementations:

* Double sliding doors  
* Double swinging doors  
* Single swinging doors

The doors use Area3D nodes to detect whether the player is within interaction range and tweens to smoothly animate their movement.

I made the opening direction and other properties configurable through the inspector so that the doors could easily be reused throughout the store.

## **Procedural Traffic and Parking**

I wanted the environment outside the store to feel alive rather than just having stationary cars in the parking lot.

I implemented a procedural traffic system using Path3D and PathFollow3D nodes. Each parking space has a corresponding path that determines how a vehicle enters and parks.

The TrafficManager handles vehicle spawning and parking availability, while the individual vehicle script handles movement.

When a vehicle is spawned, the system randomly selects an available parking space and immediately reserves it. This prevents another vehicle from being assigned the same space while the first vehicle is still traveling towards it.

Once a vehicle leaves, its parking space can be made available again.

Using predefined paths also allowed me to adjust vehicle routes directly through the Godot editor without having to implement an entire vehicle navigation system.

## **Restocking Boxes**

I modeled the restocking boxes in Blender using three separate components: the main box and its two flaps. This allowed the flaps to be animated independently.

I also worked on the initial pickup and drop mechanic and created animations for the player holding and walking with a box.

The physical box-handling mechanic was later simplified in favor of direct shelf restocking.

## **Power Outage System**

The blackout system was something I introduced to make the horror aspect of the game more interactive. Rather than having the player simply experience random scary events, I wanted them to have some control over the situation and face consequences if they chose to ignore it.

### **Outage Scheduling**

The system is controlled through the LightManager script, which is connected to the game's shift management system.

At the beginning of each shift, the outage counter and scheduling variables are reset. Starting from 3 AM, the store can experience up to two randomly timed power outages.

The system checks whether the shift is active, whether electricity is currently available, and whether the nightly outage limit has been reached before triggering another blackout.

### **Managing the Lights**

The LightManager recursively collects the SpotLight3D nodes under it and stores their original energy values in a dictionary.

When a blackout occurs, their energy values are set to zero. Storing the original values allows each light to return to its original brightness when electricity is restored.

The normal background music is also paused, horror audio begins playing, and an outline around the breaker box becomes visible.

### **Restoring Electricity**

To restore electricity, the player must locate the breaker box, interact with it to open its lid, and then hold the interaction key to complete the repair.

I wanted repairing the electricity to take some time rather than having it be an instantaneous interaction, especially since the player may already be experiencing insanity effects.

Once the repair is completed, the breaker box calls the restoration function in the LightManager.

## **Insanity Mechanic**

If the player takes too long to restore electricity, they gradually begin experiencing insanity.

I wanted insanity to be something the player could experience through changes in the environment rather than just another bar on the HUD.

The effects include:

* Gradual darkening of the environment  
* Floating eyes appearing around the player  
* Distortion of the player's field of view  
* Slower and lower-pitched horror audio  
* Periodic damage to the player

The darkness is controlled through interpolation between the original environmental lighting values and their minimum values.

The floating eyes are instantiated individually with a small delay between each spawn. I originally spawned them simultaneously but noticed a sudden lag when insanity began, so I changed their spawning behavior.

The camera distortion is achieved using a sine function to continuously adjust the player's field of view.

When electricity is restored, the system is designed to remove the eyes, reset the camera and insanity timers, restore the lighting, fade out the horror audio, and resume the normal background music.

## **Safe Zone**

I also wanted to discourage the player from wandering too far away from the store without using invisible walls.

An Area3D surrounds the intended playable area. When the player leaves this area during an active shift, the insanity mechanic begins independently of the blackout system.

Outside the safe zone, the environment darkens much faster and the horror audio becomes distorted.

Returning to the safe zone removes the location-based insanity trigger. This mechanic is separate from the electrical state of the store, meaning that the player can experience insanity outside even when the store has electricity.

## **Audio Design**

For the audio, I wanted there to be a noticeable contrast between normal gameplay and the horror elements of the game.

Relaxing background music plays during normal store operations, making the environment feel relatively comfortable.

During a blackout, this music is paused and replaced with horror audio. As insanity progresses, the pitch\_scale of the horror audio gradually decreases, making it sound slower and more distorted while also extending its duration.

When electricity is restored, the horror audio fades out using a tween and the normal background music resumes.

I also used a dictionary to track active audio tweens so that previous transitions would not interfere with new ones.

## **Optimization and Rendering**

I experimented with different ways of improving the performance of the environment, including using MultiMesh instances for repeated product models.

The initial implementation did not reduce draw calls as expected, so this remains an area for further improvement.

I also worked on adapting the environment from the Forward+ renderer to the Compatibility renderer for browser deployment. This involved adjusting and investigating issues with lighting, textures, transparency, fog, and other visual effects.

## **Assistance and Credits**

I used an LLM to assist with debugging, shader creation, understanding Godot features, and developing optimization tooling.

Third-party models, textures, and audio assets used throughout the environment are listed separately in my credits document.