# Git workflow

- Every new session works on its own branch created from `main`. Before the first file edit in a session:
  1. Run `git status`. If there are uncommitted changes, stop and ask the user what to do with them (commit, stash or leave) - never carry them silently onto the new branch.
  2. `git checkout main && git pull --ff-only`
  3. `git checkout -b <type>/<short-kebab-name>`, where `<type>` is `feature`, `fix`, `refactor`, `test` or `chore` (tooling, config, docs) (e.g. `feature/free-starting-weapons`).
- Follow-up requests in the same session stay on that session's branch - do not create another one.
- Subagents work on the branch of the session that started them - they never create branches.
- Never commit directly to `main`.

# Parallel sessions

- Sessions that run at the same time must each work in their own git worktree, never in the same folder - a branch switch in one folder changes the files under every session working there.
- If another session may be working in this folder, do not switch branches, stash, reset or clean here - ask the user or move to a worktree.
- In a worktree `main` is usually checked out in the main folder, so `git checkout main` fails there. Branch from the remote instead:
  1. `git fetch origin`
  2. New worktree: `git worktree add -b <type>/<short-kebab-name> ../da_roller-<short-kebab-name> origin/main`
     Already inside a worktree: `git checkout -b <type>/<short-kebab-name> origin/main`
- After the branch is merged, remove the worktree: `git worktree remove ../da_roller-<short-kebab-name>`.
