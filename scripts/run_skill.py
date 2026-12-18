#!/usr/bin/env python3
"""Python runner and input validator for ctr-viac-arbitration-litigation-prep."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "125",
  "slug": "ctr-viac-arbitration-litigation-prep",
  "title": "Chuẩn bị hồ sơ khởi kiện Trọng tài thương mại VIAC hoặc Tòa án nhân dân",
  "description": "Hướng dẫn rà soát điều kiện khởi kiện, kiểm tra thời hiệu, tính toán yêu cầu khởi kiện (nợ gốc, phạt 8%, lãi chậm trả, bồi thường), lập Danh mục chứng cứ và soạn Đơn khởi kiện nộp tại Trung tâm Trọng tài Quốc tế Việt Nam (VIAC) hoặc Tòa án nhân dân có thẩm quyền.",
  "category": "Hợp đồng B2B & Hành chính Nghị định 30/2020",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Thông tin Nguyên đơn & Bị đơn",
      "detail": "Tên pháp nhân, MST, địa chỉ trụ sở mới nhất (tra cứu Cổng thông tin quốc gia về ĐKDN), Người đại diện theo pháp luật."
    },
    {
      "field": "Điều khoản giải quyết tranh chấp",
      "detail": "Nguyên văn điều khoản Trọng tài hoặc Tòa án trong hợp đồng gốc."
    },
    {
      "field": "Tóm tắt diễn biến & Vi phạm",
      "detail": "Ngày ký HĐ, quá trình thực hiện, ngày phát sinh vi phạm, các lần nhắc nợ."
    },
    {
      "field": "Chi tiết Yêu cầu khởi kiện",
      "detail": "Nợ gốc, tiền phạt vi phạm (<= 8%), tiền lãi chậm trả, bồi thường thiệt hại, phí trọng tài/luật sư (nếu có)."
    },
    {
      "field": "Tài liệu chứng cứ hiện có",
      "detail": "Hợp đồng, Phụ lục, Hóa đơn, Biên bản giao nhận/nghiệm thu, Đối chiếu công nợ, Email/Công văn đòi nợ."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra Thẩm quyền (VIAC vs Tòa án) và Thời hiệu khởi kiện",
      "actions": [
        "Kiểm tra Điều khoản giải quyết tranh chấp: Nếu có thỏa thuận Trọng tài hợp lệ (ví dụ: chỉ đích danh VIAC), Tòa án sẽ từ chối thụ lý; nếu thỏa thuận trọng tài không rõ ràng hoặc không có thỏa thuận trọng tài thì nộp tại TAND nơi Bị đơn có trụ sở (hoặc nơi thực hiện hợp đồng nếu có thỏa thuận).",
        "Kiểm tra Thời hiệu khởi kiện: 02 năm theo Điều 319 Luật Thương mại 2005 (kể từ ngày quyền và lợi ích bị xâm phạm) hoặc 03 năm theo BLDS 2015; kiểm tra xem có Biên bản đối chiếu công nợ làm bắt đầu lại thời hiệu (Điều 157 BLDS) hay không."
      ]
    },
    {
      "stepTitle": "Tính toán chính xác Giá trị tranh chấp và Các khoản yêu cầu",
      "actions": [
        "Tách bạch rõ 4 khoản yêu cầu: (1) Nợ gốc; (2) Phạt vi phạm (tối đa 8% giá trị phần nghĩa vụ bị vi phạm); (3) Lãi chậm thanh toán tạm tính đến ngày nộp đơn và yêu cầu tiếp tục tính đến ngày trả xong; (4) Bồi thường thiệt hại thực tế (phải có chứng từ chứng minh).",
        "Lưu ý: Nếu khởi kiện tại Trọng tài (VIAC), có thể yêu cầu Bị đơn hoàn trả cả Phí luật sư hợp lý (Điều 34 Quy tắc VIAC); tại Tòa án thông thường rất khó được chấp nhận phí luật sư (trừ vụ án SHTT)."
      ]
    },
    {
      "stepTitle": "Sắp xếp Hệ thống Chứng cứ theo trình tự thời gian (Chronology)",
      "actions": [
        "Lập Bảng kê tài liệu chứng cứ đánh số thứ tự: Tài liệu tư cách pháp lý (Giấy ĐKDN của 2 bên) -> Hợp đồng & Phụ lục -> Chứng từ thực hiện (PO, Biên bản giao nhận, Nghiệm thu, Hóa đơn GTGT) -> Chứng từ công nợ & Đòi nợ (Đối chiếu công nợ, Công văn 1-2-3, Vi bằng email/Zalo).",
        "Kiểm tra tính hợp lệ của chứng cứ điện tử (email, tin nhắn Zalo): Khuyến nghị lập Vi bằng tại Văn phòng Thừa phát lại nếu chứng cứ quan trọng chỉ nằm trên tin nhắn/email."
      ]
    },
    {
      "stepTitle": "Soạn thảo Đơn khởi kiện chuẩn Điều 189 BLTTDS / Quy tắc VIAC",
      "actions": [
        "Trình bày đầy đủ thông tin Nguyên đơn, Bị đơn, tóm tắt nội dung vụ việc, căn cứ pháp lý, các yêu cầu khởi kiện cụ thể bằng số tiền chính xác và danh mục tài liệu kèm theo.",
        "Nếu nộp VIAC: Ghi rõ đề xuất số lượng Trọng tài viên (01 hoặc 03 Trọng tài viên) và chỉ định Trọng tài viên (hoặc đề nghị Chủ tịch VIAC chỉ định)."
      ]
    },
    {
      "stepTitle": "Đánh giá Biện pháp khẩn cấp tạm thời và Dự trù chi phí tố tụng",
      "actions": [
        "Xem xét nộp đơn yêu cầu Tòa án áp dụng Biện pháp khẩn cấp tạm thời (phong tỏa tài khoản ngân hàng, kê biên tài sản của Bị đơn) nếu có dấu hiệu tẩu tán tài sản.",
        "Hướng dẫn chuẩn bị bản sao y chứng thực hồ sơ, nộp tạm ứng án phí Tòa án (theo Nghị quyết 326/2016/UBTVQH14) hoặc tạm ứng phí trọng tài VIAC."
      ]
    }
  ],
  "rules": [
    "Thời hiệu khởi kiện: 02 năm đối với tranh chấp thương mại (Điều 319 LTM 2005); 03 năm đối với tranh chấp dân sự/hợp đồng theo BLDS 2015 (Điều 429). Áp dụng luật chuyên ngành (LTM) ưu tiên nếu cả hai bên là thương nhân.",
    "Thứ tự ưu tiên khi nộp đơn tại VIAC: Đúng số bộ hồ sơ theo quy định (05 bộ nếu Hội đồng 3 Trọng tài viên, 03 bộ nếu Trọng tài viên duy nhất).",
    "Xác minh tình trạng hoạt động Bị đơn trước khi kiện: Tra cứu trên Cổng thông tin đăng ký doanh nghiệp quốc gia để đảm bảo Bị đơn chưa giải thể, phá sản hoặc chuyển trụ sở sang tỉnh khác."
  ],
  "pitfalls": [
    "Hợp đồng có điều khoản trọng tài VIAC nhưng Nguyên đơn vẫn nộp đơn ra Tòa án nhân dân, bị Tòa án trả lại đơn gây mất thời gian và lỡ thời hiệu.",
    "Gộp chung tiền lãi chậm trả và tiền phạt vi phạm vượt quá mức luật định hoặc không tách bạch bảng tính từng ngày dẫn đến Tòa án/Trọng tài bác phần yêu cầu tính sai.",
    "Nộp bản in tin nhắn Zalo/Email rời rạc không có chứng thực/Vi bằng hoặc không chứng minh được số điện thoại/email đó thuộc về người đại diện hợp pháp của Bị đơn."
  ],
  "checklist": [
    "Đơn khởi kiện chuẩn mẫu Tòa án nhân dân (Điều 189 BLTTDS) hoặc Trung tâm Trọng tài VIAC.",
    "Bảng tính chi tiết giá trị yêu cầu khởi kiện (Nợ gốc, Phạt 8%, Lãi chậm trả tạm tính).",
    "Danh mục hệ thống tài liệu chứng cứ và hướng dẫn lập Vi bằng chứng cứ điện tử (nếu cần).",
    "Checklist thủ tục nộp đơn, kiểm tra thời hiệu và tạm ứng án phí/phí trọng tài."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
