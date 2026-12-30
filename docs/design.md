# Mr. Chess Coach: design

The chess game in the universe of Blocks & Spells (`../blocks`). It should be clear that the
same studio made it, and it keeps a character of its own: classy, a bit blocky, a bit magical.

## Decisions (agreed with Viktor, 29 December 2026)

| Topic | Decision |
| --- | --- |
| Coaching | The coach's gameplay and AI stay as they are. Only graphics and effects change there |
| Colours | The current ones stay: onyx, walnut, ivory and gold |
| Board | 2D only, seen from above (decided 29 Dec 2026, instead of a switch between 2D and 3D). The pieces are blocky, rendered in Blender ahead of time, and easy to read: a thin dark edge on both (decided 30 Dec 2026, before that ebony had a light rim). The 3D pieces appear on the start screen, in some effects and in the icon, also rendered ahead of time. Reading the board comes before everything else |
| Pieces | Simple: no gold and no collar ring. All ivory or all ebony, told apart by shape and facets. The board keeps its gold inlay |
| Background | No painted scenery behind the game: the board takes most of the room. Generated art is fine for loading screens and the like |
| Coach | A low-poly 3D character, modelled and rigged in Blender, rendered as smooth moves between moods. Recognisable: grey hair, glasses, navy suit, red bow tie. Has to look really good; if Blender does not get there, video from today's art |
| Layout | Phones, tablets and desktop, portrait and landscape. Nothing scrolls except menus |
| Offline | The game only works online (the engine and rules are under the GPL and stay on the server). Without a connection a card with the coach says so, tries again by itself, and goes away when we are back |
| Saving | Guests are invited to sign in where they have something to lose: on the progress page, when they win, after the last rules lesson, and now and then after puzzles (five solved in a row). Never in the way of playing |
| Beginners | 15 short lessons on the rules. The first tap on Play asks once whether you have played before, so experienced players skip them |
| Sign-in | None until someone plays another player. Signing in also saves the progress and brings along what a guest has done |
| Puzzles | Only checkmates, as a saga (decided 30 Dec 2026): pick a difficulty, then play its levels one after the other, with up to 3 stars each. No list of levels. The number of moves changes from level to level and is always written large. A level can be skipped and played later. Tactics are practised under Learn, your own mistakes from the review of a game |
| Progress | Only shows how it went: trophies, numbers, the latest games, charts. Nothing there suggests or starts something else |
| Moves in the text | Marked in blue in everything the coach says. A tap or the mouse shows them on the board as an arrow; a square is underlined and lights up |
| Multiplayer pace | Live with a clock (3, 10, 30 minutes) and relaxed with 3 days per move. A rating for each pace |
| Opponents | Friends by one invitation link (also as QR code and share button), and a quick match near one's rating. After about 30 seconds without a match: the coach or an invitation |
| Talking | Free text chat with invited friends, ready-made reactions with everyone else. With reporting and blocking |
| Rewards | Stars, trophies, daily streaks and ratings. No coins and no lives |
| Coach trophies | Only for beating the coach without help or undo: no hint, threats, question to the coach, shown best move, retry or undo in that game. The server keeps track, and the game shows while it is still possible |
| Logo | Viktor's drawing (`art/logo/logo.svg`), used exactly as it is, with the light-trail reveal of Blocks & Spells |
| Sound | Reuse effects and stingers from Blocks & Spells where they make sense, list the missing ones, write Suno prompts for the music |
| Platforms | Web, Mac and iPhone |
| Address | https://mrchesscoach.com (30 Dec 2026). Invitations link there, and open in the Mac or iPhone app where it is installed. The old address keeps working, as browsers store a guest's progress by address |
| First visit on the web | All pictures come before the game opens, behind the loading bar, so none turns up late (30 Dec 2026). A longer first start is fine for that |
| Marks on the board | Plain round gold dots for free squares and round gold rings for captures, no bevels (30 Dec 2026) |
| Checkmate | The king stays standing (30 Dec 2026) |

## Look of the interface (agreed 29 December 2026)

- More grown-up than the other games: common mobile patterns (tab bar at the bottom, rail on wide screens,
  sheets), light on bevels, no golden frames. Cute icons and effects stay.
- Large buttons have a small bevel, with enough light behind them to see it. Small ones are flat.
- Standard icons for buttons and tabs, filled when selected and outlined otherwise. Picture art for the flame,
  trophies, stars and cards.
- System font for all text, also in the tab bar. The lettering is for titles and large buttons.
- Phones: logo at the top left, a tight column with settings, trophies and streak at the top right, the counters
  aligned to the left. A soft shadow over the tab bar when a list runs under it.
- Start screen: you sit opposite the coach at the table in his library (a painted picture in our colours, the
  same behind the puzzles page). The logo shines once in a while, not all the time. From there the camera flies to
  the board.
- The puzzles page has its own logo (ours, with PUZZLES in teal jigsaw pieces below it, which do not move) and
  its own film of the coach, thinking over a beaten king.
- Screens change with a short fade, nothing flies past. The logo is one and the same on Play and Puzzles: it glides
  to its place on the other page and is never gone in between (`widgets/logo_stage.dart`).
- A page shows what the lobby has already, at once, and does not ask for it again.
- The interface always lies on top of the scene.
- The coach is never on the screen twice, also not behind a dialog. The pointer of a bubble points at him.
  He sits at the left, his words to the right of him and never above him, both within the width of the board. He
  is small enough to leave them room.
- Pieces on the board are flat side views with room below them and a small drop shadow.
- The coach stays close to the drawings in `reference/`: mouth flat at the top, straight teeth, natural shoulders,
  arms and hands, resting poses. No handkerchief.

## What Viktor tends to ask for (from the chats of the other games)

- Nothing flat: bevels, highlights, rim light, reflections, depth. Effects are trails and streaks, not lone dots.
- But not overdone: no messy backgrounds, starbursts, thick outlines, hard shadows or repeated texts.
- One large headline per screen. Few words, no exclamation marks in buttons or the interface.
- Text and icons optically centred, equal margins, neighbours of equal height, room at the screen edges.
- Everything matches: outline, shadow and light (upper left) are the same on every picture.
- Something always moves a little, irregularly. No flicker, stutter or sharp edge in a reveal.
- Never use an element before it has been explained. Test players must understand it without help.
- Loading on the web is fast and looks alive. No keychain prompt at the start on a Mac.
