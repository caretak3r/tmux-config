# tmux-config

My tmux setup: [oh-my-tmux](https://github.com/gpakosz/.tmux) as the base, seven switchable themes that each do something the others do not, a live info row, a map of every session, window and pane, and a floating widget per theme (a pixel-art Adventure Time stage, a CRT oscilloscope).

![adventure theme](assets/adventure.gif)

## Info row

Each theme has an info row, in the colours of the theme:

- **Indicators:** mouse mode, keyboard (comes on when you push the prefix), devices (the number of clients attached to the session), synchronized panes.
- **System:** CPU, memory, GPU, network speed (down and up) and load average.
- **IP addresses:** LAN and Wi-Fi (private) and WAN (public).
- **Disk:** free space.

If your terminal is 220 columns or wider, all of this is on one row. If it is narrower, it uses two rows, so nothing is cut off. When you resize the terminal across 220 columns, the layout changes automatically.

## Light and dark terminals

tmux finds the background colour of each terminal. On a light terminal, the themes change the parts that sit on the terminal background:

- zen and bubbles get a solid status bar (their bar is transparent on dark terminals).
- Pane borders become soft grey, and the active border becomes a darker shade of the theme accent.
- Pane titles (galaxy, neon-hud, phosphor) and phosphor's amber pane text become dark.
- The Adventure Time stage gets a night sky.

On a dark terminal, the themes do not change. When your terminal changes between light and dark, tmux changes the colours immediately. You do not have to reload. The colours are set with the `light-theme-*` and `dark-theme-*` options; refer to `themes/_base.conf`.

## Install (macOS)

```sh
git clone https://github.com/caretak3r/tmux-config ~/.config/tmux
~/.config/tmux/install.sh
tmux
```

`install.sh` does these steps:

1. Installs `tmux`, `fzf`, `btop`, `git` and the Agave Nerd Font with Homebrew.
2. Clones oh-my-tmux to `~/.local/share/tmux/oh-my-tmux` at the tested commit and links `~/.config/tmux/tmux.conf` to it.
3. Moves an old `~/.tmux.conf` to `~/.tmux.conf.bak-<date>`. tmux reads that file first, so it would hide this config.
4. Selects the theme. The first install uses `adventure`. To select a different one, set `TMUX_THEME`, for example `TMUX_THEME=zen ./install.sh`. A second run keeps the current theme unless you set `TMUX_THEME`. The script checks the name before it changes anything.

The first `tmux` start installs [tpm](https://github.com/tmux-plugins/tpm) and the plugins.

Set your terminal font to **Agave Nerd Font** (or a different Nerd Font). The themes use Nerd Font icons and true colour.

Use `SKIP_BREW=1 ./install.sh` if you install the packages yourself.

## Keys

The prefix is `C-a`.

| Keys | Action |
|---|---|
| `C-a C-t` | Theme picker. Push `1`–`7`. `●` shows the active theme. |
| `C-a M-t` | Go to the next theme. |
| `C-a S` | Show or hide the session map row. |
| `C-a s` / `C-a w` | The session and window trees, in the theme's colours. |
| `C-a W` | Jump to any session, window or pane (fzf tree, with a live preview). |
| `C-a B` | btop in a popup. |
| `C-a A` | Open or close the theme's widget (the Adventure Time stage in `adventure`). |
| `C-a Y` | Synchronize the panes in the window. |
| `C-a r` | Reload the config. |
| `C-a m` | Turn the mouse on or off. |
| `C-a N` | Show or hide your public IP address. |

The public IP address is shown by default. Push `C-a N` to hide it, for example when you share your screen. To hide it after every start, add `set -g @show-wan-ip off` to `tmux.conf.local`.

The oh-my-tmux keys also apply. Refer to its [README](https://github.com/gpakosz/.tmux#bindings).

## Session map

`C-a S` adds one status row that lists every session, the windows in it and a pip for each pane: `demo 1:editor ▪▪▪ 2:server ▪ │ ops 1:deploy ▪▪`. The session, window and pane you are in are highlighted, and each theme colours the row itself. The row is built from tmux format loops only, so it costs nothing per second. Push `C-a S` again to hide it.

`C-a W` shows the same tree in fzf with a live preview of the pane under the cursor; push Enter to go there.

## Themes

### adventure

The Land of Ooo, on a real clock. The bar accents and the candy window tabs follow the time of day: rose gold at dawn, sky blue by day, violet at dusk, and the gold night look after 20:00. The catchphrases react to what you just did — a bell, a zoom, a window rename, synchronized panes or a hot CPU each get their own answer, and the rest of the time they rotate as before. `C-a A` floats a 9-row stage over your panes where the sky follows the same clock, CPU sets the walking speed, memory makes Jake stretch taller, network traffic launches Lady Rainicorn, and BMO shows your window number and speaks the catchphrases.

![adventure](assets/adventure.png)

### bubbles

Catppuccin Mocha. Rounded tabs, and the icon in each tab is coloured by the program that runs there — green for vim, yellow for python, pink for git. Pastel bubbles drift along the bar, grow, and pop. The pills react to the mouse: click the session pill for the session tree, the CPU row for btop, the clock for a calendar, and the disk numbers for df. The session map uses round pips in the same colours.

![bubbles](assets/bubbles.png)

### galaxy

Deep space, now an observatory. The starfield in the status bar is the machine's weather: a busy CPU makes the sky denser and the stars flare more, and network traffic brings the comet back sooner. The moon next to the clock is the real moon — it shows the actual lunar phase, with the illuminated percentage on wide terminals. Window tabs are planets with a sized glyph and the active tab spells the planet's name (window 3 is Earth), and the active pane's title pill takes its planet's colour. Each pane's border shows its size, how long it has been idle, and its path.

![galaxy](assets/galaxy.png)

### neon-hud

Cyan and magenta on black: a cockpit that warns you. The right side shows a FAULT chip with the numbers of windows that have an unseen bell, a SYS word that names whatever runs hot (cpu, mem, disk or load) and floods the info row red while it lasts, the battery, and a T+ mission clock of the session's age. Window tabs are target brackets with a pane count, and their marker turns red for a bell and amber for activity. The second status row lists the panes, and each pane title bar shows a progress gauge and the result and time of the last command when a program or your shell reports them.

![neon-hud](assets/neon-hud.png)

### phosphor

An amber CRT. The window tabs have afterglow: each tab's brightness decays with time since that window was last active, so you can see where you just were. The first row has a live CPU trace that falls back to the old KITT sweep when there is no signal, plus the windows and the clock. The info row has lamps for keyboard, mouse, copy mode, zoom, sync and alerts, a devices count, CPU and network traces that fade like phosphor, a hex bus readout and binary seconds. The active pane border carries a square wave driven by live CPU and network, which glitches when a bell rings, and `C-a A` opens a floating oscilloscope with decaying traces, a sweep beam, a trigger line and RX/TX VU bars.

![phosphor](assets/phosphor.png)

### rosepine

The reading room. Words instead of instruments: the info row says `cpu 7 · mem 4 · net 4.7m↓ 43k↑` as a sentence, and the right side is a single italic dateline (the battery only appears under 25%). Window tabs are typographic — roman numerals, italic names, the current window underscored in iris, zoom spelled out as a word. The second status row is a session rail: every session as a soft rounded chip, yours inverted on iris, and it steps aside while the `C-a S` map is open. The session map, the trees and the `C-a W` jumper all wear the same Rosé Pine colours.

![rosepine](assets/rosepine.png)

### zen

A quiet row at the bottom, Kanagawa colours, and centred window tabs. Inactive panes dim what they already show instead of being repainted grey, so their colours survive. The info row is a single dot while all is well: hold the prefix, or let something run hot, and the full readout with IPs appears. Zoom a pane and everything but the clock goes away. An ensō ring beside the clock fills a quarter of the circle every 15 seconds, and `C-a A` floats the numbers at reading pace.

![zen](assets/zen.png)

## Layout

```
tmux.conf.local      oh-my-tmux settings, keys, plugins; loads the active theme
themes/_base.conf    resets layout options before each theme; shared icons and info-row defaults
themes/<name>.conf   one file per theme
themes/_info.conf    the info row(s), added below the rows of the active theme
themes/current.conf  link to the active theme (machine-local, not in git)
scripts/theme.sh     theme picker and switcher
scripts/hud.sh       CPU, memory, GPU, network and load for the info row (neon, signal or any palette)
scripts/fit.sh       re-applies the info row(s) when the terminal crosses 220 columns
scripts/anim.sh      status-bar animations (scan, pulse, spin, train, rainbow, cycle, stars, moon)
scripts/ooo.pl       Adventure Time pixel-art stage (8 fps, half-block pixels)
scripts/widget.sh    opens and closes the active theme's floating widget pane
scripts/jump.sh      fzf session/window/pane jumper
scripts/<theme>-*    helpers that only one theme uses (bubbles fizz, phosphor scope and wave, zen calm gate, ...)
```

To add a theme, copy a file in `themes/` to `themes/<name>.conf` and change it. The picker finds it automatically.

## Plugins

[tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect), [tmux-continuum](https://github.com/tmux-plugins/tmux-continuum) (saves every 15 minutes and restores on start), [tmux-fzf](https://github.com/sainnhe/tmux-fzf), [extrakto](https://github.com/laktak/extrakto) and [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).

## Limits

- macOS only. `hud.sh` and `net-ip.sh` use macOS commands (`sysctl`, `netstat -ibn`, `ioreg`, `ipconfig`, `networksetup`).
- tmux re-runs status-bar scripts at most one time each second. Thus status-bar animations move at 1 fps. Theme widgets (`C-a A`) are panes, so the Adventure Time stage and the phosphor scope move at 8 fps.
- `C-a M-t` works only if your terminal sends Option as Meta.
