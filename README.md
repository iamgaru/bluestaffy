# Blue Staffy

<p align="center">
  <img src="docs/banner.png" alt="Blue Staffy" />
</p>

A Minecraft mod that adds the Blue Staffordshire Bull Terrier as a tameable companion — with its own personality, behaviours, and that unmistakable Staffy energy.

Available for **Fabric** and **NeoForge** on Minecraft **26.3**.

---

## What's in the mod

### Appearance
- [x] Custom entity model — Staffy proportions (wide skull, rose ears, barrel chest, short thick legs, stub tail)
- [x] Blue-gray texture with white chest blaze and small dark eyes
- [x] Baby/puppy variant via `BabyModelTransform`
- [ ] Proper Blockbench-quality texture
- [ ] Collar variants

### Behaviours

#### Zoomies
The signature behaviour. Triggers in three situations:

| Trigger | Duration |
|---|---|
| Fed cooked steak while under full health | **14–18 s** + excited barking |
| Fed any other wolf food while under full health | 6–9 s |
| Owner right-clicks to unsit the dog | 3–5 s |
| Dog exits water onto solid ground (post-bath sprint) | 3–5 s |

While zooming the dog sprints at **2.5× normal speed** in tight, erratic arcs (direction changes every 5–7 ticks). Zoomies override all other goals — sit, follow, wander, and attack — at priority 0. A wolf bark/growl plays the moment they start.

**Cooked steak bonus:** triggers a burst of three barks at the moment of feeding, then the dog barks every 1.5–3 s throughout the run.

**Collision damage:** anything the Staffy runs into while zooming (mobs, players, armour stands) takes **1.5 damage** (¾ heart). A 1-second cooldown prevents hitting the same target every tick.

#### Other behaviours
- **Idle head tilt** — while standing still the head tilts side-to-side with smooth ease-in/ease-out. Three variations cycle randomly (~8 s period, stops the moment the dog moves):
  - *Single tilt* (~50%) — tilts to one side, holds, returns to centre
  - *Sweep* (~25%) — tilts to one side then flows continuously through to the other without stopping
  - *Quick-then-slow* (~25%) — snaps to one side, then drifts at a slightly slower speed to the other
- **Napping** — when tamed and sitting quietly the dog will doze off (15–45 s sessions). While asleep:
  - Head droops forward with a gentle breathing rise-and-fall
  - Occasional sighs play at random pitch (high, low, mid — unpredictable, like a sleeping dog)
  - Periodically (every 35–55 s) the dog flops to its side for 12–18 s with a deeper settling sigh as it goes down, then rights itself again
- **Resting whimper** — occasional soft whimper while sitting (~25 s average gap).
- **Idle oink/snort sounds** — Staffies are notorious snorters.
- Taming, sitting, following, and loyalty (inherited from Wolf)

### Roadmap
- [ ] Excited greeting — mini-zoomie when owner comes close (goal exists, not yet active)
- [ ] Unique idle animations (wiggle bum)
- [ ] Sounds (growls, excited barking)
- [ ] Puppy variant (model layer exists; texture and behaviour pending)
- [ ] Toy interactions
- [ ] Named dog support

---

## Vanilla edition (no mods needed)

Blue Staffy also ships as a **data pack + resource pack** for plain Minecraft 26.3: no Fabric, no
NeoForge, and friends can join a LAN world without installing anything but the resource pack.
In this edition the Blue Staffy is a custom **wolf variant**, so it uses the wolf's body shape and animations
(the custom Staffy model and head-tilt/flop animations need the mod).

| File | Goes in | Who needs it |
|---|---|---|
| `bluestaffy-datapack-<version>.zip` | `saves/<world>/datapacks/` | The world (host) |
| `bluestaffy-resourcepack-<version>.zip` | `resourcepacks/`, then enable it in Options → Resource Packs | Every player (otherwise the Staffy shows as a missing texture) |
| `bluestaffy-demo-world-<version>.zip` | Unzip into `saves/` | Anyone who wants to try it — packs are built in |

**Getting a Blue Staffy**
- Spawns naturally in **forests** (about half the wolves in newly generated forest chunks)
- Rename any wolf **"Blue Staffy"** or **"Staffy"** with a name tag and it becomes one
- `/function bluestaffy:give_egg` gives a Blue Staffy spawn egg; `/function bluestaffy:summon` spawns one where you stand

**Behaviours** (run by the data pack, so everyone in the world sees them)
- Zoomies: cooked steak while hurt (14–18 s, triple bark, barks throughout), other meat while hurt (6–9 s),
  told to stand up (3–5 s), out of the water onto dry land (3–5 s), owner returns after 30 s+ away (2–3 s).
  ~2.5× speed, erratic turns every 5–7 ticks, hops up blocks, 1.5 bump damage per target per second
- Steak at full health: an excited triple bark, no zoomies
- Snorts (pig snort) as its idle sound, plus the pug-ish "puglin" wolf voice for whines, growls and pants
- Sitting: soft whimpers; after 15 s it dozes off with sleepy sighs at random pitches
- Slate-blue coat with a white chest blaze and white toes (wild, tame, angry and puppy textures)

```bash
make packs          # build/packs/bluestaffy-{datapack,resourcepack}-<version>.zip
make demo-world     # build/packs/bluestaffy-demo-world-<version>.zip (generates a world with a vanilla server)
make deploy-packs   # install on DEPLOY_HOST: resource pack, data pack into DEPLOY_WORLDS (backed up first), demo world
```

Source lives in `vanilla/`. The coat textures are generated from vanilla's Ashen wolf by
`vanilla/tools/gen_textures.py` (re-run it after tweaking colours; edit the PNGs directly for hand-painted changes),
and `vanilla/tools/preview.py` renders a quick 3/4 preview of a coat without starting the game.

---

## Installing the mod

### Fabric

1. Install **Fabric Loader 0.20.1** for Minecraft 26.3 via the [Fabric Installer](https://fabricmc.net/use/installer/)
2. Drop **Fabric API 0.167.0+26.3** and **Architectury API 22.1.7 (Fabric)** into your mods folder
3. Drop `bluestaffy-<version>.jar` into your mods folder

```bash
make build-fabric   # produces fabric/build/libs/bluestaffy-1.0.0.jar
```

### NeoForge

1. Install **NeoForge 26.3.0.118** — download the installer from [neoforged.net](https://neoforged.net/) and run it:
   ```
   java -jar neoforge-26.3.0.118-installer.jar
   ```
2. Drop **Architectury API 22.1.7 (NeoForge)** and `bluestaffy-<version>.jar` into your mods folder

```bash
make build-neoforge   # produces neoforge/build/libs/bluestaffy-1.0.0.jar
```

### Mods folder location

| OS | Path |
|---|---|
| macOS | `~/Library/Application Support/minecraft/mods/` |
| Windows | `%APPDATA%\.minecraft\mods\` |
| Linux | `~/.minecraft/mods/` |

Create the `mods/` folder if it doesn't exist, then launch Minecraft with the correct loader profile and click Play.

To spawn one in Creative mode:
```
/summon bluestaffy:blue_staffy
```
Or find the spawn egg in the **Blue Staffy** creative tab (NeoForge) or the Spawn Eggs tab (Fabric).

---

## Development setup

### Requirements
- Java 25
- [IntelliJ IDEA](https://www.jetbrains.com/idea/) (recommended) or Eclipse

### Commands

```bash
make build            # compile and package both Fabric and NeoForge JARs
make build-fabric     # Fabric JAR only
make build-neoforge   # NeoForge JAR only
make run-fabric       # launch Fabric client for live testing
make run-neoforge     # launch NeoForge client for live testing
make clean            # wipe build artefacts
make jar-fabric       # build and print the Fabric JAR path
make jar-neoforge     # build and print the NeoForge JAR path
make deploy           # build Fabric JAR and copy it + Fabric API + Architectury to a remote instance over SSH
make help             # list all targets
```

`make deploy` defaults to the `minemac` SSH host and its official Minecraft Launcher game dir; override with
`make deploy DEPLOY_HOST=<host> DEPLOY_MC_DIR="<game dir>"`. Run `make deploy-setup` once first to add a Fabric
Loader installation to that launcher. Deploy replaces only the `bluestaffy-*`, `fabric-api-*` and `architectury-*`
jars in the `mods/` folder.

---

## Project structure

```
common/src/main/java/ai/gamu/bluestaffy/
  BlueStaffy.java              # Mod initialiser — registrations, MOD_ID
  entity/
    BlueStaffyEntity.java      # Dog entity — zoomies triggers, sounds, collision damage
    goal/
      ZoomiesGoal.java         # AI goal: 2.5× speed erratic sprint, priority 0
      NapGoal.java             # Napping detection helper
      GreetOwnerGoal.java      # Reserved: greeting mini-zoomie (not yet active)
  client/
    model/
      BlueStaffyModel.java     # Custom entity model + idle head tilt animation
    renderer/
      BlueStaffyRenderer.java  # Entity renderer
      BlueStaffyRenderState.java
  registry/
    ModEntities.java           # Entity type registration
    ModItems.java              # Spawn egg + item registration
    ModBlocks.java             # Block registration

fabric/src/main/java/ai/gamu/bluestaffy/fabric/
  BlueStaffyFabric.java        # Fabric mod initialiser (ModInitializer)
  client/
    BlueStaffyFabricClient.java # Fabric client initialiser (ClientModInitializer)

neoforge/src/main/java/ai/gamu/bluestaffy/neoforge/
  BlueStaffyNeoForge.java      # NeoForge @Mod entry point + creative tab
  client/
    BlueStaffyNeoForgeClient.java # NeoForge client event subscriber

common/src/main/resources/assets/bluestaffy/
  textures/entity/             # Entity skin (64×64, blue-gray + white chest blaze)
  textures/item/               # Spawn egg texture
  models/                      # Item + block models
  items/                       # Item definitions (26.x format)
  blockstates/                 # Block state definitions
  lang/en_us.json              # Translations
```

---

## Tech stack

| | |
|---|---|
| Minecraft | 26.3 |
| Fabric Loader | 0.20.1 |
| Fabric API | 0.167.0+26.3 |
| NeoForge | 26.3.0.118 |
| Architectury API | 22.1.7 |
| Language | Java 25 |
| Build tool | Gradle 9.7 + Architectury Loom 1.17 (no-remap) |
| Mappings | None — Minecraft 26.x ships unobfuscated |

---

## Notes for contributors

- Entity model work is done in [Blockbench](https://www.blockbench.net/) — export as a Java entity model
- `BlueStaffyEntity` extends `Wolf`, giving taming, pathfinding, and sitting for free. Custom behaviours are added as AI goals
- All entity logic lives in `common/` — neither the `fabric/` nor `neoforge/` modules touch game behaviour
- Item models use the `assets/<mod>/items/` definition format alongside traditional `models/item/` files
- Run `make run-fabric` or `make run-neoforge` to test in-game — no need to install the mod separately

---

## License

All Rights Reserved — [iamgaru](https://github.com/iamgaru)
