# Changelog

## 2026-10-04

* Removed the Cards (Texas Hold'em) mode. Anyone who had it selected returns to Quiz.
* CurseForge now lists the Retail and Forever versions the addon supports.

## 2026-09-10

* Orbit: Quiz is now Orbit: Games, with Quiz as its first game. Use `/og` or `/orbitgames`; `/og status`, `/og packs` and `/og scores` open Games, Quiz Host and Scores.
* New Host to choice (Server, Guild, Party) sets where your game is advertised. It can't be changed during a game.
* Orbit: Games no longer posts anything in chat. Pack problems show on the Host screen instead.
* Host actions and the Leave button sit in a footer at the bottom of the window, with the main action on the right.
* Games pause automatically during boss encounters, but not ordinary combat, and resume once the fight ends.
* Your score never drops below zero during a game, so your next correct answer always raises it.
* Your current total stays beside the question, with each change animating over it. Hover it to see the game's rankings, up to 100 players.
* All players in a game need this version.
* The Scores tab lists one compact row per quiz ruleset, with played, correct, wrong and unanswered counts, plus the current game.
* A cleaner Quiz display: pack name, question, a thin timer bar that stays visible when time runs out, and a plain list of clickable answers.
* In Edit Mode, drag the question text to move the Quiz. It keeps its place when its size changes and grows away from the nearest screen edge.
* New minimap button: left-click opens the quiz window, right-click opens Settings, and minimap button collectors can gather it.
* Sounds On/Off setting for streak sounds. Their volume follows the game's sound effects volume.
* Pack authors register quiz packs with `OrbitGames.Quiz:RegisterPack`.

## 2026-09-01

* Streak announcements appear below the Quiz with their own sounds, from Dominating at 5 correct answers in a row up to Godlike at 10 or more.
* Long descriptions on game cards scroll slowly so you can read them.
* The addon list shows the Orbit logo.

## 2026-08-31

* First alpha of Orbit: Quiz: host timed multiple-choice quizzes for your group, guild or server. Players find games in the browser and join without typing a host name, and only the host needs the question packs.
* Warcraft Lore pack: questions drawn from the Warcraft strategy games and every WoW expansion through Midnight.
* Questions have four to six choices, and you can change your answer until time runs out.
* Fast correct answers score more, wrong answers cost points, and answering correctly several times in a row adds a streak bonus.
* Each pack sets its own rules for timing, scoring and question order; hosts just pick a quiz.
* Your personal scores for each pack are kept across all your characters.
* Settings tab with Scale (50–200%) and Font options.
* If the host disconnects, the current question is cancelled and the game resumes when they return.
* Pack authors can copy the included example pack as a complete standalone addon.
