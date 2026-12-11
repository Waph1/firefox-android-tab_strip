---
name: update-firefox-patches
description: >-
  Guides updating, editing, adding, and verifying chrome-tabstrip patches against
  mozilla-firefox/firefox. Use when updating to a new Firefox for Android release,
  modifying existing mandatory or optional patches, or creating a new optional feature patch.
---

# Updating and Maintaining Chrome-Tabstrip Patches

Follow this runbook whenever patches in `chrome-tabstrip/patches/` need to be updated for a new Firefox release, modified, or created. **Never hand-edit `.patch` files** — always edit files inside a checkout of `mozilla-firefox/firefox` and regenerate them with `refresh.sh`.

## 1. Prepare a Sparse Firefox Checkout

Use `--fenix` to clone only `mobile/android/fenix` quickly into a temporary directory (outside the repo, e.g. `/tmp/firefox-work`):

```bash
# Latest stable release:
chrome-tabstrip/scripts/fetch-firefox.sh /tmp/firefox-work --fenix

# Or a specific tag / UPSTREAM_BASE commit:
FIREFOX_VERSION=FIREFOX-ANDROID_162_0_RELEASE chrome-tabstrip/scripts/fetch-firefox.sh /tmp/firefox-work --fenix
```

To update an existing clean checkout (ensure no patches are applied first with `unapply.sh`):

```bash
chrome-tabstrip/scripts/fetch-firefox.sh /tmp/firefox-work --fenix
```

## 2. Updating Patches for a New Firefox Release

1. Run a dry check first to see which patches fail or fall back to a 3-way merge:
   ```bash
   chrome-tabstrip/scripts/apply.sh /tmp/firefox-work --check
   ```
2. Apply patches sequentially. When `apply.sh` stops on a conflict:
   - Open the listed files in `/tmp/firefox-work` and resolve `<<<<<<<` / `>>>>>>>` conflict markers (or inspect upstream changes in `mozilla-firefox/firefox` to adapt moved hooks).
   - Regenerate the failed patch (and update `chrome-tabstrip/UPSTREAM_BASE`):
     ```bash
     chrome-tabstrip/scripts/refresh.sh /tmp/firefox-work
     ```
   - Resume applying the remaining patches:
     ```bash
     chrome-tabstrip/scripts/apply.sh /tmp/firefox-work
     ```
3. Even if a patch applied via 3-way merge without conflicts, regenerate it with `refresh.sh` (applied last) so all patches apply cleanly without 3-way fallbacks.

## 3. Editing Existing Patches

`refresh.sh` always regenerates the **last applied** patch relative to the patches applied before it.

### Editing an optional patch (`0010`–`0100`)
Always isolate the optional patch on top of `0001` + `0002` alone:

```bash
chrome-tabstrip/scripts/unapply.sh /tmp/firefox-work                 # if anything is applied
chrome-tabstrip/scripts/apply.sh /tmp/firefox-work <feature-id>      # e.g. tab-groups
# ... edit files in /tmp/firefox-work/mobile/android/fenix ...
chrome-tabstrip/scripts/refresh.sh /tmp/firefox-work
chrome-tabstrip/scripts/unapply.sh /tmp/firefox-work <feature-id>
```

### Editing `0002` (mandatory hook layer)
```bash
chrome-tabstrip/scripts/unapply.sh /tmp/firefox-work
chrome-tabstrip/scripts/apply.sh /tmp/firefox-work 0001-fenix-chrome-like-adaptive-tab-strip.patch 0002-fenix-patch-features.patch
# wait: apply.sh with a mandatory patch applies all mandatory patches (`0001` then `0002`)
# ... edit files in /tmp/firefox-work ...
chrome-tabstrip/scripts/refresh.sh /tmp/firefox-work
```

### Editing `0001` (mandatory base patch)
Because `0002` modifies files created by `0001`, unapply `0002` first:

```bash
chrome-tabstrip/scripts/unapply.sh /tmp/firefox-work
chrome-tabstrip/scripts/apply.sh /tmp/firefox-work 0001-fenix-chrome-like-adaptive-tab-strip.patch
chrome-tabstrip/scripts/unapply.sh /tmp/firefox-work 0002-fenix-patch-features.patch
# ... edit files in /tmp/firefox-work ...
chrome-tabstrip/scripts/refresh.sh /tmp/firefox-work
# Then re-apply 0002 (resolving any conflict against the updated 0001) and regenerate 0002:
chrome-tabstrip/scripts/apply.sh /tmp/firefox-work 0002-fenix-patch-features.patch
chrome-tabstrip/scripts/refresh.sh /tmp/firefox-work
```

## 4. Adding a New Optional Feature Patch

1. Add any required shared hook to `PatchFeatureHooks` in `0002` first (and regenerate `0002`).
2. With only `0001` and `0002` applied, create the new feature files (`<Name>Feature.kt`, logic, `values/` + `values-it/` strings, unit tests) under `/tmp/firefox-work/mobile/android/fenix/app/src/`.
3. Generate the new patch and register it in `chrome-tabstrip/patches/series`:
   ```bash
   chrome-tabstrip/scripts/refresh.sh /tmp/firefox-work 0110-my-feature.patch
   ```
4. Update `chrome-tabstrip/README.md` and `chrome-tabstrip/PIANO.md`.

## 5. Verification

Before committing and opening a PR:

1. Remove any temporary checkout patches (`unapply.sh /tmp/firefox-work`) and verify all patches apply cleanly both individually and together:
   ```bash
   chrome-tabstrip/scripts/apply.sh /tmp/firefox-work --check
   ```
   Confirm every patch reports `OK: ... si applica in modo pulito` and `OK: le patch facoltative si applicano anche tutte insieme`.
2. Clean up `/tmp/firefox-work` (`rm -rf /tmp/firefox-work`).
3. Verify shell/Python scripts:
   ```bash
   for s in chrome-tabstrip/scripts/*.sh; do bash -n "$s"; done
   python3 -m py_compile chrome-tabstrip/scripts/patch_features.py
   ```
4. Push the branch, open a PR, and run the remote CI test build (which compiles Fenix and executes `ci-test.sh`):
   ```bash
   gh workflow run chrome-tabstrip.yml -R Waph1/firefox-android-tab_strip --ref <branch> -f mode=test
   ```
