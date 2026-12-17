# Phantomachy
**Already dead. Still Fighting.**

Phantomachy is a local 2-4 player platform fighter made in Godot.

The name "Phantomachy" (a battle of phantoms) was chosen because I wanted it to do something with phantoms, as I was initially just making this for HackClub Phantom, but then it later turned into something I actually care about. 
The game is played on one keyboard, without controllers, and is made to be played with your friends during the school day or at parties, when you don't have a copy of Brawlhalla or Super Smash Bros. on hand, but you do have a computer. The game is a mix of Super Smash Bros/ and Gun Mayhem 2, because you collect guns that drop from the sky and use it to shoot people off the blast zone as each bullet increments their knockback percentage. Throughout the development of this game, I was imagining ways that small actions I take during development could allow future players to find some neat gimmick about the game as they are learning to play.

## How a match works

You start the game by joining on the stage vote screen with any of your direction keys.
You need at least 2 players to start a game. Use your left/right keys to pick the map, use shoot to select a map, or vote for random.
Open the settings menu by pressing ESC or backspace on the map selection screen where you can determine the amount of **lives** (1-9) and **screen shake**.
After that, you pick a fighter, use shoot to ready up, and down to unready.
Press ESC or backspace on the character select screen to return to map selection.

Everyone starts with a pistol, with random crates containing guns falling from the sky. The potential weapons are **SMG, Shotgun, Sniper, and Minigun**. 
Damage % goes up as you get hit. The higher it is, the more knockback you take.
The last phantom with lives left wins.
The super meter fills both from damage you deal *and* damage you take.
Pause (ESC / Backspace) during a game to **Resume, Restart, or go Back to Select**. 
After a match, you can rematch on the same map (or a Random map if that was voted for).

Me personally, I love it when two players have one life left and it all comes down to a high-stakes one versus one, with the other two players watching in awe in the back.

## Controls

All four players share one keyboard:

| Player | Left / Right | Jump | Down | Shoot | Super |
|---|---|---|---|---|---|
| P1 | A / D | W | S | Q | E |
| P2 | ← / → | ↑ | ↓ | . | / |
| P3 | J / L | I | K | U | O |
| P4 | F / H | T | G | R | Y |

- **Jump:** Hold to jump higher. Each fighter has a variable amount of available jumps.
- **Down:** Fall faster or drop through platforms (not the floor, fortunately 😅).
- **Shoot:** Fires your weapon.
- **Super:** Use this when your super meter is full.
- **Esc/Backspace:** pause (in a match) / settings (on stage vote).

## Fighters

- Flint: The default character. The first one you'd unlock in most games (and first one made in our case), but in this one we've changed his title to 'All-rounder', which, in my opinion, is not much better.
- Rush: The speedster. Is faster and has a dash-based super. Ooooh and do I have a story for this guy. While making his super, I knew I wanted to have a dash, and while trying to make it pierce, I somehow made him drag enemies off the stage. Then, I realized that I could give him an extra jump (from 2 to 3) and make it so that he falls down with his opponent, with the person with more jumps typically winning.
- Tomb: The tank. He was based off of, specifically Slate from Knowkout (a Smash-type game that was made at a hackathon I went to, which actually gave me the inspiration for this game: [LINK](https://devk67.itch.io/knowkout)). I just imagined Tomb's super, and the first thing that came to mind was a big smash. So that's what I did.
- Snare: The only female phantom on this roster (for inclusivity purposes), although Rush's gender isn't confirmed. She is based off of the vines that grow in her home map, the graveyard, but lore comes later.

| Fighter | Role | Jumps | Super | Facts |
|---|---|---|---|---|
| Tomb | Heavyweight | 2 | Shield Quake | slowest; takes the least knockback (0.8×). Super: hops then slams down. The farther he falls, the harder the quake launches people nearby |
| Flint | All-rounder | 2 | Frost Wave | normal stats (1.0×). Super: big slow piercing ice projectile you can combo off |
| Rush | Speedster | 3 | Blitz Slash | fastest; takes more knockback (1.15×). Super: dash slash that carries the enemy, then an explosion. Off-stage it becomes a kamikaze: Rush drags them down and risks his own life |
| Snare | Floater | 4 | Root Whip | floaty, low gravity, takes 1.1× knockback. Super: long whip that roots the first enemy it hits for 1.5 s |

My personal favorite is Snare, because of her survivability and rooting, allowing for the target's % to easily build up, and then with one good sniper shot.... They're dead. But I do typically cycle through phantoms to counterplay the map.

## Stages

Colosseum · Altar · Graveyard · Manor · Bell Tower (or vote **Random**)

The Colosseum was the first map made and where it all started. It is the classic floor with 3 platforms, the middle one the highest.
Altar was made for 1v1s in mind, with no platforms at all.
Graveyard was supposed to be an inversion of the Colosseum, with the side platforms raised and the center platform lowered. Yet, I felt the need to add 2 tombstones for cover (don't ask me why this isn't Tomb's home, I still don't know).
Manor is this beautiful haunted castle, but don't spend too long staring at the watching eyes and thundering windows, because you still can get shot off.
Bell Tower is this huge, imposing tower with a majestic bell at the top, slowly swaying in the wind. It consists of zig-zagging platforms.


## Lore
and we are **finally** at my favorite section, LORE!

So the Colosseum is a neutral ground where these four phantoms are forced to fight for godly entertainment, over and over, so much that they would rather die again.
Tomb is from the Bell Tower, and died at the top when the bell fell on him at exactly 10:07 AM (its just the time the clock was made, no specific reason).
Snare is a groundskeeper who died tangled in the vines of the graveyard she guarded, lost and abandoned, waiting for time to discover her body.
Rush was a sacrificial runner (Maze Runners reference) who was supposed to be sacrificed as a cultist ritual, but before he died, he threw the priest down into the pit he would soon fall into.
Flint was a house knight who drowned in the flooded cellar, abandoned by his master.

## Play it
**Web (itch.io):** [itch.io link](https://4lloy.itch.io/phantomachy)

## Credits
- Sprites were made using a python program, with the original concept art (emphasis on the *concept*) coming from ChatGPT, but it is no longer used.
- Stage art was made by Tungsten
- Heavy inspiration taken from Gun Mayhem 2, Super Smash Bros., Arena by theChAOTiC (https://scratch.mit.edu/projects/139025103/) and knowkout by devk67 (https://devk67.itch.io/knowkout)
