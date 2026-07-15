# Collaboration Workflow

Current lightweight collaboration branch:

- `collab/team-b-control-support`
- original lightweight snapshot base: `f6b9777e1779cdf1d62669add3ff79fa1a2e15c7`
- required Team-B startup hardening ancestor: `f7d404b091f7a87d7ec42b0c540b6c29088ff79c`

Upstream references:

- upstream accepted technical base: `480ca5200f31bb0c21cdcfbdde25ff50f40108b0`
- upstream collaboration-preparation source commit: `e74054e0fc5a15b28a2bc8c9d132b207a80c6538`
- Owner A upstream integration branch reference only: `feature/step45-clean-array-aggregation`

Owner B should run `git switch collab/team-b-control-support`, then copy and fill `collaboration/team_b/TEAM_B_ENV.example`, then read `collaboration/team_b/START_HERE_GITHUB.md`.

Per round, Owner B must:
1. Execute only one GPT-approved minimal stage.
2. Commit code, tests, and small reports only.
3. Deliver evidence tar separately.
4. Create a Draft PR.
5. Never merge directly.
6. Never modify `main` directly.
7. Never seal or release independently.
8. Send the round report and evidence to GPT.
9. Continue only after a new Codex instruction.
