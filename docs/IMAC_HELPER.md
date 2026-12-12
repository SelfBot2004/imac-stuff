# iMac status helper

**Start with one command** in the checked-out repository or trusted build workspace (replace the path):

```bash
cd "$HOME/Projects/imac-stuff" && ./imac-helper check
```

This dry-run reads the local Git commit and optionally one small local receipt. It creates no files, starts no browser or build, uses no network and changes no Mac settings. A missing or stale receipt is not proof that a build has ever run. An external build process may write one line to an ignored `.build-result`: `passed <full-HEAD-SHA>` or `failed <full-HEAD-SHA>`. It's a local report, not an independent test of the APK or the working tree. The portable tests run with a disposable Git checkout and fake home via `bash tests/smoke.sh`.

## Optional after the iMac owner agrees

1. Sign in graphically to a dedicated, standard macOS account. Do not use sudo or the owner's normal login.
2. From the desired workspace, run the official repo helper with `./imac-helper install`. It places one owner-only helper copy and one per-user LaunchAgent. It takes effect at the next graphical login. Use `./imac-helper install --open-chatgpt` instead only if you explicitly want a browser tab to open on **each** graphical login. It can open only `https://chatgpt.com/`; it cannot enter passwords, open a particular account or start a build.
3. After the next login from Terminal in that account, `./imac-helper status` shows its last snapshot and time. `./imac-helper uninstall` removes the agent, helper and current status without altering the checkout. Re-running the same install is a no-op; uninstall explicitly before changing options or replacing the helper.

Status is a single overwritten file, not a growing log. No automatic login, account changes, credentials, exposed ports, remote command execution, downloads or wake commands. No physical iMac has been touched. Hosted checks cover dry-run, plist validity and temporary-home installer behavior. Owner-approved graphical login and uninstall checks on a real iMac remain separate.

## Sleep and wake

Apple's [Wake for network access](https://support.apple.com/en-gb/guide/mac-help/mh27905/mac) covers accessing supported **shared resources** and periodic visibility. It is not a promise of browser or builder activity while the machine sleeps, not a replacement for graphical sign-in, and not proof of remote reachability from outside the home. The [per-user LaunchAgent](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/CreatingLaunchdJobs.html) runs in a login session; it does not wake a Mac, unlock its screen or run before graphical login. Treat asleep, powered off and no active graphical login as unavailable for the helper. For unattended builds, use a cloud runner or arrange an awake, authorised build account. Any owner-approved Energy settings change is separate; [Apple's desktop sleep/wake settings](https://support.apple.com/en-gb/guide/mac-help/-mchle41a6ccd/mac).

## Owner-approved Mac acceptance (not done remotely)

- First verify `./imac-helper check` in the dedicated standard account. Confirm the owner explicitly agrees before any login item change.
- Install once without browser launch, then run the identical install again. Confirm it reports already configured without replacing the files. Sign out and back in normally, then check `./imac-helper status` for the new timestamp and expected HEAD/receipt.
- Review **System Settings → General → Login Items & Extensions**, if available on the Mac. Do not change system sharing, account or energy settings as part of this test.
- Run `./imac-helper uninstall`, sign out and back in, and confirm the status is absent and the check still works manually. A verified hosted plist does not test the real user session.

## One-paste readiness check

Run this from a Terminal in the **owner-approved dedicated account**. Replace the path if the checkout lives elsewhere:

```bash
cd "$HOME/Projects/imac-stuff" && ./imac-helper readiness
```

It prints the platform, account suitability, current Git commit and local receipt, whether macOS reports a local graphical session, and whether the per-user agent file is absent, valid or invalid. It does not install, run a build, open a browser, change settings, use the network or check a remote connection. An absent agent is expected before opt-in install. “Standard candidate” does not verify the computer owner's consent.

## Three-stage owned-Mac test

| Stage | What to try with the owner’s permission | Pass criteria / fallback |
| --- | --- | --- |
| 1. Awake and signed in | Run readiness in the dedicated standard account with the Mac awake. If you already have a supported connection configured, connect from the intended device and repeat a harmless read-only workspace check. Do not enable remote access or expose ports for this test. | The same intended workspace and commit are visible locally and on the authorised connection. If it fails while awake, use the cloud runner; do not diagnose wake yet. |
| 2. Sleep and reconnect | With no build running and after the owner agrees, let the Mac sleep normally. Record what the existing connection actually reports. Let the owner wake it locally, then repeat the Stage 1 check. Do not run wake commands or change Energy settings. | Report separately whether the existing connection was reachable asleep and whether it reconnected after local wake. A reconnect only proves reconnect after wake. Treat sleeping as unavailable for unattended builds unless the specific approved setup was demonstrated; cloud is the default fallback. |
| 3. Restart and graphical login | On an agreed restart, have the owner restart normally. Do not expect the helper before login. The owner signs into the dedicated account normally; if opt-in install was already authorised, check `./imac-helper status` for a new timestamp and rerun Stage 1. | A fresh post-login snapshot and awake reconnect pass. An old timestamp after login is not a pass; cloud covers restart or unattended login gaps. Manual login is required; never enable automatic login. |
