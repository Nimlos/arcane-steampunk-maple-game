# Set up a Linux desktop for remote work

This guide turns a Linux desktop at home into the machine that runs Claude Code, Codex,
and this repo. You connect to it from a laptop over SSH. All private logins stay on the
desktop.

| Part | Tool | Runs on |
|---|---|---|
| Private network | [Tailscale](https://tailscale.com/docs/install/linux) | Both |
| Sessions that survive a disconnect | [herdr](https://herdr.dev/docs/quick-start/) | Desktop |
| Shell and prompt | zsh and [Starship](https://starship.rs/guide/) | Desktop |
| Terminal | [kitty](https://sw.kovidgoyal.net/kitty/), optional | Laptop |
| Claude Code extras | [fstack](https://github.com/forsmark/fstack), optional | Desktop |

## Start here (owner)

Do this at the desktop, with its own screen and keyboard.

1. Install `git` and `curl` with your package manager. On Ubuntu or Debian:

   ```sh
   sudo apt update && sudo apt install git curl
   ```

2. Install Claude Code, then open a new terminal:

   ```sh
   curl -fsSL https://claude.ai/install.sh | bash
   ```

3. Clone the repo and start Claude:

   ```sh
   mkdir -p ~/code && cd ~/code
   git clone https://github.com/Nimlos/arcane-steampunk-maple-game.git
   cd arcane-steampunk-maple-game
   claude
   ```

4. Sign in with your **private** Claude account, and then paste this:

   ```
   Read setup/linux-desktop.md and set up this machine.
   ```

Keep a second terminal open. Claude asks you to run the commands that need your password
or a login there. When Claude finishes, go to [Set up the laptop](#set-up-the-laptop-owner).

## Rules for Claude

You are setting up the desktop that you run on. Work through the steps in order.

- **Keep a progress file.** Write each finished step to `~/desktop-setup-progress.md`. If
  the file exists, continue from it.
- **Check before you change.** Each step starts with a check. If it passes, skip the step.
- **Hand over `sudo` and logins.** You can't type passwords. Give the owner one block to
  paste into the second terminal, say what it does, and wait. Then run the check yourself.
- **Read installers before you run them.** Download the script to a new temporary folder,
  read it, and then run it. Don't pipe a download into a shell.
- **Use the distribution's packages** when they're new enough. Otherwise, follow the
  tool's official install page.
- **Keep secrets out.** Never print, copy, or commit a token or key. This repo is public,
  so never commit the machine's name, addresses, or anything else personal.
- **Don't edit the repo.** If a step fails, report the output and ask. Don't change tests or
  factory files to make a check pass.

## Step 1: Look at the machine

Find out the following, and write it to the progress file:

- Distribution, version, and architecture: `cat /etc/os-release; uname -m`
- Desktop session: `echo "$XDG_SESSION_TYPE"`
- Login shell: `getent passwd "$USER"`
- SELinux: `getenforce`. If the command is missing, SELinux is off.
- Disk encryption: `lsblk -o NAME,FSTYPE,MOUNTPOINT`. Look for `crypto_LUKS`.

If SELinux says `Enforcing`, Tailscale's SSH server might not work. Tell the owner before
step 4, and propose OpenSSH over Tailscale instead, with key login only.

If the disk is encrypted, tell the owner that a reboot blocks remote access until someone
types the disk password at the desktop.

## Step 2: Install the base packages

| Need | Why |
|---|---|
| `git`, `curl`, `jq`, `zsh` | General use |
| `gh` | GitHub login |
| Go 1.27 or later | The game and the factory |
| Python 3.10 or later, with `venv` | The art runner and the factory |
| Xvfb with `xvfb-run` and `xauth` | Runs the game without a window over SSH |
| X11 and OpenGL libraries | Ebitengine. See [its install page](https://ebitengine.org/en/documents/install.html) |
| `kitty-terminfo` | Makes kitty display correctly over SSH |

On Ubuntu or Debian, this covers everything except Go and `gh`:

```sh
sudo apt install git curl jq make zsh python3 python3-venv xvfb xauth kitty-terminfo \
  bubblewrap socat libx11-6 libgl1 libglx-mesa0 libgl1-mesa-dri libxcursor1 libxi6 libxinerama1 \
  libxrandr2 libxrender1 libxext6
```

The factory sandboxes the code it checks with `bubblewrap`, and its workers need `socat`
too.

If the machine uses a proprietary graphics driver, leave out the Mesa packages
(`libglx-mesa0` and `libgl1-mesa-dri`). For the rest, use the official pages for
[Go](https://go.dev/doc/install) and
[`gh`](https://github.com/cli/cli/blob/trunk/docs/install_linux.md).

**Check:** `go version`, `python3 --version`, `gh --version`, `jq --version`, and
`command -v zsh xvfb-run` all succeed, with the versions above.

## Step 3: Set up the shell

1. Install [Starship](https://starship.rs/guide/).
2. Add this line to `~/.zshenv`, so that SSH commands find the tools too:

   ```sh
   export PATH="$HOME/.local/bin:/usr/local/go/bin:$PATH"
   ```

3. Add this line to the end of `~/.zshrc`:

   ```sh
   eval "$(starship init zsh)"
   ```

4. Ask the owner to make zsh the login shell: `chsh -s "$(command -v zsh)"`

**Check:** `zsh -ic 'command -v claude go starship'` prints three paths.

## Step 4: Set up Tailscale

1. Download `https://tailscale.com/install.sh` and read it. Then ask the owner to run it.
2. Ask the owner to run this, and to sign in with a **personal** account:

   ```sh
   sudo tailscale up --ssh --hostname=home-desktop
   ```

3. Ask the owner to open the [Machines page](https://console.tailscale.com/admin/machines)
   and choose **Disable Key Expiry** for this machine. Otherwise, the key expires after a
   few months and locks the owner out.

Tailscale's default policy lets the owner reach their own devices, and asks them to
confirm in a browser every 12 hours. Keep that policy.

**Check:** `tailscale status` lists this machine as `home-desktop`. The laptop test comes
later.

## Step 5: Keep the desktop awake

Ask the owner to run this:

```sh
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
```

Suggest that the owner also sets the BIOS to turn the machine on after a power cut.

**Check:** `systemctl is-enabled suspend.target` prints `masked`.

## Step 6: Install Codex and herdr

1. Install Codex from `https://chatgpt.com/codex/install.sh`.
2. Ask the owner to run `codex` and sign in with their private account.
3. Install herdr from `https://herdr.dev/install.sh`.
4. Let herdr resume agent sessions after a restart:

   ```sh
   herdr integration install claude
   herdr integration install codex
   ```

**Check:** `herdr integration status` lists both. Write the path from `command -v herdr`
to the progress file, because the laptop needs it.

## Step 7: Sign in to GitHub

1. Ask the owner to run this and sign in as `Nimlos`. Choose **HTTPS**:

   ```sh
   gh auth login --hostname github.com --scopes project
   ```

2. Set up Git with GitHub's private email address, because the repo is public:

   ```sh
   gh auth setup-git
   git config --global user.name Nimlos
   git config --global user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
   ```

**Check:** `gh api user --jq .login` prints `Nimlos`.

## Step 8: Set up the repo

From the repo root:

```sh
git submodule update --init
python3 -m venv .venv && .venv/bin/pip install -r tools/art/requirements.txt
umask 022
bash factory/checks.sh
```

Skip the watercolor tools in `AGENTS.md` unless the owner asks for them.

**Check:** `checks.sh` gets as far as the `== factory` section, and only the failures in
[What doesn't work on Linux yet](#what-doesnt-work-on-linux-yet) remain. Then start the game
without a window:

```sh
go build -o /tmp/arcane-game ./cmd/game && timeout 15 xvfb-run -a /tmp/arcane-game; echo "exit $?"
```

Exit code 124 means that the game ran until the time limit, so it works.

## Step 9: Add the Claude Code plugins

Install the plugins that the owner already uses:

```sh
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
claude plugin install superpowers@claude-plugins-official --scope user
claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill --scope user
```

Then ask the owner which fstack plugins they want. Recommend these:

| Plugin | What it does |
|---|---|
| `email-guard` | Stops Claude from sending the owner's email address in a request header |
| `usage-limits` | Tells Claude to write a handoff at 90% of the usage limit |
| `pocket` | Saves Claude's questions until the owner is back |
| `image-preview` | Shows images in the terminal. Needs kitty or Ghostty |

```sh
claude plugin marketplace add forsmark/fstack
claude plugin install <plugin>@fstack --scope user
```

Don't run fstack's `install.sh`. It also installs its author's global instructions, which
tell Claude to merge branches locally without a pull request. This repo's factory uses pull
requests.

**Check:** `claude plugin list` shows each plugin. They load in the next session.

## Step 10: Report

Tell the owner what works, what failed, and what they still need to do. Include these two
values for the laptop:

- The Linux username: `id -un`
- The herdr path from step 6

Show them in the chat only. Then point the owner to the next section.

## Set up the laptop (owner)

Before you start, check that you're allowed to install Tailscale on a work laptop.

1. Install [Tailscale](https://tailscale.com/download) and sign in with the same personal
   account. In its settings, turn off incoming connections.

2. Add this to `~/.ssh/config`, with your Linux username:

   ```
   Host home
     HostName home-desktop
     User <linux-username>
   ```

   If the name doesn't resolve, for example because of a work VPN, use the address that
   `tailscale ip -4` prints on the desktop.

3. Add this to `~/.zshrc`, with the herdr path from step 10:

   ```sh
   alias home="ssh -t home '<herdr-path>'"
   ```

4. Optional: install kitty and a font for Starship's icons. On a Mac:

   ```sh
   brew install --cask kitty font-fira-code-nerd-font
   ```

### Test the connection

1. Connect the laptop to your phone's hotspot, open a new terminal, and run `home`.
2. Start `claude`, give it a task, and close the terminal window.
3. Run `home` again. Claude is still working.

To disconnect without stopping anything, press `Ctrl+B`, then `Q`.

### Copy your Claude files

After the connection works, you can copy these from the old machine with `scp`. Ask Claude
on the desktop where each one goes:

- Your own skills in `~/.claude/skills/`, and the hooks in `~/.claude/settings.json` that
  use them.
- This project's memory in `~/.claude/projects/<project>/memory/`. The folder name comes
  from the repo's path, so it differs on the desktop.

Don't copy logins, SSH keys, work files, or `.claude/settings.local.json`. Sign in again
on the desktop instead.

## What doesn't work on Linux yet

- **The `file-card` skill.** It contains a Mac path to the GitHub login, so it stops with
  `gh is not Nimlos`.
- **The full checks without `umask 022`.**
  `test_remove_tree_removes_read_only_folders_without_following_links` can fail.
- **The game's window over SSH.** Use `xvfb-run`, or run the game at the desktop.

### Review art from the laptop

Bookmark the [private review desk](../docs/production/art-previews.md)
after desktop setup. Artists publish individual revisions there, including
interactive previews from unmerged worktrees.

#### Optional offline gallery

On the laptop, open a local terminal outside the desktop SSH session. Add this
function to your laptop's `~/.zshrc`. Use the desktop checkout path and the
SSH host alias configured above. On Linux replace `open` with `xdg-open`.

```sh
arcane_art() {
  local page="$HOME/Downloads/arcane-art.html"
  ssh -T home 'cd ~/github/arcane-steampunk-maple-game && make -s gallery' > "$page.part" &&
    mv "$page.part" "$page" && open "$page"
}
```

Open a new laptop terminal and run `arcane_art`. Run it again after new art
lands in the desktop checkout. Each export is an offline snapshot. It needs no
port forwarding, local dependencies or running server. The downloaded file
contains the artwork, so keep it private.

The desktop needs the normal art setup from AGENTS.md. Run only on a trusted
checkout because the exporter reads animation timings by executing Pixelaite
Lua sources. To review another trusted worktree, change the remote `cd` path.
The gallery shows submitted PNGs. For animated strips, pick a named sequence
or play all frames at the artist's speed. Pause and step to inspect a pose.
Save PNG downloads the original strip, including every frame.

### Play the latest main on the laptop

`arcane_play` runs on the Mac. It asks the desktop to build the latest `main` for the
Mac's architecture with [`make macos`](../docs/macos-build.md), downloads that one
binary over SSH, checks its sha256, prints its revision, and starts it on the Mac. The
game runs locally, so it reads a gamepad connected to the Mac directly. The Mac needs
only `ssh` and the `home` host from [Set up the laptop](#set-up-the-laptop-owner): no Go,
no checkout, and no port forwarding.

Install it in a local terminal on the laptop. The command reads the launcher from the
desktop's freshly fetched `origin/main`, not from the checkout's working tree, and writes
it to a `.part` file that replaces the installed launcher only when the download
succeeds:

```sh
mkdir -p ~/.local/bin &&
  ssh -T home 'cd github/arcane-steampunk-maple-game && git fetch -q origin main &&
    git show origin/main:tools/play/arcane_play' > ~/.local/bin/arcane_play.part &&
  chmod +x ~/.local/bin/arcane_play.part &&
  mv ~/.local/bin/arcane_play.part ~/.local/bin/arcane_play
```

Run that same command again to update the launcher after it changes in `main`. A failed
update leaves the installed launcher as it was. If the desktop checkout is somewhere
else, such as `~/code/arcane-steampunk-maple-game`, change the `cd` path here and set
`ARCANE_PLAY_REPO` (below).

Only once, put `~/.local/bin` on the PATH:

```sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
```

Open a new terminal and run `arcane_play`. You start at
[Central Station](../docs/production/caelbridge-expedition/playtest.md).

| Command | What it does |
|---|---|
| `arcane_play` | Builds, downloads if the revision is new, and starts the Caelbridge trip |
| `ARCANE_EXPEDITION=pump arcane_play` | Runs the [pumping station playtest](../docs/box-playtest.md) instead |
| `arcane_play --fetch-only` | Builds and downloads, and prints the binary's path without starting it |
| `arcane_play --last` | Starts the installed copy without contacting the desktop |
| `arcane_play --arch` | Prints `arm64` (Apple silicon) or `amd64` (Intel) |

To compare both routes on the same installed build, quit the game and run
`ARCANE_EXPEDITION=pump arcane_play --last`. Run `arcane_play --last`
to return to Central Station.

It picks `arm64` on Apple silicon, even from a terminal under Rosetta, and `amd64` on an
Intel Mac. Override any of these settings in the environment:

| Variable | Default | Meaning |
|---|---|---|
| `ARCANE_PLAY_HOST` | `home` | The desktop's SSH host |
| `ARCANE_PLAY_REPO` | `github/arcane-steampunk-maple-game` | The desktop checkout, relative to its home folder |
| `ARCANE_PLAY_DIR` | `~/Library/Caches/arcanesteampunk/play` | Where the game is installed on the Mac |
| `ARCANE_PLAY_ARCH` | detected | `arm64` or `amd64` |

The desktop always builds the fetched `origin/main`, never the checkout's own files. A
repeat run of the same revision downloads nothing and starts the installed copy. A new
revision is downloaded beside the installed copy, checked, and only then made the
installed one, and the older binary is removed.

**When something fails**, such as a broken build, a lost connection, or a damaged
download, `arcane_play` prints `arcane_play: FAILED: <cause>` after the desktop's own
messages, exits 1, and starts nothing. The installed copy stays as it was, and the
message names its revision. To play that older revision anyway, run `arcane_play --last`.

**Smoke test.** On the Mac, after the install:

```sh
ssh -T home 'cd github/arcane-steampunk-maple-game && git fetch -q origin main &&
    git show origin/main:tools/play/smoke_test.sh' > "$TMPDIR/smoke_test.sh.part" &&
  mv "$TMPDIR/smoke_test.sh.part" "$TMPDIR/smoke_test.sh" &&
  sh "$TMPDIR/smoke_test.sh"
```

It builds the latest `main` once and checks that the binary is native to the Mac
(with `lipo` from Apple's Command Line Tools when they are installed, otherwise with
`file`, which every Mac has) and, on Apple silicon, signed (`codesign`; Go signs only
arm64 binaries, so an Intel Mac skips this check), that a repeat run downloads nothing,
that a run that can't reach the desktop starts nothing and keeps the installed copy, and that the game
starts and stays up for 5 seconds. It opens the game's window briefly. It doesn't check
a physical gamepad; issue #91 covers that.

The tests in `tools/play` run the launcher against a fake desktop on Linux:
`go test ./tools/play -v`.
