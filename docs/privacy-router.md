# LPHA Privacy Router

## 개요

Privacy Router는 Vault 텍스트를 외부로 보내기 전에 민감정보를 검사합니다.

**핵심 원칙**:
- 외부 API 호출 없음 (v0.1)
- 로컬 패턴 매칭만 수행
- 자동으로 외부에 아무것도 전송하지 않음
- Cloud AI 전송은 사용자의 명시적 승인 후에만 가능

---

## 탐지하는 패턴

| 유형 | 설명 | 위험도 |
|------|------|--------|
| email | 이메일 주소 | 중간 |
| phone_kr | 한국 전화번호 | 중간 |
| phone_international | 국제 전화번호 | 중간 |
| rrn | 주민등록번호 유사 패턴 (6자리-7자리) | 높음 |
| api_key_prefix | API 키 유사 문자열 (sk-, pk-, api- 등) | 높음 |
| hex_token | 16진수 토큰 (32자 이상) | 중간 |
| jwt | JWT 토큰 | 높음 |
| env_secret | 환경변수 비밀정보 (PASSWORD=, SECRET= 등) | 높음 |
| aws_key | AWS Access Key 유사 패턴 | 높음 |
| private_key_header | PEM 개인키 헤더 | 위험 |
| credit_card | 신용카드 번호 유사 패턴 | 높음 |
| ip_address | 내부망 IP 주소 | 낮음 |

---

## 사용 방법

### CLI (터미널에서)
```bash
# 파일 검사
python3 ai/privacy-router.py 소설.md

# stdin으로 텍스트 검사
echo "test@example.com" | python3 ai/privacy-router.py

# JSON 출력
cat 소설.md | python3 ai/privacy-router.py --json

# 민감정보 발견 시에만 출력
cat 소설.md | python3 ai/privacy-router.py --quiet
```

### LPHA Vault Web에서
1. 에디터에서 검사할 텍스트를 선택 (또는 선택 없이 현재 문서 전체)
2. 상단 "Privacy Check" 버튼 클릭
3. 결과 확인 — 민감정보 유형, 건수, 샘플 표시
4. 필요한 경우 텍스트 수정 후 Cloud AI에 수동 전달

### lpha-ai CLI에서
```bash
python3 ai/model-manager.py status
echo "텍스트" | python3 ai/privacy-router.py
```

---

## Cloud AI 전송 워크플로우

```
[Vault 텍스트 선택]
        ↓
[Privacy Check 실행]
        ↓
[민감정보 발견?]
   ↓ YES              ↓ NO
[수정/마스킹]    [계속 진행]
        ↓
[사용자가 텍스트 복사 (Ctrl+C)]
        ↓
[Chrome에서 Cloud AI 탭 열기]
        ↓
[붙여넣기 (Ctrl+V)]
        ↓
[Cloud AI 응답 받기]
```

**중요**: LPHA-SOS는 이 과정을 자동화하지 않습니다.
사용자의 명시적 행동(복사, 붙여넣기)이 필요합니다.

---

## 한계와 주의사항

Privacy Router는 정규식 패턴 매칭 기반입니다:

- **완전하지 않음**: 모든 민감정보를 탐지하지 못합니다.
- **오탐 가능**: 정상 텍스트를 민감정보로 잘못 분류할 수 있습니다.
- **언어 한계**: 한국어 고유명사(실명 등)는 탐지하지 못합니다.
- **맥락 무시**: "비밀번호는 1234입니다"에서 1234가 실제 비밀번호인지 예시인지 구분하지 못합니다.

**이 도구는 경고 도구입니다. 보안 보장 도구가 아닙니다.**

Cloud AI에 보내기 전에 반드시 직접 텍스트를 검토하세요.

---

## v0.1 구현 상태

| 기능 | 상태 |
|------|------|
| 로컬 패턴 매칭 | ✅ 구현됨 |
| CLI 인터페이스 | ✅ 구현됨 |
| lpha-vaultd API 연동 | ✅ 구현됨 |
| LPHA Vault Web 버튼 | ✅ 구현됨 (stub) |
| 외부 AI API 연동 | ❌ 의도적으로 없음 |
| 전송 로그 | ❌ v0.2 계획 |
| 실명 탐지 | ❌ NLP 필요 |
| 사용자 정의 패턴 | ❌ v0.2 계획 |
