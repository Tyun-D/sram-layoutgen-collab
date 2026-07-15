# Collaboration Base Lock

- `lightweight_repository_role`: `LIGHTWEIGHT_GITHUB_COLLABORATION_REPOSITORY`
- `required_branch`: `collab/team-b-control-support`
- `required_base_commit`: `f6b9777e1779cdf1d62669add3ff79fa1a2e15c7`
- `upstream_full_repository_commit`: `e74054e0fc5a15b28a2bc8c9d132b207a80c6538`
- `upstream_accepted_technical_commit`: `480ca5200f31bb0c21cdcfbdde25ff50f40108b0`
- `openyield_locked_commit`: `1c34428d8b913963c4971d093b1a7c2df97a2509`

Startup rule:

- `HEAD` must descend from `f6b9777e1779cdf1d62669add3ff79fa1a2e15c7`.
- Verify with `git merge-base --is-ancestor f6b9777e1779cdf1d62669add3ff79fa1a2e15c7 HEAD`.
- Team-B may move forward later, but the collaboration base must remain in Team-B history.
