import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
import { updater } from '../js-out/app.updater.mjs';
import { DispatchOp, store } from '../js-out/app.schema.mjs';
import { EffectParams } from '../js-out/respo.schema.mjs';
import {
  LogPlugin_LogPluginOps$impl$append_log$bang as log_append,
  LogPlugin_LogPluginOps$impl$clear_logs$bang as log_clear,
  LogPlugin_LogPluginOps$impl$logs as log_entries,
  LogPlugin_RespoPlugin$impl$ui as log_ui,
  bind_root_states,
  comp_container,
  effect_log,
  use_log,
} from '../js-out/app.comp.container.mjs';
import {
  child_pair_value,
  component_tree,
  element_children,
  element_event,
  element_name,
  element_$q_,
} from '../js-out/respo.util.detect.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';
import { mount_target } from '../js-out/app.main.mjs';
import { _GT__GT_, clear_cache_$x_ } from '../js-out/respo.core.mjs';
import {
  clear_all_ephemeral_refs$bang,
  scroll_options,
  sync_scroll_metrics$bang,
  use_scroll,
  use_toggle,
  ToggleHook_ToggleOps$impl$on$q as toggle_on,
  ToggleHook_ToggleOps$impl$toggle$bang as toggle_flip,
} from '../js-out/respo.hooks.mjs';
import { begin_memo_frame_$x_, finish_memo_frame_$x_, abort_memo_frame_$x_ } from '../js-out/respo.memo.mjs';

const tags = c.init_tags(['counter', 'inc', 'states', 'a', 'data', 'draft', 'entries', 'compact', 'feed-scroll']);
const read = (value, key) => c.option_$o_unwrap(c.get(value, key));
const increment = () => c._PCT__$o__$o_(DispatchOp, tags.inc);
const editDraft = (draft) => c._PCT__$o__$o_(DispatchOp, tags.states, c._$L_(tags.a), c._$n__$M_(tags.draft, draft));

// Match render-with!: tree construction runs inside a managed memo frame.
function renderInFrame(value) {
  begin_memo_frame_$x_();
  try {
    const tree = comp_container(value);
    finish_memo_frame_$x_();
    return tree;
  } catch (error) {
    abort_memo_frame_$x_();
    throw error;
  }
}

test('enum counter dispatch increments without mutating the original store', () => {
  const t = c.init_tags(['button', 'click']);
  const root = c.option_$o_unwrap(component_tree(renderInFrame(store)));
  const toolbar = child_pair_value(element_children(root)[0]);
  const button = element_children(toolbar).map(pair => child_pair_value(pair))
    .find(node => element_$q_(node) && element_name(node) === t.button && make_string(node).includes('Inc counter'));
  let operation;
  read(element_event(button), t.click)(event__GT_edn({ type: 'click' }), value => { operation = value; });
  assert.equal(operation.__enum, DispatchOp.name);
  const updated = updater(store, operation);
  assert.equal(read(updated, tags.counter), 1);
  assert.equal(read(store, tags.counter), 0);
  assert.equal(read(updated, tags.states), read(store, tags.states));
});

test('cursor dispatch updates the intended local state and preserves counter', () => {
  const updated = updater(store, editDraft('hello'));
  const state = read(read(read(updated, tags.states), tags.a), tags.data);
  assert.equal(read(state, tags.draft), 'hello');
  assert.equal(read(updated, tags.counter), 0);
  const editAt = (key, draft) => c._PCT__$o__$o_(
    DispatchOp, tags.states, c._$L_(tags.a, key), c._$n__$M_(tags.draft, draft),
  );
  const withMixedKeys = updater(updater(updated, editAt(1, 'number')), editAt('1', 'text'));
  const branch = read(read(withMixedKeys, tags.states), tags.a);
  assert.equal(read(read(read(branch, 1), tags.data), tags.draft), 'number');
  assert.equal(read(read(read(branch, '1'), tags.data), tags.draft), 'text');
});

test('polymorphic LogPlugin input handler accepts real RespoEvent and manages log entries', () => {
  const t = c.init_tags(['input']);
  const rootStates = bind_root_states(read(store, tags.states));
  const plugin0 = use_log(rootStates, 'demo');
  assert.equal(plugin0.__struct, 'app.comp.container/LogPlugin');
  assert.equal(c.count(log_entries(plugin0)), 0);

  const panelRoot = c.option_$o_unwrap(component_tree(log_ui(plugin0)));
  const headerRow = child_pair_value(element_children(panelRoot)[0]);
  const input = element_children(headerRow).map(pair => child_pair_value(pair))
    .find(node => element_$q_(node) && element_name(node) === t.input);
  const handler = read(element_event(input), t.input);
  const event = event__GT_edn({ type: 'input', target: { value: '真实事件 🐈', checked: false } });
  assert.equal(event.__struct, 'respo.schema/RespoEvent');

  let dispatched;
  handler(event, op => { dispatched = op; });
  const updated = updater(store, dispatched);
  const logState = read(read(updated, tags.states), tags.data);
  assert.equal(read(logState, tags.draft), '真实事件 🐈');
  assert.equal(read(updated, tags.counter), 0);

  let current = updated;
  const dispatch = (op) => { current = updater(current, op); };
  const plugin1 = use_log(bind_root_states(read(current, tags.states)), 'demo');
  log_append(plugin1, '  真实事件 🐈  ', dispatch);
  const plugin2 = use_log(bind_root_states(read(current, tags.states)), 'demo');
  assert.equal(c.count(log_entries(plugin2)), 1);
  assert.equal(make_string(log_ui(plugin2)).includes('真实事件 🐈'), true);

  log_clear(plugin2, dispatch);
  const plugin3 = use_log(bind_root_states(read(current, tags.states)), 'demo');
  assert.equal(c.count(log_entries(plugin3)), 0);
});

test('memo keys keep five demos distinct and reuse unchanged demos', () => {
  clear_cache_$x_();
  const logs = [];
  const original = console.log;
  console.log = (...args) => logs.push(args.join(' '));
  try {
    renderInFrame(store);
    assert.equal(logs.filter(line => line.startsWith('Called:')).length, 5);
    logs.length = 0;
    renderInFrame(updater(store, increment()));
    assert.equal(logs.filter(line => line.startsWith('Called:')).length, 0);
    renderInFrame(updater(store, editDraft('changed')));
    assert.deepEqual(logs.filter(line => line.startsWith('Called:')), ['Called: A']);
  } finally {
    console.log = original;
    clear_cache_$x_();
  }
});

test('the named dispatch enum rejects unknown operations and malformed state payloads', () => {
  assert.throws(() => updater(store, c._PCT__$o__$o_(DispatchOp, c.init_tags(['unknown']).unknown)), /unknown/);
  assert.throws(() => updater(store, c._PCT__$o__$o_(DispatchOp, tags.states, c._$L_(tags.a))), /decode-map-as failed/);
  assert.throws(() => updater(store, c._PCT__$o__$o_(DispatchOp, tags.states, c._$L_(tags.a), 123)));
});

test('typed js-ffi mount lookup returns the host element and reports a missing mount', () => {
  const previous = Object.getOwnPropertyDescriptor(globalThis, 'document');
  const host = {};
  try {
    globalThis.document = {
      querySelector(selector) {
        assert.equal(selector, '.app');
        return host;
      },
    };
    assert.equal(mount_target(), host);
    globalThis.document.querySelector = () => null;
    assert.throws(() => mount_target(), /Missing \.app mount target/);
  } finally {
    if (previous) Object.defineProperty(globalThis, 'document', previous);
    else Reflect.deleteProperty(globalThis, 'document');
  }
});

test('effect logging crosses the typed console boundary', () => {
  const t = c.init_tags(['args', 'method', 'mount', 'action', 'target', 'at-place?']);
  const effect = effect_log('demo');
  const logs = [];
  const original = console.log;
  console.log = (message) => logs.push(message);
  try {
    read(effect, t.method)(
      read(effect, t.args),
      c._$n__PCT__$M_(EffectParams, t.action, t.mount, t.target, {}, t['at-place?'], false),
    );
  } finally {
    console.log = original;
  }
  assert.deepEqual(logs, ['Effect happen: demo :mount']);
});

test('use-toggle, use-scroll, comp-sticky-bar, and comp-back-top update container HTML', () => {
  clear_all_ephemeral_refs$bang();
  clear_cache_$x_();
  let current = store;
  const dispatch = (op) => { current = updater(current, op); };
  try {
    const html0 = make_string(renderInFrame(current));
    assert.equal(html0.includes('data-scrolled="false"'), true);
    assert.equal(html0.includes('data-name="back-top-hidden"'), true);
    assert.equal(html0.includes('Compact: OFF'), true);

    const bound0 = bind_root_states(read(current, tags.states));
    const toggle0 = use_toggle(_GT__GT_(bound0, tags.compact), false);
    assert.equal(toggle_on(toggle0), false);
    toggle_flip(toggle0, dispatch);

    const scroll0 = use_scroll(_GT__GT_(bound0, tags['feed-scroll']), scroll_options());
    sync_scroll_metrics$bang(scroll0, 48, 900, 300, dispatch);

    const html1 = make_string(renderInFrame(current));
    assert.equal(html1.includes('Compact: ON'), true);
    assert.equal(html1.includes('data-scrolled="true"'), true);
    assert.equal(html1.includes('data-name="back-top"'), true);
  } finally {
    clear_cache_$x_();
    clear_all_ephemeral_refs$bang();
  }
});
