#!/usr/bin/env python3
"""
validate-i18n.py — LPHA Vault Web i18n 검증 스크립트

검사 항목:
1. 각 언어 JSON 파일 유효성 (문법 오류)
2. 기준 언어(en) 대비 누락 key
3. _meta.dir 필드 확인 (ar/fa → rtl, 나머지 → ltr)
4. RTL 언어 목록 확인
"""

import json
import sys
import pathlib

I18N_DIR = pathlib.Path(__file__).parent.parent / "apps" / "lpha-vault-web" / "i18n"
REFERENCE_LANG = "en"
RTL_LANGS = {"ar", "fa"}
EXPECTED_LANGS = {"ko", "en", "ru", "tr", "fa", "ar", "es", "zh"}

# 필수 키 목록 (en.json에서 _meta를 제외한 모든 키)
REQUIRED_KEYS = [
    "app_title", "btn_new_file", "btn_save", "btn_privacy_check",
    "btn_local_ai", "btn_cloud_ai", "btn_git_backup", "btn_search",
    "btn_refresh", "btn_create", "btn_cancel", "btn_save_close",
    "btn_discard", "btn_delete", "btn_close", "btn_understand", "btn_confirm",
    "sidebar_vault_explorer", "sidebar_search_placeholder",
    "panel_preview", "panel_backlinks", "panel_tags", "panel_tools",
    "panel_tools_ai_tools", "panel_tools_backup_sync", "panel_tools_server_status",
    "editor_no_file_tab", "editor_placeholder_title",
    "editor_placeholder_desc", "editor_placeholder_server", "editor_textarea_placeholder",
    "preview_empty", "preview_no_content",
    "autosave_waiting", "autosave_saved",
    "backlinks_none", "backlinks_select_file", "backlinks_loading", "backlinks_load_fail",
    "tags_none", "tags_select_file", "wikilinks_none",
    "tree_empty", "tree_search_no_result", "tree_loading", "tree_load_fail",
    "status_connecting", "status_vault_prefix", "status_connect_fail",
    "status_server_ok", "status_server_fail", "status_server_start",
    "sync_label", "word_count",
    "modal_new_file_title", "modal_new_file_placeholder", "modal_new_file_hint",
    "modal_unsaved_title", "modal_unsaved_body",
    "modal_delete_title", "modal_delete_body", "modal_delete_irreversible",
    "toast_file_created", "toast_file_deleted", "toast_file_open_fail",
    "toast_save_fail", "toast_delete_fail", "toast_file_not_found",
    "toast_text_too_large", "toast_select_text", "toast_privacy_fail",
    "modal_privacy_title", "privacy_safe_msg", "privacy_warning_note",
    "privacy_no_auto_send", "privacy_cloud_steps",
    "modal_cloud_ai_title", "cloud_ai_no_auto", "cloud_ai_steps_title",
    "cloud_ai_step1", "cloud_ai_step2", "cloud_ai_step3", "cloud_ai_step4", "cloud_ai_step5",
    "cloud_ai_vault_warning",
    "modal_local_ai_title", "local_ai_manual_start", "local_ai_no_autostart",
    "local_ai_how_title", "local_ai_step1", "local_ai_step2", "local_ai_step3",
    "local_ai_step4", "local_ai_model_note",
    "modal_git_backup_title", "git_backup_note",
    "lang_label", "server_status_checking", "section_ai_section_title",
    "tools_connect_local_ai", "tools_privacy_check", "tools_cloud_ai_guide",
    "tools_git_backup", "tools_syncthing_note",
    "finding_risk_low", "finding_risk_medium", "finding_risk_high", "finding_risk_critical",
]

PASS = 0
FAIL = 0
WARN = 0


def ok(msg): global PASS; PASS += 1; print(f"  [PASS]  {msg}")
def fail(msg): global FAIL; FAIL += 1; print(f"  [FAIL]  {msg}")
def warn(msg): global WARN; WARN += 1; print(f"  [WARN]  {msg}")


def validate_lang(lang_file: pathlib.Path) -> dict | None:
    lang = lang_file.stem
    print(f"\n── {lang} ({lang_file.name}) ──")

    # 1. JSON 문법 확인
    try:
        with open(lang_file, encoding="utf-8") as f:
            data = json.load(f)
        ok("JSON 문법 유효")
    except json.JSONDecodeError as e:
        fail(f"JSON 문법 오류: {e}")
        return None
    except Exception as e:
        fail(f"파일 읽기 오류: {e}")
        return None

    # 2. _meta 필드 확인
    meta = data.get("_meta", {})
    if not meta:
        fail("_meta 필드 없음")
    else:
        ok(f"_meta 존재: lang={meta.get('lang')}, name={meta.get('name')}, dir={meta.get('dir')}")

    # 3. RTL 확인
    expected_dir = "rtl" if lang in RTL_LANGS else "ltr"
    actual_dir = meta.get("dir", "ltr")
    if actual_dir == expected_dir:
        ok(f"dir 올바름: {actual_dir}")
    else:
        fail(f"dir 불일치: 예상={expected_dir}, 실제={actual_dir}")

    # 4. 필수 key 누락 확인
    missing = [k for k in REQUIRED_KEYS if k not in data]
    if missing:
        for k in missing:
            fail(f"필수 key 누락: {k}")
    else:
        ok(f"필수 key {len(REQUIRED_KEYS)}개 모두 존재")

    # 5. 빈 값 확인
    empty = [k for k in REQUIRED_KEYS if k in data and not data[k]]
    if empty:
        for k in empty:
            warn(f"빈 값: {k}")

    return data


def main():
    print("=" * 55)
    print("LPHA Vault Web i18n 검증")
    print(f"  i18n 디렉터리: {I18N_DIR}")
    print("=" * 55)

    if not I18N_DIR.exists():
        print(f"[FAIL] i18n 디렉터리 없음: {I18N_DIR}")
        sys.exit(1)

    lang_files = sorted(I18N_DIR.glob("*.json"))
    if not lang_files:
        print("[FAIL] JSON 파일 없음")
        sys.exit(1)

    # 언어 파일 목록 확인
    print(f"\n── 언어 파일 목록 ({len(lang_files)}개) ──")
    found_langs = {f.stem for f in lang_files}
    for lang in sorted(EXPECTED_LANGS):
        if lang in found_langs:
            ok(f"언어 파일 존재: {lang}.json")
        else:
            fail(f"언어 파일 없음: {lang}.json")

    # 각 언어 검증
    for lang_file in lang_files:
        validate_lang(lang_file)

    # 결과 요약
    print("\n" + "=" * 55)
    print("검증 결과:")
    print(f"  PASS: {PASS}")
    print(f"  FAIL: {FAIL}")
    print(f"  WARN: {WARN}")
    print("=" * 55)

    if FAIL > 0:
        print(f"\n[FAIL] i18n 검증 실패 — {FAIL}개 오류")
        sys.exit(1)
    else:
        print("\n[PASS] i18n 검증 통과")
        sys.exit(0)


if __name__ == "__main__":
    main()
