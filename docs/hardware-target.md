# LPHA-SOS 대상 하드웨어

## 기준 하드웨어 (Target Spec)

| 항목 | 최소 기준 | 권장 |
|------|-----------|------|
| CPU | Intel Core i7-4700HQ 급 (4코어/8스레드, 2013년) | i5 7세대 이상 |
| RAM | 8GiB | 16GiB |
| GPU | Intel HD Graphics 4600 (내장) | 내장 그래픽 충분 |
| 저장장치 | 256GB SSD | 512GB SSD |
| 대표 기기 | Samsung 노트북 동급 | |

## 성능 목표

이 사양에서 다음이 가능해야 합니다:

### 핵심 작업
- **소설 작성**: LPHA Vault Web에서 Markdown 편집, 즉각적인 반응
- **개인 지식관리**: 수백~수천 개 노트 탐색, 빠른 검색
- **Cloud AI 보조**: Chrome에서 Cloud AI 서비스 사용 (Chrome 자체가 무거우나 허용 범위)

### 로컬 AI (선택)
- 경량 GGUF 모델 (7B 파라미터, Q4 양자화): RAM 8GiB에서 가능
- 추론 속도: 낮은 사양에서 느릴 수 있음 (수 초~십수 초/응답)
- 대형 모델은 RAM 부족으로 불가능할 수 있음

### 가벼운 개발 (dev-pack)
- Python 스크립트, Rust 빌드 (소규모 프로젝트)
- Node.js 앱 개발
- VS Code 또는 경량 에디터 사용 가능

### 경량 게임 개발 (game-pack)
- Godot 4.x 2D 개발
- 비주얼 노벨 개발
- 경량 3D (인텔 내장 그래픽으로 렌더링 제한 있음)

---

## 설계 제약

### 제외 이유
다음 기능은 이 하드웨어 사양을 고려하여 기본에서 제외합니다:

- **GNOME/KDE**: 무거운 데스크톱 환경, RAM 과다 사용
- **VS Code 기본 설치**: Electron 기반으로 무거움
- **Docker**: 비개발자에게 불필요, 리소스 사용
- **Unity/Unreal**: 고사양 GPU 필요
- **상시 AI 데몬**: 배경 AI 서버가 항상 RAM을 점유하면 8GB 부족

### 경량화 원칙
- lpha-vaultd: Python 표준 라이브러리만 사용 (최소 메모리)
- LPHA Vault Web: 순수 HTML/CSS/JS (외부 프레임워크 없음)
- Privacy Router: 정규식 기반 (가볍고 빠름)
- 로컬 AI: 수동 실행, 사용 후 종료

---

## 예상 리소스 사용량

| 구성요소 | RAM 사용 (예상) |
|---------|----------------|
| lpha-vaultd | ~20-50MB |
| LPHA Vault Web (브라우저 탭) | ~100-200MB (Chrome에 포함) |
| Chrome Secure Capsule | ~300-600MB |
| 로컬 AI (7B Q4) | ~4-5GB |
| 경량 데스크톱 (목표) | ~200-400MB |
| **합계 (AI 없음)** | **~700MB-1GB** |
| **합계 (AI 포함)** | **~5-6GB** |

8GB RAM에서 Cloud AI만 사용하면 충분한 여유가 있습니다.
로컬 AI를 동시에 사용하면 타이트합니다 (7B Q4 기준).

---

## 테스트 기기

현재 테스트 기기:
- Ubuntu 22.04 LTS (x86_64)
- Python 3.10+

목표 추가 테스트:
- Samsung 노트북 (Intel i7-4700HQ, 8GB RAM)
- Debian 12
- 다른 Linux 배포판
