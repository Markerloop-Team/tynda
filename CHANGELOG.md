# Changelog

Every release of Tynda, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and versions follow [Semantic Versioning](https://semver.org/). While Tynda is at 0.x, a minor version may change
behaviour; the notes always say so.

## [Unreleased]

## [0.9.3] — 2026-12-09

### Fixed

- **A dictation held while the previous one is typed is no longer cut short.** When Tynda typed the first
  text with its own ⌘V, macOS stopped reporting the dictation key as held. A safety net that looks for a
  missed key release believed it and ended the second recording on the spot: the island left the wave,
  and only what had been said so far was typed. Tynda no longer trusts that report after its own paste.

## [0.9.2] — 2026-12-09

### Fixed

- **A long dictation is no longer thrown away.** Tynda gave the speech engine two minutes for any
  recording. Recognising takes about a quarter of the time the speech took, so a dictation longer than
  about seven minutes ran out of time, the island said "Transcription took too long" and the text was
  gone. The wait now grows with the recording (fifteen minutes of speech were recognised in 3 min 38 s on
  an M1 Pro). The same for Normalize: Claude gets more than 45 seconds when the text is long, instead of
  the text being typed untidied.

## [0.9.1] — 2026-12-09

### Fixed

- **Speaking again while the previous dictation is still being worked on no longer loses the new one.**
  With "Normalize every dictation" on, Tynda typed the first text with its own ⌘V while you were already
  holding the key for the second — and took that ⌘V for you pressing "the key + another key", which is how
  a shortcut is told from a dictation. The new recording was silently cancelled. Tynda now knows its own
  key presses.
- **Dictations are typed in the order they were spoken.** A short second phrase used to be able to overtake
  a long first one that was still with Claude. Two texts that are ready at the same moment are also typed
  one after the other with a pause, so that the second is not pasted twice.

### Changed

- **The island says what is in work.** While Claude tidies, the island shows a small turning burst in
  Claude's colour next to the words instead of bare text. When you start speaking before earlier dictations
  are typed, the island shows the new recording and "+1" (or "+2") for the ones still on their way.
- The island is as wide as what it says: short messages no longer sit in a long empty pill.
- The island glides and dissolves from one state into the next, and rises into place when it appears.

## [0.9.0] — 2026-12-09

### Added

- **Accurate Kazakh, if you want it.** The speech model knows little Kazakh: on a test of read-aloud Kazakh
  about one word in four came out wrong. The setup window's language menu now has **Accurate Kazakh —
  download 1.6 GB**: a second model, the same one taught further on some 1,500 hours of Kazakh speech
  ([shyngys879/kazakh-whisper-large-v3-turbo](https://huggingface.co/shyngys879/kazakh-whisper-large-v3-turbo),
  Apache-2.0), which halves the wrong words (26% → 13% on the same test, 22% → 9% when Kazakh is the only
  language chosen). It reads only the Kazakh parts of a phrase; Russian, English and every other language
  go through the main model as before, and come out exactly as before. What it costs: another 1.6 GB on
  disk and in memory, and Kazakh text without commas — that model writes no punctuation, so Tynda only adds
  a capital letter at the start and a full stop at the end (Normalize puts the rest in). Nothing is
  downloaded unless you ask; untick the item to remove the model. The download is pinned to one exact
  version and checked against a fixed checksum, and only its numbers are read — nothing from it is run.

## [0.8.4] — 2026-12-09

### Fixed

- **Wireless headsets: dictation that worked every other time, and "The microphone is silent" while it was
  not.** A wireless headset (and an iPhone used as the microphone) switches over to its microphone only when
  a recording starts, gives silence for a second or two, and the sound hardware changes under the running
  recording — which stopped it. Tynda now starts the microphone again when that happens before anything
  was said, tries a second time when the microphone is not there at the first try, and says "The microphone
  is silent" only after two and a half seconds of exact silence instead of one.
- The log now names the microphone a dictation was recorded from, and says when the sound hardware changed.

### Not tested yet

- With a real wireless headset: the fix follows from how such headsets behave, and was tried by imitating
  the change on the built-in microphone. If a headset still fails, `~/Library/Logs/Tynda.log` shows what
  happened; please send it.

## [0.8.3] — 2026-12-09

### Fixed

- **Without Claude Code there was no quick way back to a dictation.** After typing, the island simply left,
  and if the text had landed nowhere — the cursor was in no field — the only way to it was the menu. The
  island now stays for six seconds as a **Copy** button with the clock next to it. With Claude Code the
  island becomes Normalize, as before. Switch the Copy button off with
  `defaults write app.tynda.mac copyOffer -bool NO`.

### Changed

- **Signing in to Claude Code no longer opens Terminal.** The **Sign in** and **Install** buttons in the
  setup window work in the background: the sign-in page opens in your browser, the setup window says what
  it is waiting for, and a **Cancel** button stops it.

## [0.8.2] — 2026-12-08

### Security

- **An update is taken only from the developer who signed your copy.** Until now Tynda checked that an
  update matched the checksum GitHub publishes and that its signature was whole — but not whose signature
  it was. Someone able to publish a release on GitHub could have handed out an app of their own. Tynda now
  refuses an update that is not signed with the Apple Developer ID of the same team as the copy that is
  running, and sends you to the release page instead. This protects copies from 0.8.2 on: the update *to*
  0.8.2 is still checked the old way. A build from source has no developer to compare with and checks,
  as before, that the signature is whole.

## [0.8.1] — 2026-12-08

### Changed

- **The island moved to the bottom of the screen.** At the top, under the menu bar, it was easy to miss.
  It now sits at the bottom centre, a little above the edge or the Dock; the list of dictations opens
  right above it.

## [0.8.0] — 2026-12-08

### Added

- **A dictation is never typed into the wrong place, and never lost.** Recognising and tidying take a few
  seconds; if you click into another app, window or field meanwhile, Tynda no longer types there (or
  nowhere at all). It remembers where the cursor was when you finished speaking, and if that place is no
  longer under the cursor, the island says "The cursor moved — not typed" with a **Copy** button that puts
  the text on the clipboard. The notice waits twenty seconds and does not go away when you click elsewhere.
- **A list of what you dictated.** A small clock on the island (next to Normalize and on the notice) and
  **Dictations…** in the menu open a panel with the last fifty dictations since Tynda was opened, newest
  first. Click one to copy it; the panel does not take the keyboard from the app you are in, so ⌘V goes
  straight where your cursor is. The list lives in memory only: nothing is written to disk, and quitting
  Tynda forgets it.
- **A sound when the work is done.** One sound when Claude has finished tidying and the text is in place,
  another when the text could not be typed and waits in the island. A plain dictation without Normalize
  stays silent. Switch the sounds off with `defaults write app.tynda.mac sounds -bool NO`.

### Changed

- "Nothing is saved" now reads precisely: nothing is saved to disk. Recent dictations are kept in memory
  until Tynda quits.

### Not tested yet

- How apps built on a browser engine (Electron, Chrome) report the field with the cursor. If Tynda ever says
  "The cursor moved" when it did not, `~/Library/Logs/Tynda.log` has the reason; please report it.

## [0.7.0] — 2026-11-26

### Changed

- **The download is signed and notarised by Apple.** No more Open Anyway in System Settings: macOS opens
  Tynda after its usual question about an app from the internet. Coming from an older version, macOS asks
  for the microphone and Accessibility permissions once more, because the signature changed; from here on
  they stay across updates.
- **Languages mixed in one dictation come out right.** Until now the whole dictation was heard as one
  language: "раз, два, три, бір, екі, үш, one, two, three" came back with the Kazakh part as Russian-sounding
  noise. Tynda now cuts the dictation at pauses, tells the language of each piece among the ones you chose,
  and reads each run of one language as that language. Capitals and punctuation carry across the seams.
  A switch of language without a pause is still heard as one language.
- **Kazakh is recognised as Kazakh more often.** The model tends to hear Kazakh as Turkish or Azerbaijani;
  when Kazakh is on your list and they are not, they now count for Kazakh (Ukrainian likewise counts for
  Russian). The punctuation lead-in for Kazakh is gone: on short phrases the model wrote it back instead
  of the speech.
- **Cost:** a dictation that switches languages takes a few seconds longer; one in a single language with
  pauses, about half a second longer; a short one, the same as before.

### Added

- **Normalize works with the Claude desktop app.** The desktop app keeps its own copy of Claude Code (from
  the first time its Code tab is opened); Tynda now finds and uses it when there is no other. That copy does
  not share the desktop app's sign-in, so the setup window offers **Sign in**, which opens Terminal for a
  one-time sign-in. With no Claude Code at all, **Install** runs Anthropic's installer in Terminal and then
  the sign-in. Normalize is not offered until Claude Code is signed in.

## [0.6.2] — 2026-11-25

### Security

- **The speech engine is installed exactly as it was tried.** Every Python package comes from a list with
  fixed versions and checksums (`engine-requirements.txt`), and the speech model is fetched at one fixed
  revision. A package or a model replaced upstream is refused instead of installed. A Mac that is already
  set up keeps what it has.

## [0.6.1] — 2026-11-24

### Changed

- **The dictation key always gets an answer.** When dictation cannot happen, the island now says why, with
  a sign and a short shake, instead of a flat wave or nothing:
  - the microphone gives no sound at all (a closed lid, a switched-off headset) — said after a second,
    while the key is still held;
  - no microphone found; no permission for the microphone;
  - no Accessibility permission — until now the key was simply not heard;
  - the speech model is not installed, is being installed, or is still loading into memory. The island no
    longer pretends to listen in these moments.

### Fixed

- The island could stop appearing over another app's full-screen window after Tynda had been running for
  days and a display had been plugged in or out. It now gets a fresh window every time it appears.

## [0.6.0] — 2026-11-20

### Changed

- **Normalize writes the text you were thinking towards.** It used to tidy a transcript; now it treats a
  dictation as thinking aloud and writes the message or the task you meant. Words about the writing itself
  — "think how to put this better", "shorter", "so he does not do anything extra" — are carried out and
  left out of the text. Everything else stays content: it is never answered or acted on, and nothing you
  did not say is added. A short remark stays a short remark.
- **Normalize knows your names.** It reads what Claude Code already keeps about you on this Mac — your
  global instructions (`~/.claude/CLAUDE.md`) and the memory indexes of your three most recent projects —
  and uses them only to recognise and spell the names, projects and terms you say: "epic one nine six"
  comes out as the identifier you use. No detail from those notes goes into the text unless you said it.
- **Privacy, plainly.** Those notes travel to Anthropic together with the dictation's text, through the
  same Claude Code that already sends them in its own sessions — and, as before, only when you click
  Normalize or have switched it on for every dictation.

## [0.5.0] — 2026-11-19

### Added

- **Normalize.** With [Claude Code](https://claude.com/claude-code) on the Mac, the island does not leave
  after a dictation: it turns into a **Normalize** button. A click, and Claude rewrites what was said into
  what was meant — your own spoken corrections applied, filler dropped, a list where you spoke in points —
  and the result replaces the raw text. The button goes away when you type or click elsewhere, start a new
  dictation, or after ten seconds. If you have moved on meanwhile, the tidy text goes to the clipboard.
- **Normalize every dictation.** A switch in the setup window, off by default: each dictation is typed
  once, already tidy, a few seconds later. If Claude Code does not answer, the words go in as spoken.
- Tynda holds no key and talks to no server itself: Normalize runs the Claude Code that is already
  installed and signed in. Without Claude Code there is no button and nothing changes.

### Changed

- **Privacy, plainly.** Normalize is the one thing that sends anything out: the text of a dictation, never
  the audio, goes to Anthropic through Claude Code — only on your click, or for every dictation if you
  switch that on. Everything else stays as it was: on the Mac, nothing saved.
- **A new island.** Larger, with a lighter typeface, on dark Liquid Glass (macOS 26; a dark blur on
  macOS 14 and 15) instead of flat black.
- Tynda looks for a new version three seconds after it starts, not twenty.
- The menu says the model is "loading into memory" at start, so it is not taken for a download.

## [0.4.1] — 2026-11-18

### Changed

- **A failed setup says why.** The setup window used to answer every failure of the speech-engine setup
  with "Check the internet connection". It now names what it can tell: which site did not answer
  (github.com, pypi.org or huggingface.co), that the disk is full, that macOS stopped the setup, or the
  step it stopped at.

## [0.4.0] — 2026-11-18

### Added

- **Tynda updates itself.** When a new version is out, the line in the menu now says "update": one click,
  and Tynda downloads the new version, checks it against the checksum of the release, puts it in place of
  the old one and starts again. No browser, no dragging, no Open Anyway. If that is not possible — Tynda sits
  in a folder it may not write to, or the download does not check out — the release page opens, as before.
  Nothing is downloaded without the click. This works from 0.4.0 on: an older Tynda still has to be
  replaced by hand once.

### Known limits

- macOS still asks for the Accessibility permission again after every update, because the app is not
  signed with an Apple Developer ID.

## [0.3.1] — 2026-11-18

### Fixed

- **Setup that could never finish.** If Tynda was quit or restarted while it was still installing its speech
  engine, every later attempt stopped within a second with "Check the internet connection and try again",
  whatever the connection was. The unfinished setup kept running in the background, and the new one wrote
  its installer over the running copy, after which macOS refused to start it. Setup now stops the leftover
  one first and starts clean. If you are stuck on 0.3.0: install 0.3.1 over it and open Tynda again.

## [0.3.0] — 2026-11-18

### Added

- **A download.** `Tynda-0.3.0.dmg` on the release page: open it, drag Tynda into Applications. No git,
  Homebrew or Terminal needed. The app is still not signed with an Apple Developer ID, so the first time
  macOS wants a click on Open Anyway in System Settings → Privacy & Security.
- **Tynda installs its own speech engine.** A downloaded Tynda fetches Python, the engine and the model on
  first launch — about 3 GB, a few minutes — and the Speech model row in the setup window shows how far it
  is, with a Try again button if the internet drops.
- **Update notice.** Once a day Tynda asks GitHub for the number of the newest release and, if there is one,
  shows a line in its menu that opens the download page. Nothing about you is sent, nothing is installed
  without a click. Switch it off with `defaults write app.tynda.mac checkForUpdates -bool NO`.
- **Report a problem** in the menu opens a new issue on GitHub.
- `tools/make_dmg.sh` builds the disk image; `tools/release.sh` attaches it to the release.

### Changed

- After an update Tynda asks macOS to forget its old Accessibility entry, so System Settings no longer shows
  the permission as switched on while it does not work.
- `uninstall.sh` also removes a Tynda that was dragged into `/Applications`.

## [0.2.1] — 2026-11-18

### Changed

- Kazakh is in the default list of languages, next to the languages of your keyboard layouts. If you do not
  need it, untick it in the setup window; a list you have already edited stays as it is.

## [0.2.0] — 2026-11-18

### Added

- **My words.** A list of names, brands and terms in the setup window, up to 100. The speech model is shown it
  before every phrase and spells those words your way more often. It is a hint: it helps most with names in
  the language they are written in, and it does not work every time.
- **The menu bar icon shows the state.** The wave means ready; dots filling in mean the speech model is
  loading; an exclamation mark means the setup needs you. The first line of the menu says the same in words.
- **A real loading indicator** for the speech model in the setup window, instead of a still grey ring.

### Changed

- **Default languages come from your keyboard layouts** instead of a fixed English, Russian and Kazakh. If you
  have already edited the list, it stays as it is.
- The setup window is more compact: the icon sits beside the title, so six steps fit a 13-inch screen.

### Fixed

- After `./install.sh` the Mac showed Tynda twice in Spotlight and Launchpad: the build left a second copy in
  the source folder. The installer now removes it.

## [0.1.1] — 2026-11-18

### Fixed

- `./uninstall.sh` failed with "permission denied": the script was published without its executable flag.
  The build check now refuses a script that cannot be run.

## [0.1.0] — 2026-11-18

The first public release. Early alpha: it works on its author's Mac and has not met many others yet.

### Added

- **Dictation with one key.** Hold fn and talk; let go and the text is typed where the cursor is.
- **Hands-free.** Double-tap the key, talk as long as you like, press it again to finish. A recording that was
  forgotten stops by itself after 45 seconds of silence and leaves the text on the clipboard.
- **Esc** throws the recording away.
- **Choose the key.** fn by default; in the setup window you can pick Option, Control, the right Command or an
  F-key instead, in case fn is taken.
- **The island.** A small black pill with a live waveform at the top of the screen while Tynda listens. It never
  takes focus.
- **On-device speech recognition.** Whisper large-v3-turbo through Apple MLX, kept loaded so a short phrase
  takes about a second and a half.
- **Languages.** English, Russian and Kazakh out of the box; add or remove languages in the setup window. Tynda
  only considers the languages on the list, which keeps stray sounds from turning into text in a language you
  do not speak.
- **Nothing is saved.** No history and no audio on disk; the only file is a log of timings.
- **Setup window.** Walks through the microphone, Accessibility, the dictation key, the languages and the speech model with a
  live status for each, has a field to try the first phrase in, and a switch to start Tynda at login.
- **Install and uninstall scripts.** `./install.sh` sets up the model, builds the app with `clang` and opens it;
  `./uninstall.sh` removes it again.

### Known limits

- Not signed or notarised: installed from source, and macOS asks for the permissions again after every rebuild.
- Apple silicon and macOS 14 or newer only.

[Unreleased]: https://github.com/Markerloop-Team/tynda/compare/v0.7.0...HEAD
[0.9.3]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.9.3
[0.9.2]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.9.2
[0.9.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.9.1
[0.9.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.9.0
[0.8.4]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.8.4
[0.8.3]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.8.3
[0.8.2]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.8.2
[0.8.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.8.1
[0.8.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.8.0
[0.7.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.7.0
[0.6.2]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.6.2
[0.6.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.6.1
[0.6.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.6.0
[0.5.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.5.0
[0.4.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.4.1
[0.4.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.4.0
[0.3.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.3.1
[0.3.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.3.0
[0.2.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.2.1
[0.2.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.2.0
[0.1.1]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.1.1
[0.1.0]: https://github.com/Markerloop-Team/tynda/releases/tag/v0.1.0
