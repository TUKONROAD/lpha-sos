# LPHA-SOS 빌드 디렉터리

## v0.1 상태

이 디렉터리의 빌드 스크립트들은 v0.1에서 **scaffold 수준**입니다.
실제 rootfs 빌드와 ISO 생성은 구현되지 않았습니다.

## 파일 목록

| 파일 | 상태 | 설명 |
|------|------|------|
| `build-rootfs.sh` | scaffold | rootfs 빌드 계획 출력 |
| `build-iso.sh` | scaffold | ISO 빌드 계획 출력 (dry-run) |
| `verify-build.sh` | 구현됨 | 저장소 구조 검증 |
| `packages/base.packages` | 목록 | 기본 패키지 후보 |
| `packages/writer.packages` | 목록 | 소설 작가 패키지 |

## 패키지 목록

`packages/` 아래의 `.packages` 파일들은 설치 후보 목록입니다.
실제 설치를 자동으로 수행하지 않습니다.

## 검증

```bash
# 저장소 구조 검증
bash verify-build.sh
```
