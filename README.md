# leftoff

See what you left unfinished across all your git repos. Written in [Blood](https://github.com/anomalyco/blood). It only reads: it never changes a repo or deletes a file.

```sh
./install.sh                  # install
./install.sh --remind 17:30   # install, plus a daily full-screen alarm
./install.sh --remind 17:30 --gentle   # the same, but a pop-up instead
./install.sh --remind 17:30 --color blue   # pick the alarm colour

leftoff                 # uncommitted, unpushed and stashed work
leftoff --log           # your commits from the last day, for standups
leftoff --log --days 7  # the same for a week
leftoff --junk          # node_modules, target, venvs... by size
leftoff --scream        # try the alarm now (add --color pink, for example)
leftoff ~/code          # scan one folder instead of your home folder
```

`install.sh` builds the program if it isn't there yet, which needs [Blood](https://github.com/anomalyco/blood#get-started) 0.0.19 and Clang 16+.

The alarm fills the screen with a pulsing message and plays a 20-second siren until you press Enter, then shows the full list. Colours: purple (default), blue, pink, green, orange, red. Run the install line again to change the time or colour. It stays silent when nothing is unfinished. The siren plays at your current volume, so turn it down first if you wear headphones. With `--gentle` you get a clickable pop-up and a chime instead (clicking needs libnotify 0.8+).

It looks 6 folders deep, doesn't follow symlinks, and skips the inside of hidden folders. "Not pushed" goes by your last fetch. Git worktrees of one repo each list its shared stashes and unpushed commits.
