<#
.SYNOPSIS
PowerShell runner for standalone skill repository ctr-viac-arbitration-litigation-prep.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ctr-viac-arbitration-litigation-prep'
)

$ErrorActionPreference = 'Stop'
$SkillId = '125'
$SkillSlug = 'ctr-viac-arbitration-litigation-prep'
$RepoUrl = 'https://github.com/vbc-official/ctr-viac-arbitration-litigation-prep.git'

$RequiredInputs = @(
    @{ Field = 'Thông tin Nguyên đơn & Bị đơn'; Detail = 'Tên pháp nhân, MST, địa chỉ trụ sở mới nhất (tra cứu Cổng thông tin quốc gia về ĐKDN), Người đại diện theo pháp luật.' },
    @{ Field = 'Điều khoản giải quyết tranh chấp'; Detail = 'Nguyên văn điều khoản Trọng tài hoặc Tòa án trong hợp đồng gốc.' },
    @{ Field = 'Tóm tắt diễn biến & Vi phạm'; Detail = 'Ngày ký HĐ, quá trình thực hiện, ngày phát sinh vi phạm, các lần nhắc nợ.' },
    @{ Field = 'Chi tiết Yêu cầu khởi kiện'; Detail = 'Nợ gốc, tiền phạt vi phạm (<= 8%), tiền lãi chậm trả, bồi thường thiệt hại, phí trọng tài/luật sư (nếu có).' },
    @{ Field = 'Tài liệu chứng cứ hiện có'; Detail = 'Hợp đồng, Phụ lục, Hóa đơn, Biên bản giao nhận/nghiệm thu, Đối chiếu công nợ, Email/Công văn đòi nợ.' }
)
$Checklist = @(
    'Đơn khởi kiện chuẩn mẫu Tòa án nhân dân (Điều 189 BLTTDS) hoặc Trung tâm Trọng tài VIAC.',
    'Bảng tính chi tiết giá trị yêu cầu khởi kiện (Nợ gốc, Phạt 8%, Lãi chậm trả tạm tính).',
    'Danh mục hệ thống tài liệu chứng cứ và hướng dẫn lập Vi bằng chứng cứ điện tử (nếu cần).',
    'Checklist thủ tục nộp đơn, kiểm tra thời hiệu và tạm ứng án phí/phí trọng tài.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm tra Thẩm quyền (VIAC vs Tòa án) và Thời hiệu khởi kiện'; Actions = @('Kiểm tra Điều khoản giải quyết tranh chấp: Nếu có thỏa thuận Trọng tài hợp lệ (ví dụ: chỉ đích danh VIAC), Tòa án sẽ từ chối thụ lý; nếu thỏa thuận trọng tài không rõ ràng hoặc không có thỏa thuận trọng tài thì nộp tại TAND nơi Bị đơn có trụ sở (hoặc nơi thực hiện hợp đồng nếu có thỏa thuận).', 'Kiểm tra Thời hiệu khởi kiện: 02 năm theo Điều 319 Luật Thương mại 2005 (kể từ ngày quyền và lợi ích bị xâm phạm) hoặc 03 năm theo BLDS 2015; kiểm tra xem có Biên bản đối chiếu công nợ làm bắt đầu lại thời hiệu (Điều 157 BLDS) hay không.') },
    @{ Step = 'Tính toán chính xác Giá trị tranh chấp và Các khoản yêu cầu'; Actions = @('Tách bạch rõ 4 khoản yêu cầu: (1) Nợ gốc; (2) Phạt vi phạm (tối đa 8% giá trị phần nghĩa vụ bị vi phạm); (3) Lãi chậm thanh toán tạm tính đến ngày nộp đơn và yêu cầu tiếp tục tính đến ngày trả xong; (4) Bồi thường thiệt hại thực tế (phải có chứng từ chứng minh).', 'Lưu ý: Nếu khởi kiện tại Trọng tài (VIAC), có thể yêu cầu Bị đơn hoàn trả cả Phí luật sư hợp lý (Điều 34 Quy tắc VIAC); tại Tòa án thông thường rất khó được chấp nhận phí luật sư (trừ vụ án SHTT).') },
    @{ Step = 'Sắp xếp Hệ thống Chứng cứ theo trình tự thời gian (Chronology)'; Actions = @('Lập Bảng kê tài liệu chứng cứ đánh số thứ tự: Tài liệu tư cách pháp lý (Giấy ĐKDN của 2 bên) -> Hợp đồng & Phụ lục -> Chứng từ thực hiện (PO, Biên bản giao nhận, Nghiệm thu, Hóa đơn GTGT) -> Chứng từ công nợ & Đòi nợ (Đối chiếu công nợ, Công văn 1-2-3, Vi bằng email/Zalo).', 'Kiểm tra tính hợp lệ của chứng cứ điện tử (email, tin nhắn Zalo): Khuyến nghị lập Vi bằng tại Văn phòng Thừa phát lại nếu chứng cứ quan trọng chỉ nằm trên tin nhắn/email.') },
    @{ Step = 'Soạn thảo Đơn khởi kiện chuẩn Điều 189 BLTTDS / Quy tắc VIAC'; Actions = @('Trình bày đầy đủ thông tin Nguyên đơn, Bị đơn, tóm tắt nội dung vụ việc, căn cứ pháp lý, các yêu cầu khởi kiện cụ thể bằng số tiền chính xác và danh mục tài liệu kèm theo.', 'Nếu nộp VIAC: Ghi rõ đề xuất số lượng Trọng tài viên (01 hoặc 03 Trọng tài viên) và chỉ định Trọng tài viên (hoặc đề nghị Chủ tịch VIAC chỉ định).') },
    @{ Step = 'Đánh giá Biện pháp khẩn cấp tạm thời và Dự trù chi phí tố tụng'; Actions = @('Xem xét nộp đơn yêu cầu Tòa án áp dụng Biện pháp khẩn cấp tạm thời (phong tỏa tài khoản ngân hàng, kê biên tài sản của Bị đơn) nếu có dấu hiệu tẩu tán tài sản.', 'Hướng dẫn chuẩn bị bản sao y chứng thực hồ sơ, nộp tạm ứng án phí Tòa án (theo Nghị quyết 326/2016/UBTVQH14) hoặc tạm ứng phí trọng tài VIAC.') }
)
$Rules = @(
    'Thời hiệu khởi kiện: 02 năm đối với tranh chấp thương mại (Điều 319 LTM 2005); 03 năm đối với tranh chấp dân sự/hợp đồng theo BLDS 2015 (Điều 429). Áp dụng luật chuyên ngành (LTM) ưu tiên nếu cả hai bên là thương nhân.',
    'Thứ tự ưu tiên khi nộp đơn tại VIAC: Đúng số bộ hồ sơ theo quy định (05 bộ nếu Hội đồng 3 Trọng tài viên, 03 bộ nếu Trọng tài viên duy nhất).',
    'Xác minh tình trạng hoạt động Bị đơn trước khi kiện: Tra cứu trên Cổng thông tin đăng ký doanh nghiệp quốc gia để đảm bảo Bị đơn chưa giải thể, phá sản hoặc chuyển trụ sở sang tỉnh khác.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Chuẩn bị hồ sơ khởi kiện Trọng tài thương mại VIAC hoặc Tòa án nhân dân'
            Category = 'Hợp đồng B2B & Hành chính Nghị định 30/2020'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
