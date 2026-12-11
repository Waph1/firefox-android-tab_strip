#!/usr/bin/env bash
# GitHub Actions: esegue i test unitari delle patch su Fenix dopo la compilazione.
#
# Uso: ci-test.sh <cartella-firefox>

source "$(dirname "$0")/common.sh"

FIREFOX_DIR="${1:-}"
require_firefox_checkout "$FIREFOX_DIR"
FIREFOX_DIR="$(cd "$FIREFOX_DIR" && pwd)"

export MOZBUILD_STATE_PATH="${MOZBUILD_STATE_PATH:-$HOME/.mozbuild}"
export MOZCONFIG="${MOZCONFIG:-$FIREFOX_DIR/mozconfig-chrome-tabstrip}"

cd "$FIREFOX_DIR"
info "Eseguo i test unitari delle patch (fenix:testDebugUnitTest)..."
./mach gradle fenix:testDebugUnitTest \
    --tests 'org.mozilla.fenix.browser.tabstrip.*' \
    --tests 'org.mozilla.fenix.browser.desktopmode.*' \
    --tests 'org.mozilla.fenix.selfupdate.*' \
    --tests 'org.mozilla.fenix.patchfeatures.*' \
    --tests 'org.mozilla.fenix.ext.BaseBrowserFragmentTest'
