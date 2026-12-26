---
name: demo
description: Make docs/demo-dark.gif and docs/demo-light.gif, the README's demo of rex-workspaces, again, or change what they show. The whole picture (sidebar, pickers, panes, captions) is drawn in HTML, traced from the Rex app, so recording needs no Rex. Use when asked to retake, update or redo the demo GIFs, to change their scenario, captions, colors or pane layout, or when the plugin's pickers or the look of Rex, Claude Code or rexiew have changed so that the GIFs no longer match them.
---

# demo

The GIFs show ⌘N opening a repository as a session and ⌃⌘N starting two worktrees, each in a tab of its own. The README shows the dark or the light one by the reader's color scheme. They are made in `docs/demo/`:

| File | What it does |
|---|---|
| `scene.html` | The scenario: draws the moment `?t=SECONDS` in, with `&look=light` for the light one: the sidebar, the pickers, the captions |
| `panes.js` | What the tabs show: Claude Code, rexiew and the shells |
| `panes.css` | The colors of the panes, dark and light, and their sizes |
| `record.sh` | Draws the pictures of `scene.html` with headless Chrome and makes the GIFs with ffmpeg |
| `assets/` | Icons cut from shots of the Rex app; those in `light/` replace the dark ones that are not masks |

`scripts/ogimage/og.html`, the social preview image, uses `panes.js`, `panes.css` and `assets/` too.

Everything the GIFs show is made up: the `acme` repositories and names. Keep it so; nothing from real work goes in.

## Make it

```sh
docs/demo/record.sh             # writes docs/demo-dark.gif and docs/demo-light.gif
docs/demo/record.sh /tmp        # or into another directory, to compare first
LOOKS=light docs/demo/record.sh # only one of them
```

It takes about a minute for both. It needs Google Chrome in `/Applications` (or `CHROME`), and ffmpeg on PATH or Nix to borrow it from.

## Check it

Look at frames of both GIFs before saying it is done:

```sh
ffmpeg -v error -y -i docs/demo-light.gif -vf "select=eq(n\,100)" -frames:v 1 /tmp/frame.png
```

- The two differ only in colors, and all text can be read on its ground.
- The icons are there: Chrome leaves out those drawn as masks when it runs without `--allow-file-access-from-files`.
- The pickers and the captions do not cover what the scene is about.

When `panes.js`, `panes.css` or an asset changed, draw the social preview too (`mise run ogimage`) and look at it.

## Change what it shows

- The scenario, the captions and the timing are in `stateAt`, `captionAt` and `T` in `scene.html`. Open `scene.html?t=SECONDS` in Chrome with `--allow-file-access-from-files` to look at one moment.
- A picture is drawn once for all frames with the same state, so whatever changes over time must come from `stateAt`.
- The worktrees' names are `FIRST` and `SECOND` in `scene.html`; the panes follow them.
- The panes mirror one person's layout (babarot/dotfiles): Claude Code and rexiew over a shell. A tab laid out as someone really works shows the plugin better than a bare one.
- A color goes into a variable, with a value for each look.
- What the picker rows say (their titles, details and glyphs) is copied from `lua/rex-workspaces/picker.lua`. When that changes, change `stateAt` to match.

## When the look of Rex or of what runs in it changes

Trace it again from the real thing:

1. Shoot the Rex app with its window at 1200 x 740 points, in front (`screencapture -x -o -l<window number>`), in both looks: `rex -C <client> do client.setting.interface.appearance.scheme value=dark`, then `light`. This takes over the user's Rex window, so ask first, and put its size, the tab it showed and the scheme back at the end. Shots have the user's sessions in the sidebar: never commit them.
2. For what a pane says and in which colors, `rex capture -b <block> --format=html`.
3. Convert the shots to sRGB before measuring colors, or they come out wrong in Chrome: `sips -m "/System/Library/ColorSync/Profiles/sRGB Profile.icc" IN --out OUT`. A pane without the focus is faded, which `panes.css` does with `opacity`, so the colors there are those before the fade.
4. Draw the same state with headless Chrome at `--force-device-scale-factor=2`, put the two side by side, and change sizes and colors until they line up.
5. Cut icons that differ into `assets/`: glyphs of one color as white masks, tab icons as they are.

## Publish

Commit the GIFs with what changed in `docs/demo/`. The repository is public: push only when the user asks.
