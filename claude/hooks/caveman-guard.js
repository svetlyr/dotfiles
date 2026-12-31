#!/usr/bin/env node
// Stop hook. When this session's caveman mode is on and the final reply reads
// as ordinary prose, it blocks the stop once and asks for an ultracave rewrite.
// UserPromptSubmit hook. Prints the reply-style reminder while that mode is on.
const fs = require('fs');
const path = require('path');
const os = require('os');

const LIMIT = Number(process.env.CAVEMAN_GUARD_LIMIT || 4); // articles per 100 prose words
const MIN_WORDS = 30;
const REMINDER = process.env.CAVEMAN_GUARD_REMINDER
  || "User's standing instruction: every chat reply follows the ultracave rules in CLAUDE.md, reports after tool work included. Leave out \"the\", \"a\", \"an\", \"I\", \"is\", \"are\".";
// The plugin's hook writes the new mode while this hook runs, so the prompt that switches off is checked by its text.
const SWITCH_OFF = /\b(normal mode|stop caveman)\b/i;

function measure(text) {
  const prose = String(text || '')
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/`[^`\n]*`/g, ' ')
    .replace(/^\s*>.*$/gm, ' ');
  const words = prose.match(/[A-Za-z']+/g) || [];
  const articles = prose.match(/\b(the|a|an)\b/gi) || [];
  return { words: words.length, pct: words.length ? (100 * articles.length) / words.length : 0 };
}

function modeOf(sessionId) {
  if (process.env.CAVEMAN_GUARD_FORCE === '1') return 'ultracave';
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(String(sessionId || ''))) return '';
  const dir = process.env.CLAUDE_CONFIG_DIR || path.join(os.homedir(), '.claude');
  try { return fs.readFileSync(path.join(dir, '.caveman-sessions', sessionId + '.mode'), 'utf8').trim(); } catch (e) { return ''; }
}

function log(row) {
  if (!process.env.CAVEMAN_GUARD_LOG) return;
  try { fs.appendFileSync(process.env.CAVEMAN_GUARD_LOG, JSON.stringify(row) + '\n'); } catch (e) {}
}

function isOn(mode) { return mode === 'caveman' || mode === 'ultracave'; }

function remind(input) {
  return isOn(modeOf(input.session_id)) && !SWITCH_OFF.test(String(input.prompt || '')) ? REMINDER : '';
}

function decide(input) {
  const m = measure(input.last_assistant_message);
  const mode = modeOf(input.session_id);
  // ponytail: article rate is a naive proxy for "reads as prose"; add function-word rate if it misfires.
  const block = !input.stop_hook_active && (mode === 'caveman' || mode === 'ultracave')
    && m.words >= MIN_WORDS && m.pct >= LIMIT;
  log({ session_id: input.session_id, active: !!input.stop_hook_active, mode, words: m.words, pct: +m.pct.toFixed(1), block,
    keys: Object.keys(input), text: process.env.CAVEMAN_GUARD_LOG_TEXT === '1' ? input.last_assistant_message : undefined });
  if (!block) return null;
  return {
    decision: 'block',
    reason: 'Reply style check: the reply above is ordinary prose (articles are ' + m.pct.toFixed(1) + '% of its words; ultracave is under ' + LIMIT + '%). '
      + 'The user\'s standing instruction is that every chat reply is ultracave: fragments, no articles (a/an/the), no copulas, no "I" narration, no recap. '
      + 'Send the same reply again in that style: same facts, same code blocks, paths, numbers and error strings, nothing added. '
      + 'Send only the rewritten reply, with no apology and no mention of this check.',
  };
}

if (require.main === module && process.env.CAVEMAN_GUARD_OFF !== '1') {
  let raw = '';
  process.stdin.setEncoding('utf8');
  process.stdin.on('data', (chunk) => { raw += chunk; });
  process.stdin.on('end', () => {
    try {
      const input = JSON.parse(raw);
      if (input.hook_event_name === 'UserPromptSubmit') { process.stdout.write(remind(input)); return; }
      const out = decide(input);
      if (out) process.stdout.write(JSON.stringify(out));
    } catch (e) { /* never block a stop on a hook error */ }
  });
  process.stdin.on('error', () => process.exit(0));
}

module.exports = { measure, decide, remind };
