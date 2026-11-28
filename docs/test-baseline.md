# Test baseline — known pre-existing failures

These tests fail on a clean tree (before any of my changes). Do not chase them
as regressions; do not "fix" them by deleting. If you touch the area, verify
the failure mode is identical.

## db package (PostgreSQL)

- `TestCompanyScopeAttribution` — in-CIDR ip insert-time attribution returns
  the wrong company_id. Fails on clean tree. Root cause not investigated;
  likely a seed-order or CIDR-match bug in the test fixture, not in the
  attribution logic itself (the other attribution tests pass).

## server package (PostgreSQL)

- `TestFindingTrafficArchiveV3RoundTripAndRetry`
- `TestFindingWorkflowAutoHintToPlannerAndSetting`
- `TestFindingWorkflowMigrationPreservesUserConfiguration`
- `TestFindingWorkflowReporterBindsBeforeWritingReport`

All four are finding-workflow tests that share one DB and pollute each other
when run in the same package. They pass in CI because the `go-db` matrix runs
each package against its own fresh PostgreSQL. Locally, run them one at a
time or accept the pollution.

## How to compare

```sh
# your branch
ARTEX_PG_DSN=$(scripts/test-db.sh dsn) go test ./db/ -count=1 2>&1 | grep -E "^--- FAIL" | sed 's/ ([0-9.]*s)$//' | sort > /tmp/after.txt

# clean tree (stash your changes)
git stash -q --include-untracked
ARTEX_PG_DSN=$(scripts/test-db.sh dsn) go test ./db/ -count=1 2>&1 | grep -E "^--- FAIL" | sed 's/ ([0-9.]*s)$//' | sort > /tmp/before.txt
git stash pop -q

diff /tmp/before.txt /tmp/after.txt && echo "identical to baseline"
```

If the diff is empty, your changes did not break anything new.
