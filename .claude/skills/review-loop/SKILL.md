---
name: review-loop
description: Review the changes of the current branch with an independent reviewer subagent, fix the findings and have the same reviewer confirm every fix, in a loop.
argument-hint: "[max rounds, default 3] [what to focus on]"
disable-model-invocation: true
---

# Review loop

You are the author. One reviewer subagent finds problems, you fix them, and the same reviewer confirms the fixes. The user has asked for this subagent by starting the skill.

Arguments: `$ARGUMENTS`. A number is the maximum number of rounds (default 3). Any other text is what the reviewer should focus on.

## 1. Collect the scope

1. Run `git status --short`, `git branch --show-current` and `git merge-base origin/main HEAD`. The scope is everything that changed since that merge base: commits, uncommitted changes and untracked files.
2. If nothing changed, say so and stop.
3. If there are uncommitted changes that you did not make in this session, ask the user whether they belong to the review. Another session may be working in this folder.
4. If the answer is no, put those files on the list of excluded files. Their uncommitted changes are not part of the review, and you must not edit these files at any step. If nothing is left in the scope, say so and stop.

## 2. Start the reviewer

Start one `general-purpose` subagent with the Agent tool. Do not use `fork`: the reviewer must not see your reasoning. Keep its id, you need it in step 4.

Put this in its prompt:

- The absolute path of the folder, the merge base commit, and how to see the scope: `git diff <merge-base>` for tracked files and `git ls-files --others --exclude-standard` for new ones.
- The list of excluded files, if any. The reviewer skips their uncommitted changes and does not report problems in them. If the branch has commits in such a file, it reviews only the committed version: `git diff <merge-base> HEAD -- <file>` and `git show HEAD:<file>`.
- What the change should do, in two or three sentences, as a requirement and not as a defence of the code.
- The focus from the arguments, if any.
- Rules of the project that affect the review: `CLAUDE.md` and the relevant notes from your memory, for example kinds of problems the user does not want reported.
- It only reads. It must not edit files, commit, stash, switch branches or start other agents.
- It reads the surrounding code, not only the diff, and checks each problem before reporting it. It reports real defects: wrong behaviour, crashes, broken rules of the game, regressions, missing tests for risky logic. No matters of taste.
- For each finding: an id (`R1`, `R2`, ...), severity (`high`, `medium`, `low`), `file:line`, what is wrong, and a concrete scenario in which it fails. If there is nothing, it says `NO FINDINGS`.

Wait for the report. Do not guess its contents.

## 3. Fix

For every open finding, check it against the code yourself, then choose one:

- **Fixed**: correct the cause. Add a test when the problem is one that a test can catch.
- **Disputed**: the finding is wrong or goes against a decision of the user. Change nothing and write down the evidence.

Never edit an excluded file. If a fix needs a change in one, leave the finding open for the user and say which change it needs.

Do not make unrelated changes. Then run `flutter analyze` and the tests that concern the changed code. Fix what your changes broke before you go on. If a failure comes from an excluded file, do not fix it, only note it for the report.

## 4. Confirm with the same reviewer

Send a message to the same subagent with `SendMessage`, using its id. Do not start a new one: it would not know the findings. If `SendMessage` is not loaded, load it with `ToolSearch`. If the reviewer can no longer be reached, start a new one with the full list of findings and tell the user.

The message lists each open id with what you changed and where, or why you dispute it. Ask the reviewer to read the current code instead of trusting your message, and to answer for each id:

- `CONFIRMED` - the problem is gone,
- `NOT FIXED` - with the scenario that still fails,
- `WITHDRAWN` - it accepts the dispute,
- `UPHELD` - it does not accept the dispute, with the reason.

It also reports new problems that the fixes brought in, with new ids.

## 5. Repeat or stop

A round is one pass through steps 3 and 4.

- Stop when every finding is `CONFIRMED` or `WITHDRAWN` and there are no new ones.
- Stop when the maximum number of rounds is reached.
- If a finding is `UPHELD` and you still disagree, do not argue about it again: leave it for the user.
- Stop when the only findings left are ones that wait for the user.
- Otherwise go back to step 3 with the findings that are still open.

## 6. Report

Once the loop ends, run `flutter analyze` and the whole `flutter test`. Then answer in the language of the user:

- the result in one line: everything confirmed, or how many findings are still open, and after how many rounds,
- a table: id, severity, the problem, what was done, the final verdict of the reviewer,
- disputes that need a decision of the user, with both positions,
- the excluded files and the findings left open because of them, if any,
- the results of the analysis and the tests, with any failures. If there are excluded files, say that these results include their uncommitted changes.

Never call a finding fixed without the `CONFIRMED` of the reviewer. Do not commit or push unless the user asked for it.
