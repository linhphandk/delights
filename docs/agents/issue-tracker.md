# Issue tracker: Linear

Issues and specs for this repo live in Linear: team **outcast** (key `OUT`). Delights Phase 1 work goes to project **Delights — Phase 1: Media Kit tool** (`P-OUT-6`); the Waitlist Outreach POC has its own project, **Nezia — Waitlist Outreach POC** (`P-OUT-7`), whose description *is* the spec. Use the Linear MCP tools (the `tools.linear.*` surface) for all operations. Reference issues as `OUT-<number>`.

## Conventions

- **Create an issue**: `save_issue` with `team` ("outcast"), `title`, `description`, `project` ("P-OUT-6"), and the triage label. Note: the `labels` parameter of `save_issue` replaces the issue's full label set.
- **Read an issue**: `get_issue` — does not include the discussion. For comments, `list_comments` with `issueId`.
- **List issues**: `list_issues` with `project` / `label` / `status` / `assignee` filters. Results are paginated: when `hasNextPage` is true, pass the returned cursor to fetch the next page.
- **Make an issue a sub-issue of a parent**: Linear supports sub-issues in the UI, but this MCP surface does not expose them. Fallback: put `Part of: OUT-<parent>` at the top of the child description.
- **Blocking**: put a `Blocked by: OUT-<n>, OUT-<n>` line at the top of the child description — the convention the `.scratch` ticket sources and the imported OUT-170…OUT-177 issues already follow. A ticket is unblocked when every blocker is in a Done/Canceled state. Where native issue relations are needed, add them in the Linear UI.
- **Comment on an issue**: `save_comment` with `issueId` + `body`; pass `parentId` to reply in an existing thread.
- **Apply / remove labels**: use `addLabels` / `removeLabels` — they preserve labels not mentioned. Prefer these over `save_issue`'s `labels` parameter when changing one label.
- **Close**: post the explanation with `save_comment`, then `save_issue` with the terminal status (e.g. Done / Canceled).
- **Status saves are flaky to verify**: `save_issue` takes `state` (not `status`) for the new status, returns the *pre-update* state, and reads back may lag. Always confirm with `get_issue` after saving — a Backlog answer means it did not take.
- **Statuses and labels are team-scoped** and differ between teams: when unsure which values team outcast supports, call `list_issue_statuses` / `list_issue_labels` for that team before filtering or setting them.

File issues only into team outcast in this workspace. Never file into another team or workspace.

## Pull requests as a triage surface

**PRs as a request surface: no.** PRs live in GitHub, and this project has no external contributor surface. Code review happens through the `code-review` skill.

## When a skill says "publish to the issue tracker"

Create a Linear issue in team outcast, project `P-OUT-6`, labeled with the triage role.

## When a skill says "fetch the relevant ticket"

Read it with `get_issue`, then `list_comments` for the discussion.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with child issues as tickets.

- **Map**: a single issue labelled `wayfinder:map` (create the label with `save_issue_label` when first needed), holding the Notes / Decisions-so-far / Fog body.
- **Child ticket**: an issue with `Part of: OUT-<map>` at the top of its description, labeled `wayfinder:<type> (`research`/`prototype`/`grilling`/`task`)`. Once claimed, the ticket is assigned to the driving dev.
- **Frontier query**: `list_issues` for open issues in the project with no assignee; drop any whose `Blocked by:` line names an issue that is not Done/Canceled; first in map order wins.
- **Claim**: `save_issue` with `assignee: "me"` — the session's first write.
- **Resolve**: `save_comment` on the ticket with the answer, set its status to Done, then append a context pointer (summary + link) to the map's Decisions-so-far via a comment on the map issue.
