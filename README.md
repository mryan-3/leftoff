# leftoff

See what you left unfinished across all your git repos. Written in [Blood](https://github.com/anomalyco/blood). It only reads: it never changes a repo or deletes a file.

![A departure board listing eight projects with statuses such as boarding, not pushed and lost luggage](docs/board.png)

## Run it

You need Linux, `git`, and an Intel or AMD computer from about 2013 or later (or 64-bit ARM).

1. Install Clang 16 or newer. On Ubuntu 24.04, Debian 13 or later:

   ```sh
   sudo apt install git curl clang
   ```

2. Install [Blood](https://github.com/anomalyco/blood#get-started). It is pre-alpha and changes often, so use the version this was written for:

   ```sh
   curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
   sh install.sh --version 0.0.19
   export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"
   ```

3. Build and install leftoff:

   ```sh
   git clone https://github.com/mryan-3/leftoff && cd leftoff
   ./install.sh
   leftoff
   ```

To keep the `leftoff` command in new terminals, add `export PATH="$HOME/.local/bin:$PATH"` to your `~/.bashrc` or `~/.zshrc`.

## Commands

```sh
leftoff                 # open the board
leftoff --text          # the same list in the terminal
leftoff --log           # your commits from the last day, for standups
leftoff --log --days 7  # the same for a week
leftoff --junk          # node_modules, target, venvs... by size
leftoff --scream        # try the alarm now (add --color pink, for example)
leftoff ~/code          # scan one folder instead of your home folder
```

## Daily reminder

```sh
./install.sh --remind 17:30                # a full-screen alarm every day at 17:30
./install.sh --remind 17:30 --color blue   # pick the alarm colour
./install.sh --remind 17:30 --gentle       # a pop-up instead

systemctl --user disable --now leftoff.timer   # turn it off
```

The alarm fills the screen with a pulsing message and plays a 20-second siren until you press Enter, then opens the page. Colours: purple (default), blue, pink, green, orange, red. Run the install line again to change the time or colour. It stays silent when nothing is unfinished. The siren plays at your current volume, so turn it down first if you wear headphones. With `--gentle` you get a clickable pop-up and a chime instead (clicking needs libnotify 0.8+).

## Good to know

The page is an airport split-flap board: each project is a flight, and clicking one shows its unfinished files. The flaps clatter once you click the page, because browsers keep pages silent until then; the sound button turns that off. It is one file, `~/leftoff-report.html`, rewritten each time and never sent anywhere. Reloading it doesn't check again; run `leftoff` for that.

It looks 6 folders deep, doesn't follow symlinks, and skips the inside of hidden folders. "Not pushed" goes by your last fetch. Git worktrees of one repo each list its shared stashes and unpushed commits.

## License

[MIT](LICENSE). The embedded font, [Barlow Condensed](https://github.com/jpt/barlow), is under the SIL Open Font License (`FONT-LICENSE.txt`).
