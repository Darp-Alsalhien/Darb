#!/bin/bash
# A/B LCP: serve dist A or B on port 4176 (restarting only our own PID), measure, alternate order.
cd /tmp/t17-landing-src
serve() {
  if [ -f /tmp/t17-landing.pid ]; then kill "$(cat /tmp/t17-landing.pid)" 2>/dev/null; sleep 2; fi
  nohup nice -n 10 npx vite preview --outDir "$1" --port 4176 --strictPort --host 127.0.0.1 > /tmp/t17-landing-preview.log 2>&1 &
  echo $! > /tmp/t17-landing.pid
  for i in $(seq 1 30); do curl -s -o /dev/null http://127.0.0.1:4176/en/ && break; sleep 1; done
}
for round in 1 2; do
  if [ $round = 1 ]; then order="before after"; else order="after before"; fi
  for v in $order; do
    serve /tmp/t17-dist-$v
    for w in 390 1440; do
      echo "== round $round $v width $w"
      node /tmp/t17-scripts/lcp.mjs http://127.0.0.1:4176 5 $w en ar de
    done
  done
done
echo AB_DONE
