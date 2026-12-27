#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
export SITE_HOST="${SITE_HOST:-${VERCEL_PROJECT_PRODUCTION_URL:-${VERCEL_URL:-}}}"
if [[ -z "$SITE_HOST" ]]; then
  echo 'Thiếu tên miền. Đặt SITE_HOST hoặc bật biến hệ thống Vercel.' >&2
  exit 1
fi

thu_muc_tam=$(mktemp -d)
trap 'rm -rf -- "$thu_muc_tam"' EXIT
export GITHUB_OUTPUT="$thu_muc_tam/ket-qua"
node cong-cu/ghep-ho-so.mjs

if ! grep -qx 'co=1' "$GITHUB_OUTPUT" || [[ ! -s _site/index.html ]]; then
  echo 'Dựng trang thất bại. Kiểm tra tệp hồ sơ AM trong thư mục gốc.' >&2
  exit 1
fi

ten_mien=$(sed -n 's/^host=//p' "$GITHUB_OUTPUT")
python3 -m venv "$thu_muc_tam/python"
"$thu_muc_tam/python/bin/python" -m pip install --quiet Pillow
"$thu_muc_tam/python/bin/python" cong-cu/dong-dau.py _site "$ten_mien" assets/bai-viet
