# Karma Yoga CLI

Karma Yoga CLI runs a fleet of Claude Code, Codex, Pi, Cursor and Antigravity agents in your terminal. You talk to one manager agent. It hands the work to the other agents, has it built and reviewed, and reports back. Sessions keep going when you close the window, and agents keep their conversations across restarts.

![Karma Yoga session: manager pane on the left, agents on the right](docs/demo.gif)

The full guide is at [karmayogaapp.com/cli](https://karmayogaapp.com/cli/).

## Install

On macOS and Linux, run the install script.

```sh
curl -fsSL https://karmayogaapp.com/install.sh | sh
```

On Windows, Karma Yoga CLI runs through WSL2. Open PowerShell as administrator, run `wsl --install` and restart your computer. Open Ubuntu from the Start menu, choose a username and password, then run the install script inside Ubuntu.

Check that it installed with `karma --version`.

<details>
<summary>Install from GitHub Releases</summary>

Each [release](https://github.com/karmayogasoftware/karmayoga/releases) has an archive for each platform and a SHASUMS256.txt. This works on macOS (arm64 and x86_64) and Linux (x86_64 and aarch64).

```sh
v=$(curl -fsSL https://get.karmayogaapp.com/latest)
os=$(uname -s | tr A-Z a-z); [ "$os" = darwin ] && os=macos
a=karma-$v-$os-$(uname -m).tar.gz
curl -fLO https://github.com/karmayogasoftware/karmayoga/releases/download/v$v/$a
curl -fLO https://github.com/karmayogasoftware/karmayoga/releases/download/v$v/SHASUMS256.txt
grep " $a\$" SHASUMS256.txt | shasum -a 256 -c
tar -xzf $a
mkdir -p ~/.local/bin && mv karma ~/.local/bin/
```

Make sure `~/.local/bin` is on your PATH.

</details>

## Quick start

You need at least one of Claude Code, Codex, Pi, Cursor or Antigravity, on your own account. If you already use one, `karma doctor` checks it. Otherwise install one and sign in. Use `codex`, `cursor` or `antigravity` in place of `claude`. For Pi, run `karma tools install pi`, then open Pi and type `/login`. If you use Antigravity, run `karma tools login antigravity` after installing it, even if you already signed in outside Karma Yoga CLI. Install more than one so each agent can run on the tool that suits its part.

```sh
karma tools install claude
karma tools login claude
karma init
karma new reports
```

`karma init` sets up this computer once, with the tools that are installed and signed in. `karma new reports` creates a session called reports in the current directory and takes you into it. The manager is on the left, and a builder, a reviewer and a copy-writer are on the right. Type in the manager's pane and give it the whole job, for example this.

```text
Add a CSV export to the reports page. Build it, test it, have it reviewed.
```

Press Ctrl-\ to detach, or close the terminal, and the work keeps going. `karma open reports` takes you back in.

## Everyday commands

- `karma ls` lists your sessions and their agents. `--all` adds archived ones.
- `karma open NAME` goes into a session, and starts it first if it is stopped.
- `karma stop NAME` stops a session. Its conversations stay, and `karma start NAME` starts it again without going in.
- `karma pause NAME` pauses an idle session and keeps its conversations and a saved screen, which is shown while the session starts again. `karma archive NAME` stops it and hides it from `karma ls`.
- `karma restart NAME` restarts every agent of a session on its conversation.
- `karma usage` shows your account limits, when they reset and what each agent used. `karma machine` shows CPU, memory and disk.
- `karma plugins list` shows the plugins you can install, such as tasks. A new setup starts with none.
- `karma update` installs the latest release and keeps your agents on their conversations.
- `karma feedback send "What went wrong"` sends us a problem report.

## FAQ

**What accounts do I need?**
At least one of Claude Code, Codex, Pi, Cursor or Antigravity, signed in on your own account. Depending on the tool, you can use a subscription, API billing or a provider such as Bedrock or Vertex, and Karma Yoga CLI adds no cost. Pi needs Node.js 22.19 or newer and npm. Antigravity signs in with your Google account.

**Does it run on Linux and Windows?**
It runs on macOS (arm64 and x86_64) and on Linux (x86_64 and aarch64). On Windows it runs inside WSL2.

**How do I update or uninstall it?**
Run `karma update`. Once every session is stopped, `karma uninstall` removes it.

**What does it send?**
Never your code, prompts or conversations, apart from the lines of an unrecognized tool prompt in a crash report. Analytics and crash reports are on by default, and `karma settings set telemetry false` turns them off.

**Where does it keep its files?**
In `~/.karmayoga`. Claude Code, Codex and Pi keep their conversations in their usual locations. Karma Yoga CLI keeps Cursor and Antigravity agent conversations under `~/.karmayoga`. `karma delete NAME` deletes a stopped session for good and never touches your project folder.

## Contact

Our website is [karmayogaapp.com](https://karmayogaapp.com). Please send questions and bug reports to [hello@karmayogaapp.com](mailto:hello@karmayogaapp.com), or run `karma feedback send "What went wrong"`.

## License

See [LICENSE.md](LICENSE.md).
