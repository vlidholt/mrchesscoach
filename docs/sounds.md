# Sound effects

`mrchesscoach_flutter/lib/audio/sfx.dart` plays them. Most come from Blocks & Spells,
so the two games sound like one family. The game works without the missing ones: a
reused sound stands in for each.

## Reused from Blocks & Spells

| File | Where it plays |
|---|---|
| `logo` | The logo appears |
| `button` | Every button |
| `pick` | A piece is picked up |
| `place_1`, `place_2`, `place_3` | A piece is set down, twice for castling |
| `crate` | Together with `place`, a piece is captured |
| `bell` | Check. Also when your own time gets short |
| `gem` | A hint, a best move |
| `prism` | A great move |
| `power_create` | A brilliant move, a pawn is promoted |
| `mystery` | A mistake |
| `invalid` | A blunder, a wrong puzzle move |
| `clear_1` to `clear_8` | Right moves in a row in puzzles and drills, a rising scale |
| `star_1`, `star_2`, `star_3` | The stars of a puzzle |
| `firework_1`, `firework_2` | Fireworks after a win |
| `chest` | An opponent is found or joins |
| `popup` | A chat message arrives |

The stingers are reused as well: `victory` (a game is won or drawn, a puzzle or a drill
is solved), `fail` (a game is lost) and `treasure` (a trophy is won).

## Missing: to record

Everything here sounds acceptable with the stand-in, but would be better with its own
recording. The first two matter most.

How to make them in Suno: choose **Sounds**, then **One Shot**, and leave BPM and key
empty. Suno returns two takes for a prompt. Pick the one that starts at once and has
the least echo. Length, volume and silence at the ends are fixed in the project. Use
the file names below.

**`piece_1`, `piece_2`, `piece_3`**: a piece is set down (stand-in: `place`)

```text
Single chess piece set down firmly on a thick wooden chess board, heavy carved wood with a felt base, warm deep knock, very short, close-up, dry, no reverb
```

**`capture_1`, `capture_2`**: a piece hits another one off the board (stand-in: `crate`)

```text
Wooden chess piece knocking another wooden chess piece over, one crisp hard clack followed by a short hollow tumble on a wooden table, half a second, close-up, dry
```

**`slide`**: castling, the rook slides past the king (stand-in: `place`, twice)

```text
Heavy wooden chess piece with a felt base sliding quickly across a wooden board and stopping with a soft knock, half a second, close-up, dry
```

**`king_falls`**: checkmate, the king tips over (stand-in: none)

```text
Large wooden chess king tipping over slowly and falling on a wooden board, one heavy knock, then it rolls a little and comes to rest, one and a half seconds, close-up, dry
```

**`tick`**: every second of your last ten in a timed match (stand-in: none)

```text
Single tick of an old mechanical wooden chess clock, soft and precise, very short, close-up, dry
```

**`clock`**: your own time gets short (stand-in: `bell`)

```text
Small brass desk bell of an antique chess clock struck once, clear and polite, not alarming, one second, dry
```

**`message`**: a chat message arrives (stand-in: `popup`)

```text
Small soft wooden pop like a cork, friendly, slightly rising pitch, very short, dry
```

**`joined`**: an opponent joins (stand-in: `chest`)

```text
Heavy door knocker, two friendly knocks on an oak door, then a short warm shimmer of small chimes, one second, no music
```

**`offer`**: a draw or a rematch is offered (stand-in: `popup`)

```text
Two gentle marimba notes going up like a polite question, half a second, warm, dry
```

## The coach

He has no voice. A few small sounds without words would bring him to life. They should
play rarely.

**`coach_hm_1`, `coach_hm_2`**: he thinks

```text
Middle-aged man making one short thoughtful hum with closed mouth, warm and friendly, curious, half a second, no words, dry
```

**`coach_laugh`**: a brilliant move, or you beat him

```text
Middle-aged man with a short warm chuckle, delighted and kind, cartoon character, one second, no words, dry
```

**`coach_oh`**: a blunder

```text
Middle-aged man making one short surprised sympathetic "oh", kind not mocking, cartoon character, half a second, dry
```
