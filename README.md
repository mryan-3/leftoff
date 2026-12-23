# leftoff

See what you left unfinished across all your git repos. Written in [Blood](https://github.com/anomalyco/blood). It only reads: it never changes a repo or deletes a file.

```sh
./install.sh                  # install
./install.sh --remind 17:30   # install, plus a daily full-screen alarm
./install.sh --remind 17:30 --gentle   # the same, but a pop-up instead
./install.sh --remind 17:30 --color blue   # pick the alarm colour

leftoff                 # open a page of uncommitted, unpushed and stashed work
leftoff --text          # the same list in the terminal
leftoff --log           # your commits from the last day, for standups
leftoff --log --days 7  # the same for a week
leftoff --junk          # node_modules, target, venvs... by size
leftoff --scream        # try the alarm now (add --color pink, for example)
leftoff ~/code          # scan one folder instead of your home folder
```

`install.sh` builds the program if it isn't there yet, which needs [Blood](https://github.com/anomalyco/blood#get-started) 0.0.19 and Clang 16+.

The alarm fills the screen with a pulsing message and plays a 20-second siren until you press Enter, then opens the page. Colours: purple (default), blue, pink, green, orange, red. Run the install line again to change the time or colour. It stays silent when nothing is unfinished. The siren plays at your current volume, so turn it down first if you wear headphones. With `--gentle` you get a clickable pop-up and a chime instead (clicking needs libnotify 0.8+).

The page is an airport split-flap board: each project is a flight, and clicking one shows its unfinished files. Turn the clatter on with the sound button. It is one file, `~/leftoff-report.html`, rewritten each time and never sent anywhere. Reloading it doesn't check again; run `leftoff` for that.

It looks 6 folders deep, doesn't follow symlinks, and skips the inside of hidden folders. "Not pushed" goes by your last fetch. Git worktrees of one repo each list its shared stashes and unpushed commits.

The page embeds [Barlow Condensed](https://github.com/jpt/barlow), under the SIL Open Font License (`FONT-LICENSE.txt`).
