# iMac build host

**Latest timing:** 18:00 UK is the progress goal; development continues until 21:30 UK. Begin no new work at cutoff.

A small, opt-in user-session helper for a dedicated macOS development account, plus a checklist for using the iMac as a build/test host. Nothing in this repo has been installed on a real iMac. The computer owner's permission is required before installing the helper, changing settings, or enabling remote access. Do not use the owner's normal login.

## Start here

[One-command dry run and optional setup](docs/IMAC_HELPER.md). GitHub’s hosted macOS and Ubuntu checks passed; a real iMac login, wake and reconnect have not been tested.

## MVP and behaviour

- Provide a dry-run check that reports only the workspace’s Git commit and the status of an optional local build receipt. Do not dump filenames, secrets, machine identifiers or login details.
- Optional per-user LaunchAgent after explicit install: create only its own application data/log directory, run a bounded health check once after login, open ChatGPT only if the user enables it, and exit. No auto-login, root daemon, administrator permission, arbitrary commands from the internet or public listening socket.
- Provide a disable/uninstall path scoped to its own job. Keep logs local, capped, and free of credentials. A failed start reports the missing requirement rather than repeatedly launching apps.
- Leave builds on GitHub Actions by default. A connected Mac is an additional lane for local device/emulator work, not a requirement for MobTube.

## Dev timeline and backups (12 Dec, UK)

| Time | Primary implementation | Backup if blocked | Evidence |
| --- | --- | --- | --- |
| 15:30–16:15 | Stage startup health checker, dry-run, and dedicated-account setup doc. | If Mac absent, implement platform-independent argument/policy tests using a temporary fake home and mocked tools. | Fresh dry-run does not touch login settings, network or shared files. |
| 16:15–17:15 | Add opt-in LaunchAgent installer, bounded logging and uninstall/rollback. | If macOS tools unavailable, validate plist schema and shell in hosted CI; defer real launchctl acceptance. | No sudo; rerun is idempotent; uninstall only removes the job's own files. |
| 17:15–18:15 | Record awake, locked, sleep, reconnect and power-loss test procedure. Use first-party Mac and ChatGPT tools where permitted. | Without hardware or permission, write a no-changes checklist and make remote setup an explicit manual gate. Do not expose ports or configure someone else's account. | Distinguish awake reconnect, waking from sleep and reboot. Don't call mocked wake a hardware pass. |
| 18:15–21:10 | Validate candidate with valid/missing home paths, unwritable log target and repeated invocation. Prepare a small build-host smoke check. | Harden failure messages/capped files, check installer rollback, or finish the backup cloud instructions. | Reversible dry-run, exact tests and limitations documented in the repo. |
| 21:10–21:30 | Freeze new features, verify candidate and deliver clear setup/blocked status. | If no device, report host checks and next step without promising a working connection. | No installation or permission changes without consent. |

## Remote wake is a separate capability

For a Mac desktop, Apple documents **System Settings → Energy → Wake for network access** for supported access to shared resources. It is not a guarantee that ChatGPT can wake a sleeping machine from a phone. Test the actual iMac and network with the owner's permission. For an unattended session, the more dependable starting point is a plugged-in Mac that stays awake with the display off and the paired desktop app running. A powered-off or newly rebooted Mac is a separate scenario; the helper cannot run before a user session starts.

[Apple: Wake for network access](https://support.apple.com/en-gb/guide/mac-help/mh27905/mac) · [ChatGPT Remote connections](https://learn.chatgpt.com/docs/remote-connections)
