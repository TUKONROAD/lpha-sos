# 소설 작가 워크플로우

## LPHA-SOS에서 소설 쓰는 방법

LPHA-SOS의 기본 작업 중심은 **소설 작성**입니다.
이 문서는 LPHA-SOS를 활용한 소설 작성 워크플로우를 설명합니다.

---

## Vault 구조

```
~/Vaults/Novel/
├── 00_Inbox/          # 빠른 메모, 아이디어 수집
├── 01_Ideas/          # 아이디어 발전
├── 02_Worldbuilding/  # 세계관 설정
├── 03_Characters/     # 인물 설정
├── 04_Plot/           # 플롯 구조
├── 05_Scenes/         # 장면 초고
├── 06_Drafts/         # 챕터 초고
├── 07_Revision/       # 수정 작업
├── 08_Research/       # 리서치 노트
├── 09_AI_Assist/      # AI 보조 작업 기록
├── 10_Backups/        # 중요 버전 백업
├── 99_Publish/        # 최종 원고
└── Templates/         # 템플릿 파일들
```

---

## 일반적인 작업 흐름

### 1. 아이디어 포착

```
아이디어 → 00_Inbox/ 에 새 파일 → 나중에 정리
```

- LPHA Vault Web에서 `Ctrl+N` → `00_Inbox/새아이디어.md`
- 빠르게 메모 후 저장
- 나중에 01_Ideas/로 이동하거나 삭제

### 2. 세계관 구축

```
02_Worldbuilding/ 폴더에 World.md 템플릿 사용
```

- Templates/World.md를 복사
- 세계관 규칙, 금기, 경제, 정치, 기술/마법 기록
- `[[위키링크]]`로 인물/장면과 연결

### 3. 인물 개발

```
03_Characters/ 폴더에 Character.md 템플릿 사용
```

- 이름, 욕망, 결핍, 비밀, 관계, 말투, 변화 arc
- `[[인물이름]]` 형식으로 다른 파일에서 참조
- 백링크 패널에서 이 인물이 언급된 모든 파일 확인

### 4. 플롯 설계

```
04_Plot/ 폴더에 Timeline.md + 챕터별 구조
```

- Timeline.md: 실제 발생 순서 vs 독자가 보는 순서
- 복선 추적 테이블 관리
- 각 챕터에 Chapter.md 템플릿 사용

### 5. 장면/챕터 초고

```
05_Scenes/ 또는 06_Drafts/ 에 Scene.md / Chapter.md 사용
```

- 장면 목적, 갈등, 전환점 명확히 설정
- LPHA Vault Web 에디터에서 Markdown으로 작성
- 자동저장 활성화 (1.5초 debounce)

### 6. AI 보조 활용

```
로컬 AI (수동 실행) 또는 Cloud AI (수동 붙여넣기)
```

**로컬 AI**:
1. ai-pack 설치 후 모델 등록
2. 수동으로 AI 서버 시작
3. LPHA Vault Web에서 "Local AI" 버튼으로 연결

**Cloud AI**:
1. 피드백 받고 싶은 문장/단락 선택
2. "Privacy Check" 버튼 클릭
3. 민감정보 없는지 확인
4. 텍스트 복사 → Chrome에서 Cloud AI에 붙여넣기
5. AI 피드백을 Vault에 수동으로 기록

### 7. 수정

```
07_Revision/ 에 Revision.md 템플릿 사용
```

- 1차: 구조/내용 (플롯, 인물, 세계관)
- 2차: 문장/대사/묘사
- 3차: 교열

### 8. 버전 관리

```
Git으로 Vault 버전 관리
```

```bash
cd ~/Vaults/Novel
git add -A
git commit -m "챕터 3 초고 완성"
```

---

## 권장 도구 설정

### LPHA Vault Web 설정
- 자동저장: 활성화 (기본)
- 우측 패널: 미리보기 또는 백링크 선택

### 집필 모드 팁
- 우측 패널은 미리보기로 설정
- 파일 트리는 최소화 (넓은 편집 공간)
- 초고 작성 중에는 수정 충동 억제 (미리보기 패널 숨기기)

### 일일 루틴
1. `00_Inbox/YYYY-MM-DD.md` 일일 노트 생성
2. 오늘 작업할 챕터/장면 파일 열기
3. 집필
4. `git commit -m "일일 작업"`
5. 내일 이어할 메모 기록

---

## 소설 AI 프롬프트 팁

`Templates/AI-Prompt.md`를 참고하세요.

Privacy Check 없이 AI에 보내지 마세요:
- 실명, 연락처, 실제 장소 이름이 포함된 내용
- API 키나 비밀번호가 메모에 포함된 경우

소설 내용 자체(가상의 인물, 장소)는 일반적으로 보낼 수 있습니다.
단, 실제 개인을 바탕으로 한 내용은 주의하세요.
