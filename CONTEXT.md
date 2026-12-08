# Domain glossary

Terms used in code, tests, specs and tickets. Code is in English; the UI is
in French.

| Term | Meaning | UI (fr) |
| --- | --- | --- |
| **Account** | Optional sign-in (email and password, or Google) that keeps the device's players and sessions, synced to its other devices. An account owns its players; a friend's games stay in the account of the phone they played on. | compte |
| **Player name** | Not unique: two players (local, friend or own) may share a name; ids tell them apart (ADR 0012, amended 2026-12-08). Only an empty name is refused. | joueur |
| **Own player** | The player who is the person signed in to an account. Its id is bound to the account on the server once (`claim_own_player`) and it never changes: nothing merges players by name any more, and adoption by name needs exactly one player of that name (ADR 0012, amended 2026-12-08). Until the friends migration is applied to the hosted project (ticket 17) the server cannot bind it. | vous |
| **Friend** | Another account linked to mine after one entered the other's **friend code** and the other accepted. On my devices a friend is a catalog player whose id is the friend's own player; a session I record with them is shared with them, if both were friends when it was saved (ADR 0012). Either side may **remove** the friend: sessions already shared stay on both sides, later ones are not shared, and the friend becomes a local player again. | ami, Retirer |
| **Friend request** | Someone entered my friend code; I accept ("Accepter") or refuse ("Refuser"). Sending one is limited to 10 attempts an hour, wrong codes included. A wrong or replaced code says "Code inconnu" and never whose code it was. | demande |
| **Avatar** | A coloured circle with an icon (10 colours, 12 icons), stored on the player by ids, never in a journal. Until chosen, derived from the player's id. A friend's avatar is theirs and cannot be edited here. | avatar |
| **Link** | "Lier à un ami": a local player is archived and linked (`linked_to`) to a friend. Their past games show under the friend on the account's devices; journals are not rewritten, so only later games name the friend and are shared. | Lier à un ami |
| **Friend code** | The code an account gives to be added as a friend (`DART-XXXX-XXXX`), also as a QR code and a link. Permanent; "Changer de code" replaces it if it leaked, and the old one stops working. Not the six-digit share **code**. | code d'ami |
| **Shared session** (account) | A session recorded by a friend in which my own player appears: in my history and stats, read-only; I may only **hide** it, for me alone. It stays if the friend deletes their account (then **ownerless**: no one writes it, and it goes when the last friend who reads it deletes theirs). Not a live **share**. | « Partie de {nom} », « Compte supprimé » |
| **Hidden session** | A friend's session I chose to hide: out of my history and stats on every device of my account, listed under "Sessions masquées (n)" with "Afficher". Only that flag is mine; the session itself is never changed or deleted from here. | masquer, Afficher |
| **Session** | A group of players chaining games in one sitting, whatever the time of day. Ends explicitly, then goes to the history. Never "night" or "soirée". | session |
| **Game** | One game inside a session, of one **game kind** (X01, Cricket, Shanghai, Killer, Halve-It, Golf, Around the Clock, Bob's 27, Count-Up or Baseball), with its own config and winner. | partie |
| **Game kind** | Which game is played; a game's config says its kind. Stored by name with every game started. | — |
| **Leg** | An X01 game that is part of a match. | manche |
| **Set** | A group of legs: the first to the legs asked takes the set. | set |
| **Match** | X01 legs chained with the same players and rules, won by the first to the legs asked, or to the sets asked. Not stored: it is read off the session's consecutive games. | match |
| **Rematch** | The next game with the same players and rules; whoever started last throws last. | Rejouer |
| **Visit** | One player's turn: up to three darts (a **round** for Cricket). Entered as a total or dart by dart in X01 and Count-Up; dart by dart only in the other games. Entered dart by dart, it stays open after its last dart until the players **end** it ("Fin de tour"), so the thrower reads it before the turn passes; only a dart that wins the game ends it by itself. A visit ended before its third dart counts the missing darts as misses, except in Golf, where the last dart thrown stands. | volée |
| **Dart** | One throw: a sector (1–20, 25) with a multiplier (single, double, treble), or a miss. | fléchette |
| **Bull** | The centre of the board, worth 50: the double of 25 (also "inner bull", "bullseye"; "double bull" in Cricket). There is no treble bull. | Bull, 50 |
| **Outer bull** | The ring around the bull, worth 25 (also "single bull"). | 25 |
| **Remaining** | Points a player still has to score in X01. | reste |
| **Bust** | A visit that would leave the remaining below 0, on 1 in double-out, or on 0 without a double; it scores nothing. Entered as a total that reaches 0, the players are asked whether the last dart was a double. | BUST |
| **Checkout** | The visit that brings the remaining to exactly 0 and wins the game. | checkout |
| **Dart at a double** | A dart thrown with a one-dart finish left under the out rule (a double, or a treble too in master-out). Counted on visits entered dart by dart; asked on totals only when the game tracks doubles. | fléchette sur un double |
| **Checkout rate** | Checkouts per dart at a double, over the visits that say how many there were. | pourcentage de checkout |
| **Out rule** | How a game must be finished: straight-out (any dart), double-out (a double or the bull) or master-out (a double or a treble). | Double-out |
| **Double-in** | An X01 option: a player's darts score nothing until they hit a double. A visit entered as a total gets them in when it scores. | Double-in |
| **Mark** | A hit count toward closing a Cricket number (need 3; S/D/T = 1/2/3; outer/inner bull = 1/2). | marque |
| **MPR** | Marks per round (visit) in Cricket. | MPR |
| **Cricket round** | A player's nth visit of a Cricket game; the board shows the one being played, and a finished game how many its winner took. | Round |
| **Killer** | Party game: claim a number, become Killer on its double, remove lives on others’ doubles. | Killer |
| **Shanghai** | Fixed number sequence; score S/D/T on that number; optional instant win on S+D+T in one visit. | Shanghai |
| **Halve-It** | Fixed targets (20, 16, D7, 14, T10, 17, bull), everyone starting on 0; hits on the target add up, a visit without one halves the score, rounding up. Highest score wins. | Halve-It |
| **Golf** | Hole n is the number n, over 9 or 18 holes. Up to three darts, the last one thrown counts: double 1 **stroke**, treble 3, single 4, anything else 5. Fewest strokes win. | Golf |
| **Stroke** | What a Golf hole costs a player. | coup |
| **Around the Clock** | Hit 1 to 20 in order, any ring counting, then the bull unless the players leave it out. The first to finish wins at once. | Tour de l'horloge |
| **Bob's 27** | Everyone starts on 27 and throws three darts at each double from D1 to D20, then the bull. Each hit adds the target's value, a visit without one takes it away; at zero or less a player is out. Highest score wins. | Bob's 27 |
| **Count-Up** | Every dart scores what it is worth, over 8 or 10 rounds. Highest total wins. | Count-Up |
| **Baseball** | Nine **innings**: inning n is thrown at the number n, a single scoring 1 run, a double 2, a treble 3. Most runs win; a tie for the lead plays extra innings. | Baseball |
| **Round** | In Count-Up, Shanghai, Halve-It, Golf and Bob's 27: one visit by every player on the same target. (Cricket's MPR counts a player's own visits as their rounds.) | manche |
| **Inning** | A round of Baseball. | manche |
| **Hit and Beat** | Each visit must reach the total of the one before, which becomes the next target; falling short costs a life and the next player sets a fresh target. Last with lives wins. | Hit and Beat |
| **Powers of Two** | Count down from 63, 127, 255 or 511; a visit only counts when its total is a power of two no greater than what is left. First to 0 wins. | Puissances de deux |
| **Beer tap** | Each dart pours its score in ml into a 500 ml glass; a full glass is a **beer**, what goes over the brim is spilled. Most beers after the rounds win. | Tireuse à bière |
| **Combat** | Everyone claims a number; hits on another's number take 1–3 lives, on your own heal as much up to the start. Last standing wins. | Combat |
| **Radar** | Each round shows three spots, the same for everyone: a single, a double and a treble on different numbers; a dart in one does 1, 2 or 3 damage. Most damage wins. | Radar |
| **Minigolf** | A course of holes played by aiming: each dart is a stroke, its number the direction and its ring the length; the bull putts. Fewest strokes win. Not the Golf game, played on numbers 1 to 18. | Minigolf |
| **Football** | Two sides push a ball toward each other's goal: darts in the top half push it up, in the bottom half down. Most goals win; a draw plays on to the next goal. | Football |
| **Warlord** | Numbers are territories: take free ones beside yours, fortify yours with a double, conquer a neighbour's with trebles. Eleven numbers, or the last one in, wins. | Warlord |
| **Petits chevaux** | Two dice a visit; a dart on a number shown plays that die, moving pieces round a 20-square track; first with every piece home wins. | Petits chevaux |
| **Draw** | What a game leaves to chance, drawn when it starts and stored in its rules (a Radar seed), so replaying the journal gives the same game. A rematch draws again. | Tirage |
| **Run** | What a dart on the inning's number scores in Baseball. | run |
| **Team** | Several people sharing one score: one side of a game. Teams need not be the same size. Its members take turns to throw, round after round. Stored as a player with **members**. | équipe |
| **Thrower** | Who is at the oche: the active player, or the member of the active team whose turn it is. | — |
| **Virtual opponent** | A player the app throws for, to a chosen three-dart average. Plays the games entered as totals (X01, Count-Up); in no catalog and no stats. Also "bot" in code. | adversaire virtuel |
| **Stats** | Counted per person over one **game kind** at a time, never across kinds, and over a period that goes by when each game started. Throwing stats count every dart thrown; games, wins and records count finished games only. A team member is counted for the visits they threw; a team's win is a win for each member. A tie on the best score of a game that ends on a score (Golf, Shanghai, Halve-It, Count-Up, Bob's 27) is a **shared win**: every tied side wins, the end screen says "Égalité" and the session detail "Victoire partagée : ...". A bust counts the darts thrown when entered dart by dart, three when entered as a total. Cricket MPR leaves out marks on a number everyone closed, on the stats screen as at the end of a game. Scores of games of different lengths (holes, rounds) are never mixed: a chip per length. | statistiques |
| **Player catalog** | The players known to the app across sessions; players who played are archived, not deleted. | joueurs |
| **Journal** | The ordered events of a session; the session's state is a fold of it. | — |
| **Share** | A session put on the line under a **code**, for other devices to join: each holds the whole journal, shows the same game and may enter into it. Nothing is stored on the way; the session is kept by the device that shares it, and only played on the ones that join, which may **keep a copy** once they leave. Two inputs made at once: one stands, the other is lost. The device that shares does not take from the line a change to games already played, and may **lock the input**: its guests are then screens. | session partagée, partager |
| **Code** | The six digits a share is joined with. A session keeps its code while it stays shared, across leaving and resuming it. | code |
| **Guest** | A device that joined a share. It opens in screen mode, does not end the session, and throws for a virtual opponent only when the device that shares does not. | — |
| **Kept copy** | A joined session written to the guest's own history and stats, ended, once it is left. Devices do not share player ids, so its people are matched with the guest's players by name, the guest confirming or correcting who is who; the others become new players. Kept again after more was played, it replaces the earlier copy. | garder cette session |
| **Screen mode** | The game screen with its input put away, the state taking the whole screen: for a phone set down as the scoreboard while another one enters. A finished game shows its result all the same. | mode écran, masquer le clavier |
| **Off the line** | A share the network keeps from carrying: what a guest shows may be out of date, and what is entered waits. It catches up by itself once the network is back. | connexion perdue |
