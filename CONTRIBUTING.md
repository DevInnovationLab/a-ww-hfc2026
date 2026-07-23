# CONTRIBUTING

This repository hosts a **teaching exercise**: every participant (or table)
works on their own branch and submits their completed checks through a pull
request. The flow below mirrors how DIL projects actually use GitHub — the
exercise is also practice for that.

## Setting up on a new computer

- [ ] If you don't have a local git client installed, install one
      ([GitHub Desktop](https://desktop.github.com/) is a good option for beginners)
- [ ] Clone this repository: click on the green *Code* button, then
      *Open with GitHub Desktop*
- [ ] Add your computer's username and file path to `main.do` (Section 2)
      and commit that change on your branch
- [ ] Run `main.do` end to end and check that:
  - [ ] The code ran — no error message
  - [ ] Today's report was created in `output/`

## What branch should I work on?

**Never work directly on `main`.** Create one branch per table (or per person),
named so we can tell whose it is:

```
table-1, table-2, ...        (in-session tables)
yourname-hfc                 (individual work)
```

All exercise work — completing do-files 3 to 6, plus the report your run
produces — happens on that branch.

## Submitting your work (opening a pull request)

- [ ] On your branch, run `main.do` top to bottom one final time. Make sure
      every check runs and all report sheets are populated.
- [ ] Commit your changes: the completed do-files and today's report in
      `output/`. Write commit messages that say *what changed and why* —
      "completed missingness check by enumerator", not "updates".
- [ ] Push the branch and open a **pull request** to `main`. In the PR
      message, list your table's three most important flags and what you
      would do about each (programming action, field action, or both).
- [ ] The facilitators review the PR: we read the code in *Files changed*,
      comment line by line, and either approve or request changes —
      exactly like a real DIL code review.

## Review checklist (what we look for)

- The check answers a DQAP row: right variables, right condition.
- Refusals and legitimate skips are NOT counted as missing
  (`consent == 1`, `stored_yn` gate).
- `storage_time`'s valid 99 code is not flagged as an outlier.
- Exports land in the right `data_*` sheet with `sheetmodify`.
- The output report opens and the new sheets are populated.
