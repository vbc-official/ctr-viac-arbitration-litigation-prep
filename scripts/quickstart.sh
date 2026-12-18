#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="125"
SKILL_SLUG="ctr-viac-arbitration-litigation-prep"
REPO_URL="https://github.com/vbc-official/ctr-viac-arbitration-litigation-prep.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Thông tin Nguyên đơn & Bị đơn" "Tên pháp nhân, MST, địa chỉ trụ sở mới nhất (tra cứu Cổng thông tin quốc gia về ĐKDN), Người đại diện theo pháp luật."
  printf '  - %s: %s\n' "Điều khoản giải quyết tranh chấp" "Nguyên văn điều khoản Trọng tài hoặc Tòa án trong hợp đồng gốc."
  printf '  - %s: %s\n' "Tóm tắt diễn biến & Vi phạm" "Ngày ký HĐ, quá trình thực hiện, ngày phát sinh vi phạm, các lần nhắc nợ."
  printf '  - %s: %s\n' "Chi tiết Yêu cầu khởi kiện" "Nợ gốc, tiền phạt vi phạm (<= 8%), tiền lãi chậm trả, bồi thường thiệt hại, phí trọng tài/luật sư (nếu có)."
  printf '  - %s: %s\n' "Tài liệu chứng cứ hiện có" "Hợp đồng, Phụ lục, Hóa đơn, Biên bản giao nhận/nghiệm thu, Đối chiếu công nợ, Email/Công văn đòi nợ."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Đơn khởi kiện chuẩn mẫu Tòa án nhân dân (Điều 189 BLTTDS) hoặc Trung tâm Trọng tài VIAC."
  printf '%s\n' "2. [ ] Bảng tính chi tiết giá trị yêu cầu khởi kiện (Nợ gốc, Phạt 8%, Lãi chậm trả tạm tính)."
  printf '%s\n' "3. [ ] Danh mục hệ thống tài liệu chứng cứ và hướng dẫn lập Vi bằng chứng cứ điện tử (nếu cần)."
  printf '%s\n' "4. [ ] Checklist thủ tục nộp đơn, kiểm tra thời hiệu và tạm ứng án phí/phí trọng tài."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
