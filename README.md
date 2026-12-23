# leftoff

See what you left unfinished across all your git repos. Written in [Blood](https://github.com/anomalyco/blood). It only reads: it never changes a repo or deletes a file.

```sh
./install.sh                  # install
./install.sh --remind 17:30   # install, plus a daily desktop reminder

leftoff                 # uncommitted, unpushed and stashed work
leftoff --log           # your commits from the last day, for standups
leftoff --log --days 7  # the same for a week
leftoff --junk          # node_modules, target, venvs... by size
leftoff ~/code          # scan one folder instead of your home folder
```

`install.sh` builds the program if it isn't there yet, which needs [Blood](https://github.com/anomalyco/blood#get-started) 0.0.19 and Clang 16+.

The reminder plays a sound and stays on screen until you deal with it, and on some desktops it shows even in Do Not Disturb. Click it to open the full list in a terminal (needs libnotify 0.8+). To see it now: `systemctl --user start --no-block leftoff.service`.

It looks 6 folders deep, doesn't follow symlinks, and skips the inside of hidden folders. "Not pushed" goes by your last fetch. Git worktrees of one repo each list its shared stashes and unpushed commits.
