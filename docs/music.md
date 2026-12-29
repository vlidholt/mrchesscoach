# Music

The game reuses three short pieces from Blocks & Spells: `victory`, `fail` and
`treasure`. Its own songs are still to be made, with the prompts below. **No code has to
change:** put a song into `mrchesscoach_flutter/assets/music/` under its name, start the
app again, and it plays. Until then the menus and games have no music.

| File | Where it plays | |
|---|---|---|
| `menu.opus` | Home and the menus | first |
| `game.opus` | At the board: games, puzzles, drills and reviews | second |

## How to make them

- Use Advanced (Custom) mode in Suno, turn **Instrumental** on and paste the prompt
  into **Styles**. Paste the exclude list into **Exclude** under Advanced Options.
- Both prompts end with the same sentence. It is the one from Blocks & Spells with a
  little more wood and velvet, so the games stay related. Leave it as it is.
- Prefer a take that stays even over one that builds to a climax. In a loop, a climax
  comes back every two minutes.
- The sound effects are in C major, so the music should be in C major or A minor. Suno
  does not always follow the key.
- Loops do not have to be seamless, and short pieces may come out long. Both get cut in
  the project.
- Download WAV if your plan offers it. To be used commercially, the pieces have to be
  downloaded with a paid plan. Make each piece new from its prompt instead of with
  Cover or Remix.

**Exclude, for all pieces:**

```text
vocals, singing, choir, spoken word, drum kit, heavy percussion, bass drops, electric guitar, distortion, synth lead, EDM, trap, lo-fi beats, vinyl crackle, saxophone solo
```

## The prompts

### 1. Menu, the main theme

```text
Elegant and slightly magical main theme for a chess game, A minor turning to C major, 92 BPM, gentle waltz in 3/4. A clever, simple melody that is easy to hum, first on clarinet, then answered by celesta and pizzicato strings, like two players taking turns. An old library at night with a warm lamp, a wooden chess board and a charming teacher who knows a few magic tricks. Witty, warm and inviting. Short intro, even energy, no big climax. Storybook chamber orchestra instrumental with clarinet, upright piano, celesta, pizzicato strings, warm cello and harp, soft shimmering chimes, clean and intimate mix.
```

### 2. Game

```text
Calm background music for deep concentration, A minor, 76 BPM, 4/4. Soft upright piano in a slow, sparse pattern, quiet cello notes held for a long time, now and then a few celesta drops with long pauses between them. Late evening by a fireplace, two people thinking over a chess board, focused, noble and unhurried. Very sparse, steady and unobtrusive from start to end, no build-ups, no strong melody. Storybook chamber orchestra instrumental with clarinet, upright piano, celesta, pizzicato strings, warm cello and harp, soft shimmering chimes, clean and intimate mix.
```

## Later, if you like

These need a few lines of code each.

### 3. Match against another player

```text
Playfully tense background music for a duel of minds, A minor, 100 BPM, 4/4. Sneaking pizzicato strings and bass clarinet, a soft ticking woodblock like a chess clock, short celesta figures that ask and answer. Two clever rivals smiling at each other, focused and mischievous, never dark. Steady pulse from start to end, no build-ups. Storybook chamber orchestra instrumental with clarinet, upright piano, celesta, pizzicato strings, warm cello and harp, soft shimmering chimes, clean and intimate mix.
```

### 4. Checkmate, a win of its own

```text
Very short victory fanfare for a chess game, C major, 116 BPM. Three confident low string notes like three chess moves, then a quick upward harp glissando and a bright five-note melody on clarinet, celesta and light brass, ending on one big sparkling major chord that rings out. Proud, witty and magical, over in ten seconds. Storybook chamber orchestra instrumental with clarinet, upright piano, celesta, pizzicato strings, warm cello and harp, soft shimmering chimes, clean and intimate mix.
```

### 5. The coach wins

```text
Very short, kind melody for a lost chess game, A minor turning to C major, 78 BPM. A bassoon steps softly downward like a king lying down, then a small hopeful clarinet phrase rises at the end, as if to say one more game. Gentle and a little humorous, never sad, over in eight seconds. Storybook chamber orchestra instrumental with clarinet, upright piano, celesta, pizzicato strings, warm cello and harp, soft shimmering chimes, clean and intimate mix.
```

### 6. A trophy

```text
Very short trophy reveal, C major, 108 BPM. Three seconds of curious tiptoeing pizzicato and a rising harp, then a burst of glittering celesta, bells and warm noble horns on a wide major chord. Proud and generous, over in ten seconds. Storybook chamber orchestra instrumental with clarinet, upright piano, celesta, pizzicato strings, warm cello and harp, soft shimmering chimes, clean and intimate mix.
```
