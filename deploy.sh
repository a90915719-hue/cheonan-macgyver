#!/bin/sh
# 천안 맥가이버 마스터 → GitHub Pages 배포 스크립트 (저장소가 이미 존재할 때 실행)
set -e
REPO=a90915719-hue/cheonan-macgyver
cd "$(dirname "$0")"

echo "== 1. 저장소 확인"
gh api "repos/$REPO" >/dev/null && echo "repo ok"

echo "== 2. 원격 연결 및 푸시"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
git push -u origin main --force

echo "== 3. GitHub Pages 활성화"
if gh api "repos/$REPO/pages" >/dev/null 2>&1; then
  echo "pages already enabled"
  gh api "repos/$REPO/pages"
else
  gh api -X POST "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/"
fi

echo "== 4. 빌드 상태 대기 (최대 3분)"
i=0
while [ $i -lt 18 ]; do
  status=$(gh api "repos/$REPO/pages" --jq '.status' 2>/dev/null || echo pending)
  echo "status: $status"
  [ "$status" = "built" ] && break
  i=$((i+1))
  sleep 10
done

echo "== 5. 실제 접속 확인"
curl -sS -o /dev/null -w "index.html HTTP:%{http_code} size:%{size_download}\n" "https://a90915719-hue.github.io/cheonan-macgyver/"
curl -sS -o /dev/null -w "manifest.json HTTP:%{http_code} size:%{size_download}\n" "https://a90915719-hue.github.io/cheonan-macgyver/manifest.json"
