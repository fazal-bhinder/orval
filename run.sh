curl -fsSL https://bun.sh/install | bash -s bun-v1.4.4 >/dev/null 2>&1; export PATH=$HOME/.bun/bin:$PWD/node_modules/.bin:$PATH
bun install --frozen-lockfile > /tmp/i.log 2>&1 || { tail -20 /tmp/i.log; exit 1; }
vp run -F './packages/*' build:debug > /tmp/b.log 2>&1 || tail -30 /tmp/b.log
rc=0; for p in core zod; do (cd packages/$p && vp test run 2>&1 | grep -E "FAIL|Tests|^[-+] " | cut -c1-250) || rc=1; done; exit $rc
