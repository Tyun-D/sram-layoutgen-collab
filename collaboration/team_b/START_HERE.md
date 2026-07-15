# Team-B Start Here

## Goal

Close the remaining OpenYield control-support module backlog without touching project ledgers, reusable release assets, approved reusable GDS, OpenYield source, or Owner A integration code.

## Baselines

### A. Current Team-B GitHub collaboration baseline

- Branch: `collab/team-b-control-support`
- Original lightweight snapshot base: `f6b9777e1779cdf1d62669add3ff79fa1a2e15c7`
- Required Team-B startup hardening ancestor: `f7d404b091f7a87d7ec42b0c540b6c29088ff79c`
- Startup rule: current `HEAD` may move forward later, but it must keep `f7d404b091f7a87d7ec42b0c540b6c29088ff79c` as an ancestor.

### B. Upstream full-project technical baseline

- Accepted technical baseline commit: `480ca5200f31bb0c21cdcfbdde25ff50f40108b0`

### C. Upstream collaboration-preparation source commit

- Upstream source commit: `e74054e0fc5a15b28a2bc8c9d132b207a80c6538`
- Owner A upstream integration branch reference: `feature/step45-clean-array-aggregation`

### D. OpenYield lock

- OpenYield locked commit: `1c34428d8b913963c4971d093b1a7c2df97a2509`
- `OPENYIELD_ROOT` must point to Owner B's own clean checkout at that exact commit.

## Your Assigned Modules

- Family 1: `PNAND2`, `PNAND3`, `AND2`, `AND3`
- Family 2: `pdrive`, `pdrive2_for_pre`, `wl_pdrive`
- Family 3: `delay_chain`, `wen_delay_chain`

## Hard Prohibitions

- Do not start `TEAM-B0` execution until GPT audit explicitly authorizes that exact next stage.
- Do not generate any new GDS unless a later GPT audit explicitly authorizes that exact next stage.
- Do not start `Wave4A2`.
- Do not start `TIME` or final `CONTROL_LOGIC` implementation.
- Do not modify approved reusable GDS.
- Do not modify `OPENYIELD_ROOT`.
- Do not modify the four project ledger files.
- Do not change `next_stage_allowed`.
- Do not seal or release anything yourself.

## Existing GDS Scope

- `TEAM-B0` may audit source topology, parameter binding, dependency closure, and metadata inventory only.
- `delay_chain` historical candidates listed in `collaboration/team_b/TEAM_B_EXISTING_GDS_AVAILABILITY.csv` are metadata-only in this lightweight repository.
- Do not claim byte-level GDS parsing or reuse qualification for missing candidate bytes.
- If a later stage requires byte-level review, Owner A must provide a minimal candidate asset package outside GitHub.
- Evidence tar packages still do not enter the lightweight GitHub repository.

## Stage Discipline

- Execute exactly one GPT-approved minimal stage per round.
- Stop after each round and generate a report plus a tarball of evidence.
- Submit the report and tarball back to project GPT for audit.
- Do not auto-advance without the next GPT instruction.

## Review Discipline

- Machine PASS does not mean reusable.
- Human review is organized by Owner A.
- Team B may produce candidates and evidence only after explicit stage approval.
- Team B never self-labels anything as reusable or human reviewed.

## Working Rules

- Stay inside `collaboration/ALLOWED_PATHS_TEAM_B.txt`.
- Treat `collaboration/FORBIDDEN_PATHS_TEAM_B.txt` as read-only.
- Run `collaboration/team_b/ENVIRONMENT_CHECK.sh` before every round.
- Read `collaboration/EXISTING_GDS_QUALIFICATION_POLICY.md` before evaluating any prior artifact.
- Use `collaboration/team_b/HANDOFF_TEMPLATE.md` for every submission.
