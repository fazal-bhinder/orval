# orval: shards 0 = format, lint, package tests; 1 = generated samples, snapshots, type checks, prints the patch
curl -fsSL https://bun.sh/install | bash -s bun-v1.4.4 >/dev/null 2>&1; export PATH=$HOME/.bun/bin:$PWD/node_modules/.bin:$PATH
bun install --frozen-lockfile > /tmp/i.log 2>&1 || { tail -20 /tmp/i.log; exit 1; }
F="tests/zod-model-type-checks.spec.ts packages/core/src/schema-graph/model-type-check-skips.ts packages/core/src/schema-graph/model-type-check-skips.test.ts packages/zod/src/index.ts packages/zod/src/zod.test.ts docs/content/docs/guides/zod.mdx"
rc=0
if [ $SHARD = 0 ]; then vp fmt --write $F || rc=1
  vp run -F './packages/*' build:debug > /tmp/b.log 2>&1 || { tail -30 /tmp/b.log; rc=1; }
  vp lint packages 2>&1 | tail -15 || rc=1
  vp run -F './packages/*' typecheck > /tmp/t.log 2>&1 || { tail -30 /tmp/t.log; rc=1; }
  for p in core zod effect valibot; do (cd packages/$p && vp test run 2>&1 | tail -60 | cut -c1-250) || rc=1; done
else vp run -F './packages/*' build:release > /tmp/b.log 2>&1 || { tail -30 /tmp/b.log; exit 1; }
  cd tests; git status --short | head; vp run clean > /dev/null 2>&1; vp run generate-api > /tmp/g.log 2>&1 || { tail -30 /tmp/g.log; exit 1; }
  vp run test:snapshots:update 2>&1 | tail -12 || rc=1; vp run build 2>&1 | tail -15 || rc=1; cd ..; fi
git diff --stat | tail -30; echo B64START; git diff | gzip -9 | base64 -w 200; echo B64END; exit $rc
