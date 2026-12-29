# Mr. Chess Coach: design

The chess game in the universe of Blocks & Spells (`../blocks`). It should be clear that the
same studio made it, and it keeps a character of its own: classy, a bit blocky, a bit magical.

## Decisions (agreed with Viktor, 29 December 2026)

| Topic | Decision |
| --- | --- |
| Coaching | The coach's gameplay and AI stay as they are. Only graphics and effects change there |
| Colours | The current ones stay: onyx, walnut, ivory and gold |
| Board | 2D only, seen from above (decided 29 Dec 2026, instead of a switch between 2D and 3D). The pieces are blocky, rendered in Blender ahead of time, and easy to read: a thin light rim on ebony, a thin dark edge on ivory. The 3D pieces appear in transitions, in some effects and in the icon, also rendered ahead of time. Reading the board comes before everything else |
| Pieces | Simple: no gold and no collar ring. All ivory or all ebony, told apart by shape and facets. The board keeps its gold inlay |
| Background | No painted scenery behind the game: the board takes most of the room. Generated art is fine for loading screens and the like |
| Coach | A low-poly 3D character, modelled and rigged in Blender, rendered as smooth moves between moods. Recognisable: grey hair, glasses, navy suit, red bow tie. Has to look really good; if Blender does not get there, video from today's art |
| Layout | Phones, tablets and desktop, portrait and landscape. Nothing scrolls except menus |
| Sign-in | None until someone plays another player. Signing in also saves the progress and brings along what a guest has done |
| Puzzles | Checkmate in 1, 2, 3 and 4+ come first, each with numbered levels, up to 3 stars and one big Play button. Below: Daily puzzle, Tactics, Your mistakes. Always say who moves and what wins |
| Multiplayer pace | Live with a clock (3, 10, 30 minutes) and relaxed with 3 days per move. A rating for each pace |
| Opponents | Friends by one invitation link (also as QR code and share button), and a quick match near one's rating. After about 30 seconds without a match: the coach or an invitation |
| Talking | Free text chat with invited friends, ready-made reactions with everyone else. With reporting and blocking |
| Rewards | Stars, trophies, daily streaks and ratings. No coins and no lives |
| Coach trophies | Only for beating the coach without help or undo: no hint, threats, question to the coach, shown best move, retry or undo in that game. The server keeps track, and the game shows while it is still possible |
| Logo | Viktor's drawing (`art/logo/logo.svg`), used exactly as it is, with the light-trail reveal of Blocks & Spells |
| Sound | Reuse effects and stingers from Blocks & Spells where they make sense, list the missing ones, write Suno prompts for the music |
| Platforms | Web and Mac are polished and tested now |

## What Viktor tends to ask for (from the chats of the other games)

- Nothing flat: bevels, highlights, rim light, reflections, depth. Effects are trails and streaks, not lone dots.
- But not overdone: no messy backgrounds, starbursts, thick outlines, hard shadows or repeated texts.
- One large headline per screen. Few words, no exclamation marks in buttons or the interface.
- Text and icons optically centred, equal margins, neighbours of equal height, room at the screen edges.
- Everything matches: outline, shadow and light (upper left) are the same on every picture.
- Something always moves a little, irregularly. No flicker, stutter or sharp edge in a reveal.
- Never use an element before it has been explained. Test players must understand it without help.
- Loading on the web is fast and looks alive. No keychain prompt at the start on a Mac.
