#!/bin/bash
# All quick checks, after simulateur/setup.sh. "run.sh all" adds the 7-minute page test and the long soak.
cd "$(dirname "$0")/../build"; bad=0
for t in v3 suite menu bend tempo links talk live vu step; do echo "== $t"; ./$t looper_os.bin || bad=1; done
echo "== upd"; ./upd os.bin looper.mid 0 looper_os.bin
if [ "$1" = all ]; then echo "== mod"; ./mod looper_os.bin; ./mod looper_os.bin 1; ./mod looper_os.bin 2; echo "== cut"; ./cut os.bin looper.mid 200; echo "== rescue"; ./rescue os.bin n2kos2.mid 0 2 || bad=1; echo "== soak2"; ./soak2 looper_os.bin 20 5; echo "== 36 voix (FF71)"; for t in bend links tempo v3 talk live vu step; do NOVA_CHIPS=FF71 ./$t looper_os.bin | tail -1 | grep -q "^0 echec" && echo "OK   $t" || { echo "FAIL $t sur 36 voix"; bad=1; }; done; fi
echo "== bend"; node ../tests/bend.js || bad=1; node ../tests/bend_nova.js || bad=1
echo "== page"; node ../tests/$([ "$1" = all ] && echo e2e || echo e2l).js || bad=1
exit $bad
