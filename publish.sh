#!/usr/bin/env bash
# 도율·도원 포켓몬 칭찬스티커 v2 — GitHub Pages 배포
# 사용법: ./publish.sh
# 전제: gh/git이 사용자의 GitHub(lovejackie5952)로 인증되어 있고,
#       저장소가 Pickle GitHub 앱에 추가되어 있어야 합니다.
set -euo pipefail

OWNER="${OWNER:-lovejackie5952}"
REPO="${REPO:-doyul-dowon-stickers}"
BRANCH="main"
HERE="$(cd "$(dirname "$0")" && pwd)"
URL="https://${OWNER}.github.io/${REPO}/"

cd "$HERE"
[ -f index.html ] || { echo "index.html이 없습니다."; exit 1; }

echo "== 1) 저장소 확인 =="
if gh repo view "${OWNER}/${REPO}" >/dev/null 2>&1; then
  echo "저장소가 이미 있습니다: ${OWNER}/${REPO}"
else
  echo "저장소 생성 시도..."
  gh repo create "${OWNER}/${REPO}" --public \
    --description "도율·도원 포켓몬 칭찬스티커 — 스티커판·포켓몬 잡기·쌍둥이 공평 세트·배틀"
fi

echo "== 2) 파일 올리기 =="
TMP="$(mktemp -d)"
cp index.html "${TMP}/index.html"
[ -f README.md ] && cp README.md "${TMP}/README.md"
[ -f .nojekyll ] && cp .nojekyll "${TMP}/.nojekyll"
cd "${TMP}"
git init -q -b "${BRANCH}"
git config user.name "lovejackie5952"
git config user.email "lovejackie5952@users.noreply.github.com"
git add -A
git commit -qm "도율·도원 포켓몬 칭찬스티커 v2"
gh auth setup-git >/dev/null 2>&1 || true
git remote add origin "https://github.com/${OWNER}/${REPO}.git"
git push -u origin "${BRANCH}" --force

echo "== 3) GitHub Pages 켜기 =="
gh api -X POST "repos/${OWNER}/${REPO}/pages" \
  -f 'source[branch]=main' -f 'source[path]=/' >/dev/null 2>&1 \
  || gh api -X PUT "repos/${OWNER}/${REPO}/pages" \
     -f 'source[branch]=main' -f 'source[path]=/' >/dev/null 2>&1 \
  || echo "Pages API 권한이 없습니다. GitHub 웹에서 Settings → Pages → Deploy from a branch → main / (root)를 선택해 주세요."

echo "== 4) 주소 확인: ${URL} =="
for i in $(seq 1 30); do
  CODE="$(curl -s -o /dev/null -w '%{http_code}' "${URL}" || true)"
  echo "  시도 ${i}: HTTP ${CODE}"
  if [ "${CODE}" = "200" ]; then
    echo "✅ 배포 완료: ${URL}"
    exit 0
  fi
  sleep 10
done
echo "⚠️ 아직 200이 아닙니다. Pages 빌드가 진행 중일 수 있으니 1~2분 뒤 ${URL} 를 확인해 주세요."
