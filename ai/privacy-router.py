#!/usr/bin/env python3
"""
LPHA Privacy Router — 외부 전송 전 민감정보 검사 모듈

v0.1: 외부 API 호출 없음. 로컬 패턴 매칭만 수행.
이 모듈은 자동으로 외부에 아무것도 전송하지 않습니다.
사용자의 명시적 승인 없이 Cloud AI로 데이터를 전송하지 않습니다.
"""

import argparse
import json
import re
import sys
from dataclasses import dataclass, field, asdict
from typing import List, Optional


ROUTER_VERSION = "0.1.0"


@dataclass
class Finding:
    type: str
    description: str
    count: int
    samples: List[str] = field(default_factory=list)
    risk_level: str = "medium"


@dataclass
class PrivacyCheckResult:
    safe: bool
    findings: List[Finding]
    total_findings: int
    message: str
    recommendation: str
    external_send_approved: bool = False
    warning: str = (
        "이 검사는 완전하지 않습니다. "
        "정규식 패턴 매칭이며 모든 민감정보를 탐지하지는 못합니다. "
        "외부 전송 전에 반드시 직접 내용을 확인하세요."
    )


PATTERNS = [
    {
        "type": "email",
        "description": "이메일 주소",
        "pattern": r"\b[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b",
        "risk_level": "medium",
    },
    {
        "type": "phone_kr",
        "description": "한국 전화번호",
        "pattern": r"\b0\d{1,2}[-\s]?\d{3,4}[-\s]?\d{4}\b",
        "risk_level": "medium",
    },
    {
        "type": "phone_international",
        "description": "국제 전화번호",
        "pattern": r"\+\d{1,3}[-\s]?\d{2,4}[-\s]?\d{3,4}[-\s]?\d{4}\b",
        "risk_level": "medium",
    },
    {
        "type": "rrn",
        "description": "주민등록번호 유사 패턴 (6자리-7자리)",
        "pattern": r"\b\d{6}[-\s]?\d{7}\b",
        "risk_level": "high",
    },
    {
        "type": "api_key_prefix",
        "description": "API 키 유사 문자열 (sk-, pk-, api- 등)",
        "pattern": r"\b(?:sk|pk|api|token|bearer)[-_][A-Za-z0-9\-_]{20,}\b",
        "risk_level": "high",
    },
    {
        "type": "hex_token",
        "description": "16진수 토큰 (32자 이상)",
        "pattern": r"\b[0-9a-fA-F]{32,}\b",
        "risk_level": "medium",
    },
    {
        "type": "jwt",
        "description": "JWT 토큰",
        "pattern": r"\beyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\b",
        "risk_level": "high",
    },
    {
        "type": "env_secret",
        "description": "환경변수 비밀정보 패턴",
        "pattern": r"(?:PASSWORD|SECRET|API_KEY|TOKEN|PRIVATE_KEY|ACCESS_KEY)\s*[=:]\s*\S+",
        "risk_level": "high",
    },
    {
        "type": "aws_key",
        "description": "AWS Access Key 유사 패턴",
        "pattern": r"\bAKIA[0-9A-Z]{16}\b",
        "risk_level": "high",
    },
    {
        "type": "private_key_header",
        "description": "PEM 개인키 헤더",
        "pattern": r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----",
        "risk_level": "critical",
    },
    {
        "type": "credit_card",
        "description": "신용카드 번호 유사 패턴",
        "pattern": r"\b(?:4[0-9]{12}(?:[0-9]{3})?|5[1-5][0-9]{14}|3[47][0-9]{13})\b",
        "risk_level": "high",
    },
    {
        "type": "ip_address",
        "description": "IP 주소 (내부망 포함)",
        "pattern": r"\b(?:192\.168|10\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}\b",
        "risk_level": "low",
    },
]


def redact_sample(sample: str, max_len: int = 20) -> str:
    """샘플 문자열을 부분 마스킹합니다."""
    if len(sample) <= 6:
        return "***"
    visible = min(3, len(sample) // 4)
    return sample[:visible] + "***" + sample[-visible:] if visible > 0 else "***"


def check_text(text: str) -> PrivacyCheckResult:
    """텍스트에서 민감정보 패턴을 검사합니다. 외부 API 호출 없음."""
    findings = []

    for pat_def in PATTERNS:
        try:
            matches = re.findall(pat_def["pattern"], text, re.IGNORECASE | re.MULTILINE)
        except re.error:
            continue

        if matches:
            samples = []
            for m in matches[:3]:
                s = m if isinstance(m, str) else (m[0] if m else "")
                samples.append(redact_sample(s))

            findings.append(Finding(
                type=pat_def["type"],
                description=pat_def["description"],
                count=len(matches),
                samples=samples,
                risk_level=pat_def["risk_level"],
            ))

    safe = len(findings) == 0
    high_risk = [f for f in findings if f.risk_level in ("high", "critical")]

    if safe:
        message = "민감정보 패턴이 감지되지 않았습니다."
        recommendation = "외부 전송 전에도 직접 내용을 확인하는 것을 권장합니다."
    elif high_risk:
        message = f"고위험 민감정보 패턴이 {len(high_risk)}종류 감지되었습니다."
        recommendation = "고위험 항목을 반드시 제거하거나 마스킹한 후에만 외부로 전송하세요."
    else:
        message = f"{len(findings)}종류의 민감정보 패턴이 감지되었습니다."
        recommendation = "각 항목을 검토하고 필요한 경우 제거 또는 마스킹 후 전송하세요."

    return PrivacyCheckResult(
        safe=safe,
        findings=findings,
        total_findings=len(findings),
        message=message,
        recommendation=recommendation,
    )


def check_file(file_path: str) -> PrivacyCheckResult:
    """파일 내용을 읽어 민감정보 검사를 수행합니다."""
    try:
        with open(file_path, "r", encoding="utf-8", errors="replace") as f:
            text = f.read()
    except FileNotFoundError:
        raise ValueError(f"파일을 찾을 수 없습니다: {file_path}")
    except PermissionError:
        raise ValueError(f"파일 읽기 권한이 없습니다: {file_path}")
    return check_text(text)


def format_result_text(result: PrivacyCheckResult) -> str:
    """검사 결과를 사람이 읽기 쉬운 텍스트로 포맷합니다."""
    lines = []
    lines.append("=" * 60)
    lines.append("LPHA Privacy Router — 민감정보 검사 결과")
    lines.append("=" * 60)
    lines.append(f"상태: {'안전' if result.safe else '경고'}")
    lines.append(f"메시지: {result.message}")
    lines.append("")

    if result.findings:
        lines.append("발견된 패턴:")
        for f in result.findings:
            risk_label = {"low": "[낮음]", "medium": "[중간]", "high": "[높음]", "critical": "[위험]"}.get(
                f.risk_level, "[?]"
            )
            lines.append(f"  {risk_label} {f.description} ({f.count}건)")
            if f.samples:
                lines.append(f"    예시: {', '.join(f.samples)}")
    else:
        lines.append("감지된 패턴 없음.")

    lines.append("")
    lines.append(f"권고: {result.recommendation}")
    lines.append("")
    lines.append(f"주의: {result.warning}")
    lines.append("")
    lines.append("중요: 이 도구는 자동으로 외부에 아무것도 전송하지 않습니다.")
    lines.append("      Cloud AI 전송은 사용자의 명시적 승인 후에만 가능합니다.")
    lines.append("=" * 60)
    return "\n".join(lines)


def result_to_dict(result: PrivacyCheckResult) -> dict:
    return {
        "safe": result.safe,
        "total_findings": result.total_findings,
        "message": result.message,
        "recommendation": result.recommendation,
        "warning": result.warning,
        "external_send_approved": result.external_send_approved,
        "findings": [
            {
                "type": f.type,
                "description": f.description,
                "count": f.count,
                "samples": f.samples,
                "risk_level": f.risk_level,
            }
            for f in result.findings
        ],
    }


def main():
    parser = argparse.ArgumentParser(
        description=f"LPHA Privacy Router v{ROUTER_VERSION} — 민감정보 검사 (외부 API 없음)"
    )
    parser.add_argument("file", nargs="?", help="검사할 파일 (없으면 stdin)")
    parser.add_argument("--json", action="store_true", help="JSON 출력")
    parser.add_argument("--quiet", action="store_true", help="발견 시에만 출력")
    args = parser.parse_args()

    try:
        if args.file:
            result = check_file(args.file)
        else:
            text = sys.stdin.read()
            result = check_text(text)
    except ValueError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        sys.exit(2)

    if args.json:
        print(json.dumps(result_to_dict(result), ensure_ascii=False, indent=2))
    else:
        if not args.quiet or not result.safe:
            print(format_result_text(result))

    sys.exit(0 if result.safe else 1)


if __name__ == "__main__":
    main()
