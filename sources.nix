# Release metadata for JDownloader 2.
#
# Upstream ships a single self-updating bootstrap jar (the same file for every
# OS/architecture), so there are no per-system artifacts. The `version` is the
# build date recorded in the jar's zip entries, not a semantic version.
#
# Updated automatically by scripts/update.sh (see the daily GitHub workflow):
#   ./scripts/update.sh
{
  # Build date of the launcher jar, as YYYY-MM-DD.
  version = "2026-11-30";

  url = "https://installer.jdownloader.org/JDownloader.jar";
  hash = "sha256-sojCWzCOKaogOosczVrlCrAHUqYo2Gx5CHhkqvfTOg0=";
}