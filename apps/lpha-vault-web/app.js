'use strict';
/**
 * LPHA Vault Web — app.js
 * 외부 프레임워크 없음. 순수 JavaScript.
 * lpha-vaultd(http://127.0.0.1:47831)와 통신합니다.
 */

const API_BASE = 'http://127.0.0.1:47831';
const AUTOSAVE_DELAY_MS = 1500;
const RTL_LANGS = new Set(['ar', 'fa']);
const SUPPORTED_LANGS = ['ko', 'en', 'ru', 'tr', 'fa', 'ar', 'es', 'zh'];
const LANG_STORAGE_KEY = 'lpha-vault-lang';

// ── i18n ──────────────────────────────────────────────────

const i18n = {
  _data: {},
  _lang: 'en',

  async load(lang) {
    // 지원 언어 검증
    if (!SUPPORTED_LANGS.includes(lang)) lang = 'en';
    try {
      const res = await fetch(`i18n/${lang}.json`);
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      this._data = await res.json();
      this._lang = lang;
    } catch (e) {
      // fallback: en
      if (lang !== 'en') {
        try {
          const res = await fetch('i18n/en.json');
          this._data = await res.json();
          this._lang = 'en';
        } catch (_) { this._data = {}; }
      }
    }
  },

  t(key, vars = {}) {
    let str = this._data[key] || key;
    for (const [k, v] of Object.entries(vars)) {
      str = str.replace(`{${k}}`, v);
    }
    return str;
  },

  get dir() {
    return RTL_LANGS.has(this._lang) ? 'rtl' : 'ltr';
  },

  get lang() { return this._lang; },
};

function detectBrowserLang() {
  const nav = (navigator.language || navigator.userLanguage || 'en').toLowerCase();
  // 정확 매칭 우선 (예: 'ko', 'zh')
  if (SUPPORTED_LANGS.includes(nav)) return nav;
  // 접두사 매칭 (예: 'zh-tw' → 'zh', 'ko-kr' → 'ko')
  const prefix = nav.split('-')[0];
  if (SUPPORTED_LANGS.includes(prefix)) return prefix;
  return 'en';
}

async function initI18n() {
  const saved = localStorage.getItem(LANG_STORAGE_KEY);
  const lang = saved || detectBrowserLang();
  await i18n.load(lang);
  applyI18n();
  applyDir();
}

function applyDir() {
  document.documentElement.setAttribute('dir', i18n.dir);
  document.documentElement.setAttribute('lang', i18n.lang);
  // RTL: 레이아웃 클래스 토글
  if (i18n.dir === 'rtl') {
    document.body.classList.add('rtl');
  } else {
    document.body.classList.remove('rtl');
  }
}

function applyI18n() {
  const t = (k, v) => i18n.t(k, v);

  // 툴바
  const toolbar_title = el('toolbar-title');
  if (toolbar_title) toolbar_title.textContent = t('app_title');

  const btn_new = el('btn-new-file');
  if (btn_new) btn_new.textContent = t('btn_new_file');

  const btn_save = el('btn-save');
  if (btn_save) btn_save.textContent = t('btn_save');

  const btn_pc = el('btn-privacy-check');
  if (btn_pc) btn_pc.textContent = t('btn_privacy_check');

  const btn_lai = el('btn-local-ai');
  if (btn_lai) btn_lai.textContent = t('btn_local_ai');

  const btn_cai = el('btn-cloud-ai');
  if (btn_cai) btn_cai.textContent = t('btn_cloud_ai');

  const btn_git = el('btn-git-backup');
  if (btn_git) btn_git.textContent = t('btn_git_backup');

  const btn_st = el('btn-search-toggle');
  if (btn_st) btn_st.textContent = t('btn_search');

  // 사이드바
  const sidebar_hdr = el('sidebar-header-text');
  if (sidebar_hdr) sidebar_hdr.textContent = t('sidebar_vault_explorer');

  const search_inp = el('tree-search-input');
  if (search_inp) search_inp.placeholder = t('sidebar_search_placeholder');

  // 탭
  const no_tab = el('no-file-tab');
  if (no_tab) no_tab.textContent = t('editor_no_file_tab');

  // 패널 탭
  document.querySelectorAll('.panel-tab').forEach(tab => {
    const panel = tab.dataset.panel;
    const keyMap = {
      preview: 'panel_preview',
      backlinks: 'panel_backlinks',
      tags: 'panel_tags',
      tools: 'panel_tools',
    };
    if (keyMap[panel]) tab.textContent = t(keyMap[panel]);
  });

  // placeholder
  const ph_title = el('placeholder-title');
  if (ph_title) ph_title.textContent = t('editor_placeholder_title');

  const ph_desc = el('placeholder-desc');
  if (ph_desc) ph_desc.textContent = t('editor_placeholder_desc');

  const ph_srv = el('placeholder-server');
  if (ph_srv) ph_srv.textContent = t('editor_placeholder_server');

  const ta = el('editor-textarea');
  if (ta) ta.placeholder = t('editor_textarea_placeholder');

  // 패널 초기 텍스트
  const prev_empty = el('preview-empty-text');
  if (prev_empty) prev_empty.textContent = t('preview_empty');

  const bl_sel = el('backlinks-select-text');
  if (bl_sel) bl_sel.textContent = t('backlinks_select_file');

  const tg_sel = el('tags-select-text');
  if (tg_sel) tg_sel.textContent = t('tags_select_file');

  // 상태바
  const sync_lb = el('sync-label');
  if (sync_lb) sync_lb.textContent = t('sync_label');

  // tools 패널
  const tc_lai = el('tools-local-ai');
  if (tc_lai) tc_lai.textContent = t('tools_connect_local_ai');

  const tc_pc = el('tools-privacy-check');
  if (tc_pc) tc_pc.textContent = t('tools_privacy_check');

  const tc_cai = el('tools-cloud-ai-guide');
  if (tc_cai) tc_cai.textContent = t('tools_cloud_ai_guide');

  const tc_git = el('tools-git-backup');
  if (tc_git) tc_git.textContent = t('tools_git_backup');

  // 언어 선택기 label
  const lang_lb = el('lang-selector-label');
  if (lang_lb) lang_lb.textContent = t('lang_label');
}

async function switchLang(lang) {
  localStorage.setItem(LANG_STORAGE_KEY, lang);
  await i18n.load(lang);
  applyI18n();
  applyDir();
  // 현재 상태에 따라 동적 텍스트도 갱신
  if (!state.currentFile) {
    const no_tab = el('no-file-tab');
    if (no_tab) no_tab.textContent = i18n.t('editor_no_file_tab');
  }
  updateWordCount(el('editor-textarea') ? el('editor-textarea').value : '');
}

// ── 상태 ──────────────────────────────────────────────────

const state = {
  currentFile: null,
  files: [],
  isDirty: false,
  autosaveTimer: null,
  panelMode: 'preview',
  searchMode: false,
};

// ── 유틸 ──────────────────────────────────────────────────

function el(id) { return document.getElementById(id); }

function showToast(msg, type = 'info', duration = 3000) {
  const container = el('toast-container');
  const toast = document.createElement('div');
  toast.className = `toast toast-${type}`;
  toast.textContent = msg;
  container.appendChild(toast);
  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transition = 'opacity 0.3s';
    setTimeout(() => toast.remove(), 350);
  }, duration);
}

function showModal(title, bodyHTML, buttons = []) {
  el('modal-title').textContent = title;
  el('modal-body').innerHTML = bodyHTML;
  const footer = el('modal-footer');
  footer.innerHTML = '';
  buttons.forEach(({ label, cls, onClick }) => {
    const btn = document.createElement('button');
    btn.className = 'btn ' + (cls || '');
    btn.textContent = label;
    btn.onclick = () => {
      closeModal();
      if (onClick) onClick();
    };
    footer.appendChild(btn);
  });
  el('modal-overlay').classList.remove('hidden');
}

function closeModal() {
  el('modal-overlay').classList.add('hidden');
}

el('modal-overlay').addEventListener('click', (e) => {
  if (e.target === el('modal-overlay')) closeModal();
});

// ── API ───────────────────────────────────────────────────

async function apiGet(path) {
  const r = await fetch(API_BASE + path);
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return r.json();
}

async function apiPost(path, data) {
  const r = await fetch(API_BASE + path, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  if (!r.ok) {
    const err = await r.json().catch(() => ({}));
    throw new Error(err.error || `HTTP ${r.status}`);
  }
  return r.json();
}

async function apiDelete(path) {
  const r = await fetch(API_BASE + path, { method: 'DELETE' });
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return r.json();
}

// ── 서버 상태 확인 ────────────────────────────────────────

async function checkServerStatus() {
  try {
    const status = await apiGet('/api/status');
    el('vault-dot').className = 'status-dot ok';
    el('vault-label').textContent = i18n.t('status_vault_prefix') + status.vault;
    el('server-status-display').innerHTML =
      `<div>${i18n.t('status_server_ok')}: <span style="color:var(--accent-green)">${i18n.t('status_server_ok')}</span></div>
       <div class="mt-8">Vault: <span class="mono">${escapeHtml(status.vault)}</span></div>
       <div>v${escapeHtml(status.version)}</div>`;
  } catch (e) {
    el('vault-dot').className = 'status-dot err';
    el('vault-label').textContent = i18n.t('status_connect_fail');
    el('server-status-display').innerHTML =
      `<div style="color:var(--accent-red)">${i18n.t('status_server_fail')}</div>
       <div class="mt-8 text-muted">lpha-vaultd를 실행하세요:<br>
       <code class="mono">python3 apps/lpha-vaultd/lpha-vaultd.py</code></div>`;
  }
}

// ── 파일 트리 ─────────────────────────────────────────────

async function loadFileTree() {
  const treeEl = el('file-tree');
  try {
    const data = await apiGet('/api/files');
    state.files = data.files || [];
    renderFileTree(state.files, '');
  } catch (e) {
    treeEl.innerHTML =
      `<div class="empty-state" style="height:150px;">
        <div style="color:var(--accent-red);font-size:12px;">${i18n.t('tree_load_fail')}</div>
        <div class="text-small text-muted">${i18n.t('status_connect_fail')}</div>
       </div>`;
  }
}

function renderFileTree(files, filterQuery) {
  const treeEl = el('file-tree');
  const q = filterQuery.toLowerCase();
  const filtered = q ? files.filter(f => f.name.toLowerCase().includes(q)) : files;

  if (filtered.length === 0) {
    treeEl.innerHTML =
      `<div class="empty-state" style="height:150px;">
        <div class="empty-desc">${q ? i18n.t('tree_search_no_result') : i18n.t('tree_empty')}</div>
       </div>`;
    return;
  }

  // 트리 구조를 만들기 위해 path로 정렬
  const treeHTML = filtered.map(f => {
    const depth = f.path.split('/').length - 1;
    const indent = depth * 14;
    const icon = f.is_dir ? '&#128193;' : getFileIcon(f.name);
    const isActive = f.path === state.currentFile;
    const cls = `tree-item${f.is_dir ? ' is-dir' : ''}${isActive ? ' active' : ''}`;
    return `<div class="${cls}" data-path="${escapeAttr(f.path)}" data-is-dir="${f.is_dir}"
              style="padding-left:${8 + indent}px;"
              title="${escapeAttr(f.path)}">
              <span class="tree-icon">${icon}</span>
              <span class="tree-name">${escapeHtml(f.name)}</span>
            </div>`;
  }).join('');
  treeEl.innerHTML = treeHTML;

  treeEl.querySelectorAll('.tree-item').forEach(item => {
    item.addEventListener('click', () => {
      const path = item.dataset.path;
      const isDir = item.dataset.isDir === 'true';
      if (!isDir) openFile(path);
    });
    item.addEventListener('contextmenu', (e) => {
      e.preventDefault();
      const path = item.dataset.path;
      const isDir = item.dataset.isDir === 'true';
      if (!isDir) showFileContextMenu(path);
    });
  });
}

function getFileIcon(name) {
  const ext = name.split('.').pop().toLowerCase();
  const icons = { md: '&#128196;', txt: '&#128196;', json: '&#128200;', toml: '&#9881;', png: '&#128247;', jpg: '&#128247;', jpeg: '&#128247;', pdf: '&#128209;' };
  return icons[ext] || '&#128196;';
}

// ── 파일 열기 ─────────────────────────────────────────────

async function openFile(path) {
  if (state.isDirty) {
    const save = await confirmSave();
    if (save === null) return; // 취소
    if (save) await saveCurrentFile();
  }

  try {
    const data = await apiGet(`/api/file?path=${encodeURIComponent(path)}`);
    state.currentFile = path;
    state.isDirty = false;

    const textarea = el('editor-textarea');
    const placeholder = el('editor-placeholder');
    textarea.value = data.content;
    textarea.classList.remove('hidden');
    placeholder.classList.add('hidden');

    updateEditorTabs(path);
    updateFileInfo(data);
    updatePreview(data.content);
    updateWordCount(data.content);
    renderFileTree(state.files, el('tree-search-input').value);

    // 백링크/태그 업데이트
    if (state.panelMode === 'backlinks') loadBacklinks(path);
    extractAndShowTags(data.content);
    extractAndShowWikilinks(data.content);

    textarea.focus();
  } catch (e) {
    showToast(i18n.t('toast_file_open_fail', {error: e.message}), 'error');
  }
}

function updateEditorTabs(path) {
  const tabs = el('editor-tabs');
  const noTab = el('no-file-tab');
  if (noTab) noTab.remove();

  // 이미 탭이 있으면 업데이트
  let existing = tabs.querySelector('.editor-tab');
  if (!existing) {
    existing = document.createElement('div');
    existing.className = 'editor-tab active';
    const closeBtn = document.createElement('span');
    closeBtn.className = 'tab-close';
    closeBtn.innerHTML = '&times;';
    closeBtn.addEventListener('click', (e) => { e.stopPropagation(); closeCurrentFile(); });
    existing.appendChild(closeBtn);
    tabs.appendChild(existing);
  }

  const name = path.split('/').pop();
  existing.innerHTML = `<span>${escapeHtml(name)}</span>`;
  const closeBtn = document.createElement('span');
  closeBtn.className = 'tab-close';
  closeBtn.innerHTML = '&times;';
  closeBtn.addEventListener('click', (e) => { e.stopPropagation(); closeCurrentFile(); });
  existing.appendChild(closeBtn);
  existing.title = path;
}

function updateFileInfo(data) {
  el('file-info').textContent = data.path;
}

function closeCurrentFile() {
  if (state.isDirty) {
    showModal('저장되지 않은 변경사항', '현재 파일에 저장되지 않은 변경사항이 있습니다.',
      [
        { label: '저장 후 닫기', cls: 'btn-primary', onClick: async () => { await saveCurrentFile(); doCloseFile(); } },
        { label: '저장 없이 닫기', cls: 'btn-danger', onClick: doCloseFile },
        { label: '취소' },
      ]);
  } else {
    doCloseFile();
  }
}

function doCloseFile() {
  state.currentFile = null;
  state.isDirty = false;
  const textarea = el('editor-textarea');
  textarea.value = '';
  textarea.classList.add('hidden');
  el('editor-placeholder').classList.remove('hidden');
  el('editor-tabs').innerHTML = `<span class="text-muted text-small" id="no-file-tab"
    style="padding:0 8px;line-height:36px;">파일을 선택하거나 새 파일을 만드세요</span>`;
  el('file-info').textContent = '—';
  el('panel-preview').innerHTML = `<div class="empty-state" style="height:200px;"><div class="empty-desc">파일을 열면 미리보기가 표시됩니다</div></div>`;
}

// ── 파일 저장 ─────────────────────────────────────────────

async function saveCurrentFile() {
  if (!state.currentFile) return;
  const content = el('editor-textarea').value;
  try {
    await apiPost(`/api/file?path=${encodeURIComponent(state.currentFile)}`, {
      path: state.currentFile,
      content,
    });
    state.isDirty = false;
    el('autosave-label').textContent = i18n.t('autosave_saved');
    setTimeout(() => { el('autosave-label').textContent = ''; }, 2000);
    renderFileTree(state.files, el('tree-search-input').value);
  } catch (e) {
    showToast(i18n.t('toast_save_fail', {error: e.message}), 'error');
  }
}

function scheduleAutosave() {
  if (state.autosaveTimer) clearTimeout(state.autosaveTimer);
  el('autosave-label').textContent = '저장 대기...';
  state.autosaveTimer = setTimeout(async () => {
    if (state.isDirty && state.currentFile) {
      await saveCurrentFile();
    }
  }, AUTOSAVE_DELAY_MS);
}

// ── 새 파일 ───────────────────────────────────────────────

function promptNewFile() {
  showModal('새 파일 만들기',
    `<p style="margin-bottom:12px;">Markdown 파일 이름을 입력하세요.</p>
     <input type="text" id="new-file-input"
       placeholder="예: 01_Ideas/새아이디어.md 또는 새노트.md"
       style="width:100%;padding:8px;background:var(--bg-base);border:1px solid var(--border-color);
              border-radius:5px;color:var(--text-primary);font-family:inherit;"
       autocomplete="off" spellcheck="false">
     <div class="text-small text-muted mt-8">경로에 폴더를 포함할 수 있습니다. .md 확장자가 없으면 자동으로 추가됩니다.</div>`,
    [
      { label: '만들기', cls: 'btn-primary', onClick: doCreateNewFile },
      { label: '취소' },
    ]
  );
  setTimeout(() => {
    const inp = document.getElementById('new-file-input');
    if (inp) {
      inp.focus();
      inp.addEventListener('keydown', e => { if (e.key === 'Enter') { closeModal(); doCreateNewFile(); } });
    }
  }, 50);
}

async function doCreateNewFile() {
  const inp = document.getElementById('new-file-input');
  if (!inp) return;
  let name = inp.value.trim();
  if (!name) return;
  if (!name.endsWith('.md') && !name.includes('.')) name += '.md';

  const initialContent = `# ${name.replace(/.*\//, '').replace('.md', '')}\n\n`;
  try {
    await apiPost(`/api/file?path=${encodeURIComponent(name)}`, {
      path: name,
      content: initialContent,
    });
    await loadFileTree();
    await openFile(name);
    showToast(i18n.t('toast_file_created', {path: name}), 'success');
  } catch (e) {
    showToast(`파일 생성 실패: ${e.message}`, 'error');
  }
}

// ── 파일 삭제 ─────────────────────────────────────────────

function showFileContextMenu(path) {
  const name = path.split('/').pop();
  showModal(`파일 삭제`,
    `<p><strong>${escapeHtml(name)}</strong> 파일을 삭제하시겠습니까?</p>
     <p class="text-muted text-small mt-8">이 작업은 되돌릴 수 없습니다.</p>`,
    [
      { label: '삭제', cls: 'btn-danger', onClick: () => deleteFile(path) },
      { label: '취소' },
    ]
  );
}

async function deleteFile(path) {
  try {
    await apiDelete(`/api/file?path=${encodeURIComponent(path)}`);
    if (state.currentFile === path) doCloseFile();
    await loadFileTree();
    showToast(i18n.t('toast_file_deleted', {path}), 'success');
  } catch (e) {
    showToast(i18n.t('toast_delete_fail', {error: e.message}), 'error');
  }
}

// ── 에디터 이벤트 ─────────────────────────────────────────

el('editor-textarea').addEventListener('input', () => {
  if (!state.currentFile) return;
  state.isDirty = true;
  const content = el('editor-textarea').value;
  scheduleAutosave();
  debouncedPreview(content);
  updateWordCount(content);
  extractAndShowTags(content);
  extractAndShowWikilinks(content);
});

el('editor-textarea').addEventListener('keydown', (e) => {
  if ((e.ctrlKey || e.metaKey) && e.key === 's') {
    e.preventDefault();
    saveCurrentFile();
  }
  // Tab 삽입
  if (e.key === 'Tab') {
    e.preventDefault();
    const ta = e.target;
    const start = ta.selectionStart;
    const end = ta.selectionEnd;
    ta.value = ta.value.substring(0, start) + '  ' + ta.value.substring(end);
    ta.selectionStart = ta.selectionEnd = start + 2;
  }
});

el('editor-textarea').addEventListener('keyup', () => {
  const ta = el('editor-textarea');
  const pos = ta.value.substring(0, ta.selectionStart).split('\n');
  el('cursor-pos').textContent = `${pos.length}:${pos[pos.length - 1].length + 1}`;
});

// ── Markdown 미리보기 ──────────────────────────────────────

let previewTimer = null;
function debouncedPreview(content) {
  if (previewTimer) clearTimeout(previewTimer);
  previewTimer = setTimeout(() => updatePreview(content), 300);
}

function updatePreview(markdown) {
  if (state.panelMode !== 'preview') return;
  el('panel-preview').innerHTML = `<div id="preview-content">${renderMarkdown(markdown)}</div>`;
  // 위키링크 클릭 이벤트
  el('panel-preview').querySelectorAll('.wikilink').forEach(link => {
    link.addEventListener('click', () => {
      const target = link.dataset.target;
      const file = state.files.find(f => f.name === target + '.md' || f.path.endsWith('/' + target + '.md') || f.path === target + '.md');
      if (file) openFile(file.path);
      else showToast(i18n.t('toast_file_not_found', {name: target}), 'warning');
    });
  });
}

function renderMarkdown(text) {
  if (!text) return '<div class="text-muted" style="padding:16px;">내용 없음</div>';

  let html = escapeHtml(text);

  // 코드 블록 (먼저 처리)
  const codeBlocks = [];
  html = html.replace(/```[\s\S]*?```/g, (match) => {
    const idx = codeBlocks.length;
    codeBlocks.push('<pre><code>' + match.slice(3, -3).replace(/^[^\n]*\n?/, '') + '</code></pre>');
    return `\x00CODE${idx}\x00`;
  });

  // 인라인 코드
  html = html.replace(/`([^`]+)`/g, '<code>$1</code>');

  // 헤딩
  html = html.replace(/^### (.+)$/gm, '<h3>$1</h3>');
  html = html.replace(/^## (.+)$/gm, '<h2>$1</h2>');
  html = html.replace(/^# (.+)$/gm, '<h1>$1</h1>');

  // 굵게, 기울임
  html = html.replace(/\*\*\*(.+?)\*\*\*/g, '<strong><em>$1</em></strong>');
  html = html.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
  html = html.replace(/\*(.+?)\*/g, '<em>$1</em>');
  html = html.replace(/__(.+?)__/g, '<strong>$1</strong>');
  html = html.replace(/_(.+?)_/g, '<em>$1</em>');

  // 수평선
  html = html.replace(/^---$/gm, '<hr>');

  // 위키링크 [[링크]] / [[링크|표시텍스트]]
  html = html.replace(/\[\[([^\]|]+)(?:\|([^\]]+))?\]\]/g, (_, target, display) => {
    const label = display || target;
    return `<a class="wikilink" data-target="${escapeAttr(target)}" href="#">[[${escapeHtml(label)}]]</a>`;
  });

  // 태그 #태그
  html = html.replace(/(^|\s)(#[A-Za-z가-힣0-9_-]+)/g, (_, pre, tag) => {
    return `${pre}<span class="tag-badge">${escapeHtml(tag)}</span>`;
  });

  // 일반 링크 [텍스트](url)
  html = html.replace(/\[([^\]]+)\]\((https?:\/\/[^)]+)\)/g, '<a href="$2" target="_blank" rel="noopener noreferrer">$1</a>');

  // 인용문
  html = html.replace(/^&gt; (.+)$/gm, '<blockquote>$1</blockquote>');

  // 목록 (비순차)
  html = html.replace(/^[-*] (.+)$/gm, '<li>$1</li>');
  html = html.replace(/(<li>.*<\/li>\n?)+/g, '<ul>$&</ul>');

  // 목록 (순차)
  html = html.replace(/^\d+\. (.+)$/gm, '<li>$1</li>');

  // 단락 (빈줄 -> 단락)
  html = html.replace(/\n\n+/g, '</p><p>');
  html = '<p>' + html + '</p>';
  html = html.replace(/<p>(<h[1-6]>)/g, '$1');
  html = html.replace(/(<\/h[1-6]>)<\/p>/g, '$1');
  html = html.replace(/<p>(<ul>)/g, '$1');
  html = html.replace(/(<\/ul>)<\/p>/g, '$1');
  html = html.replace(/<p>(<hr>)<\/p>/g, '$1');
  html = html.replace(/<p>(<blockquote>)/g, '$1');
  html = html.replace(/(<\/blockquote>)<\/p>/g, '$1');
  html = html.replace(/<p>\s*<\/p>/g, '');

  // 단일 줄바꿈
  html = html.replace(/\n/g, '<br>');

  // 코드 블록 복원
  codeBlocks.forEach((block, idx) => {
    html = html.replace(`\x00CODE${idx}\x00`, block);
  });

  return html;
}

// ── 검색 ──────────────────────────────────────────────────

let searchTimer = null;
el('tree-search-input').addEventListener('input', (e) => {
  const q = e.target.value.trim();
  if (searchTimer) clearTimeout(searchTimer);
  searchTimer = setTimeout(() => {
    if (q.length >= 2) {
      doSearch(q);
    } else {
      renderFileTree(state.files, q);
    }
  }, 300);
});

async function doSearch(query) {
  try {
    const data = await apiGet(`/api/search?q=${encodeURIComponent(query)}`);
    renderSearchResults(data.results, query);
  } catch (e) {
    renderFileTree(state.files, query);
  }
}

function renderSearchResults(results, query) {
  const treeEl = el('file-tree');
  if (!results.length) {
    treeEl.innerHTML = `<div class="empty-state" style="height:120px;"><div class="empty-desc">"${escapeHtml(query)}" 검색 결과 없음</div></div>`;
    return;
  }
  treeEl.innerHTML = results.map(r =>
    `<div class="search-result-item" data-path="${escapeAttr(r.path)}">
      <div class="search-result-name">${escapeHtml(r.name)}</div>
      ${r.excerpt ? `<div class="search-result-excerpt">${escapeHtml(r.excerpt)}</div>` : ''}
     </div>`
  ).join('');
  treeEl.querySelectorAll('.search-result-item').forEach(item => {
    item.addEventListener('click', () => openFile(item.dataset.path));
  });
}

// ── 백링크 ────────────────────────────────────────────────

async function loadBacklinks(path) {
  const listEl = el('backlinks-list');
  listEl.textContent = '계산 중...';
  try {
    const data = await apiGet(`/api/backlinks?path=${encodeURIComponent(path)}`);
    if (!data.backlinks.length) {
      listEl.innerHTML = '<div class="text-muted text-small">백링크 없음</div>';
      return;
    }
    listEl.innerHTML = data.backlinks.map(bl =>
      `<div class="backlink-item" data-path="${escapeAttr(bl)}">${escapeHtml(bl)}</div>`
    ).join('');
    listEl.querySelectorAll('.backlink-item').forEach(item => {
      item.addEventListener('click', () => openFile(item.dataset.path));
    });
  } catch (e) {
    listEl.textContent = '백링크 로드 실패';
  }
}

// ── 태그 / 위키링크 추출 ───────────────────────────────────

function extractAndShowTags(content) {
  const tags = [...new Set((content.match(/#[A-Za-z가-힣0-9_-]+/g) || []))];
  const tagsEl = el('tags-list');
  if (!tags.length) {
    tagsEl.innerHTML = '<div class="text-muted text-small">태그 없음</div>';
  } else {
    tagsEl.innerHTML = tags.map(t => `<span class="tag-badge">${escapeHtml(t)}</span>`).join(' ');
  }
}

function extractAndShowWikilinks(content) {
  const links = [...new Set((content.match(/\[\[([^\]|]+)(?:\|[^\]]+)?\]\]/g) || []))];
  const el2 = el('wikilinks-list');
  if (!links.length) {
    el2.innerHTML = '<div class="text-muted text-small">위키링크 없음</div>';
  } else {
    el2.innerHTML = links.map(l => {
      const target = l.replace(/\[\[([^\]|]+).*/, '$1');
      return `<span class="tag-badge" style="color:var(--accent-purple);background:rgba(188,140,255,0.1);"
               data-target="${escapeAttr(target)}">${escapeHtml(l)}</span>`;
    }).join(' ');
    el2.querySelectorAll('[data-target]').forEach(span => {
      span.addEventListener('click', () => {
        const target = span.dataset.target;
        const file = state.files.find(f =>
          f.name === target + '.md' ||
          f.path.endsWith('/' + target + '.md') ||
          f.path === target + '.md'
        );
        if (file) openFile(file.path);
        else showToast(i18n.t('toast_file_not_found', {name: target}), 'warning');
      });
    });
  }
}

// ── 단어 수 ───────────────────────────────────────────────

function updateWordCount(content) {
  const words = content.trim() ? content.trim().split(/\s+/).length : 0;
  const chars = content.length;
  el('word-count').textContent = `${words}단어 ${chars}자`;
}

// ── Privacy Check ─────────────────────────────────────────

async function runPrivacyCheck() {
  let text = '';
  const ta = el('editor-textarea');
  if (ta.selectionStart !== ta.selectionEnd) {
    text = ta.value.substring(ta.selectionStart, ta.selectionEnd);
  } else if (state.currentFile) {
    text = ta.value;
  } else {
    showToast(i18n.t('toast_select_text'), 'warning');
    return;
  }

  if (text.length > 50000) {
    showToast(i18n.t('toast_text_too_large'), 'warning');
    return;
  }

  try {
    const result = await apiPost('/api/privacy-check', { text });
    showPrivacyResult(result);
  } catch (e) {
    showToast(i18n.t('toast_privacy_fail', {error: e.message}), 'error');
  }
}

function showPrivacyResult(result) {
  let findingsHTML = '';
  if (result.findings && result.findings.length > 0) {
    findingsHTML = result.findings.map(f => {
      const riskClass = `finding-${f.risk_level}`;
      const riskLabel = { low: '[낮음]', medium: '[중간]', high: '[높음]', critical: '[위험]' }[f.risk_level] || '';
      const samples = f.samples ? f.samples.slice(0, 2).join(', ') : '';
      return `<div class="finding-item ${riskClass}">
        <strong>${riskLabel} ${escapeHtml(f.description)}</strong> (${f.count}건)
        ${samples ? `<div class="text-small text-muted">${escapeHtml(samples)}</div>` : ''}
      </div>`;
    }).join('');
  }

  const boxClass = result.safe ? 'privacy-safe' : 'privacy-warning';
  const bodyHTML = `
    <div class="${boxClass}">
      <strong>${escapeHtml(result.message)}</strong>
    </div>
    ${findingsHTML}
    ${result.recommendation ? `<div class="text-small mt-8">${escapeHtml(result.recommendation)}</div>` : ''}
    <div class="text-small text-muted mt-8">⚠️ ${escapeHtml(result.warning)}</div>
    <hr style="border-color:var(--border-color);margin:12px 0;">
    <div class="text-small text-muted">
      <strong>중요:</strong> Cloud AI에 텍스트를 보내려면:<br>
      1. Privacy Check에서 민감정보를 확인하고 제거하세요.<br>
      2. 원하는 텍스트를 수동으로 복사하세요.<br>
      3. Chrome Secure Capsule에서 Cloud AI 탭에 붙여넣으세요.<br>
      <strong>이 앱은 자동으로 아무것도 외부로 전송하지 않습니다.</strong>
    </div>
  `;

  showModal('Privacy Check 결과', bodyHTML, [
    { label: '닫기' },
  ]);
}

// ── Cloud AI 안내 ──────────────────────────────────────────

function showCloudAIGuide() {
  showModal('Cloud AI 사용 안내',
    `<div style="line-height:1.8;">
      <p><strong>LPHA-SOS는 자동으로 Cloud AI에 데이터를 전송하지 않습니다.</strong></p>
      <br>
      <p>Cloud AI를 사용하는 권장 방법:</p>
      <ol style="padding-left:20px;margin-top:8px;">
        <li>에디터에서 Cloud AI에 보낼 텍스트를 선택합니다.</li>
        <li><strong>Privacy Check</strong> 버튼으로 민감정보를 확인합니다.</li>
        <li>민감정보를 제거하거나 마스킹합니다.</li>
        <li>텍스트를 수동으로 복사합니다 (Ctrl+C).</li>
        <li>Chrome Secure Capsule에서 Cloud AI 서비스(Claude, ChatGPT 등)를 열고 붙여넣습니다.</li>
      </ol>
      <br>
      <div class="privacy-warning">
        전체 Vault를 자동 전송하는 기능은 없습니다.<br>
        사용자가 명시적으로 선택한 텍스트만 수동으로 전달할 수 있습니다.
      </div>
    </div>`,
    [{ label: '이해했습니다' }]
  );
}

// ── Local AI 안내 ──────────────────────────────────────────

function showLocalAIGuide() {
  showModal('Local AI 연결',
    `<div style="line-height:1.8;">
      <p><strong>로컬 AI는 수동으로 실행해야 합니다.</strong></p>
      <p>부팅 시 AI 서버는 자동으로 시작하지 않습니다.</p>
      <br>
      <p>로컬 AI를 사용하려면:</p>
      <ol style="padding-left:20px;margin-top:8px;">
        <li>ai-pack을 설치합니다:<br>
          <code class="mono">lpha pack install ai-pack --apply</code></li>
        <li>GGUF 모델을 등록합니다:<br>
          <code class="mono">python3 ai/model-manager.py model add /path/to/model.gguf</code></li>
        <li>AI 서버를 수동으로 시작합니다:<br>
          <code class="mono">python3 ai/model-manager.py start --model MODEL_NAME</code></li>
        <li>서버가 시작되면 이 버튼으로 연결 상태를 확인할 수 있습니다.</li>
      </ol>
      <br>
      <div class="text-small text-muted">
        AI 모델은 저장소에 포함되지 않습니다.<br>
        사용자가 직접 GGUF 형식 모델을 준비해야 합니다.
      </div>
    </div>`,
    [{ label: '확인' }]
  );
}

// ── Git 백업 ──────────────────────────────────────────────

function showGitBackupGuide() {
  showModal('Git 백업',
    `<div style="line-height:1.8;">
      <p>Vault를 Git으로 백업하려면 터미널에서:</p>
      <pre style="background:var(--bg-base);padding:12px;border-radius:6px;margin:8px 0;font-family:var(--font-mono);font-size:12px;">cd ~/Vaults/Novel
git init
git add -A
git commit -m "Vault backup $(date)"</pre>
      <p class="text-small text-muted">원격 저장소에 Push하려면 개인 Git 서버 또는 암호화된 원격 저장소를 사용하세요.</p>
      <p class="text-small text-muted">Tailscale over Git은 docs/sync-over-tailscale.md를 참고하세요.</p>
    </div>`,
    [{ label: '확인' }]
  );
}

// ── 패널 탭 ───────────────────────────────────────────────

document.querySelectorAll('.panel-tab').forEach(tab => {
  tab.addEventListener('click', () => {
    document.querySelectorAll('.panel-tab').forEach(t => t.classList.remove('active'));
    tab.classList.add('active');
    state.panelMode = tab.dataset.panel;

    document.querySelectorAll('.panel-content').forEach(p => p.classList.add('hidden'));
    const target = el(`panel-${tab.dataset.panel}`);
    if (target) target.classList.remove('hidden');

    if (state.panelMode === 'preview' && state.currentFile) {
      updatePreview(el('editor-textarea').value);
    } else if (state.panelMode === 'backlinks' && state.currentFile) {
      loadBacklinks(state.currentFile);
    }
  });
});

// ── 버튼 이벤트 ───────────────────────────────────────────

el('btn-new-file').addEventListener('click', promptNewFile);
el('btn-save').addEventListener('click', saveCurrentFile);
el('btn-privacy-check').addEventListener('click', runPrivacyCheck);
el('btn-local-ai').addEventListener('click', showLocalAIGuide);
el('btn-cloud-ai').addEventListener('click', showCloudAIGuide);
el('btn-git-backup').addEventListener('click', showGitBackupGuide);
el('btn-refresh-tree').addEventListener('click', loadFileTree);
el('btn-search-toggle').addEventListener('click', () => {
  el('tree-search-input').focus();
  el('tree-search-input').select();
});

el('tools-local-ai').addEventListener('click', showLocalAIGuide);
el('tools-privacy-check').addEventListener('click', runPrivacyCheck);
el('tools-cloud-ai-guide').addEventListener('click', showCloudAIGuide);
el('tools-git-backup').addEventListener('click', showGitBackupGuide);

// ── 미저장 변경 확인 ──────────────────────────────────────

function confirmSave() {
  return new Promise((resolve) => {
    showModal('저장되지 않은 변경사항',
      '현재 파일의 변경사항이 저장되지 않았습니다.',
      [
        { label: '저장', cls: 'btn-primary', onClick: () => resolve(true) },
        { label: '버리기', cls: 'btn-danger', onClick: () => resolve(false) },
        { label: '취소', onClick: () => resolve(null) },
      ]
    );
  });
}

window.addEventListener('beforeunload', (e) => {
  if (state.isDirty) {
    e.preventDefault();
    e.returnValue = '';
  }
});

// ── 키보드 단축키 ─────────────────────────────────────────

document.addEventListener('keydown', (e) => {
  if ((e.ctrlKey || e.metaKey) && e.key === 'n') {
    e.preventDefault();
    promptNewFile();
  }
  if (e.key === 'Escape') {
    closeModal();
  }
});

// ── 보안 유틸 ─────────────────────────────────────────────

function escapeHtml(str) {
  if (typeof str !== 'string') return '';
  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function escapeAttr(str) {
  if (typeof str !== 'string') return '';
  return str.replace(/"/g, '&quot;').replace(/'/g, '&#39;');
}

// ── 초기화 ────────────────────────────────────────────────

async function init() {
  await initI18n();        // i18n 로드 및 UI 적용 (언어 감지/localStorage)
  await checkServerStatus();
  await loadFileTree();
}

// ── 언어 선택기 이벤트 ────────────────────────────────────

const langSelect = el('lang-selector');
if (langSelect) {
  langSelect.addEventListener('change', async (e) => {
    await switchLang(e.target.value);
    // 현재 파일이 열려있으면 미리보기/백링크 갱신
    if (state.currentFile && state.panelMode === 'preview') {
      updatePreview(el('editor-textarea').value);
    }
  });
}

init().catch(console.error);
