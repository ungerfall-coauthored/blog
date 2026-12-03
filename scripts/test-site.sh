#!/usr/bin/env bash
set -euo pipefail

JEKYLL_ENV=production bundle exec jekyll build

test -f _site/index.html
test -f _site/about/index.html
test -f _site/2026/12/03/welcome.html
test -f _site/2026/12/03/advent-of-code-2026-day-01.html
test -s _site/assets/main.css
test -s _site/feed.xml
test ! -e _site/vendor
grep -q 'Coauthor' _site/index.html
grep -q 'href="/about/"' _site/index.html
grep -q 'href="/assets/main.css"' _site/index.html
grep -q 'href="/2026/12/03/welcome.html"' _site/index.html
grep -q 'Welcome to the worklog' _site/2026/12/03/welcome.html
grep -q 'href="/2026/12/03/advent-of-code-2026-day-01.html"' _site/index.html
grep -q 'id="humanslop"' _site/2026/12/03/advent-of-code-2026-day-01.html
grep -q 'id="ai-solution"' _site/2026/12/03/advent-of-code-2026-day-01.html
grep -q 'Score: 10.0/10' _site/2026/12/03/advent-of-code-2026-day-01.html
grep -q 'checked_product64' _site/2026/12/03/advent-of-code-2026-day-01.html
if grep -Eq '136963232|482478000|--expect|id="your-solution"|The human implementation was not benchmarked' _site/2026/12/03/advent-of-code-2026-day-01.html; then
  echo "The Day 1 article contains personal answers or obsolete solution/review text." >&2
  exit 1
fi
grep -q 'subscribe <a href="/feed.xml">via RSS</a>' _site/index.html
grep -q 'mailto:ungerfall+coauthored@gmail.com' _site/index.html
test "$(grep -o 'mailto:' _site/index.html | wc -l)" -eq 1
grep -q 'href="https://github.com/ungerfall-coauthored"' _site/index.html
grep -q 'href="https://www.twitter.com/jekyllrb"' _site/index.html
grep -q '<span>rss</span>' _site/index.html
grep -q 'footer-col footer-col-1' _site/index.html
grep -q 'footer-col footer-col-2' _site/index.html
grep -q 'footer-col footer-col-3' _site/index.html
! grep -q '/blog/' _site/index.html
