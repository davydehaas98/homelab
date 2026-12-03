---
name: triage-updates
description: >-
  Use when checking the open Renovate PRs, or asked which updates can be merged. Reviews every update that did not
  automerge, image tags included, before anything is merged.
---

# Triage the open updates

Renovate automerges patch and digest updates once `validate` passes; everything else waits here. A small diff and a
green check say nothing about breaking changes, so no update counts as easy without its release notes.

1. **List** the open PRs with their checks (`gh pr list`; without a login, the Renovate branches with `git fetch` and
   the checks from the GitHub API). Leave patch and digest updates to the automerge, and group a minor that a newer one
   of the same package replaces with that newer one.
2. **Review** every remaining update, chart or image tag alike, with one `upgrade-reviewer` agent each, in parallel.
   Tools only used in CI or the dev container need their release notes read, not a render.
3. **Compare with use** where the risk is in the app's own configuration rather than the manifests: the breaking
   changes of a Home Assistant release against the integrations in `.storage` (the `hass-inspector` agent), and of
   other apps against their settings.
4. **Report** per PR the verdict, what was read and what was not, and merge nothing without the user's yes. After a
   merge, check the app's sync, pods and logs.
