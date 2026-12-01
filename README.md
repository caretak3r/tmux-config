# tmux-config

My tmux setup: [oh-my-tmux](https://github.com/gpakosz/.tmux) as the base, seven switchable themes, a live info row in every theme, animations, and a pixel-art Adventure Time stage.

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

The Land of Ooo. Each window tab has a different candy colour. The session name shows a moving rainbow, and the catchphrases change every 6 seconds. `C-a A` opens a 9-row stage where Finn and Jake walk over the hills, BMO watches, and Lady Rainicorn flies past.

![adventure](assets/adventure.png)

### bubbles

Catppuccin Mocha. Rounded tabs, one icon for each program in a window, and a load spinner.

![bubbles](assets/bubbles.png)

### galaxy

Deep space. The status bar has a starfield that twinkles, and a comet goes across it. Each window tab has the colour of a planet (window 3 is Earth). A moon turns next to the clock. The active pane border shows a strip of night sky.

![galaxy](assets/galaxy.png)

### neon-hud

Cyan and magenta on black, with a CPU sparkline, a memory gauge and heat colours on the info row. The second status row lists the panes. Each pane has a title bar.

![neon-hud](assets/neon-hud.png)

### phosphor

An amber CRT. The first status row has a KITT scanner, the windows and the clock. The info row has lamps that come on for keyboard, mouse, copy mode, zoom, sync and alerts, a devices count, CPU and network traces that fade like phosphor, a hex bus readout and binary seconds. The active pane border has a moving square wave.

![phosphor](assets/phosphor.png)

### rosepine

The original Rosé Pine setup. The second status row lists the panes.

![rosepine](assets/rosepine.png)

### zen

A quiet row at the bottom, Kanagawa colours, and dimmed inactive panes. The info row uses the same muted colours.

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
scripts/anim.sh      status-bar animations (scan, pulse, spin, train, rainbow, cycle, stars)
scripts/ooo.pl       Adventure Time pixel-art stage (8 fps, half-block pixels)
scripts/widget.sh    opens and closes the active theme's floating widget pane
scripts/jump.sh      fzf session/window/pane jumper
```

To add a theme, copy a file in `themes/` to `themes/<name>.conf` and change it. The picker finds it automatically.

## Plugins

[tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect), [tmux-continuum](https://github.com/tmux-plugins/tmux-continuum) (saves every 15 minutes and restores on start), [tmux-fzf](https://github.com/sainnhe/tmux-fzf), [extrakto](https://github.com/laktak/extrakto) and [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator).

## Limits

- macOS only. `hud.sh` and `net-ip.sh` use macOS commands (`sysctl`, `netstat -ibn`, `ioreg`, `ipconfig`, `networksetup`).
- tmux re-runs status-bar scripts at most one time each second. Thus status-bar animations move at 1 fps. The Adventure Time stage is a pane, so it moves at 8 fps.
- `C-a M-t` works only if your terminal sends Option as Meta.
