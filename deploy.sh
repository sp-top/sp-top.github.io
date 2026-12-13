#!/usr/bin/env bash
# sp-top.github.io 배포 스크립트
# 저장소: https://github.com/sp-top/sp-top.github.io (public, main 브랜치 루트 = Pages)
set -euo pipefail
cd "$(dirname "$0")"

git init -b main 2>/dev/null || true
git add index.html robots.txt sitemap.xml llms.txt llms-full.txt img/ deploy.sh
git -c user.name="SP Tabletop" -c user.email="sptabletop@gmail.com" \
  commit -m "${1:-에스피테블탑 브랜드 페이지 — 채널·스펙·가격 통일 및 llms.txt 배포}" || true
git remote remove origin 2>/dev/null || true
git remote add origin https://github.com/sp-top/sp-top.github.io.git
git push -u origin main

# GitHub Pages 활성화 (main 브랜치 루트) — 이미 켜져 있으면 PUT으로 갱신
gh api -X POST /repos/sp-top/sp-top.github.io/pages \
  -f 'source[branch]=main' -f 'source[path]=/' 2>/dev/null || \
gh api -X PUT /repos/sp-top/sp-top.github.io/pages \
  -f 'source[branch]=main' -f 'source[path]=/'

echo "빌드 상태:"
gh api /repos/sp-top/sp-top.github.io/pages/builds/latest --jq '.status,.updated_at' || true
echo "확인: curl -sI https://sp-top.github.io/llms.txt"
