# A Goodman is Dead

**CS 4730 Game Project - Team 01**

## Team members

- Deadman, Emilie

- Ellis, Jack

- Mullins, Liam

- Rasulova, Ayan

## How to play

Welcome to 1940s New York… You are a deadbeat alcoholic detective who is here because “A Goodman is Dead…” Collect evidence, question tenant, fall in love, but most importantly- figure out whodunnit!

Use process of elimination to eliminate suspects from your list in order to win the game. There is no losing condition. 

## Controls

Controller support is required. List the controller layout, and keyboard/mouse if also supported.

| Action                 | Controller | Keyboard/Mouse (optional) |
|----------------------|----------|-------------------------|
| Movement / UI          | D-PAD      | Arrow Keys OR WSAD        |
| Interact               | A          | Enter                     |
| Journal                | B          | Escape                    |
| Navigate Journal Pages | Triggers   | Pg Up/Down OR Z/X         |

## How to run the web build

* We used C# because we used Dialogue Manager (a popular Godot plugin) for our gameplay! This means we cannot have a web build, but we did not know this until we checked the box, where it was shown as a bulletpoint, so we sent an email about this issue

## Known issues

- Pressing “A” when on the ending screen triggers a dialogue scene that already happened.

- Opening the journal while on the main menu breaks the game (if this happens, just close + reopen)

- Once all the suspects have been crossed off, there should be a dialogue prompt to go to the bar to have a drink, however, sometimes it does not show, so once you cross off all the suspects, go to the bar 
