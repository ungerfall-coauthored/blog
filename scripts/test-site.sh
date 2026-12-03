#!/usr/bin/env bash
set -euo pipefail

JEKYLL_ENV=production bundle exec jekyll build

test -f _site/index.html
test -f _site/about/index.html
test -f _site/2026/12/03/welcome.html
test -s _site/assets/css/style.css
test ! -e _site/vendor
grep -q 'Worklog' _site/index.html
grep -q '/blog/about/' _site/index.html
grep -q '/blog/assets/css/style.css' _site/index.html
grep -q '/blog/2026/12/03/welcome.html' _site/index.html
grep -q 'Welcome to the worklog' _site/2026/12/03/welcome.html
