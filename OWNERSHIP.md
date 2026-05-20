# Scriptor OS / LPHA-SOS 소유권 및 저작자 정보

## 프로젝트 기본 정보

- **Product name (브랜드/제품명)**: Scriptor OS
- **Current release name**: Scriptor OS Lite v0.1
- **Internal technical name (내부 기술 구조명)**: LPHA-SOS — Local Personal Hybrid AI Secure OS
- **GitHub repository name**: lpha-sos
- **Initial creator / author**: HWAKSUNG OH
- **Creation year**: 2026
- **Primary purpose**: 소설 작성, 개인 지식관리, AI 보조 (novel writing, personal knowledge management, AI assistance)
- **Repository purpose**: GitHub 공개 MVP scaffold — 보안/AI/창작 중심 OS 레이어의 설계 및 구조 검증

## 브랜드 구조 설명

| 이름 | 역할 |
|------|------|
| **Scriptor OS** | 공식 브랜드/제품명. 사용자와 시장을 향한 이름. |
| **Scriptor OS Lite** | 현재 릴리스 라인 (Lite = MVP/경량 버전) |
| **LPHA-SOS** | 내부 기술 구조명 (Local Personal Hybrid AI Secure OS). 설계 원칙과 컴포넌트 이름에 사용. |
| **lpha-sos** | GitHub 저장소명. 기술명 기반. |

**Scriptor OS**는 소설 작가, 창작자, 지식노동자를 위한 제품 브랜드입니다.
**LPHA-SOS**는 그 제품을 구동하는 OS 레이어의 기술 구조 명칭입니다.
두 이름은 서로 다른 계층을 가리키며, 동일 프로젝트의 두 얼굴입니다.

---

## 저작물 범위

이 저장소에는 달리 명시되지 않는 한 다음 항목이 포함됩니다:

- 원본 소스 코드 (lpha-vaultd, privacy-router, model-manager, tools/lpha, LPHA Vault Web 등)
- 원본 문서 (README, docs/, legal/ 등)
- 원본 소설 Vault 템플릿 및 PKM 템플릿
- 원본 설정 파일, 스크립트, 보안 정책 초안
- 원본 아키텍처 설계 및 위협 모델 문서

---

## 제3자 소프트웨어

**Third-party software keeps its own license.**

다음은 이 저장소에 포함되지 않으며, 각각의 라이선스를 따릅니다:

| 소프트웨어 | 저작권자 | 라이선스 |
|-----------|---------|---------|
| Google Chrome | Google LLC | Google Chrome EULA |
| Chromium | The Chromium Authors 외 | BSD 3-Clause 외 |
| Obsidian | Dynalist Inc. | Obsidian EULA |
| Brave Browser | Brave Software, Inc. | MPL-2.0 외 |
| Godot Engine | Juan Linietsky, Ariel Manzur 외 | MIT |
| llama.cpp | Georgi Gerganov 외 | MIT |
| AI 모델 파일 | 모델별 상이 | 각 모델 라이선스 |
| Tailscale | Tailscale Inc. | BSD 3-Clause 외 |
| Syncthing | The Syncthing Authors | MPL-2.0 |

---

## 향후 소유권 옵션

저작권은 창작 시점에 발생할 수 있으나, 분쟁 시 입증 자료의 존재와 품질이 중요합니다.
아이디어 자체보다 실제 코드, 문서, UI, 커밋 기록, 릴리스 기록이 더 강한 증거가 됩니다.

현재는 개인 명의(HWAKSUNG OH)로 관리되며, 향후 다음 옵션을 고려할 수 있습니다:

### 옵션 1: 개인 소유 유지
- 저작자(HWAKSUNG OH)가 개인 명의로 모든 권리를 보유합니다.
- Apache-2.0 라이선스로 공개 배포합니다.

### 옵션 2: 회사 명의 프로젝트
- 회사(예: TUKONROAD Co.,Ltd. 또는 TUKONROAD A.Ş.)가 프로젝트 권리를 보유합니다.
- 이 경우 **서면 권리 양도 계약(written assignment)**이 필요합니다.
- 개인 저작자로서의 기여 기록(attribution)은 유지될 수 있습니다.

### 옵션 3: 이중 구조 (권장 검토)
- 저작자 표시(attribution)는 HWAKSUNG OH로 유지합니다.
- 경제적 권리(economic rights)를 회사에 양도하거나 사용권을 설정합니다.
- 이 구조는 법적 전문가와 함께 설계해야 합니다.

---

## 회사 명의 이전 시 필요 사항

회사(TUKONROAD 등)로 소유권을 이전하려면 **이전 전에** 다음이 필요합니다:

- [ ] 서면 IP 양도 계약 (IP Assignment Agreement)
- [ ] 저작자 표시 조건 명확화
- [ ] 기여자별 권리 귀속 확인
- [ ] 고용계약 또는 개발 위탁계약에서 IP 귀속 조항 확인
- [ ] 공동 저작자가 있는 경우 공동저작권 처리
- [ ] 법적 전문가 검토

**주의**: 이 문서는 법적 조언이 아닙니다. 실제 이전 전에 법률 전문가에게 문의하세요.

---

## 증거 체계

이 프로젝트는 다음 증거 체계를 갖추는 것을 목표로 합니다:

1. GitHub 공개 저장소 + commit history
2. Signed commits + signed tags
3. GitHub Releases + release artifacts
4. SHA-256 manifest
5. Optional timestamp proof (OpenTimestamps 등)
6. 한국저작권위원회 등록 (준비 중)
7. 도메인 + 공식 웹사이트
8. 저작권 증빙용 문서 export 구조

자세한 내용: [legal/release-evidence-checklist.md](legal/release-evidence-checklist.md)

---

## 연락처

저작자: HWAKSUNG OH  
문의: GitHub Issues 또는 SECURITY.md 참고
