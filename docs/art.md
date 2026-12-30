# Art contract

Everything drawn is made by a script in `art/` that can be run again (headless Blender, Python).
Change the script, not the picture. Finished files go to `mrchesscoach_flutter/assets/`. Look at
`../blocks/art` for tools (`blender/hd_kit.py`, `ui/`, `blender/shade.py`, `shade_sheets.py`): copy
what is needed into `art/`, never change that repository.

## Look

Low-poly with purpose: big planes, crisp bevels, a thin rim of light along the edges. Rich materials
(ivory, ebony, walnut, polished gold). Classy, a bit blocky, a bit magical. Light comes from the
upper left, key slightly warm, rim cool. Shadows are ink `#0B0A09`, soft, never hard. No black
outlines, no starbursts, no dots of glitter baked into pictures. Everything must match: the same
gold, the same bevel, the same shadow.

| Role | Colours |
| --- | --- |
| Onyx: ground, panels | `#0B0A09`, `#15130F`, `#1E1B16`, `#2A261F` |
| Walnut: board frame, dark squares, panel wood | `#3A2119`, `#5C382A`, `#7A4E3A` |
| Ivory: light squares, white pieces, text on dark | `#F3EAD7`, `#FBF4E4`, shade `#D9CBAE` |
| Gold: rims, stars, trophies, magic | deep `#8A5E1E`, main `#D4AF6A`, bright `#F2CF7E`, light `#FFF0C4` |
| Bow tie red: the coach's accent, danger | `#A81E2C`, light `#E0525A` |
| Emerald: only the main action ("Play") and good moves | deep `#0F5A3A`, main `#1F9A5E`, light `#7FE0A8` |
| Suit navy: the coach, second accent | `#1C2742`, light `#4A6396` |
| Magic: light trails and glows | gold `#FFD88A` with moon blue `#9CC4FF` beside it |

The font is Alegreya (as in Blocks & Spells); only the logo has letters of its own.

## Pieces and board

- `images/pieces/{w,b}{k,q,r,b,n,p}.webp`: the pieces on the board, 320x320, transparent. Rendered from the
  front and a little above, made for reading at 40 px: large heads, strong silhouettes. A thin dark
  contour keeps them apart from the squares, black on ebony and walnut on ivory (`finish_flat.py`). Check
  changes on both kinds of square in `art/previews/board_2d.png`, which also shows them small and in grey.
  All ivory or all ebony, no gold. Feet on the same line, sizes graded king to pawn.
- `images/board.webp`: the board from straight above, 2048x2048.
  The squares reach from 5.5 % to 94.5 % of the picture on both axes, exactly.

- `images/pieces/film/{w,b}{k,q,r,b,n,p}.webp`: the 3D piece turning head over heels, 16 frames in 4 x 4 cells
  of 176 px, for captures. Made by `tumble.py` and `finish_tumble.py`, drawn by `lib/board/piece_film.dart`.

The 3D set itself is not in the app. It is the source for the start screen, effects and the icon, which are
rendered ahead of time:

- `art/models/{pawn,knight,bishop,rook,queen,king}.glb`: 1 square = 1.0 unit, foot centred on the origin,
  +Y up, front towards +Z. Blocky and faceted (flat shading, 8-sided bodies), at most 1,500 triangles,
  silhouettes that can never be confused. A piece is one material from foot to head: no gold, no
  collars or bands. One material, `body`, in white, to be coloured where it is used. `COLOR_0`
  holds baked occlusion. King and knight lean back a little to be read from above, so do not turn
  the pieces of the far side round.
- `art/models/board.glb`: 8x8 squares of 1.0 centred on the origin, top of the squares at y = 0, walnut frame
  with a thin gold inlay, room on the frame for the coordinates (drawn by the app). Materials `light`,
  `dark`, `frame`, `inlay`. Squares slightly bevelled.

## Coach

- `images/coach/<clip>.webp` and `coach.json` in the format of the fox and the Shade: head and
  shoulders, transparent, cells of 320x320, 24 fps. `neutral` has an idle loop and a blink; every mood has
  in, loop and out; `talk` is a mouth loop that starts and ends in neutral.
- Moods: `happy`, `laughing`, `thoughtful` (hand at the chin), `surprised`, `proud` (a slow nod), `wince`
  (a blunder hurts), `talk`.
- `images/opposite/`: the first page, "you sit opposite Mr. Chess Coach" (`art/coach/opposite.py`,
  `opposite_pack.py`). One camera for everything, so the pictures lie on top of each other: `chair`, `table`,
  `pieces` (the board), `him` and his loop `him_idle` (cut to his box). `flight.webp` holds 20 frames of the
  camera rising until the board fills the square exactly as `board.webp` does; the game opens with it.
- `puzzle_desk`, `puzzle_him`, `puzzle_him_idle`: the same for the puzzles page, chin in hand over a beaten king
  (`art/coach/puzzle_hero.py`, `puzzle_hero_pack.py`; the numbers for placing it are in `widgets/puzzle_hero.dart`).
- `library_wide` and `library_tall`: his library behind both. Made with Magnific from our colours
  (`art/library/{wide,tall}.png`), `art/library/pack.py` lets their edges run out into the dark.

## Interface (`images/ui/`)

Buttons, cards, sheets, switches and tabs are drawn by the app (`widgets/surface.dart`, `buttons.dart`):
flat surfaces with soft corners and a thin line, no bevels and no golden frames. Pictures are only for
what should be cute: `star_on/off`, `star_big_on/off`, `flame`, `check`, `glow_soft`, and
- `trophy_1..8.webp`: one per strength of the coach (Novice to Grandmaster), each a chess piece on a plinth,
  richer from pawn to a crowned king among stars. Clearly different outlines. The same picture dimmed is
  the locked one, so no extra file.
- `checkmate.webp`: the winning king and the beaten one at his feet (`art/ui/checkmate.py`), with a light rim, as
  it is shown small on dark ground.
- `flame.webp`: painted by `art/ui/flame.py`, smooth and glossy. The one picture without facets, as fire has none.
- `play_coach`, `play_friend`, `progress` (three bars) icons, 256 px.
- Kings that lie down or are seen from the side are `straight_king` in `art/pieces/shapes.py`: the cross of the
  others leans back for the camera above them, and would look broken off.

## Logo (`images/ui/`)

`logo.webp` and `logo_trace.webp/.json` (the light trails that draw it), both made from Viktor's drawing
`art/logo/logo.svg` by `art/logo/build.sh`. The drawing is used exactly as it is: its letters are Eczar and
Molle adjusted by hand (narrowed, tightened, thickened), so the name must never be set again in the fonts.

`puzzles_tag.webp`: PUZZLES in jigsaw pieces of teal enamel, for below the logo. Set in Eczar
(`art/logo/Eczar.ttf`, SIL Open Font License) by `art/logo/puzzles.py`.

## For links (`mrchesscoach_flutter/web/`)

`share.jpg` and `share_invite.jpg` (1200 x 630) are what chats and social media show with a link to the game and with
an invitation: the coach at his board, the logo, one line. Made by `art/share/share.py` from the pictures above. The
words beside them are in `web/index.html`, and those for invitations in `lib/src/web/invitation_preview.dart` of the
server. They sell the coaching, the learning and playing friends, and never mention how many puzzles there are.
