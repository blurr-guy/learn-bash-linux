/* highlight.js — tiny, dependency-free syntax highlighter.
 * Works by escaping first and wrapping matched tokens; no HTML from the source ever
 * reaches the page unescaped. */

import { esc } from './ui.js';

const BASH_RE = /(#[^\n]*)|(\$?'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")|(\$\{[^}\n]*\}|\$\([^)\n]*\)|\$[A-Za-z_][A-Za-z0-9_]*|\$[0-9@#?$!*-])|(\b\d+\b)|(\b(?:if|then|else|elif|fi|for|while|until|do|done|case|esac|in|function|select|time|return|exit|break|continue|local|export|readonly|declare|typeset|unset|shift|source|set|trap|eval|exec|read|printf|echo|test|true|false|alias|unalias|cd|pwd|type|command|builtin|let|getopts|wait|kill|jobs|fg|bg|umask|readarray|mapfile|shopt)\b)|(\|\||&&|[|&;<>]=?|\[\[|\]\]|\(\(|\)\)|;;)|(\b[A-Za-z_][\w.-]*\b)(?=\s*\(\s*\))/g;
const BASH_CLASSES = [null, 'tok-com', 'tok-str', 'tok-var', 'tok-num', 'tok-kw', 'tok-op', 'tok-fn'];

const C_RE = /(\/\/[^\n]*|\/\*[\s\S]*?\*\/)|("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')|(^[ \t]*#[ \t]*[a-z]+(?:[ \t]*<[^>\n]*>|[^\n]*))|(\b(?:auto|break|case|char|const|continue|default|do|double|else|enum|extern|float|for|goto|if|inline|int|long|register|restrict|return|short|signed|sizeof|static|struct|switch|typedef|union|unsigned|void|volatile|while|_Bool|bool|size_t|ssize_t|FILE|NULL|pid_t|sig_atomic_t)\b)|(\b\d+(?:\.\d+)?[uUlLfF]*\b)|(\b[A-Za-z_]\w*(?=\s*\())/gm;
const C_CLASSES = [null, 'tok-com', 'tok-str', 'tok-pre', 'tok-kw', 'tok-num', 'tok-fn'];

const JSON_RE = /("(?:\\.|[^"\\])*")(\s*:)?|\b(true|false|null)\b|-?\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b/g;
const JSON_CLASSES = [null, (m) => (m[2] !== undefined ? 'tok-key' : 'tok-str'), 'tok-kw', 'tok-num'];

function runTokens(code, re, classes) {
  let out = '';
  let last = 0;
  let m;
  re.lastIndex = 0;
  while ((m = re.exec(code)) !== null) {
    if (m[0] === '') {
      re.lastIndex += 1;
      continue;
    }
    out += esc(code.slice(last, m.index));
    let cls = null;
    for (let g = 1; g < m.length; g += 1) {
      if (m[g] !== undefined && classes[g]) {
        cls = typeof classes[g] === 'function' ? classes[g](m) : classes[g];
        break;
      }
    }
    out += cls ? `<span class="${cls}">${esc(m[0])}</span>` : esc(m[0]);
    last = m.index + m[0].length;
  }
  out += esc(code.slice(last));
  return out;
}

function hlBash(code) {
  return runTokens(code, BASH_RE, BASH_CLASSES);
}

function hlMakeVars(text) {
  const re = /(\$[({][^)}]*[)}])|(#[^\n]*)|([:+?]?=)/g;
  return runTokens(text, re, [null, 'tok-var', 'tok-com', 'tok-op']);
}

function hlMake(code) {
  return code
    .split('\n')
    .map((line) => {
      if (/^\s*#/.test(line)) return `<span class="tok-com">${esc(line)}</span>`;
      if (/^\t/.test(line)) return `\t${hlBash(line.slice(1))}`;
      const target = line.match(/^([A-Za-z0-9_./% -]+):(?!=)(.*)$/);
      if (target && !/^\s*[A-Za-z_][\w]*\s*[:+?]?=/.test(line)) {
        return `<span class="tok-fn">${esc(target[1])}</span><span class="tok-op">:</span>${hlMakeVars(target[2])}`;
      }
      return hlMakeVars(line);
    })
    .join('\n');
}

function hlIni(code) {
  return code
    .split('\n')
    .map((line) => {
      if (/^\s*[#;]/.test(line)) return `<span class="tok-com">${esc(line)}</span>`;
      const sec = line.match(/^(\s*)(\[[^\]]*\])(.*)$/);
      if (sec) return `${sec[1]}<span class="tok-kw">${esc(sec[2])}</span>${esc(sec[3])}`;
      const kv = line.match(/^(\s*)([^=:#\s][^=:]*?)(\s*[=:]\s*)(.*)$/);
      if (kv) return `${kv[1]}<span class="tok-key">${esc(kv[2])}</span><span class="tok-op">${esc(kv[3])}</span><span class="tok-str">${esc(kv[4])}</span>`;
      return esc(line);
    })
    .join('\n');
}

function hlDiff(code) {
  return code
    .split('\n')
    .map((line) => {
      if (/^(\+\+\+|---)/.test(line)) return `<span class="tok-kw">${esc(line)}</span>`;
      if (/^@@/.test(line)) return `<span class="tok-hunk">${esc(line)}</span>`;
      if (line.startsWith('+')) return `<span class="tok-add">${esc(line)}</span>`;
      if (line.startsWith('-')) return `<span class="tok-del">${esc(line)}</span>`;
      return esc(line);
    })
    .join('\n');
}

const ALIASES = {
  sh: 'bash', shell: 'bash', zsh: 'bash', console: 'bash', shellsession: 'bash',
  h: 'c', 'c++': 'c', cpp: 'c',
  make: 'makefile', mk: 'makefile',
  jsonl: 'json', jsonc: 'json', ndjson: 'json',
  conf: 'ini', cfg: 'ini', properties: 'ini', toml: 'ini',
  patch: 'diff', text: 'plain', txt: 'plain', ascii: 'plain', diagram: 'plain', output: 'plain', plaintext: 'plain',
};

const LABELS = {
  bash: 'bash', c: 'c', makefile: 'makefile', json: 'json', ini: 'config', diff: 'diff',
  plain: 'text', transcript: 'terminal', yaml: 'yaml', sql: 'sql', css: 'css', html: 'html', markdown: 'markdown',
};

export function langLabel(lang) {
  const l = String(lang || 'plain').toLowerCase();
  return LABELS[l] || l;
}

export function highlight(code, lang) {
  let l = String(lang || 'plain').toLowerCase();
  l = ALIASES[l] || l;
  const src = String(code ?? '');
  switch (l) {
    case 'bash': return hlBash(src);
    case 'c': return runTokens(src, C_RE, C_CLASSES);
    case 'makefile': return hlMake(src);
    case 'json': return runTokens(src, JSON_RE, JSON_CLASSES);
    case 'ini': return hlIni(src);
    case 'diff': return hlDiff(src);
    case 'css': return runTokens(src, /(\/\*[\s\S]*?\*\/)|("(?:\\.|[^"\\])*"|'[^']*')|(--[\w-]+|@[\w-]+)|(\b\d+(?:\.\d+)?(?:px|rem|em|%|s|ms)?\b)/g, [null, 'tok-com', 'tok-str', 'tok-kw', 'tok-num']);
    case 'yaml': return runTokens(src, /(#[^\n]*)|("(?:\\.|[^"\\])*"|'[^']*')|(^[ \t-]*[\w.-]+(?=\s*:))|(\b(?:true|false|null)\b)|(\b\d+(?:\.\d+)?\b)/gm, [null, 'tok-com', 'tok-str', 'tok-key', 'tok-kw', 'tok-num']);
    case 'sql': return runTokens(src, /(--[^\n]*)|('(?:''|[^'])*')|(\b(?:SELECT|FROM|WHERE|INSERT|INTO|VALUES|CREATE|TABLE|UPDATE|SET|DELETE|JOIN|ON|AND|OR|ORDER|BY|GROUP|LIMIT|AS|NOT|NULL|PRIMARY|KEY)\b)/gi, [null, 'tok-com', 'tok-str', 'tok-kw']);
    default: return esc(src);
  }
}

/* Transcript blocks: lines starting with "$ " are commands, "# " lines are notes,
 * everything else is expected output. */
export function highlightTranscript(code) {
  return String(code ?? '')
    .split('\n')
    .map((line) => {
      const cmd = line.match(/^\$ (.*)$/);
      if (cmd) return `<span class="tline"><span class="transcript-prompt">$</span> <span class="transcript-cmd">${hlBash(cmd[1])}</span></span>`;
      if (/^# /.test(line)) return `<span class="tline transcript-note">${esc(line)}</span>`;
      return `<span class="tline transcript-out">${esc(line)}</span>`;
    })
    .join('\n');
}

export function transcriptCommands(code) {
  return String(code ?? '')
    .split('\n')
    .filter((line) => line.startsWith('$ '))
    .map((line) => line.slice(2))
    .join('\n');
}
