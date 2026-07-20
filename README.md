# AutoProver web tests

Blind test cases for [AutoProver](https://app.certora.com/).

**Each case lives on its own branch.** Point AutoProver at this repository and select a single case branch.

Do not use `main` as an AutoProver input — it only contains the index and commit table.

## Index

- [100 case branches](COMMIT_TABLE.md)
- Machine-readable: [commit_table.json](commit_table.json)

## How to run a case

1. Open https://app.certora.com/
2. Connect this repo: `buggzy/autoprover-web-tests`
3. Select branch `case/<id>` (see [COMMIT_TABLE.md](COMMIT_TABLE.md))
4. Design doc: `design.md`
5. Main contract: see `UPLOAD.md` on that branch

## Rules

- One case / one branch / one AutoProver session
- Do not read `COMMIT_TABLE.md` or oracle expectations before recording results
- Oracle answers stay in the local workspace (`autoprover-web-tests/oracle/`), not in this repo

## Regenerating branches

Cases are generated from the local `autoprover-web-tests` pack and pushed as orphan branches.
