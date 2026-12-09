# Changelog

## 0.5.3

### Messages and prompts:

- `karma human` reports the time, session and source of the person's last message to an
  agent and estimates activity from local records. Karma records metadata for successful
  sends and observed terminal turns by default. Its first report can look back up to 28
  days in supported tool histories. (karm-bav8, karm-tnvb, karm-1jez, karm-3s63)
- Karma confirms more tells that Claude Code takes from its queue during a running turn.
  During restart or update, if a queued tell returns to the composer, Karma cancels the stop
  if it cannot verify the tell before pressing Enter. If verification times out after Enter,
  Karma leaves delivery unconfirmed and presses Enter only once.
  (karm-o6sv)
- If a detached restart or update is refused to protect a tell held in the requesting manager's
  message box, Karma logs the failure and leaves that tell untouched. (karm-g9to)
- After a slow send to an idle agent, Karma can wait for the tool's own record of the tell.
  It can also confirm a tell when its draft is clipped above a boxed footer. (karm-mxya, karm-3ufa)
- Karma can confirm a Claude Code tell it added to a collapsed draft when it can match
  the resulting turn to the tell. (karm-jsy2)
- Codex tells awaiting proof stay unconfirmed. A later history read can confirm delivery if
  it can tie a matching turn to that send. Karma no longer mistakes a partially redrawn ready
  pane with no visible composer for a blocking prompt. (karm-fthd, karm-euq6)
- If a starting tool stays on a screen Karma cannot read, the live session remains available
  to open. Karma can ask the owner or person to inspect it. (karm-all9, karm-yqle)
- Karma attempts to send a new manager its introduction and any starting prompt even on an
  unfamiliar startup screen. If Karma cannot confirm the starting prompt arrived, it queues
  a notice for an owning manager or the person. (karm-zlny)
- Karma pastes a new agent's first task as it would a tell, even if the screen is unfamiliar
  or busy, the capture fails, or the pane is in copy mode. A recognised blocking menu still
  stops the send. When `karma agent create --prompt` sends the task, its result reports the
  task's receipt. (karm-zlny)
- Karma attempts ordinary tells even if the screen capture fails. An ordinary tell can reach
  a scrolled pane without changing your scroll position. Karma attempts notices and goal actions
  on unfamiliar screens. When a recognised blocking menu is open, it refuses the tell and explains why.
  A tell can join text already in the composer. For a raw command, Karma first tries to submit a
  visible draft as written, then sends the command unless a blocking menu opened. If the draft
  remains, the command can still join it. Delivery stays unconfirmed if Karma cannot verify it.
  A standalone interrupt can dismiss a prompt before stopping the turn and reports a screen
  capture error if one occurs. (karm-yqle)
- Karma distinguishes Claude Code's sign-in menu from output about sign-in or an API error.
  Quoted sign-in text in Codex or Cursor output no longer looks like a sign-in screen.
  (karm-kw39, karm-mmjy)
- Karma confirms more Antigravity tells when loading, working through a plan or showing an active
  status line. It recognises an Antigravity first task from the plan spinner.
  (karm-ud7g, karm-05qi, karm-1o99, karm-5qfs)
- An explicit goal accepted into Antigravity's native queue reports that it is queued. (karm-3ptb)
- Tells and notices that may have been sent show as unconfirmed in history, including JSON.
  A tell sent during Codex startup can stay unconfirmed after it runs.
  (karm-sryc, karm-fejg, karm-d9ms)
- Karma can retry Enter for a tell it finds still in the composer and confirm delivery even when
  some saved history is unreadable. (karm-n6qn, karm-gvhp)
- Rebuilding the tell history index no longer holds the lock used by operations across the
  machine. The watcher updates changed entries during ordinary operation without constantly
  rebuilding the index. (karm-8uh9, karm-o93o)
- Before a forced model switch, park, restart or update interrupts an agent, Karma checks its queued
  tells within a time limit. If it cannot read them, it refuses before interrupting the agent.
  (karm-y8je, karm-jtvi)
- Karma serialises its writes to the same agent pane so tells, notices and agent controls cannot
  mix their keystrokes in the composer. (karm-w4yj)
- A tell carrying a live report can reach a busy manager in another session. A tell to a saved
  session that is stopped says the session is stopped. (karm-4nln, karm-fr9j)
- After a restart or an update that restarts sessions, Karma skips the warning that an Antigravity
  tell may still run when it can confirm which turn already took it. Repeated identical tells stay
  unconfirmed when Karma cannot tell which one ran. (karm-7z9w)
- The manager of an owned session gets its workers' prompt notices. The owning session is warned
  when the child manager repeats an answered prompt. Failed turns and hard usage limits can
  also notify its owner. Karma avoids sending a second copy of the same warning when delivery
  is uncertain.
  (karm-tem9, karm-s4v8, karm-17u4)
- A clipped Antigravity plan above the Auto composer no longer triggers a stuck prompt notice.
  (karm-ydj5)
- When Karma sees Codex newly queue a tell behind its current step, the unconfirmed delivery
  warning identifies the queue. When it detects compaction, the warning says so. (karm-ef50)
- During a running turn, `karma crew status` shows a Claude Code or Codex tool approval when
  Karma recognises it as blocking and still awaiting an answer. Codex model picker prompts
  show their question. A guarded reply to a Codex Replace goal prompt stays valid as text
  streams above it. (karm-uerz, karm-j4xq, karm-2hj6)

### Sessions and agents:

- `karma init` creates a main session on a fresh setup. On an existing setup with local
  roots and no main session, interactive init asks the person which root to name and offers
  Not now. The person can also name a root with `karma main NAME`. A vacant main role can go
  to the first root created. Updating or restoring an existing setup leaves the choice alone.
  (karm-fyyv, karm-vcfe, karm-0q5t)
- The person or the current main manager can hand the main role to another local root with
  `karma main NAME`. The main manager can rename another local session or use
  `karma transfer --yes` to move it to a local owner or to `@person`.
  (karm-nker)
- The person can use `karma transfer` to move sessions to a local owner or to `@person`.
  Other managers use `--yes` and can move descendants to their own session or another
  session in their branch. The main session must stay a root. Terminal confirmation
  groups the sessions and their children and shows the keys to confirm or cancel.
  (karm-tem9, karm-e48m, karm-nt4z)
- `karma delete` refuses to delete a stopped session that still owns children, even with
  `--yes`. Only the person can delete the main session, and if other saved sessions exist,
  they must name an eligible root with `--new-main`. Karma refuses to archive the main
  session while another root remains. (karm-tem9, karm-t3kz)
- A direct owner can inspect a stuck child manager and answer a prompt if it still matches
  what Karma showed. The main manager can inspect and answer a current blocking prompt in
  any local manager. Both roles can interrupt or restart just that manager, including a busy
  manager with `--force` for restart. Before restarting, Karma checks whether it submitted
  the existing draft and asks for explicit consent if restarting would discard it.
  (karm-yfbq, karm-fyyv, karm-khcm)
- With linked terminal Open enabled, a raw terminal can switch directly to a verified vacant running seat on Link protocol 21 or newer. Older peers use the ordinary switch. (karm-8pmc)
- `karma open NAME` opens a local session. To open a linked session from the terminal,
  enable `link.terminal_linked_sessions` and add `--host HOST`. Linked terminal Open is off
  by default. (karm-r85o, karm-pmnu)
- In an interactive terminal, `karma agents` groups agents by session and shows their
  state and resource use. It shows the local machine by default. Add `--links` for linked
  machines or `--verbose` for parked counts and background terminal details. Each machine's
  footer shows running sessions, live, busy and idle agents, CPU cores and use, and total and
  free memory and disk. (karm-w7gf, karm-2s9h, karm-4o4m)
- `karma agents` omits agents from archived sessions in both the table and JSON. Its `TASK`
  column shows only open or in progress tasks assigned to the agent. (karm-wmzd, karm-5hpl)
- The Pi extension can defer a requested goal pause until the current round ends. (karm-dxbg)
- The bar counts agents from the same rows as `karma crew status`. The bar and Mac app keep the
  last known state when a reading goes stale. The bar drops the uptime line.
  (karm-hjfa, karm-11fr, karm-crg1)
- A linked terminal says when it is waiting for a fresh screen or cannot get the session list.
  Wait for the fresh screen before typing. (karm-2dge)
- Linked terminals wait through brief drops before showing the reconnecting notice. (karm-rlsi)
- When another terminal takes over a linked session, the displaced viewer shows the session name. (karm-widc)
- When macOS blocks a screenshot thumbnail dropped into a linked terminal, Karma asks you to save it and drag the saved file from Finder. (karm-eipw)
- With linked terminal Open enabled, resuming from the linked paused screen or reopening from
  its viewer retries if the other machine is too busy to return its session list. (karm-81gw)
- If the other Mac takes too long to reply, Karma can say "Link timed out. Check if it finished."
  (karm-ks7f)
- Starting or resuming a session leaves its owners as they are. This includes opening a stopped
  child from a linked 0.5.2 Mac while its owner is paused. A manager can use Start to resume
  a paused session over Link when the host runs the 0.5.3 release or later. A 0.5.2 host and the
  protocol 19 alpha refuse manager Start. Update the host or send a tell to resume the session.
  (karm-dpi4, karm-ylxv, karm-f99b)
- When a person sends a tell to an agent in a paused session over Link, Karma resumes that
  session and waits for it to be ready before sending the tell. (karm-cm77)
- A person can use `karma restart NAME` to bring back a paused or stopped session locally or
  over Link. (karm-hhxm)
- A person can pause a linked session from the bar or the terminal even when another terminal
  is attached. Confirming Pause detaches viewers so the pause can finish. Both actions need
  Link protocol 18 or later. Hosts on 0.5.2, 0.5.3 RC 3 or the protocol 19 alpha cannot handle
  them. (karm-vdae)
- The terminal confirmation for Pause, Stop and Archive shows which busy agents and
  descendant sessions are affected. In a small terminal it can show counts instead.
  (karm-uqbk)
- The launcher and terminal session picker use the session table, one machine at a time.
  The picker reloads the list when opened and can open running, paused and stopped sessions.
  It shows ownership even in a narrow terminal. (karm-sxa2, karm-uq50, karm-va39, karm-tsuj)
- The terminal's session switch keys cycle through directly owned local sessions by default.
  Set `sessions.switch_direct_reports` to `false` to include descendants. When linked
  terminal Open is enabled, both modes also include live linked seats. (karm-7h6d, karm-ubne)
- With linked terminal Open enabled, opening a paused session over Link can retry the attach if
  the selected viewer seat is replaced. If the terminal loses its connection during the attach,
  the paused sessions screen shows the original error. (karm-h2zm)
- Restart, stop and restore check fresh agent state even when the pane hides the composer or is
  in copy mode. A restarted Codex row uses its new run. (karm-nefm, karm-bxsm, karm-p7hr)
- Restarted agents stay busy while their composer loads. Old errors redrawn on restart no longer
  block readiness at the new composer, and a tell just after an Antigravity restart can go through.
  If an agent reaches its restart limit without launching again, Karma saves the failure so it
  remains visible in status views. (karm-6ssb, karm-m0sq, karm-hmzk)
- Karma recognises the Codex 0.172.0 navigation footer, including Vim and warning indicators,
  when starting or waking an agent, sending it a tell or checking whether to interrupt it.
  It reads the current achieved goal marker and preserves draft lines that quote the queue shortcut.
  (karm-xy3y, karm-kt6n, karm-nw8v, karm-omn0, karm-9kzq, karm-c177)
- `karma crew status` shows a parked agent as soon as it parks and shows the latest available
  transcript text during a Codex turn. Status rows keep their source when saved or displayed.
  (karm-247o, karm-hhtd, karm-10vg, karm-l74l)
- `karma crew status` shows a working Antigravity agent as busy when it has queued tells. (karm-zu1t)
- Karma no longer treats a dismissible announcement above an Antigravity message box as a prompt,
  including when the agent is idle. (karm-zu1t)
- A tell left queued by a stopped Antigravity run no longer keeps the resumed agent from showing
  idle. (karm-zu1t, karm-ap4q)
- Antigravity keeps a working turn visible when a help tip is open, and keeps a finished turn
  when a goal marker beside a tool call is ambiguous. It keeps live status across New Year
  and does less work to check an idle turn whose history is unchanged.
  (karm-xfj8, karm-uiol, karm-fvh0, karm-r5n5)
- Cursor reports a stopped sign-in screen as signed out. Antigravity reports an error when it stops
  at sign-in or on a backend error. Active Antigravity retries stay busy.
  (karm-2edy, karm-e1lc, karm-d971)
- Codex and Antigravity show a stopped usage limit as an error with its reset time when available.
  A live retry stays busy. (karm-qd5i)
- `karma agent see` keeps Antigravity reply lines that look like status text. Karma also shows and
  remembers Antigravity model and effort changes made in the agent's pane. (karm-omcw, karm-q693)
- `karma agent see` can fill in older Antigravity replies from its transcript when it can match
  them to the visible conversation. It also keeps live output readable during a turn and shows
  the Claude Code and Pi model and effort footers outside the requested line count.
  (karm-r1vj, karm-osrs, karm-64mc, karm-50v9, karm-gt6u, karm-e483)
- The Done indicator waits for a tool's reported background work to finish. (karm-lzlf)
- An imported Codex conversation keeps its own model. A Codex goal read preserves words that wrap
  at a hyphen. (karm-e9fd, karm-l0ep)
- When a forced model switch pauses a Pi goal, Karma prints the command to resume it. Asking to
  clear an achieved Antigravity goal reports that it is already complete and keeps it in place.
  (karm-ozcw, karm-vq12)
- `karma agent goal clear` reports that Cursor cannot clear a goal before waking the agent.
  Model change errors name the tool whose model or effort is unavailable. (karm-dk3z, karm-tsrr)
- Karma reports Pi provider failures that stop at a sign-in or recovery prompt. Pi model
  discovery explains when Pi exits before returning its catalog. A malformed Pi session
  MCP file is reported by path. (karm-ttee, karm-03kp, karm-qlzc)
- Karma checks whether a new Claude Code or Codex agent is ready before trying its first task.
  It uses evidence from the new run to confirm accepted first tasks, even after a slow start.
  Uncertain first tasks show as unconfirmed. (karm-z314, karm-onvs, karm-6eus, karm-68us, karm-kfu7)
- Karma submits a new Claude Code agent's first task if it finds the task still pasted in the
  composer after a slow send. A transcript read deadline after confirmed delivery goes to the
  session log and leaves the receipt delivered. (karm-97vx, karm-5etv)
- When you create an agent with `--prompt`, Karma can wait for another operation to release
  the lock before spending the first task's delivery time. It can also confirm a first task
  from transcript evidence that arrives after the send. (karm-lsnu)
- A person can manage any local session. A manager can interrupt or restart its own session and
  start, pause, stop, archive, rename or restart sessions it owns, including descendants of those
  sessions. A manager handles descendants first. Before pausing their owner, they must be paused,
  stopped or archived. Before stopping it, they must be stopped or archived. Before archiving it,
  they must be archived. Pause checks whether the selected session is running. Karma permits one
  start, restore or restart of a session at a time. If a failed agent start needs to close its
  launch pane, Karma stops that pane's processes. Only a person can run `karma settings reset`.
  (karm-tem9, karm-ul7n, karm-0ol4, karm-fekx, karm-zg7r)
- The person and any manager can use `karma start NAME` to resume a paused local session.
  If a manager sends a plain tell to another local session's manager, Karma resumes the
  paused session and sends one copy of the tell once its manager is ready. The person or an
  owning manager must first start a stopped or archived session. (karm-br4y)
- When you start or restart a session, or open it in a terminal, Karma can keep checking
  within the original wait for its manager to be ready. It can recognise that a resumed
  Claude Code manager is ready for input. A second local terminal Open can follow the same
  start and show its result. (karm-81gw, karm-mtu6, karm-czuv)
- When you resume a session in the app or a terminal, locally or over Link, Karma can keep
  the saved screen until the manager pane can draw, then show the live pane while the
  session is still starting. The app keeps the live workspace when the start succeeds
  and can show why that same start failed if it stops. (karm-op81, karm-yqle)
- Showing a linked session while it resumes needs Link protocol 20. With older clients, including
  0.5.2 and the protocol 19 alpha, a 0.5.3 host waits for the paused Open resume to finish before
  replying so the client can attach. On 0.5.3 clients, enable linked terminal Open first.
  (karm-lmti)
- Before attaching to an exact paused resume, Karma checks for Link protocol 20 or newer on the active connection for both raw and sync. (karm-gn2x)
- Karma checks manager readiness with fewer calls to the terminal server when starting a
  session and can retry one brief disconnect during that check. (karm-yws4)
- When a local terminal Open or local session picker is still starting a saved session, Stop
  prevents that Open from bringing it back. An explicit later Open can start the saved session
  again. With linked terminal Open enabled, an Open of a stopped linked session can still
  start it if the host accepts the request after a Stop. (karm-ehvi)
- Local terminal Open and the local session picker can reconnect to the same saved session when an
  update replaces the server, even if the live pane had already appeared. If the start fails after
  that pane appears, the terminal can report the failure. (karm-ehvi, karm-op81)
- Start and resume logs record each attempt's outcome, including refusals and their reasons.
  For Link, the requesting Mac and the host use the same request ID. If a manager verification
  sample times out, the logs show it separately from the final start outcome. (karm-n6wi, karm-6ujr)
- `karma ls` shows startup progress. Both `karma ls` and `karma doctor` explain when Mac sessions
  are waiting for someone to log in after a reboot. Restore continues with the other sessions if
  one saved entry is malformed.
  (karm-9e6m, karm-gm7c, karm-7d3p)
- When a linked machine's listing cannot refresh, the terminal marks its last reported
  state as cached. Large Link listings can omit owner labels to keep the session rows
  available. (karm-hpn0, karm-i216)
- Interactive `karma ls` shows one session table per machine, stars the local main session,
  and indents children under their visible owners. It lists local sessions by default and
  names linked machines below the table. Use `--links` for their tables and `--verbose`
  for parked counts. Piped and JSON listings keep their format.
  (karm-jl94, karm-l4rg, karm-fi2x, karm-971l)
- Interactive `karma ls` shows the active update notice in place of startup advice.
  Session tables keep shortened names distinguishable within each machine's list and show
  the most recently paused sessions first where their ownership permits it. Undated paused
  sessions come last. (karm-33i4, karm-t9j4, karm-0uc1)
- When Karma refuses to reopen a saved conversation, it keeps the reason and gives recovery
  commands for the caller's role. When recovery requires deactivating a worker, it identifies
  the manager pane and names the session in the command. (karm-cjjw, karm-u64t)
- `docs/outage.md` explains what to check when sessions do not start. (karm-u1be)
- `karma machine` shows CPU, memory and disk use. It groups active and quiet sessions and
  shows available CPU and memory figures for sessions whose activity is unknown. When your
  own session's saved status is stale or missing, Karma can use live agent readings to group
  the session and show its manager status and worker counts. A worker that reaches its restart
  limit counts as an error in the session summary. Name a session to see its agents. Use
  `--show-inactive` to include parked agents. (karm-0j8w, karm-o0lq, karm-r9xn, karm-mbzi, karm-r6xi)
- `karma machine` omits the Quiet and Parked lines when their counts are zero. (karm-c6rh)
- `karma new` skips ready toasts while it creates a session. (karm-7w6n)
- The watcher uses less CPU by reading a busy Antigravity agent's status once per check
  and processing each changed transcript once per usage check. (karm-86y5)
- A low disk notice directs cleanup to the machine owner. (karm-mqku)
- Task dependency help explains that tasks in the same project can depend on each other across
  sessions. (karm-ofdn)

### Setup and updates:

- Linked machines show the names saved for them on your account, including in the app and
  on the web and phone. Use `karma link rename` to change a name. Pairing no longer takes
  local names in `karma link accept` or `karma link add`, or `--as` in SSH setup.
  `karma link alias` was removed. After updating, use the current machine name or fingerprint
  if an old `--host` selector no longer works. A retired alias cannot select a different
  machine. (karm-c1y5, karm-stde, karm-1l05)
- On Linux and Windows via WSL2, Karma calls a device a computer. (karm-spjq)
- `link.stream` now defaults to `auto`. In 0.5.2 it defaulted to `sync`. Auto uses sync on measured slow links or metered macOS connections. On unmetered connections, it uses raw when the link is fast or timing is unavailable. It falls back to raw if sync fails to open. (karm-r9jw)
- Verified session managers can use `karma settings get` and `set` with `--host` for `link.stream`, `link.terminal_linked_sessions` and `link.desktop_linked_sessions`. Update hosts below Link protocol 23. (karm-8hch)
- The tool settings `command`, `enabled`, `permissions`, `auto_update` and `unset_env` and the settings `dictate.enabled` and `sentry.dsn` are reserved for the person. Only the person can run `karma tools enable` or `karma tools disable`. (karm-8hch, karm-1aoj)
  Local managers can install or uninstall plugins with `--human-approved`. These commands
  update `plugins.installed` and migrate legacy names from `features.experimental`.
  Both plugin keys are read-only through `karma settings set`.
- A person's channel update skips an older version unless they explicitly request it or
  recover from a withdrawn build. An agent's `karma update` without a version installs what
  the channel serves, even when it is older. (karm-qxqx, karm-if02)
- The update badge skips older RC builds unless the installed build was withdrawn. (karm-u1do)
- Clicking an RC update badge can install the advertised release candidate. (karm-gs11)
- If the CLI and server use different runtime generations, Karma reports the mismatch.
  Agents see the diagnosis without an instruction to update. (karm-gyqf, karm-if02)
- The installer now counts installs by reporting progress and fixed failure codes. It sends
  the Karma version when known, operating system family, processor type and a pseudonymous
  device ID. It sends no raw machine identifier, usernames, file paths or session contents.
  It skips reporting for development installs and installs run from a Karma session, and
  respects the telemetry setting and `DO_NOT_TRACK=1`. (karm-afgt)
- The first interactive `karma new` shows the crew while it is being created. Press a key, including
  Tab, to open the session. The screen shows how to leave with Ctrl+C. A refused start clears
  that screen and leaves the error. After detaching, Karma shows how to open the session again.
  Piped `karma new` can return once the panes exist while the agents are still starting.
  Ctrl+C on the first crew screen can exit with status 130, restore the terminal
  and tell you how to reopen a session that was already created. (karm-i4g5, karm-6x7n, karm-dff7, karm-gva6,
  karm-7zct, karm-t1vc)
- Ctrl+C at an early `karma new` prompt cancels setup. If this command started the server
  directly and nothing else needs it, Karma stops it. Ctrl+C also works after you press Enter
  on the first crew screen, and Karma restores the terminal if creation fails. (karm-t1vc)
- If a model or effort check times out, `karma new` warns and can start the chosen tool with the
  requested settings unchecked. (karm-i4g5)
- `karma new` shows the available tools in the folder trust question and selects No by default.
  It checks Antigravity workspace hooks and MCP configuration, and refuses before launch if the
  chosen tools cannot start without project code. (karm-itwy, karm-gpof, karm-j28s, karm-xukp)
- Karma adds a shell hook to the agents it starts or resumes. It blocks commands such as
  deleting a session or resetting settings. Claude Code and Codex need hooks enabled for the
  block to run. Ordinary Karma commands keep the tool's existing permissions. `karma secrets run`,
  mutation testing with a supplied test command, statusline forwarding and plugin removal with
  `--human-approved` go through the tool's approval process. Codex uses its configured approval
  policy. Pi asks the person in an interactive session and refuses these commands without one.
  (karm-h8gz)
- `karma init` runs its checks in parallel, reports each result and keeps existing setup if
  interrupted. First setup fails if the only selected tool is too old or rejects its key.
  (karm-fu3m, karm-ep8x, karm-m3qr)
- Once a tool's sign-in is confirmed, plain `karma init` groups missing optional tools in one note.
  Missing tools that are enabled or explicitly requested still show install instructions.
  Successful setup points to `karma open NAME` when sessions already exist.
  (karm-3v9w, karm-w7a1, karm-xyss)
- `karma tools enable` reports a tool's startup or first turn error as soon as it is known.
  `karma tools` shows the account, plan or provider each tool is using when available.
  (karm-29a0, karm-rbj0, karm-vzjz)
- `karma tools` warns when a configured command is missing and checks sign-in using the
  configured route. Setup recognises Claude Code 2.1.332's marked replies. New Antigravity
  agents default to Gemini 4 Neon at high effort. (karm-5v3r, karm-9rh5, karm-0avk, karm-qnq7)
- `karma doctor` names slow checks as warnings, explains missing dictation models and clears its
  link listener warning once the listener starts. Both `karma tools` and `karma doctor` explain
  when they cannot verify an Antigravity sign-in. (karm-2t4w, karm-xoih, karm-5ngs, karm-2wv3, karm-xbyq)
- `karma doctor` checks current sign-in, can reuse recent tool checks, and reports a model
  catalog timeout separately from a rejected model or effort. Healthy checks need no warning,
  and an intentionally disabled recorder needs no repair. It warns if a connected machine's
  configured SSH fallback failed its check. (karm-5tur, karm-9hso, karm-0nm0, karm-ru5o, karm-f9n2, karm-x5g0)
- Link diagnostics record changes in peer connection state and report when relay sign-in
  expiry ends a connection. (karm-5bof, karm-dub3)
- Antigravity can run supported read-only Git commands in its sandbox, including `git ls-remote`.
  A sandbox denial of the session socket now explains the denial.
  (karm-hnda, karm-z4zw)
- `karma update` and `karma tools update` update enabled tools installed through their official
  installers to the latest tested versions. They skip package manager copies and tools whose
  installer only offers an untested version, keep any newer versions, and preserve the working
  copy if an update fails. `karma tools update latest` selects current vendor releases even if
  Karma has yet to test them. (karm-wrrd, karm-ui5b, karm-wbvt)
- A `karma update` started from a pane keeps running when it replaces the server. A failed Mac app
  update warning names the requesting session. The update screen drops its footer.
  (karm-i63y, karm-743q, karm-dpxg)
- `karma update` shows progress as sessions return. When output is piped, Karma reports
  each session's final result, including when restore fails and the replacement server is
  confirmed absent. If Karma cannot verify that a goal is active, its notice says so.
  (karm-cypw, karm-ywwr, karm-tjct)
- Updates can replace a running server even when it has no sessions. If Karma cannot stop
  the previous server, or you cancel its confirmation, Karma restores the previous CLI.
  Karma checks that the replacement server answers before completing the update.
  (karm-la4c, karm-yqle, #2900)
- Uninstall keeps saved Claude Code and Codex conversations and the local record of
  messages you sent. It removes the generated skill view. (karm-g10w)
- Explicit agent restarts load current launch settings while reopening the saved
  conversation. (karm-h8gz)
- An update avoids waiting for settings when there are no old settings to migrate. You can
  save an existing key binding again with the same spelling. (karm-cfpd, karm-s8fu)
- The installer tells you how to put Karma on the current shell's path even when your profile
  already has the right entry. (karm-w9v6)
- The CLI page lists all five tools, the short changelog links to the full history, and Quick
  Start names the correct default session folder. (karm-y00d, karm-i3s5)

### Usage:

- `karma usage --host HOST` reads a saved report within your scope on a linked machine
  on the same account. Named agent reports, custom time windows and recalculation still
  run locally. Update hosts below Link protocol 22. (karm-u7ej)
- `karma usage` shows the Antigravity and Cursor plan and account when their tools report them. (karm-7elc)
- If Cursor is enabled and there is no saved billing reading, Karma makes an automatic
  first request even if you only use Cursor outside Karma. (karm-mk9m)
- Automatic usage checks for idle tools with healthy readings run at most once every four hours.
  This lets a background check renew saved Claude Code or Codex account details even when
  you have no new turns. (karm-e4is, karm-mk9m)
- The launcher's Tools in use section reads the saved usage report and hides expired figures.
  The launcher can draw the session table before the usage figures arrive. (karm-3eer)
- `karma usage` at a person's terminal shows a shorter report with account emails, named quota
  bars and Codex credit resets. The five-hour windows stay available in detailed views. Text
  reports omit the Tip and data age reminders, and sort sessions by spending in the last 30
  days. (karm-4yr3, karm-ny8o, karm-m6wt, karm-sxuu, karm-x8po, karm-zmou, karm-hyo0, karm-20rb, karm-kx0e)
- A person's usage report lines up quota bars with their pace and puts failures below the
  tables. It names tools with unreadable transcripts and shows a Codex account read failure
  once. Historical reports with an explicit end date label the day and period with dates.
  (karm-b623, karm-f4q7, karm-sikk, karm-c3rr)
- Usage advice in JSON names the configuration path when two accounts for the same tool share a
  plan. (karm-vutd)
- Plain `karma usage` shows the saved report promptly, refreshes old data after an update and
  refreshes recently read views in the background based on spending or age. The background
  refresh cooldown applies per view. Once a session's refresh finishes, another session can start
  its own. A failed transcript read preserves the last complete report. The saved report can update
  shared quota forecasts when the running agents change. A crash record newer than the report and
  the worker's last start leaves that worker out of the forecast. If Karma cannot list the agents,
  it tries again the next time you read the report.
  (karm-lvw1, karm-czme, karm-8kwy, karm-ozz5, karm-7u84, karm-hmzk)
- Automatic quota checks use recent activity. They can also retry a failed reading while the
  tool is idle or check again after an idle Antigravity sign-in. Run `karma usage --refresh` to
  ask for fresh data even while a tool is idle. (karm-aqgy, karm-2d00, karm-j5zk)
- When Karma checks a saved usage report against matching Claude Code readings, it uses the
  newest usable reading for each quota window. (karm-mtll, karm-vydj)
- Karma keeps a private log of requests to check usage. Quota checks can continue if the
  log cannot be written. (karm-mtll, karm-t21n)
- Older readings keep their quota and pace when available. Karma hides quota, plan, email and
  billed spend when Cursor's shared account reading expires. The usage summary can still
  report an actual refresh failure, including a Cursor timeout. Cursor's background refresh
  allows more time for its reply.
  (karm-icup, karm-ggqr, karm-1q4z, karm-ljup)
- Cursor usage shows personal spend on Enterprise and separates included and on-demand usage
  on standard plans. (karm-egp5)
- Usage reads Antigravity quota from its shared sign-in and recognises live Antigravity agents.
  (karm-as01, karm-xkf0)
- Usage estimates a model without a listed price from the closest priced model when it can.
  A report scoped to a session or agent identifies the price used when one is shown.
  (karm-eq01, karm-wz8m)

### Audio on macOS:

- Call recording skips known dictation and screen recording apps. Use `ignoredClients` or
  `allowedClients` in `~/.karmayoga/audio/config.json`, then run `karma audio restart` to
  control which other apps can start a recording. (karm-4stf)
- New audio configs label speakers in call transcripts by default. Existing configs made from
  the old template can pick up the default when audio setup or repair refreshes them. (karm-pyub)
- Selecting a meetings model starts its download in the background. Audio repair can prepare a
  speech model during a call after an update, and an unreadable recorder config no longer blocks
  saving the dictation model setting. (karm-a88b, karm-zw60, karm-8n0w)
- Karma verifies a speech model again if its file changed without changing size. Cancelling
  one download request leaves another active request for the same model running.
  (#2896, #2899)
- Audio repair tries to bring an enabled, stopped recorder back before waiting for a speech
  model. It checks recorder status again afterward. You can turn recording off while the
  model is prepared. During a recorder upgrade, repair asks you to try again if the CLI or
  recorder changes while the model is being prepared.
  (karm-chx9, karm-3byt, karm-0oij, karm-l9fr)
- Audio setup and repair can upgrade a loaded recorder when it is safe. When switching to the
  new tool search path, Karma checks for `ffmpeg` before stopping the recorder. The recorder
  and `karma doctor` use the same search path for recorder tools. An ordinary update reload no
  longer logs an error.
  (karm-mri0, karm-0v6o, karm-a7yh)
- Audio status, repair and `karma doctor` explain when a loaded recorder is unresponsive.
  A pending recorder update with no other problem is shown as a note.
  (karm-lqvz, karm-6gpc, karm-8yy1)
- Uninstalling the audio plugin requires stopping a loaded recorder first. If no recorder is
  loaded, uninstall can run before someone logs in to the Mac. (karm-yme4, karm-36bv)
- Karma lowers agent scheduling priority while a call records. After a Zoom, Meet or Teams
  call releases the microphone, the recorder waits at least 30 seconds to finish if the app
  stays open, or longer if you set a longer delay. It can finish sooner if it confirms the app
  quit or another call app took over. (karm-k9va, karm-cgd7, karm-4pq9)
- Dictation recovers when the microphone format changes. Call recording can reconnect the same
  mic or fall back to the built-in mic and preserves the reason when a mic ends during a rebind.
  (karm-tifp, karm-wgyk, karm-najm, karm-2g3x)
- A Zoom, Meet or Teams call can stay in one recording through a headset switch. If Karma
  confirms a handoff to another call app while waiting after the microphone is released,
  the first file keeps the other side's audio up to that point. The recorder keeps capturing
  a healthy microphone if system audio stalls, and gives system audio time to return when the
  output device changes.
  (karm-gc31, karm-zzua, karm-vq1k, karm-4pq9, karm-hkoi)
- Recovery keeps readable audio tracks and the verified prefix of system audio after a capture
  fault. Transcription can read tracks when the container has no duration. (karm-jpc0, karm-u86m, karm-pa0d)
- Low disk space can defer recording finalisation while other transcripts continue. A successful
  capture result is kept when an adopted recorder stops. (karm-w6jy, karm-lcol)
- The recorder stops a capture if it cannot save that the call ended. This keeps another
  call from joining the same recording. (karm-zrk9)
- Deferred transcription can resume once the recorder is idle. If a new call starts first,
  transcription stays queued. The recorder scans saved transcripts less often in the
  background. (karm-4zuu, karm-tqts, karm-9xew)
- Audio salvage treats the retained parts of one failed recording as one attempt and keeps
  it discoverable by session afterward. If several attempts match, select the file to
  recover. (karm-v7ct, karm-q48v, karm-0zxn)

### Browser, reviews and feedback:

- If `karma browser read` finds no text while Chrome is still loading the page, it reports
  that the page is loading and suggests running the command again. (karm-nxcq)
- The truncated history warning in `karma code-review` names up to five affected pull
  requests and counts the rest. (karm-vv04)
- Feedback reports leave more space for recent errors in their attached logs by skipping
  timings from fast tell history refreshes. (karm-s63j)

### Backup and messaging plugins:

- Backup can select multiple sessions, resume interrupted jobs and use S3-compatible
  destinations. Restore can read from a registered destination and preview conflicts
  before writing. (karm-hwc6)
- The WhatsApp plugin installs its bridge dependencies and checks for Node 22.5 or later.
  On macOS, the linked account syncs at login and every six hours. (karm-hwc6)
- Email keeps mailbox definitions on the machine and access grants per session. It verifies
  the requesting session before reading its saved credentials. (karm-hwc6)

### Docs and skills:

- The agent skill changed.
- The manager skill changed.
- Help changed: karma, karma agents, karma archive, karma delete, karma feedback note, karma feedback close, karma feedback reopen, karma init, karma ls, karma human, karma machine, karma new, karma slack dm-open, karma social, karma social serve, karma tools, karma tools update, karma transfer, karma usage, karma agent create, karma agent deactivate, karma agent see, karma crew tell, karma doctor, karma interrupt, karma pause, karma restart, karma settings, karma start, karma stop, karma tasks dep, karma tasks dep add, karma tasks dep remove, karma tools disable, karma tools enable.
- Manager help omits `karma settings reset`. `karma link` help refers to machines on the account.
- The manager instructions put command execution and edits with the manager or its agents,
  explain how to ask for permission for a specific action, and describe `karma human`
  activity as an estimate. (karm-g6zq, karm-mupf)
- Help for feedback notes, closing and reopening explains which details each action sends.
  (karm-4sdc)
- Help for `karma slack dm-open --confirm-human` says to use the flag only after a person
  approves the exact action. (karm-b28x)

### Known issues:

- When another call app takes over the microphone, a short gap between recordings can cut off
  speech from other participants. (karm-gxx2)
- If system audio stops for the rest of a call while the microphone keeps working, Karma records
  only the microphone from then on. The bar shows a yellow dot and `karma audio status` shows
  `LOSS`. Karma sends no alert for the loss of system audio. (karm-1jf3)
- A tell cannot wake a parked agent on a linked computer. Wake the agent on that computer first. (karm-a0ay)
- Opening a linked session by name can show "request admission is full" while Karma looks up
  the session. Try opening it again. (karm-81gw)
- A file dropped into a linked session can be pasted into a different pane from the one that
  appears focused. Check which pane received the file before pressing Enter. (karm-s82k)
- macOS can block access to the floating screenshot preview when you drag it into a linked
  session. Drag the saved screenshot instead. (karm-eipw)
- `karma agent goal NAME` can show unknown for an Antigravity goal while it waits on a tool
  approval or after it completes. The goal still runs, so check the agent's screen. (karm-vcgh)
- `karma agent interrupt` can report interrupted while an Antigravity agent's turn keeps running.
  Check `karma agent see NAME` before relying on it. (karm-pv45)
- `karma start`, or resuming a paused session, can print "Waiting for an unknown screen" while a
  tool is still drawing a long resumed conversation or shows a blank screen at startup. The session
  starts normally and needs no answer. (karm-c9r2)
- Opening an archived session in the local terminal can wait until its manager is ready before
  showing the pane. In 0.5.2 the terminal could show the manager while it was starting. (karm-evv0)
- If karma's terminal layer stops suddenly, a session can stay failed because its old agent was
  still exiting. `karma open NAME` or `karma start NAME` brings it back. (karm-eloe)
- The app can briefly show a replacement run's conversation beside the earlier linked terminal
  frame. If a Resume reply arrives after the app sees that the session stopped, Start can stay
  disabled. (karm-jjox)
- Busy or compacting Codex agents, and Cursor agents shortening their conversation, can take
  a tell that Karma cannot confirm at the time. An earlier identical tell can also make
  delivery ambiguous. Check `karma crew history --full` and use
  `karma agent see NAME` if you can inspect the pane. Otherwise, wait for a reply or ask the
  recipient to check before resending.
  (karm-33t7, karm-3q3e, karm-0ruw, karm-0sye)
- A tell to a busy Claude Code agent that queues it can be reported as failed: `karma crew tell`
  exits 1 and says to check the pane before resending, although the agent took the tell. The
  history row can turn to delivered later. A resend can arrive twice. Check `karma agent see
  NAME` or wait for the reply before resending. (karm-zsh8, karm-43na)
- A tell sent with `--interrupt` to a Codex agent that is busy or has just started can reach the
  agent twice, and the agent may act on it twice. `karma crew history` shows it once. Check
  `karma agent see NAME` after such a tell. (karm-zifo)
- A tell sent during Codex startup, a Cursor draft submitted with a later tell, or a tell
  added to a busy Claude Code draft can stay unconfirmed after the agent takes it. A tell
  sent before the transcript exists can miss early confirmation. Look for the tell in the
  conversation before resending. (karm-z9zn, karm-1f9e, karm-21vw)
- A tell to a busy Cursor agent can stay unconfirmed even though Cursor took it once. Look for it
  in the conversation before resending. (karm-v72b)
- `karma human` can miss terminal activity when a Karma tell to the same agent was sent from
  60 seconds before the turn through 2 seconds after it, or when an earlier queued tell may
  belong to that turn. (karm-c51r)
- Claude Code and Pi can accept a tell into their queue while `karma crew history`
  already shows it as delivered. Check the receiving pane or wait for a reply if you
  need to know when it ran. (karm-s1f6)
- A clipped composer can hide a held tell that is lost when the agent stops. A restart or update
  can also discard a held notice or submit a matching draft when an older tell has the same text.
  Check the pane before stopping or resending. (karm-ilnn, karm-01qs, karm-n1bx)
- An open manager menu can block delivery. Try an undelivered tell again after someone answers the
  prompt. A slow tell or a slow history lookup can delay other sends. (karm-mwhm, karm-3z4p, karm-qudo)
- Waiting for queued tell records during a stop can still delay other operations. If a tell
  times out, check its history before trying again. (karm-b1ss, karm-3syb)
- A tool confirmation during a running turn can still be missing from prompt notices. Check the
  pane if a turn appears to stall. A prompt that briefly disappears can lose its attention
  indicator. If another prompt replaces an answered one and the original prompt immediately
  repeats, the repeat can fail to close cleanly. (karm-uerz, karm-grje, karm-318b)
- A long Codex command can be cut off in an approval notice or in `karma agent see`. Inspect
  the pane before approving. (karm-b4mb)
- A Codex goal pause made during a stop can be missed. Check the goal after restarting the
  agent. (karm-b736)
- If no model is set in Karma or in your personal Codex settings, Karma's Sol choice can override
  a trusted project's Codex model. Select the project's model explicitly in Karma. (karm-na0w)
- Pi can end a turn while shortening its conversation and leave the task unfinished. Sending
  `/model` as a tell can also open the picker without confirming delivery. Check the pane before
  resending. (karm-msry, karm-ex9a)
- When you paste a multiline message into Claude Code 2.1.332 and its first line ends in 32 or
  more spaces, Karma's chat view drops 32 of those spaces. The transcript and the message Claude
  received are intact. Copy from the transcript if you need the exact spacing. (karm-39hl)
- Setting a Cursor goal can report failure even when the goal is active. Check the goal before trying
  again. (karm-44ro)
- Cursor's instruction check covers the first turn. A missing read of Karma's instructions after
  a summary can go undetected. Ask the agent to reread the instructions if needed. (karm-cw5x)
- If Cursor cannot prepare a queued tell for the running turn, pressing Enter to steer can start
  the message in a new turn and end the old one. Check the pane before resending. (karm-t59t)
- A Cursor agent can accept a tell after restart while its receipt stays unconfirmed.
  Check the conversation before resending. (karm-w7by)
- Cursor can report a failed turn without its cause, or miss some provider errors shown only in
  the pane. Check the pane for the original error. (karm-4o1e, karm-mlj7)
- Cursor can start with a model or effort its plan refuses. Choose a model or effort available
  on your plan. (karm-z2fy)
- Cursor's model picker can flicker in an agent pane. (karm-py88)
- When the Mac is under heavy load, Karma's command check for a Cursor agent can time out and
  Cursor blocks the command. Run it again when the load drops. (karm-00wz)
- A live agent can briefly show as unknown when Karma has no current state reading. Check the
  pane if you need to act before status updates. (karm-hokf)
- An Antigravity tell still queued at restart or update can remain unconfirmed and run after the
  agent returns. If the receiving agent was renamed while it waited, history may keep it queued
  and the sender may miss the notice. Check the conversation before resending.
  (karm-vvs2, karm-ppoz, karm-9nhi)
- Karma reports an Antigravity goal as queued only if it sees the goal in the queue during
  the send. If Karma cannot verify the goal within 25 seconds, it reports it as unconfirmed.
  The goal can still run later. Check the agent's screen before trying again.
  (karm-xwp2, karm-3ptb)
- On a Mac with a managed Antigravity sign-in, Usage can show allowance without a plan label
  or omit the account email. Check the account in Antigravity. (karm-17z2, karm-p8yu)
- After switching Cursor accounts, `karma usage` can show the previous account's plan, email
  and billed spend while that account's cached reading is still fresh. Run
  `karma usage --refresh` to request a new account reading. (karm-2ut9)
- Per agent Cursor tokens and cost in `karma usage` can differ from Cursor's bill. Check Cursor's
  account billing page (Billing and Invoices) for what you are charged. (karm-1bio)
- The Codex credit reset notice can disappear five minutes after the last reading. Run
  `karma usage --refresh` to request a fresh reading. (karm-mk9m)
- Several agents on one account can each generate the same quota notice. (karm-ri3p)
- Cursor setup can take about a minute for its tool check. (karm-f5to)
- Pressing Ctrl+C at the roster, name or project code prompt in `karma new` leaves the
  Karma server running when launchd or systemd runs it. The next session uses that server.
  `karma stop` stops the server after the last session if nothing else needs it.
  (karm-t1vc, tracked for 0.5.4 in karm-89un)
- An update can take several minutes when it restarts many sessions. Follow its progress before
  retrying. (karm-yid3, karm-sbax)
- The automatic Pi update can report "unrecognized tool version" even though Karma updated
  and the installed Pi still works. Run `karma tools` to check the installed version. (karm-4ic3)
- If Claude Code asks for approval or refuses when you pipe a command such as `karma ls` to
  `head` or `tail`, run the Karma command on its own. (karm-3y54)
- On macOS with Xcode selected, Git commands from Claude Code can start many short Xcode
  processes and raise system load. (karm-knxs)
- On a Mac with an Apple chip, a native install of 0.3.4 or older can stop at the download when
  updating. Run `curl -fsSL https://karmayogaapp.com/install.sh | sh` from a terminal outside
  Karma. (karm-ik49)
- If the update popup or mouse selection fails to respond over SSH, use `karma update` in
  the terminal or switch panes with the keyboard. (karm-d9su)
- Heavy builds or tests during a call can still interrupt capture of system audio. Run them
  after the call when possible. (karm-k9va)
- Repair can report that a loaded recorder is unresponsive and leave it running. After any
  active call ends, run `karma audio off` followed by `karma audio on` at the Mac. (karm-lqvz)
- An existing audio config from the old template can keep transcripts unlabelled after a routine
  update. Run `karma audio repair` to pick up the new default. (karm-5bf1)
- Under heavy load, `karma machine --cleanup` can show 0 MB if it runs out of time before
  sizing the caches. Try again when the machine is less busy or allow more time with
  `karma machine --cleanup --budget 30`. (karm-hbnj)
- Low disk notices can reach several managers at once. Have one person handle the warning.
  (karm-ubm7)

## 0.5.2

### Compatibility:

- Karma 0.5.2 supports Antigravity agents alongside Cursor, Claude Code, Codex and Pi.
  (karm-yn64, karm-bu1d, karm-ss75)

### Messages and prompts:

- Karma confirms more tells, messages sent with `karma crew tell`, when Claude Code starts or
  queues them, even when saved delivery records are busy or out of date. Karma also confirms
  more tells Pi queues. (karm-4qvl, karm-mxya, karm-69gs, karm-279g, karm-2368)
- When Karma recognises a tell held by Codex during startup, it warns against resending it
  and skips automatic recovery while Codex finishes starting. Check the conversation before
  resending, even if history says failed. (karm-967b, karm-d9ms)
- `karma agent interrupt` can resubmit an unsent tell even while another Karma operation is
  running. (karm-6acg)
- Karma combines several waiting plain notices to the same agent into one message. A notice
  refused before it was entered still needs to be sent, even if Karma later delivers a notice
  with identical text. The saved delivery records track those attempts separately.
  (karm-fkte, karm-zyng)
- Karma skips a stuck prompt reminder while an earlier notice is waiting. It reports a sign-in
  screen once. (karm-vck9)
- Permission notices show the request itself, including the available text of a command.
  (karm-ofmv)
- The Mac app keeps a possibly sent message out of the message box so it is harder to send it
  twice. (karm-10ne)

### Sessions and agents:

- A manager can see and answer a stuck prompt from the manager of a session it owns. Karma
  records the creating session as owner. (karm-tem9, karm-8wk6)
- `karma ls` shows sessions while they start, and interrupted busy sessions get a restore
  notice. (karm-9e6m, karm-dsui)
- On restore, Karma recognises agents that started once their input wait ends and reports
  failures per agent, even when one agent's status is unreadable. (karm-p101, karm-9z1z)
- Karma saves the agent's conversation before stopping a session. Restart or reactivation can leave an agent stopped if Karma cannot recover its previous conversation. If the manager cannot come back, start a separate session to keep working. (karm-ph3r)
- An update that restarts the runtime saves conversation IDs from live panes before stopping them. In 0.5.1, an update could miss an ID that the pane knew before Karma saved it. (karm-y6pm)
- Commands that need the live session, such as `karma restart` and `karma crew tell`, wait up to
  a limit during an update. `karma ls` and `karma crew status` can run during that time.
  Claude Code tells queued during the update can show as delivered. (karm-6u0o)
- After an update, the browser service and a foreground `karma social serve` can reload once
  idle. On upgrade from 0.5.1, the next browser command can replace the old service once idle.
  A manually launched 0.5.1 `karma social serve` exits once idle and needs one manual relaunch.
  (karm-2bh9)
- `karma update --dev` updates the command-line app without installing a new Mac app. (karm-qgyi)
- After a forced restart or model switch, Karma warns that detached commands may still be
  running. (karm-e5kz)
- If a saved model is no longer offered, Karma can wake the agent on the tool's default and tell
  the manager when a message wakes it on the replacement. (karm-wv1g)
- Karma selects the newest Sol when no model is set in Karma or in your personal Codex
  settings. This can override a trusted project's Codex model. (karm-bm35, karm-na0w)
- Karma retries opening the Codex goal picker after a restart so a paused goal can resume.
  (karm-cfn7)
- Agents stopped by a usage limit can continue when it resets, with a grouped report to the
  manager. (karm-o6p4)
- Pi shortens the conversation to make room at Karma's configured limits for agents and
  managers. It picks up changes to those settings while running. (karm-s4h2)
- Detached Claude Code agents refresh AWS sign-in without opening a browser. (karm-2gg0)
- Claude Code agents receive launch rules denying reads of Karma's secrets store and key.
  (karm-xh8l)
- `karma agent see` preserves command output rows, interruption lines and banners and hides the
  empty input placeholder. (karm-58ao)
- By default, `karma agents` and `karma ls` show the error status in the table.
  Add `--verbose` to show available reasons below it. (karm-ynxq)
- `karma feedback --help` points to `karma feedback --all` or `karma feedback show N` for replies.
  The update notice can list fixes to try. `karma feedback send --help` explains what is sent in
  a first report, a follow-up note, a closure or a reopening. (karm-lh74)

### Usage:

- The default `karma usage` report outside a session starts with tool and account information.
  Session reports list their agents, and naming an agent shows its own usage. (karm-dnff,
  karm-ug1m, karm-vxji)
- The spending summary outside a session and its session table show costs for Today, This month
  and Last 30 days. The table defaults to the five highest spending sessions this month and
  shows a total for all sessions. Where available, the report shows when the usage allowance
  resets and when it may run out. (karm-nwia)
- You can name several agents and set a time range with `--since` and `--until`. Both accept
  dates and times, `90m` for 90 minutes, and `today` or `month`. Use `--since today` or `--since month`
  for the current day or month. The default window is the last 24 hours. (karm-c5ps)
- `karma usage` removes `--day`, `--week`, `--month` and `--year` and retires the
  `usage.limit` and `usage.period` settings. (karm-dnff)
- From a terminal outside Karma, run `karma usage --all` to list active and archived sessions.
  It replaces `--all-sessions`. Old scripts that use `--all` for a session, a named agent or
  an agent's own lifetime usage now fail. Use `--since` with the start date for those reports.
  (karm-c5ps, karm-skbj)
- Usage shows tokens and costs by model and makes the displayed totals add up to the shown cents.
  Providers can report billed amounts directly. Karma also calculates costs from recorded
  tokens at published rates and labels those costs as billed for metered APIs. List prices
  are estimates, and unpriced entries have no available price. On Amazon Bedrock, Claude Code pricing
  shows its surcharge, and Pi shows model prices and the correct price labels. (karm-ub9d,
  karm-dq2t, karm-psj0, karm-z3x8, karm-5k3z)
- Usage shows how old its data is and keeps the newest observed Claude Code usage allowance.
  It can also show Codex credits and Pi's billing information. (karm-lkvi, karm-y8zm,
  karm-ub9d, karm-cbfo)
- Usage shows cached readings promptly and can update them in the background. It labels stale
  readings and retries when an account changes during the read. (karm-cbfo, karm-idl6,
  karm-ohbu, karm-mn90, karm-eoy6)
- Usage picks up new transcript entries without recounting old ones. Use `--refresh` for fresh
  usage allowances or `--recalculate` to rebuild usage from its sources. (karm-fsiy)

### Linked machines:

- `karma ls` and `karma agents` show machine names and live counts for linked Macs.
  `karma link ls` shows each Mac's name, sessions and agents. It shows the Karma version at
  100 columns or wider, or with `--details`. (karm-xajj, karm-78f1, karm-xsp9)
- `karma ls --verbose` shows why an agent on a linked Mac is in error. (karm-qv6u)
- `karma agents --verbose` shows why an agent is in error. (karm-ynxq)
- By default, the terminal switcher and the Mac app hide sessions from linked Macs. Turn on
  `link.terminal_linked_sessions` for the switcher or `link.desktop_linked_sessions` for the app.
  (karm-xf9x, karm-sum4, karm-ie5v)
- The most recently attached linked screen can take control of the session. Karma drops any
  pending switch from the previous screen and closes the view when the saved session is gone.
  (karm-44sx, karm-fet4, karm-4qga)
- Keystrokes sent to an agent's terminal stay in order, and typing on the phone shows quicker
  feedback as the remote screen catches up. (karm-29g8, karm-r2m1)
- Links can switch between a direct connection and a relay. Phone links can use a relay when
  a direct connection is unavailable. Linked Macs can return to a direct connection after
  switching networks.
  (karm-29g8, karm-3vxd, karm-d0pv, karm-u0pf, karm-nglf)
- The linked terminal stays open during a connection switch, but input typed during the switch
  can be lost before it reaches the other Mac. (karm-9vlc)
- Web links reconnect after a Mac updates or tries the connection again. Linked Macs can
  reconnect after a restart. (karm-3mjd, karm-3vxd)
- Idle links use less bandwidth and send fewer updates, and the link service quiets down when
  there are no peers or invitations. (karm-tg8b, karm-tv1z)

### Call recording on macOS:

- The bar shows off, on, or a steady recording indicator with elapsed time. It updates promptly
  when toggled and shows the reason if turning audio on fails. (karm-v8cr, karm-zt12, karm-z0wy,
  karm-3973, karm-sbps, karm-tryw)
- The bar warns when the microphone or system audio drops. Verification reports capture loss and
  silence for each track, and audio status checks for a live recorder before saying it is
  recording. (karm-hbzd, karm-dg77, karm-h8iz)
- A qualifying call can stay in one recording if its app releases the microphone for up to 30
  seconds. The bar and status return to idle during that gap. (karm-gc31, karm-cgd7)
- Recording defaults to the built-in microphone. You can opt into automatic selection. Karma can
  recover from more device and format changes and retry a missing microphone while system audio
  keeps recording. (karm-wwxg, karm-xzlt, karm-xk26, karm-xwdo, karm-wzfg, karm-jopu)
- System audio is less likely to drop during heavy work. The recorder skips pieces of system
  audio that arrive out of order so the rest of the call remains playable. (karm-6vxd,
  karm-9wq7, karm-a1au, karm-h8iz)
- The recorder can recover sound after an unexpected exit, preserve microphone timing, and keep
  temporary microphone files for recovery when a capture fails. (karm-i85c, karm-wgx2, karm-csaw,
  karm-pq1u, karm-woxp, karm-yl5h)
- Short discarded recordings and temporary recording files stay out of the recording list and
  do not count toward how many recordings Karma keeps. Cleanup preserves audio that still
  needs recovery. (karm-5duq, karm-yl5h, karm-v9by, karm-f4y7)
- The call detector can keep track of a real call through brief lookup failures and avoids
  starting a phantom call while the old recorder finishes. (karm-dvjx, karm-nb4v, karm-97uz)
- Updates reload the recorder once it is idle. Restarting it during a call is refused, and if a
  call starts during restart the new recorder takes it. (karm-2b9j, karm-h153, karm-j06u)
- Audio turns off after macOS confirms the recorder has stopped. A failure from a remote
  terminal connection over SSH names that connection. (karm-lka6, karm-mms7)
- Most audio commands require the audio plugin. `karma audio off` and `karma audio uninstall`
  still run after it is disabled. Run `karma audio off` once calls are idle before uninstalling
  the plugin. If the recorder is still loaded, `karma plugins uninstall audio` disables the
  plugin and warns that the background recorder service could not be removed. (karm-zdar)
- A bad transcription job no longer holds up the queue. Karma keeps the Mac awake through
  finalization and transcription and observes the configured retry delays. (karm-lyqd,
  karm-l9na, karm-6pxm, karm-zr67)
- Meeting recordings no longer create automatic copies on the Desktop. (karm-lohe, karm-c7ex)
- `karma audio doctor` finds the Homebrew copies of its tools when configured paths are missing, and
  identifies tools that cannot run and missing microphone permission. macOS permission prompts
  name Karma Yoga. (karm-sfel, karm-kphf)
- Concurrent audio settings changes preserve each other's updates, and audio help now describes
  dictation. (karm-ortm, karm-0tr6)

### Antigravity:

- Karma can import an existing Antigravity conversation and reopen it after a failed wake.
  (karm-5x5o)
- Antigravity uses managed agent settings while shell commands can use your usual home
  settings. Karma requires Antigravity CLI 1.5.14 or newer. (karm-yn64)
- New Antigravity agents get separate settings folders (their homes), even when their sessions
  use the same working directory and terminal position. Resumed agents keep their saved settings
  folders. If an older worker is stuck after sharing a home, create a replacement under a new
  name. For an idle or failed worker, run `karma agent deactivate OLD`. If its screen still shows
  a running turn, run `karma agent deactivate OLD --interrupt` to ask it to go idle before
  parking. Karma can still refuse while the turn or background commands are running. The session
  manager cannot be deactivated. (karm-tp1l)
- If you rely on your personal Antigravity sign-in, run
  `karma tools login antigravity` in a terminal before resuming agents. Managed agents share
  this sign-in across updates and restarts. You can still use a separately configured API key.
  (karm-22bz)
- Auto mode can call the session's connected tools without asking each time. If a server
  command points to an absolute path Karma cannot find, Karma warns that the tool may
  be unavailable. (karm-nm5b, karm-5qrh)
- Auto launch rules allow common Git commands and remote build commands where permitted,
  including Git commands with `-C`, and respect saved Ask and Deny rules. (karm-888u,
  karm-e26e, karm-g8er, karm-11v7, karm-k8oh, karm-x820)
- Karma asks Antigravity agents in Auto mode to send their plain replies to the session manager
  outside the terminal sandbox, because the sandbox blocks Karma's connection. (karm-tnks)
- Busy tells that Antigravity accepts into its queue show as queued. History shows delivered when
  Karma verifies a start and not started when Antigravity withdraws the queue entry on interrupt.
  Session restart and runtime update wait briefly. If a tell is still queued when the agent stops,
  history shows unconfirmed until Karma verifies that it started. It may still run after restart.
  Karma notifies the sending manager on the same Mac after the receiving agent restarts and first
  becomes idle, if the tell is still unconfirmed. If the receiving agent was renamed while the tell
  waited, history can still show it as queued and no notice is sent. Check the conversation before
  resending. A sender on another Mac or a sender who was renamed, replaced or parked can miss the
  notice. (karm-vvs2, karm-ppoz, karm-od9k, karm-4gy0, karm-9nhi, karm-apvw)
  Tells containing a built-in slash command arrive as text. (karm-npls, karm-y6ou, karm-fizs, karm-myuw)
- Antigravity drafts and empty Auto prompts no longer trigger false prompt notices, including
  when the task panel is clipped. Karma recognises empty Auto input when setting or resuming a
  goal. (karm-ys5p, karm-t2az, karm-3h43, karm-il4r)
- Antigravity can continue an active goal after going quiet, and a tell sent together with a
  goal update no longer leaves the agent in error. (karm-ruch, karm-7g84)
- Declining an Antigravity approval records an interruption. Escape rejects a file edit request,
  and a command approval clipped in the agent's terminal still shows as blocking. (karm-wq6n, karm-d9is,
  karm-u5ph, karm-cscd)
- Antigravity shows background commands and subagents as activity. Completed turns and model
  changes settle to their proper state. (karm-t2df, karm-irep, karm-va1c, karm-c4cb, karm-1b1v)
- After a model change, Karma gives Antigravity a short time to finish opening before deciding
  whether the agent is ready. A sign-in prompt that stays open still needs attention.
  (karm-br7z, karm-cvt5)
- Karma can park Antigravity agents in more states and can distinguish an already active agent
  from one that needs waking. (karm-173c, karm-c4cb, karm-36w0)
- When Antigravity reaches its usage allowance, it shows as limited and can show the reset
  time. Reactivating an agent can show why it stopped, and it can continue after the reset.
  (karm-wkso, karm-vlm6, karm-qqj5, karm-ue8u, karm-l1n2)
- Antigravity shows how much room the conversation uses and shortens it at Karma's limits for
  agents and managers, including when an idle agent is already over its limit. (karm-gej7,
  karm-z3d3, karm-nil2)
- Antigravity starts on Carbon at medium effort by default and leaves Orchestrator models out of
  the model list. (karm-f4cx, karm-jg1h)
- Usage combines Antigravity readings for the same account, reports verified spending and shows
  the plan when verified. On a Mac with a managed sign-in, usage limits can appear without a
  plan label. It prices supported models using published rates. (karm-bmx0, karm-c0wj,
  karm-hgka, karm-jg1h, karm-17z2)

### Cursor:

- A single tell can steer a running Cursor turn. Karma checks the follow-up box before steering
  and can still confirm the tell on a clipped screen. (karm-gn4s, karm-kqxf, karm-bhei,
  karm-j5su)
- Cursor shortens the conversation to make room at Karma's limits for agents and managers.
  (karm-ares)
- Usage reads Cursor billing for personal and team accounts. It keeps the last good reading
  when the macOS password store (login Keychain) is unavailable or the read times out. The
  account's Current cycle line shows billed spending. The This month column and All sessions
  total use costs from recorded conversations, with Cursor estimates marked. (karm-i3ng,
  karm-nwia, karm-jfbi)
- Usage estimates per-agent Cursor tokens and list price from its chat store and prices Cursor's
  own models. (karm-34d9, karm-hgka)

### Docs and skills:

- The manager skill changed.
  (karm-vufs)
- Help changed: karma agents, karma audio, karma feedback, karma feedback send, karma usage.
  (karm-vufs, karm-ynxq)

### Known issues:

- A tell can wake a parked local agent without reaching it. Check the agent's terminal before
  resending. Wake a parked agent on a linked Mac from that Mac first. (karm-7uep, karm-a0ay)
- Karma can fail to confirm delivery to a busy Claude Code agent or to Codex while it shortens
  the conversation to make room, even if the agent got the tell. Check the agent's terminal
  with `karma agent see NAME` before resending. (karm-o6sv, karm-7llg, karm-fthd)
- Karma can fail to confirm a tell after it arrives if an identical tell was cleared from the
  message box in the last hour, the reply to a second Enter was lost, or saved delivery records
  were unreadable. Check the agent's terminal before resending. (karm-33t7, karm-wyt1, karm-gvhp)
- A tell Karma could not confirm can stay in the message box and be lost when the agent stops.
  Check the terminal and `karma crew history --full` before resending. Leave the message box
  alone if an Enter may already be pending. (karm-n6qn, karm-8pyi, karm-ilnn)
- A restart or update can discard a notice still in the message box. If an older tell has the same
  text as one in the box, a restart can send a second Enter or submit a matching draft you
  typed. Check the agent's terminal before restarting or updating. (karm-01qs, karm-n1bx)
- A blocking manager menu can hold incoming tells until someone answers it. (karm-mwhm)
- A Codex goal pause made during a stop can be missed. Check the goal after restarting the
  agent. (karm-b736)
- While Codex is starting, a short tell with a blank line before its reply instructions can
  miss Karma's warning and its protection against automatic recovery. A tell Codex submits
  later can still show as failed or unconfirmed in history. Check the conversation before
  resending, even if history says failed. (karm-d9ms)
- When no model is set in Karma or your personal Codex settings, Karma's Sol choice can
  override a trusted project's Codex model. Select the project's model explicitly in Karma.
  (karm-na0w)
- Pi can end a turn while shortening the conversation to make room and leave the task
  unfinished. (karm-msry)
- Karma can fail to confirm delivery when you send `/model` as a tell to Pi, even after the
  model picker opens. Check the agent's terminal before resending. (karm-ex9a)
- `karma agent goal clear` refuses for Cursor because Cursor has no native clear action.
  (karm-vq12)
- Cursor's instruction check covers the first turn. A missing read of Karma's instructions after
  a summary can go undetected. (karm-cw5x)
- Setting a Cursor goal can report failure even when the goal is active. Check the goal before
  trying again. (karm-44ro)
- When Cursor cannot prepare a queued tell for the running turn, pressing Enter to steer can
  stop that turn and try the message in a new turn. The screen can look the same before Enter.
  Check the agent's terminal before resending. (karm-t59t)
- A failure in Antigravity's state recording can leave an agent's turn state unknown.
  (karm-3qxq)
- Antigravity Auto can block Git, network or Karma commands under its terminal restrictions
  even when they are allowed, then retry without those restrictions. Remote copy commands
  can still ask for approval. (karm-xl8m, karm-pf1j)
- At restart or update, an Antigravity tell that is still waiting can remain unconfirmed and may
  still run after the agent returns. If the receiving agent was renamed while it waited, history
  can still show it as queued and the sender can miss the notice. Check the conversation before
  resending. (karm-vvs2, karm-ppoz, karm-9nhi)
- On a Mac with a managed Antigravity sign-in, Usage can show the allowance without a plan
  label. (karm-17z2)
- On a Mac with an Apple chip, a native install of 0.3.4 or older can stop at the download when
  updating. Run `curl -fsSL https://karmayogaapp.com/install.sh | sh` from a terminal outside Karma.
  Macs with an Intel chip and an archive install retry with the `macos-x86_64` archive. (karm-ik49)
- After a Mac reboots, its sessions can stay down until someone signs in, even when `karma ls`
  suggests a different step. (karm-gm7c)
- Heavy builds or tests during a call can leave gaps in the system audio track. (karm-k9va)
- When call recording is on, microphone use in other apps can start a recording. Karma
  ignores known dictation and screen recording apps by default. Add apps to `ignoredClients`
  in `~/.karmayoga/audio/config.json`, or use `allowedClients` to limit which apps trigger
  recording, then run `karma audio restart`. (karm-4stf)
- Turning audio on or running repair can leave an already loaded recorder on an older version.
  (karm-mri0)
- After choosing a new meeting transcription model in settings, run `karma audio repair` to
  download it before the next call. (karm-a88b)
- A slow cleanup scan can show zero or incomplete sizes and miss large build folders. Low disk
  notices can reach several managers at once. (karm-hof9, karm-y26n, karm-mqku, karm-ubm7)

## 0.5.1

- `karma update` on a Mac with Karma Yoga.app installed no longer exits with "Karma Yoga.app was not
  updated" when the release has no app image. It says no app image is available and leaves the app
  as it is. (karm-ahah)
- When `karma update` keeps the running runtime, it retries sessions whose last restore had
  already failed. If one is still down after a successful update, Karma names it and shows the
  recorded reason. (karm-7gd8)
- Updating from 0.5.0 to 0.5.1 restarts running sessions.

### Known issues:

- Everything open under 0.4.1 stays open, except what docs/known-issues.md lists as no longer open.
- A message sent from another Mac to a parked agent is not delivered. Wake the agent on its own Mac
  first.
- Link between two Macs hasn't been tested on this release.
- On an Apple Silicon Mac running a native build of 0.3.4 or older, `karma update` to 0.5.1 stops at
  the download and leaves your installed CLI and running sessions working. Open a terminal outside
  Karma and run `curl -fsSL https://karmayogaapp.com/install.sh | sh`. Intel archive installs retry
  with the `macos-x86_64` archive. (karm-ik49)
- A tell that Karma couldn't confirm can stay unsubmitted in the agent's composer. Check the pane
  with `karma agent see NAME` and review `karma crew history --full` before resending. Leave the
  composer alone if an Enter may already be pending. If the tell is still in the composer when the
  agent stops, it is cleared without being sent. `karma agent deactivate`, a restart or an update
  can name it in a warning, but not every time. `karma stop`, `karma pause` and `karma archive`
  don't name it. `karma crew history --full` keeps its text to send again.
- `karma agent interrupt` can skip resubmitting a message while another Karma operation is running,
  and then warns that the message may be unsent. Check the pane with `karma agent see NAME` and
  review `karma crew history --full` before retrying. Leave the composer alone if an Enter may
  already be pending.
- A tell with the same text as one cleared from the composer in the last hour can read unconfirmed
  though the agent got it. Check the agent with `karma agent see NAME` before you send it again.
- A tell sent while a message that looks the same is on the agent's screen can read unconfirmed
  though the agent got it. Check the agent with `karma agent see NAME` before you send it again.
- A tell sent while an agent is busy can show unconfirmed even after the agent takes it, from its
  queue or later in a long turn. Check the pane before resending. (karm-j5su, karm-o6sv)
- A raw /model tell to a Pi agent can read unconfirmed even though Pi opened its model picker.
  Check the pane before resending. (karm-ex9a)
- karma audio can lose part of the microphone track on calls where the audio route changes, such as
  AirPods. A call can split into two recordings if microphone use drops for at least the configured
  stop debounce (stopDebounceSeconds in ~/.karmayoga/audio/config.json, one second by default) and
  then resumes. (karm-gc31)
- When call recording is on, microphone use in any app can trigger a recording by default, except
  for known dictation and screen recording apps such as Superwhisper and OpenScreen. To exclude
  another app, add its name to `ignoredClients` in `~/.karmayoga/audio/config.json` and run
  `karma audio restart`. A nonempty `allowedClients` list restricts which apps can trigger
  recording. (karm-4stf)
- After a paste times out, Karma can send Enter to finish submitting the tell. If the reply to that
  Enter is lost, Karma has up to two seconds to read a record showing that the agent started or
  queued the tell. If Karma can't read that record in time, the tell can read unconfirmed even though
  the agent got it. 0.4.1 could report it as delivered. Check the agent with `karma agent see NAME`
  before you send it again.
- If Karma's saved tell history is damaged or unreadable, a tell can read unconfirmed if Karma can't
  finish reading the agent's transcript record in the first two seconds of checking. That can happen
  even when the agent recorded the tell within those two seconds and 0.4.1 would have reported it as
  delivered. Check the agent with `karma agent see NAME` before you send it again.
- Before restarting a whole session, including during an update, Karma skips recovery for notices it
  records before trying to deliver them. A notice still in the composer when the agent stops can be
  discarded. Check the pane with `karma agent see NAME` before restarting or updating. 0.4.1 also
  skipped recovery for these notices.
- During a whole-session restart, including one during an update, Karma can press Enter again for a
  newer tell with the same text as an older one if it has queued the first Enter but has yet to save
  that result. If a prompt opens between the two keypresses, the second Enter can answer it. This
  could also happen in 0.4.1. During the restart, Karma can also submit a draft you typed yourself
  if it matches an older tell.
- Pi hooks outside the TUI have no terminal Escape input; commands use their configured timeout
  (60 seconds by default). In the TUI, Karma uses Pi's native terminal-input listener to cancel
  idle prompt hooks, before Pi has a run signal; running hooks use Pi's abort signal.
- Restarting Pi refreshes Karma's owned extension. A legacy saved launch whose owned resource
  is missing, changed or unidentifiable fails naming Pi before stopping the agent; recreate it.
  Personal extensions and the old resource are left untouched. Running processes keep their
  loaded extension until restart. Older Pi managers can still report another agent's conversation
  as open; stop and start that session to refresh every Pi process before restarting or waking workers.
- Project trust in Pi applies to the whole process. By default, Karma launches Pi with `--approve`,
  which loads the agent folder's `.pi` settings.json, mcp.json, extensions, skills, prompts, themes,
  SYSTEM.md and APPEND_SYSTEM.md, installs the missing packages named in that settings.json, and
  loads the `.agents/skills` folder of every ancestor up to the git root (up to the filesystem root
  when no git folder is above). It wins over a saved "Do not trust", a `defaultProjectTrust` of
  "never" and any `project_trust` extension decision, and writes nothing to Pi's `trust.json`. Pi
  has no trust for the working folder alone.
- For sessions created with `--no-project-code`, Karma uses `--no-approve` to skip the project's
  settings, MCP servers, extensions and packages.

## 0.5.0

### Tells:

- After a usage limit or a failed turn, Karma can submit some of its own unconfirmed tells and
  notices from the last hour that it finds alone in a ready composer.
- Karma reports a new tell as undelivered only when nothing was pasted. One that may have been
  pasted but can't be confirmed is recorded as failed, and the history table shows it as
  unconfirmed.
- When a tell to `@all` can't be confirmed for every agent, Karma names the agents to tell again and
  those to check first without resending.
- After a tell to a Codex agent, Karma gives the transcript time to show the message when the screen
  is clipped or being redrawn. For any agent, it also doesn't press Enter again during that send
  once the session server has queued Enter after the paste timed out.
- Karma can press Enter again when Claude Code holds a pasted tell with image attachments in its
  composer, unless the session server already queued Enter after that paste timed out.
- With `karma agent interrupt @all`, Karma tries to interrupt every busy agent except the manager
  before it tries to resubmit any of their messages.
- A tell that timed out in the send queue before anything was written is sent once more. If the
  reply to a send is lost, Karma doesn't send again.
- Local tells usually need no separate client process, and Karma commands skip a macOS startup step.
  Both steps could hang in Codex's sandbox.
- A plain tell leaves a person who is scrolling back where they were reading, unless Karma first has
  to clear a stuck rename.
- When a blocking Claude Code permission prompt cuts off a command, the manager's notice and
  `karma agent see` show the full command or its possible matches, if the transcript has them.
- `karma crew history` names the recipient of each message, in text and as `recipient` in JSON.
- A process left over from an earlier session server can no longer act as the agent that now has its
  pane ID.
- A failed wake in `karma --json crew tell` or `karma --json agent reactivate` gives a stable error
  code, as does starting a session that is already running.
- More tells sent to a busy Claude agent read delivered once Claude queues or starts them, and Karma
  still doesn't report one as delivered before Claude has taken it. (karm-cihr)

### Sessions and agents:

- The pause key and the pause cell in the session bar are in release builds. The default key is
  Ctrl+6, shown as `⌃^`, and `keys.pause` changes it.
- If Ctrl+6 is already bound and `keys.pause` is unset, or the saved pause key is invalid or is also
  another action's key, Karma picks a free key for pause. It refuses a key change that would give
  pause and another action the same key.
- The help of `karma agent model` and `karma agent restart` says when an agent keeps its
  conversation, starts an empty one or is refused.
- When a local `karma update`, `karma restart`, `karma restart --agent` or `karma agent restart`
  interrupts an agent and brings it back, Karma tries to resume a goal that was still active when it
  stopped the agent, in the same conversation. A later `karma start` and recovery after an
  unexpected stop don't resume goals this way. Neither does an update from 0.3.4 or earlier, which
  the older Karma carries out.
- Karma doesn't send that resume into a draft. It tries to warn the manager when the goal may still
  be paused or couldn't be read before the stop.
- Setting the same text on a paused Codex goal with `karma agent goal` resumes that goal in place
  instead of replacing it, unless `--keep` is given.
- An agent in auto permissions is refused a Claude model that the catalog lists without auto mode,
  and `karma models` marks those models.
- `karma agent goal` reads a Claude goal that was set during a turn, and setting one on a busy
  Claude agent is confirmed by Claude's own record.
- Before Karma pauses a stalled goal, it checks the agent's screen and leaves the goal alone if a
  different one is shown.
- A stalled goal of an agent that is waiting for a reply pauses without a notice to the manager.
- `karma agent reactivate` still starts an agent whose saved conversation ended in a failed turn,
  and gives that error in `warning`.
- For a person, `karma crew status` prints the name and reason of each agent with an error below the
  table, when a reason is known.
- Status shows the sign-in advice when a Claude Code login has reached its time limit.
- Agent status shows the effort Codex used in its latest observed turn.
- An interrupted Codex turn no longer reads as a failed turn.
- `karma agents` keeps session, agent, tool and activity whole when it narrows the table to fit a
  terminal.
- `karma agent see` fills a Pi agent's view with earlier conversation above the live screen.
- Claude Code no longer asks you to trust the session workspace each time an agent starts.
- Restarting a Codex agent no longer adds another copy of its skill settings to the launch
  arguments.
- An agent that a session stop interrupted is told that the session stopped when it comes back. An
  idle agent, or a manager that stopped its own session, gets no notice.
- Restores retry some interrupted state reads. After such a failure, a continuation notice is sent
  again only if none of it could have been pasted.
- Continuation notices after a restart look up the agent's last message in an index when they can,
  instead of reading the whole history.
- The watcher reuses transcript, screen, history and settings data that has not changed, so it
  repeats less work with many agents.
- A low disk or memory warning returns after free space has recovered and dropped again, or when it
  falls by another fifth since the last warning.
- `karma machine --cleanup` reports the space used in known workspace and worktree folders as
  protected. Caches there that can be rebuilt still count as space you can free.
- The manager skill explains `karma kmux` for reading clients, panes and scrollback. A refused
  `list-panes -a` points to `list-panes -s`.

### Usage:

- `karma usage` groups subscription limits by window, with the pace and when each is projected to
  run out. It also shows estimated cost and any Codex credit resets.
- Without an agent name, `karma usage --json` shares a core set of fields across roles, including a
  verdict on how much to run. An agent sees only its own account and row, and scripts that read the
  old shape need an update.
- When a saved report can be used, `karma usage` shows it at once with the age of its readings and
  refreshes it in the background once it is stale. `--refresh` asks for a new one.
- If only a Codex credit reset lookup fails during a refresh, `karma usage` still uses the fresh
  report and warns that some credit reset requests failed. JSON output includes that warning as
  `refresh_error`.
- When the current roster for a session in the report can't be read, `karma usage` can still report
  the transcript totals it finds and marks them incomplete.
- Built-in prices are normally refreshed from models.dev at each release. Pi agents on Amazon
  Bedrock or OpenAI are priced by the model in the transcript when its price is known.
- When a usage limit menu blocks a Claude agent and the account has room again, Karma chooses Stop
  and tells the agent to continue. It never chooses usage credits.
- A manager can choose Stop on the usage limit menu of another session's agent with
  `karma crew tell NAME --session S --key N`.
- `karma models` shows up to ten models for each tool, including the default, and `--all` shows
  every one. JSON has no limit of ten, and without `--all` it leaves out hidden models other than
  the default.
- `karma models` answers from its saved list at once and refreshes an old list in the background.
- Claude's model list no longer times out when Claude Code keeps running after it has answered.
- By default, Pi on Amazon Bedrock hides duplicate regional copies and models the AWS account is
  known not to be able to invoke, except the default model. An unfinished check keeps the saved
  list.
- A person's plain `karma usage` covers the last 30 days. `--day`, `--week`, `--month`, `--year`,
  `--hours` and `--since` choose another period, and each table names its range. An agent's own
  usage still covers the last 24 hours by default. (karm-tzaz)
- For a person, `karma usage --all-sessions` lists every running and saved session when no session
  or agent is selected. (karm-tzaz)
- The estimated cost table prices every tool at list price, including accounts on a plan. When a
  tool reports its own billed spend, the table shows it in a Billing cycle column. (karm-hdiq)
- `karma usage` no longer ends with a line for each tool saying when it was read. (karm-aiqn)
- `karma usage` shows tokens and cost for a tool's parked agents and current builds, which it
  couldn't read before. (karm-dxh3)
- `karma models` shows list prices for the models a tool serves from other providers. A blank USAGE
  now comes with a note when the tool's own pricing has no list price. (karm-so4f)

### Feedback:

- `karma feedback` has five commands: `send`, `show`, `note`, `close` and `reopen`. A person can
  send a report and follow it by number, and so can a manager with the person's permission.
- `karma feedback --text TEXT` is removed, so use `karma feedback send TEXT` to send a report. The
  old form's error names the new command.
- `karma feedback` lists the fixes waiting for your test and counts other reports. `--all`,
  `--open`, `--limit` and `--page` choose what it lists.
- When an update restarts sessions, the notice to a returning manager can list fixes that are ready
  to retest. Feedback notices no longer appear in the session bar.
- `karma feedback show` says why a report was closed and names the original of a duplicate. A won't
  fix needs no reply, and you can reopen it with your reason.
- A machine can send up to 100 new reports a day, and a refusal over the limit says when it resets.
  If the same text was saved in this Karma home within the past hour, sending it again returns the
  saved report without another upload.
- When the feedback service limits requests, `karma feedback show` waits up to a minute and tries
  each limited page once more.
- Karma homes on one Mac share a feedback identity when Karma can read the hardware ID. A copied
  home starts a fresh report list when it detects other hardware.
- The log attached to a feedback report cuts the pane text that Karma's send warnings quote.

### Link:

- `karma auth` signs this computer in to a Karma account, shows its status and lists or signs out
  the account's devices. `karma auth login --device` signs in a computer without a browser.
- If an offline sign-out left a saved sign-in on this Mac, signing in here again can replace it
  instead of adding another machine.
- Link is on in release builds. The account service allows more than one Mac on an account. When
  you are signed in, use `karma link ls` to see other Macs listed by the account and any known
  connection status. Use `karma link rename` to rename this Mac.
- Use `karma link ls --details` to see cached connection details for each machine.
- Link tries to connect Macs on the same account directly. If that fails, it can try an encrypted
  relay.
- When Link has lists from several Macs, `karma ls` and `karma agents` group the results by Mac.
  `karma ls` can show when a Mac became unreachable and which paths Link tried.
- If no local session matches, `karma open NAME` looks for that name on linked Macs. When it finds
  just one reachable match and no other match, it opens it. Otherwise it lists any known matching
  `--host` commands.
- On a connected Mac, `--host` can select a Mac for a plain tell, an interrupt of one agent, marking
  a message read, or starting, stopping or restarting a whole session.
- When a session you are viewing over Link pauses itself, the remote viewer can show the paused
  session menu.
- Link retries stale connections and checks for network changes while retrying. If the sign-in has
  ended, `karma doctor` and `karma link ls` tell you to run `karma auth login`.
- Release builds can pair machines with `karma link add` and `karma link accept`, and manage those
  links with `karma link alias` and `karma link rm`. If SSH setup needs to install Karma on the
  other machine, it tries the release channel (0.5.0 or later), the RC channel (0.5.0-rc.2 or
  later), then a compatible dev build on macOS.
- A person's tell over Link uses the receiving Mac's user name when Karma can read it.
- A linked tell can report undelivered and give the reason when the receiving Mac refuses it before
  pasting. For a manager's tell, this includes a stopped session, a paused session that could not
  start, or a manager that could not start. For a person's `--host` tell, this includes an agent
  that exited, restarted or refused input, or a session or agent that changed after lookup.

### Setup and update:

- The installer is at `https://karmayogaapp.com/install.sh`, and the support address is
  hello@karmayogaapp.com.
- The Homebrew install path is retired, so `karma update` in a Homebrew copy can't install 0.5.0.
  Run the installer from a terminal outside Karma and make sure the install directory
  (`~/.local/bin` by default) comes before Homebrew's bin directory on your PATH.
- On an Apple Silicon Mac running a native build of 0.3.4 or older, `karma update` to 0.5.0 stops at
  the download and leaves your installed CLI and running sessions working. Open a terminal outside
  Karma and run `curl -fsSL https://karmayogaapp.com/install.sh | sh`. Intel archive installs retry
  with the `macos-x86_64` archive. (karm-ik49)
- First setup stays unfinished and exits 1 when no chosen tool's sign-in could be checked, and
  prints the command to rerun from a desktop terminal.
- `karma tools enable` reports failure when it cannot check a sign-in, and prints a failed test's
  reason on one line.
- If Anthropic refuses the API key set in the environment and setup has no verified native sign-in
  to use, it tells you to fix or unset that key.
- The first `karma init` reuses a test start that `karma tools enable` passed if the checks and the
  model still match.
- `karma tools` no longer shows a sign-in as missing when it finishes during the check.
- SIGTERM gives `karma new`, `karma init`, `karma doctor`, plain `karma tools`, and its install,
  enable and disable commands time to stop what they started.
- `karma update` waits for a restarted agent's conversation before it reports that the agent did not
  come back.
- When no copy of an installed tool passes its version check, `karma tools` and its install, enable
  and login commands show the path and the error instead of reporting the tool as missing.
  `karma doctor` does the same for a disabled tool.
- An unchanged warning about `config.toml` is logged once instead of by every command.

### Plugins:

- `karma tasks search` puts exact IDs first, then unfinished tasks. Within each status, a title with
  every search word ranks above body and comment matches, and a search for owners also finds owner.
- `karma code-review readme` prints text in a pipe, and JSON with `--json`.
- `karma code-review status` gives a count of findings to recheck, names pull requests whose GitHub
  history is cut off, and no longer says head unknown for an unreviewed one.
- `karma code-review show` names who raised each finding in a joint review. `amend` can correct one
  finished report while the other reviewer works.
- A failed GitHub read in `karma code-review` includes GitHub's answer when one was returned.
- When an analyzer fails, `karma code-quality` shows the first nonblank line of its error output, if
  there is one. It also asks analyzers not to use color.
- `karma backup` is now an opt-in alpha plugin. If you already run backups, run
  `karma plugins install backup` after updating to resume them. `karma restore` and `karma secrets`
  work without the plugin.

### Audio:

- When call recording is on, microphone use in any app can trigger a recording by default, except
  for a built in list of dictation and screen recording apps. A nonempty `allowedClients` list
  restricts which apps can trigger recording. (karm-4stf)
- A new audio config records the built-in microphone and falls back to the default input. An
  existing microphone setting is unchanged. (karm-lohe)
- `karma audio restart` reloads the current config and restarts the recorder if it was running or
  enabled. `karma audio reset` restores factory settings, keeping any existing retention settings.
  If there is an existing config, reset backs it up beside the config file and prints the backup
  path. Both keep the recording gate as it was and refuse while a recording or other audio work is
  in progress. (karm-3i0j)
- `karma audio on` shows the model download's progress. (karm-rzoa)
- The audio cell in the bottom bar shows a circle instead of a microphone: a dim circle and "off"
  when recording is off, and a red circle while karma audio waits for a call. During a recording it
  alternates red and dim beside the elapsed time. A failed check can show a yellow circle with a short
  reason; karma audio status says more. (karm-wh8y, karm-yrls)
- With dictation on, the mic now appears at the right of pane titles, including in narrow panes.
  (karm-3467)
- `karma audio --help` explains dictation: F9 or the mic starts and stops it, and F10 or a right
  click on the mic shows saved results. (karm-0tr6)
- `karma audio acceptance` passes when the only reason the check gives is informational. A check
  that fails or warns, or a transcript without the phrase, still fails it. (karm-c350)

### Docs and skills:

- The manager skill changed.
- Help changed: karma, karma audio, karma audio reset, karma audio restart, karma feedback, karma feedback send, karma feedback show, karma feedback note, karma feedback close, karma feedback reopen, karma init, karma ls, karma models, karma new, karma tools, karma tools install, karma tools login, karma tools enable, karma tools disable, karma update, karma usage, karma vdisplay, karma vdisplay status, karma vdisplay on, karma vdisplay off, karma vdisplay capture, karma vdisplay windows, karma vdisplay tree, karma vdisplay click, karma vdisplay move, karma vdisplay drag, karma vdisplay scroll, karma vdisplay type, karma vdisplay key, karma agent create, karma agent model, karma agent restart, karma audio acceptance, karma audio access, karma audio access status, karma audio devices, karma audio export, karma audio list, karma audio logs, karma audio off, karma audio on, karma audio probe, karma audio readme, karma audio recover-spool, karma audio repair, karma audio salvage, karma audio selftest, karma audio status, karma audio transcribe, karma audio transcripts, karma audio transcripts get, karma audio transcripts latest, karma audio transcripts list, karma audio uninstall, karma audio verify, karma code-review amend, karma tasks, karma tasks comment, karma tasks file, karma tasks list, karma tasks ready, karma tasks report, karma tasks search, karma tasks show.

### Known issues:

- Everything open under 0.4.1 stays open, except what docs/known-issues.md lists as no longer open.
- A message sent from another Mac to a parked agent is not delivered. Wake the agent on its own Mac
  first.
- Link between two Macs hasn't been tested on this release.
- On an Apple Silicon Mac running a native build of 0.3.4 or older, `karma update` to 0.5.0 stops at
  the download and leaves your installed CLI and running sessions working. Open a terminal outside
  Karma and run `curl -fsSL https://karmayogaapp.com/install.sh | sh`. Intel archive installs retry
  with the `macos-x86_64` archive. (karm-ik49)
- A tell that Karma couldn't confirm can stay unsubmitted in the agent's composer. Check the pane
  with `karma agent see NAME` and review `karma crew history --full` before resending. Leave the
  composer alone if an Enter may already be pending. If the tell is still in the composer when the
  agent stops, it is cleared without being sent. `karma agent deactivate`, a restart or an update
  can name it in a warning, but not every time. `karma stop`, `karma pause` and `karma archive`
  don't name it. `karma crew history --full` keeps its text to send again.
- `karma agent interrupt` can skip resubmitting a message while another Karma operation is running,
  and then warns that the message may be unsent. Check the pane with `karma agent see NAME` and
  review `karma crew history --full` before retrying. Leave the composer alone if an Enter may
  already be pending.
- A tell with the same text as one cleared from the composer in the last hour can read unconfirmed
  though the agent got it. Check the agent with `karma agent see NAME` before you send it again.
- A tell sent while a message that looks the same is on the agent's screen can read unconfirmed
  though the agent got it. Check the agent with `karma agent see NAME` before you send it again.
- A tell sent while an agent is busy can show unconfirmed even after the agent takes it, from its
  queue or later in a long turn. Check the pane before resending. (karm-j5su, karm-o6sv)
- A raw /model tell to a Pi agent can read unconfirmed even though Pi opened its model picker.
  Check the pane before resending. (karm-ex9a)
- karma audio can lose part of the microphone track on calls where the audio route changes, such as
  AirPods. A call can split into two recordings if microphone use drops for at least the configured
  stop debounce (stopDebounceSeconds in ~/.karmayoga/audio/config.json, one second by default) and
  then resumes. (karm-gc31)
- When call recording is on, microphone use in any app can trigger a recording by default, except
  for known dictation and screen recording apps such as Superwhisper and OpenScreen. To exclude
  another app, add its name to `ignoredClients` in `~/.karmayoga/audio/config.json` and run
  `karma audio restart`. A nonempty `allowedClients` list restricts which apps can trigger
  recording. (karm-4stf)
- After a paste times out, Karma can send Enter to finish submitting the tell. If the reply to that
  Enter is lost, Karma has up to two seconds to read a record showing that the agent started or
  queued the tell. If Karma can't read that record in time, the tell can read unconfirmed even though
  the agent got it. 0.4.1 could report it as delivered. Check the agent with `karma agent see NAME`
  before you send it again.
- If Karma's saved tell history is damaged or unreadable, a tell can read unconfirmed if Karma can't
  finish reading the agent's transcript record in the first two seconds of checking. That can happen
  even when the agent recorded the tell within those two seconds and 0.4.1 would have reported it as
  delivered. Check the agent with `karma agent see NAME` before you send it again.
- Before restarting a whole session, including during an update, Karma skips recovery for notices it
  records before trying to deliver them. A notice still in the composer when the agent stops can be
  discarded. Check the pane with `karma agent see NAME` before restarting or updating. 0.4.1 also
  skipped recovery for these notices.
- During a whole-session restart, including one during an update, Karma can press Enter again for a
  newer tell with the same text as an older one if it has queued the first Enter but has yet to save
  that result. If a prompt opens between the two keypresses, the second Enter can answer it. This
  could also happen in 0.4.1. During the restart, Karma can also submit a draft you typed yourself
  if it matches an older tell.
- Pi hooks outside the TUI have no terminal Escape input; commands use their configured timeout
  (60 seconds by default). In the TUI, Karma uses Pi's native terminal-input listener to cancel
  idle prompt hooks, before Pi has a run signal; running hooks use Pi's abort signal.
- Restarting Pi refreshes Karma's owned extension. A legacy saved launch whose owned resource
  is missing, changed or unidentifiable fails naming Pi before stopping the agent; recreate it.
  Personal extensions and the old resource are left untouched. Running processes keep their
  loaded extension until restart. Older Pi managers can still report another agent's conversation
  as open; stop and start that session to refresh every Pi process before restarting or waking workers.
- Project trust in Pi applies to the whole process. By default, Karma launches Pi with `--approve`,
  which loads the agent folder's `.pi` settings.json, mcp.json, extensions, skills, prompts, themes,
  SYSTEM.md and APPEND_SYSTEM.md, installs the missing packages named in that settings.json, and
  loads the `.agents/skills` folder of every ancestor up to the git root (up to the filesystem root
  when no git folder is above). It wins over a saved "Do not trust", a `defaultProjectTrust` of
  "never" and any `project_trust` extension decision, and writes nothing to Pi's `trust.json`. Pi
  has no trust for the working folder alone.
- For sessions created with `--no-project-code`, Karma uses `--no-approve` to skip the project's
  settings, MCP servers, extensions and packages.

## 0.4.1

- A new session no longer sends `/rename` to its manager on any tool, so the manager hears who it
  is sooner. A manager can still rename its conversation with the tool's own command.
- Codex agents in Karma's managed homes use your `~/.claude/CLAUDE.md` as a fallback when no
  native `AGENTS.md` exists. Existing owned files and native overrides keep precedence. Pi agents
  receive the file alongside their native rules. Both honor `CLAUDE_CONFIG_DIR` and leave personal
  files unchanged.
- The browser and Slack plugins are now beta.
- `karma browser windows --profile ACCOUNT` lists the profile's live windows and tabs, and
  `open --profile ACCOUNT --window ID --url URL` opens a new tab in the chosen window.
- A browser launch reuses Chrome's startup New Tab page instead of leaving an extra blank tab.
- `karma browser open` warns when it uses the default profile because neither `--profile` nor
  `--tab` was supplied.
- Browser consent dismissal now tries reject, then necessary cookies only, without falling back
  to accept. Use `--prefer accept` to opt in to accepting cookies.
- Browser inspection reports a detected blocking modal or consent overlay in `blocking_overlay`
  without dismissing it.
- Browser argument errors explain that a page URL must follow `--url` and that `wait --state`
  takes `present` or `absent` with `--selector`.
- On macOS, `karma browser open --hidden` keeps headed Chrome and its new windows on the Karma
  Virtual Display, starts the shared display automatically and holds it while the run has tabs.
- A hidden browser's `wait --human` brings the tab's window to the real screen and restores its
  bounds when the wait ends. Named-value `login` opens a temporary window on the real screen.
- Slack help now gives each command its own options and examples, including nested setup,
  access and outbox commands.
- `karma slack mentions` searches messages addressed to you, and `karma slack read @HANDLE`
  reads an existing direct message without opening a new conversation.
- Slack output to a pipe is one JSON document per command, including failures with an explanation
  and next action. `--human` keeps readable output when piped.
- Slack login retries a browser capture runtime failure once using the same dedicated profile,
  so a completed sign-in can be captured without another window.
- Browser and Slack sign-in capture failures name the stage that failed without printing captured
  credentials.
- Slack channel, people and DM directories apply filters and limits while collecting pages,
  so a limited read no longer needs to scan the entire directory first.
- Partial Slack reads return `next_command` with the original selection and continuation cursor.
  An unread conversation whose details could not be read remains available on the next call.
- Slack rate limits now pause only the affected API method in that workspace, so unrelated read
  methods and identity checks can still run.
- Budget errors during Slack API reads identify the workspace, API method, remaining seconds and
  retry time, and repeated source errors are grouped with their counts and affected conversations.
- Slack name lookups and catch-up retries reuse successful read pages for up to five minutes,
  so retrying the same window can make progress after a rate limit. Action previews and sending
  still collect fresh evidence.
- Changing an agent's model waits for its restored input before returning or sending the notice
  that lets interrupted work continue.
- Claude Code conversation text that wraps like a menu option no longer makes a tell look blocked
  when there is no selection hint.
- Karma notices no longer include a receipt line in the agent's conversation; delivery history
  still tracks them.
- `karma agents` uses the same published state as `karma crew status` and shows full model names
  without shortening them in narrow terminals.
- `karma usage` shows the start date of the current spending period and labels earlier periods
  as past periods.
- A person can run `karma feedback --text "TEXT"` from a terminal outside a session, as a manager
  already could from its session.
- `karma init` explains why each tool was left out and gives the install, login or enable command
  needed to add it.
- An ambiguous conversation error names the tools to choose from instead of suggesting a flag
  that the calling command might not accept.
- When the manager asks which task tracker you use, it recommends `karma tasks`, and installs it
  once you agree.
- With telemetry enabled in a configured build, recovered startup waits no longer send failure
  reports; a failed operation carries the preceding observations in its report.
- Closing a command's standard error pipe no longer prints a panic or reports a crash.

## 0.4.0

- Pi is a third agent tool beside Claude Code and Codex, for managers and agents. `karma tools
  install pi` runs Pi's official installer, which needs Node.js 22.19 or newer and npm.
- A first `karma init` sets Pi up with the other tools when Pi is installed and signed in to a
  model provider. On a computer set up before 0.4.0 a plain `karma init` does the same. A Pi that
  is turned off stays off until `karma tools enable pi` passes.
- Pi runs with bypass permissions: it has no per-tool approval or sandbox, and karma trusts the
  project folder for each Pi session only.
- With `sessions.auto_pause` turned on, a session that stays idle is paused by itself and continues
  where it was when you open it. It is off by default.
  `karma archive NAME` stops a session and hides it from `karma ls`; `karma ls --all` shows it.
- `karma pause NAME` pauses a session by hand as the idle auto pause does, and a manager may pause
  its own session.
- With `agents.auto_park` turned on, an idle agent is parked and wakes when it is told something.
  It is off by default. A parked agent keeps its conversation and shows its last saved output.
- Switching away from a session shows your paused sessions with how long ago each was paused and
  the keys that open one or leave the screen. Stopped sessions are not listed there. When no session
  is paused, the screen is skipped: switching goes straight to the next session, and leaving a linked
  session that no longer exists returns you to your last session or to the shell with the reason.
- Opening a paused or stopped session in a terminal starts it at once behind its saved screen and
  shows a progress line. Enter retries a start that failed, and the detach key or Ctrl+C leaves
  while the session keeps starting.
- Keys typed while a session is opening no longer show up as stray characters on the terminal.
- `karma ls` lists running sessions first, then paused, then stopped, each by last activity.
  `karma agents` shows when each agent was last active.
- `karma agents` lists the agents, for people, managers and agents alike. `karma agent ls` still
  runs for scripts that call it, and no help shows it.
- `karma plugins` replaces `karma experimental`. `karma plugins` lists what karma can do beyond
  sessions and agents, `karma plugins search TEXT` finds one, and a person installs or removes one
  with `karma plugins install NAME` and `karma plugins uninstall NAME`. A manager does it only when
  the person said yes, and passes `--human-approved` to say so; other agents cannot. Each plugin
  shows whether it is alpha or beta; one with no mark is complete. What you had turned on in 0.3.4
  stays installed.
- `karma tasks` is a plugin. A new setup has no plugin installed, tasks included. An update from
  0.3.4 keeps tasks installed.
- New alpha plugins: `events` (agent and task events with attention notifications), `vdisplay`,
  `social`, `video`, `email`, `slack`, `calendar` and `whatsapp`.
- The `audio` plugin shows a meetings item in the bar. A click turns meetings on or off, or
  cancels the model preparation while it runs.
- Meetings transcribe with the English only model `whisper.small.en.q8` unless `meetings.model` or
  `dictate.model` is set. Once it is ready, `karma audio on` deletes the multilingual
  `ggml-small.bin` from 0.3.4, and so does `karma audio repair` once `on` has upgraded the
  recorder. For calls in other languages, run
  `karma settings set meetings.model whisper.small`.
- `karma tools` installs, signs in and tests Claude Code, Codex and Pi (`karma tools install`,
  `login`, `enable`, `disable`). `enable` tests the tool's agents and turns the tool on when they
  answer, and `disable` turns it off. `karma doctor` only diagnoses and names the command that
  fixes each row.
- Once karma is set up, `karma init` and `karma tools enable TOOL` never turn off a tool that is
  enabled. A check that fails says why and points to `karma doctor`, and `karma init --tools`
  turns off no tool it leaves out.
- `karma doctor` shows only the settings you changed, and `karma settings ls` shows all of them.
  A tool that offers more than 10 models shows its default and the command that lists them.
- `karma settings` with nothing after it opens the settings screen in a terminal outside a session.
  `karma settings ls` lists every setting.
- `karma update` runs from any terminal or agent, keeps sessions running when the new build can
  work with the running one, and shows "updating" in the session bar instead of a dialog. The bar
  shows "(update)" when a newer build exists; clicking it asks once in a popup and then shows
  "updating karma".
- If the session server is killed while sessions should be running, it is started again with them.
  A karma home no longer replaces the running server of another karma home.
- A session that failed to restore is recovered by the next update, and opening a session works
  even when its layout cannot be set up.
- A terminal that another terminal takes over stays open with a notice and can reattach.
- A tell that follows an interrupted one is delivered even when the earlier message can no longer
  be checked.
- `karma crew tell @all` leaves parked agents out.
- `karma crew tell --key` no longer takes `BTab`, and a `--key` or `--type` that starts with `[` is
  refused.
- From a manager, `karma crew tell --raw` needs an empty message box and takes plain text or a
  slash command the tool lists, so `--raw /goal` is refused and `karma agent goal` remains.
  A manager's `--key` and `--type` reach only a blocking prompt, apart from `--key Escape`, which
  goes to any screen.
- `karma new` lets the terminal in once the panes are up and starts the workers beside the manager.
  It does not wait for the sign-in check of a tool found signed in less than 15 minutes ago, so a
  tool signed out since then can start with a warning instead of being refused. In a terminal,
  `karma new` now opens the session once its panes are up, so `--open` is no longer needed;
  `karma new -d` or `--detach` creates it without opening it, and a script run in a terminal needs
  `--detach`. The terminal goes in before the agents finish starting: an agent that fails to start
  shows on the session bar, and the failure and any late sign-in warning are printed again when you
  leave.
- `KARMA_SPEEDUP_OFF` set to any value, or a file named `speedup-off` in the karma home for the
  whole machine, puts back the path karma took before each speedup of this release: the in-process
  kmux client, the late sign-in checks, the workers starting beside the manager, the versions kept on
  disk and the early terminal.
- Agents compact at `agents.auto_compact_tokens`, default 200000, and the manager at
  `agents.manager_auto_compact_tokens`, default 300000. karma passes them at launch,
  where it wins over your own Codex or Claude Code setting, so an agent you had set to compact
  earlier now compacts later. 0 passes nothing and keeps each tool's own setting.
- `karma init` on a home that is already set up no longer starts a test agent for a tool that
  answered before and has not changed since: the same karma version, executable, tool version and
  sign-in. `karma tools enable NAME` and `karma init --tools NAME` still test it.
- `karma init` ends by naming the supported tools that are not set up and points to `karma tools`
  for them. It no longer warns about a signed out tool before it starts.
- `karma --licenses` prints the licences of the third party software built into karma. It works
  offline and before setup.
- A new session sends `/rename` only to a Claude Code manager. A Codex or Pi manager starts without
  it, so its first message arrives sooner.
- `karma agent goal NAME` reads a Claude agent's goal after its acknowledgement has scrolled away.
- An agent start on macOS that finds the pty table full for a moment, as happens while another
  terminal closes, is retried instead of failing with "open /dev/ptmx: Device not configured".
- Settings that a release removed, starting with the old coffee settings, are cleaned out of
  config.toml by `karma update`, and commands no longer print a warning for each of them.
- The karma safety guard is removed, together with its setting `features.safety_guard`. karma no
  longer checks the shell commands of an agent that runs in bypass. `karma update` cleans the
  setting out of config.toml. Session hooks of your own keep working.
- `karma update` moves the list of turned on features that 0.3.4 kept in `features.experimental`
  to `plugins.installed`.
- Changing an agent's model or effort, or restarting it, several times in a row no longer stops
  the agent. An agent that the session server stopped restarting after it crashed several times
  can be started again with `karma agent restart`, or parked with `karma agent deactivate` and
  started later with `karma agent reactivate`. Either way it keeps its conversation.
- When `karma agent restart` fails because Codex refuses a setting, the error shows Codex's own
  reason.
- `karma new --manager codex --manager-conversation ID` starts a session whose manager continues
  an existing Codex conversation, as it already could with Claude Code.
- When your Codex home keeps its sign-in in an `auth.json` file, new Codex agents run in a Codex
  home of karma's own under `KARMA_HOME/.codex`, with your sign-in, settings, skills and hooks
  linked in, so their threads are not in the ChatGPT app or your `codex resume` list.
- `karma new --copy-writer TOOL` picks the copy-writer's tool, as `--builder` and `--reviewer` do
  for theirs.
- `karma browser` reaches buttons, fields and file inputs inside open shadow roots.
- Claude Code agents no longer stop at "Teach auto mode about your environment?". karma turns off
  Claude Code's auto-mode-setup skill for its agents, so the dialog never shows and
  `/auto-mode-setup` is not offered inside karma agents. Karma Yoga is tested with Claude Code up
  to 2.1.322.
- `karma coffee` keeps the Mac awake only while it is on a charger.
- `karma code-quality` checks Rust sources and brings its own skill.
- Granting write access needs a person at a terminal.
- In a terminal, `karma new` lists the files in the folder that run programs when an agent starts,
  such as the project's own settings, hooks, MCP servers and extensions, and asks "Trust this
  folder?". "No, start without them" starts the session's agents without them, and
  `karma new --no-project-code` chooses that without the question. The session keeps the choice
  for agents created later. Only a person is asked. A Yes is remembered for the folder until
  what it would run changes.
- Only a person changes a tool's permission mode. `karma settings set TOOL.permissions` works at a
  terminal outside karma sessions or from the Mac app, and is refused for a manager or an agent.
- From a manager, `karma agent config` and `karma agent create --config` refuse the Claude Code and
  Codex settings that change what an agent may do without asking: permissions, sandbox, profiles,
  hooks and plugins. A person sets them at a terminal outside karma sessions.
- `karma kmux` is new: it runs one reading command on karma's session server. It is for a manager,
  on its own session, and agents are refused.
- `karma feedback` sends only with `--text`.
- macOS downloads are separate arm64 and x86_64 binaries.
- Downloads, updates and feedback moved to getkarmayoga.com.

## 0.3.4

- `karma tasks` moves from one list per session to named projects, each with its own id prefix. A
  task has a managing session, a manager can take it for its session, and it can be handed over.
  Outside a session, `karma tasks ls` is the one task command, and only a manager closes a task.
- `karma tasks` needs a project first: `karma tasks project create NAME --prefix P`. Tasks from
  before this release stay in their old session stores until you run `karma tasks migrate SESSION`
  for each session. `show` and `search` still find a task by its old id; a command that changes a
  task refuses an old id and names the current one.
- A `/model` change now stays with that agent across restarts. New agents still start on the
  configured model.
- A restart or update stays silent for a session only when the manager and all its agents have been
  idle for at least an hour.
- `karma ls` shows when each session was last active.
- A new manager follows its skill from the first message instead of being told to ask you.
- `karma browser` matches agent-browser more closely across launch, tabs, uploads, frames, dialogs,
  screenshots and rate limits.

## 0.3.3

Init:

- `karma init` asks nothing, of a person or an agent. A first run finds Claude Code and Codex by
  itself, and `--tools claude`, `codex` or `both` picks them instead. It installs nothing and signs nothing in: a missing or too old tool fails with
  `karma doctor install TOOL`, and a signed out one with `karma auth login TOOL`.
- `karma doctor install`, `karma auth status` and `karma auth login` are new and work before setup
  has passed. Piped, each says what to run next, and what the agent tells the person.
- Karma Yoga supports Claude Code 2.1.316 and Codex 0.166.0.
- `karma doctor install` and `karma doctor --fix` show how far a Claude Code or Codex install has
  got: the size downloaded so far, the rate and the time taken.
- `karma init` no longer ends with a line about telemetry. The `telemetry` setting is unchanged,
  and `karma settings set telemetry false` turns it off.

Agents and goals:

- A manager now runs every command but `delete`, `uninstall`, `experimental set` and `update --install`.
  It can create, open, stop and restart sessions, change settings and repair with `doctor --fix`.
- An agent outside every session, such as Claude Code on your machine, runs only `init`, `new`, the
  install commands and reads. For anything else karma tells it that a person runs that. Stdin is the
  signal, so cron and ssh with a command count as agents; piping karma's output does not.
- A goal that runs five rounds without a tool call is paused, and the manager is told once.
  `karma agent goal NAME` shows it as paused with its objective, and the next `karma crew tell` to
  the agent sets it again. The manager's own goal is never paused.
- Agents and managers can run `karma agent ls`, which lists their own session; `--session` stays
  for people.
- `karma crew status` no longer reads idle for up to one watcher tick after a turn starts, as it
  did right after a tell or a background launch.
- The TASK column of `karma agent ls` and `karma crew status` holds only ticket ids, without
  `task-`, with their count first when there are several: `[2] 71tc cv1g`. Goal text no longer
  shows there.
- `karma agent goal` confirms a goal whose objective the screen wraps after a hyphen or inside a
  long word, instead of exiting with "result not verified", and replacing a Codex goal accepts a
  wrapped objective. A confirmed goal reports the objective as it was sent.
- A resumed agent's start, as after an update, a restart or a restore, no longer fails on an old
  error or sign-in line its replayed conversation shows; only errors from the new start count.
- karma no longer presses Escape at Codex's "Set up security for Daybreak mode" notice, which could
  cancel a message being sent or interrupt the turn that had just begun.
- A delivered `karma crew tell` reports `status=ok` in its receipt even when the pane redrew late.
- An agent keeps a model or effort a person chose with `/model` or `/effort` through a restart. It
  used to come back on what karma had started it with. Claude Code's fallback on an overload is not
  saved. A `[1m]` ending is not kept, because the transcript does not record it, and an `ultrathink`
  turn moves a saved effort until the next turn.
- Ctrl-Z no longer reaches an agent. Claude Code stayed on its "suspended" notice with no way back,
  and Codex blanked its pane for seconds.

Update:

- `karma update` installs the new binary before it interrupts busy agents, so a failed install
  interrupts none, and agents interrupted by an update whose restart then fails are told to
  continue.
- After an update whose restore took the session down, `karma update` reports the restore's
  failure at once instead of waiting a minute and listing every agent as not back, and it tells
  the manager about the update only once the manager is back.
- A manager in a Codex sandbox can run `karma update --yes`: the update runs through the session
  server, outside the sandbox, survives the server's restart and tells the manager when it fails.

Machine:

- The session watcher uses much less CPU. It samples processes once a minute instead of every 3 s,
  counts an agent's background terminals from that agent's own processes, and searches only a
  Claude agent's own project folder for its conversation when that folder exists. `karma ls` shows
  CPU as the share over the last minute.
- `karma crew status` and the watcher's status reads no longer wait while an agent of the session
  is being created or reactivated.
- `karma machine` shows the CPU of each karma server and its watcher, so a stray server stands out.
- The watcher warns every live session manager when free disk or memory is low, at most once an
  hour for each. `machine.disk_warning_percent` defaults to 10 and `machine.memory_warning_percent`
  to 20.

Browser:

- `karma browser` treats sites as agent-browser does. It saves cookies only on `checkpoint` and
  when Chrome quits, starts Chrome with agent-browser's flags, focuses a field with a real click and
  types without events a page can tell were not typed, and no longer marks password fields in the
  page. `quit` and `close --all` save cookies and close Chrome. `inspect --host` counts the cookies
  saved at the last checkpoint, so a sign-in since then is not counted until the next one.
- Each command opens its own connection to Chrome and closes it at the end. A slow or refused reply
  no longer breaks the connection, connection and reply timeouts follow agent-browser's, and a
  command's time limit no longer cuts a reply short. A write cut short by its timeout or a reply
  that is not JSON leaves the connection usable, and the next call reopens a lost one.
- `read` reads the page's visible text as agent-browser does, 8000 characters by default with no
  cap and a note of how much was cut, and `read` and `wait` report the page's URL.
- A `--selector` that matches several elements acts on the first live match, as agent-browser does.
  A selector whose snapshot hint matches several elements still fails as ambiguous unless
  `--visible` or `--nth` picks one.
- A download a page starts outside the `download` command is no longer refused; it goes to
  Chrome's download folder inside the profile.
- `download` follows Chrome's download events as agent-browser does. The file keeps Chrome's
  suggested name, `--name` and the 32 MiB limit are gone, and the wait is 30 s by default and at
  most 150 s. A download that is canceled or does not finish in time now replies with its status
  under `download` instead of failing, and karma no longer stops it.
- A launched Chrome gets 15 s to start answering, as agent-browser gives it, and a launch that fails
  stops its Chrome, so the next command does not find the profile in use.
- `open` creates the tab at its URL, brings it to the front and returns without waiting for the
  load, as agent-browser does, so its reply no longer has `loaded`. If a tab of karma's is already
  on that URL, compared as agent-browser normalizes it, `open` reuses it, the one it focused last
  when there are several, so two tabs on one URL are no longer an error. Navigating an existing tab
  waits up to `--timeout`, 15 s by default, for Chrome's load event and then briefly for the page to
  settle, and its reply gives the page's status as `page`. A page Chrome fails to load is reported
  there instead of as an error, and a load that times out names the URL. `open` and `download` take
  any URL agent-browser takes, such as `about:`, `data:`, `blob:` and `view-source:`, except local
  files, Chrome's own pages and URLs with a user name or password. Pages karma attaches to report
  `navigator.webdriver` as false, and click, fill, press and scroll bring their tab to the front
  first.
- `wait` reads the page's status on every poll, every 200 ms with a 10 s default timeout, and its
  reply gives the page's title, ready state, any challenge or navigation issue and the time taken.
  `--network-idle`, and the new `--lifecycle-settled` and `--element-stable`, wait first for the
  network, the page's loading or an element's position to settle, and the reply lists which ran.
  A plain `--selector` now passes once the element exists, hidden or not, as agent-browser's does.
- `fill` no longer refuses a field by its tag or type. A select option matches by value, text or
  label, and `fill --checked` clicks a checkbox or radio only when its state differs, reads
  nothing back and reports `checked` in place of `verified`. A field is cleared as agent-browser
  clears it, with Delete, then select all and Backspace, then Backspace for each character, and
  `fill` fails if text is left. The check after typing now ignores differences in whitespace.
- `click` presses the element it is given at that element's centre, as agent-browser does, where it
  used to press the control around it, and a button that moves after the check still gets the press
  at the first point; only an element that became occluded is refused then. `click` no longer reads
  the page before and after, so its reply has no `readback`. The limits on sending still judge the
  control the element activates.
- A click whose `--expect-text` or `--expect-gone` is not met succeeds when the page moved on, with
  `postcondition.state` `uncertain_after_progress`, as agent-browser's does. If the page did not
  move, an ordinary click is activated once more through DOM events, and fails with
  `expectation_failed` only if that changes nothing either. A send is never activated twice: when
  the page moved on, with or without an expectation, it succeeds and its receipt reads `progressed`;
  otherwise it stays uncertain.
- `click --consent` takes accept, reject or the new necessary and takes no target. It dismisses a
  cookie overlay with agent-browser's probe, which knows eight consent managers and the buttons of
  any blocking overlay, and presses Escape when no button works. An overlay that stays is now a
  success, with `dismissed` false and `overlay_remains` true under `consent`. As in agent-browser,
  `--consent accept` also clicks accept, agree, continue or OK on any blocking overlay, a terms
  dialog included.
- `press` sends the key as written, so a name such as `Control+a` is no longer a chord. With a
  target it focuses as agent-browser does and clicks the element when focus does not take. With no
  target the key goes straight to the page, Enter and Space included, with no receipt, sign-in check
  or readback.
- `scroll` on the page sends one wheel event, `--delta-y` 600 by default, and on an element scrolls
  it into view with no wheel. Neither reads the position back.
- `upload` sets the selected file itself, not a private copy, and reads nothing back. It also works
  through an upload button, as agent-browser's does: when the target is not a file input but names
  an upload, file or image, karma clicks it and sets the file on the file chooser it opens. The
  reply's `method` says `file_input` or `file_chooser`. A button that opens no chooser fails, and a
  button that sends is refused.
- After a click, fill, press or scroll, karma watches for a JavaScript dialog for a second and
  reports it in the reply, and `press --dialog` answers it, with `--prompt-text` for the text of a
  prompt. `open --tab` watches until a second after the load and reports a dialog under `page`, also
  when the dialog held the load past its timeout. With no dialog open, `press --dialog` now succeeds
  with `handled` false instead of failing. A click that Chrome leaves unanswered for five seconds
  reports that a dialog may be open instead of failing.
- `open` and `tabs` no longer print a redacted URL with a doubled closing bracket.
- Every `open --tab`, click, fill, press, scroll, upload and download counts against its host before
  it is sent, paced as agent-browser's rate governor paces it, with spacing between actions, jitter
  and caps per run and per day. `inspect`, `read` and `wait` do not count. On sensitive sites such
  as X and LinkedIn a post or reply keeps the posting pace: it is checked before the click and
  recorded after it lands, one post per account at a time, and a post whose expectation was not met
  is not recorded. Posts also share a ceiling across every profile signed in to the account, which
  `inspect --rate` and `wait --rate` show as `rate.shared`. `inspect --rate --kill REASON` stops
  every counted action for a profile, on one host with `--host`, until `--resume`.
- `inspect --host H --live` replaces the `--selector` and `--text` sign-in check, and `inspect
  --text` is no longer accepted. It works as agent-browser's `auth status --live`: it loads the
  host's sign-in probe page in a blank tab, reports the state and account it finds and closes the
  tab. Without `--live`, `inspect --host` reports the state as unknown with the last state seen.
  `open` and a completed navigation to a site karma has a probe for record the state and report it
  as `auth`.

Releases:

- The installer is published with each release, so it never lags behind one.
- Internal fixes to the release process and the tests: release builds use thin link-time
  optimisation, a stopped release no longer holds the build host, end-to-end runs propose the tool
  versions they passed as karma's supported range, test servers end with their tests, and the
  browser builds as its own crate.

Experimental:

- `karma review` is now `karma code-review` and `karma sw-quality` is now `karma code-quality`, with
  no aliases. Turn them on again under the new names; an old flag left in `config.toml` is ignored.
  The ledger moves to `~/.karmayoga/code-review/ledger.jsonl`, `AGENT_REVIEW_LEDGER` is now
  `CODE_REVIEW_LEDGER`, and the limits file `.agent-quality.toml` is now `.code-quality.toml`.
- `karma code-review add`, `sync` and `posted` without gh, or signed out of it, now fail with the
  install step or `gh auth login`. `sync` used to exit 0 on an empty ledger in that state.
- `karma code-review claim --join` lets several reviewers record their own verdict and conversation
  on one round, and `karma code-review amend --add-finding` adds a finding without a new round.

## 0.3.2

Init and new:

- `karma init` sets up each tool so you only sign in, and a tool passes only once an agent of it
  answers. It asks which tools to set up, counts the seconds its test start has taken out of the
  most it may take, and finishes with whatever passed when a tool or the supervisor install fails,
  with one plain line for each failure. Setup servers of an interrupted `karma init` or
  `karma doctor test` stop on their own.
- The installer ends with "Run karma init to set up your tools", and says why when it cannot read
  a release and what to do.
- A new session starts a manager, a builder, a reviewer and a copy-writer. With both tools signed
  in, the reviewer runs on Codex and the others on Claude Code; with one tool, all four use it.
  `karma new --model MODEL --effort EFFORT` chooses the manager's model and effort.
- `karma new NAME` works in the current folder. In your home folder it asks for a folder, with
  `~/NAME` as the default, and creates it. It waits until every agent is ready and opens the
  session only with `--open`; otherwise it ends with the command that opens it.
- `karma new` starts the manager as soon as its own tool's sign-in check passes and the workers at
  the same time as each other, greets each agent once it has started, and gives the time each step
  was reached in `karma new --json`.
- `karma new` reports an agent whose start failed instead of calling it ready, and keeps the
  session and its other agents.
- Each session has a workspace folder, `~/.karmayoga/workspace/NAME`, for its agents' briefs,
  drafts, logs and caches, and `~/.karmayoga/secrets/NAME` for its tokens. Both move with the
  session when it is renamed.

Tasks:

- `karma tasks` keeps a task list for each session. Agents file, claim, comment on, assign and
  close tasks, set priorities and dependencies, and list the tasks that are ready.
- `karma tasks search TEXT` searches titles, bodies and comments, with exact phrases first and the
  matches highlighted.
- A task goes through review before it closes: reviewed names the reviewer, the PR and its head,
  in review means merged, verified means checked on a real build, and closed means shipped, with a
  resolution.
- Tasks take a target release and a parent epic, and closing one as fixed names the release that
  shipped it.
- A person in a plain terminal, or another session, reaches a session's tasks with
  `--session NAME`, and can file, list, show, search and comment on them but not edit them or
  change their status. Every change records who made it.
- `karma tasks ls` shows the tasks in progress by default, one line each, with switches for the
  other statuses.

Usage:

- `karma usage` is no longer experimental.
- It shows each account's windows once, with what is left, how far that is from an even pace and
  whether it lasts until the reset, then one sentence per account on how much to run on it. A
  person sees the running sessions, a manager its agents and an agent itself. Accounts billed by
  the token, such as an API key or Bedrock, show their spend at list prices.
- `--hours`, `--since` and `--all` choose the period, and `--day`, `--week`, `--month` and `--year`
  a calendar period.
- It asks every tool at the same time behind a spinner, keeps a report for 5 minutes
  (`usage.cache_minutes`), and `--refresh` asks again.
- Prices cover Codex's Terra models.

Machine and cleanup:

- `karma machine` shows the host's load, memory and disk and the karma agents using them, each with
  its model alias and effort: a session's own agents from inside it, a line per session from
  outside, and one session with `--session NAME`.
- `karma agent ls` lists every session's agents with their tool, model, effort and the CPU and
  memory each one's processes use, and `karma ls` shows each session's CPU and memory.
- `karma machine --cleanup` lists the build caches, karma logs, test leftovers and tool caches
  that could be freed, with their sizes, whether each is in use and the command that frees it,
  including the session workspaces. A cache a running build works in is in use. It frees nothing
  itself. `karma machine --full-cleanup` lists the biggest folders on the disk, without counting a
  folder twice through macOS firmlinks.

Browser:

- `karma browser`, an experimental feature, drives Chrome with account profiles that keep their
  sign-ins across sessions, with the commands listed under Experimental.
- Opening, reading and closing pages are more reliable: a cold open returns its tab when the load
  takes longer than the wait, text in pages with a zero height body is read, a closed tab is gone
  before the command returns, and a busy Chrome gets a bounded time to answer.
- Profiles work across Codex sandboxes: a stale browser process from another sandbox is replaced,
  commands that only read do not start a stopped profile, and a profile counts as signed in only
  with a cookie for the site and the account's name on the page.
- Filling and clicking reach the page as a person's input, fill works on email sign-in fields, and
  sign-in checks look only at the control's own block.

Agents and crew:

- A person in a terminal can message a session's manager with `karma crew tell manager TEXT`,
  adding `--session NAME` when several sessions run.
- An agent that is compacting its conversation, or whose Codex background terminals or Claude Code
  background shells run, counts as busy, and `karma crew status` gives their count. Claude Code
  2.1.312 is supported.
- `karma crew tell` refuses before pasting at Codex startup prompts, questions and dialogs with no
  choices, so Enter never answers one. It confirms a tell a busy or compacting Codex queued, keeps
  confirming across redraws and updates, does not count old history redrawn on screen as a
  delivery, does not take boxed text above the composer for a menu, and waits a moment after an
  agent restarts.
- `karma agent goal NAME --clear` succeeds when Codex has no goal. Replacing a busy agent's goal no
  longer reports a failure when a screen read takes longer than 5 seconds, which 0.3.1 listed as
  open; a change that never confirms still fails. A long Codex objective that wraps can be
  replaced, and once a Claude goal is achieved a new one can be set, as on Codex.
- `karma agent model NAME MODEL` changes an agent's model, and `--force` changes a busy one and
  then tells it it can continue. The agent keeps its effort when the new model takes it. Model
  names take aliases such as `opus`, `sol`, `terra` and `luna`, each the newest model of its
  family, and human lists leave out hidden and specialist models.
- `karma interrupt` takes the same forms as `karma restart`, and a manager's
  `karma agent interrupt @all` stops every busy agent but the manager.
- An idle manager restarts after its tool has updated itself, and a Codex manager can restart its
  agents.
- After `karma stop` and `karma start`, an agent that was stopped in the middle of its work is told
  to continue.
- Claude Code and Codex startup dialogs, including the workspace trust question, are answered the
  same way on both tools, and a reactivated agent waits until they are gone.
- Codex agents in Auto mode can use karma's browser, tasks, review and workspace folders, and an
  agent's `env.NAME=VALUE` setting reaches the commands Codex runs.
- An agent whose introduction karma could not confirm is introduced again before its next
  message, and a resumed manager's restore no longer fails when a question disappears from the
  screen while karma answers it.
- Copying from a pane joins the lines the tool wrapped, and a double-click opens the link under the
  pointer.
- `karma crew status` and `karma ls` read the session watcher's last snapshot and start no other
  programs, and a renamed session stays listed as running.
- Claude Code's feedback survey is turned off for karma agents, so it cannot hold up a tell.
- `karma doctor --fix` keeps the tools it finds unless given `--reinstall`, and a locked ssh
  keychain is not reported as a sign-out.
- `karma feedback "TEXT"` sends a report to the Karma Yoga developers.
- With telemetry on, karma reports its own failures and crashes through a private outbox, and
  commands do not wait for it.
- `karma experimental ls` leaves out features this system does not support, such as coffee on
  Linux.

Experimental:

- Coffee holds while it is on without sudo, suspends once every agent has been idle, and the cup in
  the bar turns it off and on.
- `karma audio` records calls and keeps their transcripts, on macOS.
- `karma review` and `karma sw-quality` are new, off by default.

Update and test builds:

- `karma --changelog` prints the notes of the last five releases from a copy built into karma, so
  it works offline, and update notices say to run it.
- `karma update --rc` installs the newest candidate build of the next release, and a plain
  `karma update` goes back to the latest release.
- Releases publish archives only, and the installer's debug option is gone.

Docs and skills:

- The manager and agent skills are rewritten. A manager picks models from `karma models` and
  `karma usage`, keeps every usage window above 10%, tracks work in `karma tasks` or the person's
  own tracker, and parks agents whose work is merged. An agent's skill says how to take a task,
  which tests to run and where the session's workspace and secrets are, and that an agent never
  changes its own model but tells the manager when its account cannot go on.
- `karma crew history NAME --help` says which messages NAME matches and what `--full` shows.

## 0.3.1

- The Mac binary is notarized by Apple, and the public repository has `install.sh` at its top
  level and the binaries under `cli/`.
- Telemetry is a setting. It is on by default, `karma init` says so at the end, and
  `karma settings set telemetry false` turns it off, after which karma sends nothing to analytics.
  Turning it off sends one last event saying so.
- `karma crew tell` refuses when the agent has a selection menu open, such as Codex's `/model`
  picker, instead of pressing Enter on it. A message karma cannot confirm the agent took is
  reported as not delivered. `karma agent goal` refuses to change a goal while a prompt, a menu or
  an unsent draft is open, and history records a goal change as delivered only once the tool
  confirms it.
- When Codex asks "Resume paused goal?", karma answers "Leave paused", so a restored agent does
  not start working on an old goal by itself.
- `karma agent interrupt` waits up to 15 seconds for the agent to stop, and `karma crew tell @all`
  reports only the agents that are running.
- The settings page of `karma init` redraws in place instead of adding a copy below the old one.

## 0.3.0

- Karma Yoga CLI runs Claude Code and Codex agents together in one terminal session. A manager
  agent gives tasks to the agents beside it, and you can talk to any of them.
- `karma init` sets up Claude Code, Codex or both, and `karma new` starts a session.
- Sessions keep running when you leave them, and `karma open` takes you back. After a crash or a
  reboot, every agent comes back on its own conversation.
- `karma doctor` checks your tools, and `karma update` installs a new release and restarts your
  sessions on it.
- It runs on macOS and Linux, and on Windows through WSL2.
