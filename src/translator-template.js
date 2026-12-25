/* Capy desktop Simplified Chinese localization (runtime DOM translator) */
(function () {
  'use strict';
  if (window.__capyZhCn) return;
  window.__capyZhCn = true;

  var DICT = /*__DICT__*/;
  var LOWER = {};
  Object.keys(DICT).forEach(function (k) {
    if (k.length > 3) LOWER[k.toLowerCase()] = DICT[k];
  });

  var ATTRS = ['placeholder', 'title', 'aria-label', 'aria-description', 'alt', 'data-tooltip'];
  var SKIP_SELECTOR = 'pre, code, kbd, samp, script, style, noscript, textarea, [contenteditable="true"], .xterm, .cm-editor, .cm-content, .markdown-body, .prose, .prose-invert, [data-capy-zh-skip]';

  var UNIT = {
    second: '秒', seconds: '秒', sec: '秒', secs: '秒',
    minute: '分钟', minutes: '分钟', min: '分钟', mins: '分钟',
    hour: '小时', hours: '小时', hr: '小时', hrs: '小时',
    day: '天', days: '天', week: '周', weeks: '周', month: '个月', months: '个月', year: '年', years: '年'
  };

  function unit(u) {
    return UNIT[String(u).toLowerCase()] || u;
  }

  var RULES = [
    [/^(\d+) of (\d+)$/, function (m) { return '第 ' + m[1] + ' 项，共 ' + m[2] + ' 项'; }],
    [/^(\d+) more$/, function (m) { return '另外 ' + m[1] + ' 项'; }],
    [/^and (\d+) more$/, function (m) { return '以及另外 ' + m[1] + ' 项'; }],
    [/^Show (\d+) more$/, function (m) { return '再显示 ' + m[1] + ' 项'; }],
    [/^(\d+) selected$/, function (m) { return '已选择 ' + m[1] + ' 项'; }],
    [/^(\d+) files?$/, function (m) { return m[1] + ' 个文件'; }],
    [/^(\d+) threads?$/, function (m) { return m[1] + ' 个会话'; }],
    [/^(\d+) issues?$/, function (m) { return m[1] + ' 个议题'; }],
    [/^(\d+) members?$/, function (m) { return m[1] + ' 位成员'; }],
    [/^(\d+) repositor(?:y|ies)$/, function (m) { return m[1] + ' 个仓库'; }],
    [/^(\d+) subagents?$/, function (m) { return m[1] + ' 个子代理'; }],
    [/^(\d+) projects?$/, function (m) { return m[1] + ' 个项目'; }],
    [/^(\d+) lines?$/, function (m) { return m[1] + ' 行'; }],
    [/^(\d+) changes?$/, function (m) { return m[1] + ' 处更改'; }],
    [/^(\d+) commits?$/, function (m) { return m[1] + ' 个提交'; }],
    [/^(\d+) (seconds?|secs?|minutes?|mins?|hours?|hrs?|days?|weeks?|months?|years?) ago$/i, function (m) { return m[1] + ' ' + unit(m[2]) + '前'; }],
    [/^in (\d+) (seconds?|secs?|minutes?|mins?|hours?|hrs?|days?|weeks?|months?|years?)$/i, function (m) { return m[1] + ' ' + unit(m[2]) + '后'; }],
    [/^(\d+) (seconds?|secs?|minutes?|mins?|hours?|hrs?|days?|weeks?|months?|years?) left$/i, function (m) { return '剩余 ' + m[1] + ' ' + unit(m[2]); }],
    [/^([\d.,]+[KMB]?)\s+tokens?$/i, function (m) { return m[1] + ' Token'; }],
    [/^Message delivered with (\d+) files?\.?$/, function (m) { return '消息已送达，包含 ' + m[1] + ' 个文件。'; }],
    [/^(\d+) (seconds?|secs?|minutes?|mins?|hours?|hrs?|days?)$/i, function (m) { return m[1] + ' ' + unit(m[2]); }]
  ];

  function lookup(core) {
    if (Object.prototype.hasOwnProperty.call(DICT, core)) return DICT[core];
    var lower = core.toLowerCase();
    if (Object.prototype.hasOwnProperty.call(LOWER, lower)) return LOWER[lower];
    for (var i = 0; i < RULES.length; i++) {
      var m = RULES[i][0].exec(core);
      if (m) return RULES[i][1](m);
    }
    return undefined;
  }

  function translateString(raw) {
    if (!raw) return raw;
    var lead = raw.match(/^\s*/)[0];
    var trail = raw.match(/\s*$/)[0];
    var core = raw.slice(lead.length, raw.length - trail.length);
    if (!core || core.length > 160) return raw;
    if (!/[A-Za-z]/.test(core)) return raw;
    var out = lookup(core);
    if (out === undefined || out === core) return raw;
    return lead + out + trail;
  }

  function skipped(node) {
    var el = node.nodeType === 1 ? node : node.parentElement;
    if (!el || !el.closest) return false;
    try {
      return !!el.closest(SKIP_SELECTOR);
    } catch (e) {
      return false;
    }
  }

  function translateTextNode(node) {
    if (!node || node.nodeType !== 3) return;
    if (skipped(node)) return;
    var cur = node.nodeValue;
    var next = translateString(cur);
    if (next !== cur) node.nodeValue = next;
  }

  function translateAttributes(el) {
    if (!el || el.nodeType !== 1) return;
    if (!el.getAttribute) return;
    for (var i = 0; i < ATTRS.length; i++) {
      var name = ATTRS[i];
      var v = el.getAttribute(name);
      if (!v) continue;
      var next = translateString(v);
      if (next !== v) {
        try { el.setAttribute(name, next); } catch (e) {}
      }
    }
  }

  function walk(root) {
    if (!root) return;
    if (root.nodeType === 3) { translateTextNode(root); return; }
    if (root.nodeType !== 1 && root.nodeType !== 9 && root.nodeType !== 11) return;
    if (root.nodeType === 1) {
      if (skipped(root)) return;
      translateAttributes(root);
    }
    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT, {
      acceptNode: function (node) {
        if (node.nodeType === 1 && skipped(node)) return NodeFilter.FILTER_REJECT;
        return NodeFilter.FILTER_ACCEPT;
      }
    });
    var n;
    while ((n = walker.nextNode())) {
      if (n.nodeType === 3) translateTextNode(n);
      else translateAttributes(n);
    }
  }

  var queue = [];
  var scheduled = false;
  function flush() {
    scheduled = false;
    var items = queue;
    queue = [];
    for (var i = 0; i < items.length; i++) {
      try { walk(items[i]); } catch (e) {}
    }
  }
  function schedule(node) {
    queue.push(node);
    if (!scheduled) {
      scheduled = true;
      (typeof requestAnimationFrame === 'function' ? requestAnimationFrame : setTimeout)(flush, 16);
    }
  }

  var observer = new MutationObserver(function (mutations) {
    for (var i = 0; i < mutations.length; i++) {
      var m = mutations[i];
      if (m.type === 'childList') {
        for (var j = 0; j < m.addedNodes.length; j++) {
          var added = m.addedNodes[j];
          if (added.nodeType === 3) translateTextNode(added);
          else if (added.nodeType === 1) schedule(added);
        }
      } else if (m.type === 'characterData') {
        translateTextNode(m.target);
      } else if (m.type === 'attributes') {
        translateAttributes(m.target);
      }
    }
  });

  function start() {
    try { document.documentElement.lang = 'zh-CN'; } catch (e) {}
    if (document.body) walk(document.body);
    try {
      observer.observe(document.documentElement, {
        childList: true,
        subtree: true,
        characterData: true,
        attributes: true,
        attributeFilter: ATTRS
      });
    } catch (e) {}
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start, { once: true });
  } else {
    start();
  }
})();
