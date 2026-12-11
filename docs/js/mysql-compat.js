// MySQL 8.4 쿼리를 브라우저의 SQLite(sql.js)에서 비슷하게 돌리기 위한 얇은 맞춤층.
// 완전한 MySQL이 아니다. 책의 본실습은 내 PC의 MySQL 8.4에서 한다.
// 브라우저와 Node(검증 스크립트) 양쪽에서 같은 파일을 쓴다.
(function (root) {
  const DOMAINS = ["shop", "bank", "game", "civic"];

  // 문자열·주석 밖에서만 바꾸기 위해 SQL을 조각으로 나눈다
  function split(sql) {
    const parts = []; // {code:true|false, text}
    let i = 0, buf = "";
    const push = (code, t) => { if (t) parts.push({ code, text: t }); };
    while (i < sql.length) {
      const c = sql[i], n = sql[i + 1];
      if (c === "'" || c === '"' || c === "`") {
        push(true, buf); buf = "";
        let j = i + 1;
        while (j < sql.length) {
          if (sql[j] === "\\" && c !== "`") { j += 2; continue; }
          if (sql[j] === c) { if (sql[j + 1] === c) { j += 2; continue; } break; }
          j++;
        }
        push(false, sql.slice(i, j + 1)); i = j + 1; continue;
      }
      if ((c === "-" && n === "-") || c === "#") {
        push(true, buf); buf = "";
        let j = sql.indexOf("\n", i); if (j < 0) j = sql.length;
        push(false, sql.slice(i, j)); i = j; continue;
      }
      if (c === "/" && n === "*") {
        push(true, buf); buf = "";
        let j = sql.indexOf("*/", i + 2); j = j < 0 ? sql.length : j + 2;
        push(false, sql.slice(i, j)); i = j; continue;
      }
      buf += c; i++;
    }
    push(true, buf);
    return parts;
  }

  // 코드 조각 안의 MySQL 표현을 SQLite 표현으로 바꾼다
  function rewriteCode(t) {
    t = t.replace(new RegExp("\\b(" + DOMAINS.join("|") + ")\\.(?=[A-Za-z_`])", "gi"), "");
    t = t.replace(/\bTIMESTAMPDIFF\s*\(\s*(\w+)\s*,/gi, "TIMESTAMPDIFF('$1',");
    t = t.replace(/\bEXTRACT\s*\(\s*(\w+)\s+FROM\b/gi, "EXTRACT_PART('$1',");
    t = t.replace(/\bINTERVAL\s+(-?\d+)\s+(DAY|MONTH|YEAR|HOUR|MINUTE|SECOND|WEEK)S?\b/gi, "'$1 $2'");
    t = t.replace(/\bAS\s+(SIGNED|UNSIGNED)(\s+INTEGER)?\b/gi, "AS INTEGER");
    t = t.replace(/\bAS\s+CHAR(\s*\(\s*\d+\s*\))?/gi, "AS TEXT");
    t = t.replace(/\bAS\s+DECIMAL\s*\(\s*\d+\s*(,\s*\d+\s*)?\)/gi, "AS REAL");
    t = t.replace(/\bAS\s+DATE\b/gi, "AS TEXT");
    // a DIV b (정수 몫): 단순한 두 항일 때만 바꾼다
    t = t.replace(/([\w.]+(?:\([^()]*\))?|\([^()]*\))\s+DIV\s+([\w.]+(?:\([^()]*\))?|\([^()]*\))/gi, "INTDIV($1, $2)");
    // MySQL의 / 는 소수까지 나눈다. SQLite는 정수끼리면 몫만 남기므로 1.0을 곱해 둔다
    t = t.replace(/\/(?!\*)/g, "*1.0/");
    return t;
  }

  // 여러 문장으로 나누고(USE·SET NAMES 처리) SQLite 문장 목록을 돌려준다
  function prepare(sql) {
    const parts = split(sql);
    let out = "";
    for (const p of parts) out += p.code ? rewriteCode(p.text) : (p.text.startsWith("--") || p.text.startsWith("#") || p.text.startsWith("/*") ? " " : p.text);
    let use = null;
    const stmts = [];
    for (const s of splitStatements(out)) {
      const m = s.match(/^\s*USE\s+`?(\w+)`?\s*$/i);
      if (m) { use = m[1].toLowerCase(); continue; }
      if (/^\s*SET\s+NAMES\b/i.test(s)) continue;
      if (/^\s*$/.test(s)) continue;
      stmts.push(s.trim());
    }
    return { use, stmts, domain: use || guessDomain(sql) };
  }

  function splitStatements(t) {
    const res = []; let buf = ""; let q = null;
    for (let i = 0; i < t.length; i++) {
      const c = t[i];
      if (q) { buf += c; if (c === q) q = null; continue; }
      if (c === "'" || c === '"' || c === "`") { q = c; buf += c; continue; }
      if (c === ";") { res.push(buf); buf = ""; continue; }
      buf += c;
    }
    res.push(buf);
    return res;
  }

  function guessDomain(sql) {
    const m = sql.match(new RegExp("\\b(" + DOMAINS.join("|") + ")\\.", "i"));
    return m ? m[1].toLowerCase() : null;
  }

  // ---- 날짜 도우미 ----
  function parseDT(v) {
    if (v === null || v === undefined) return null;
    const s = String(v).trim();
    const m = s.match(/^(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?/);
    if (!m) return null;
    return { y: +m[1], mo: +m[2], d: +m[3], h: +(m[4] || 0), mi: +(m[5] || 0), s: +(m[6] || 0), hasTime: !!m[4] };
  }
  const pad = (n, w = 2) => String(n).padStart(w, "0");
  const toUTC = (o) => Date.UTC(o.y, o.mo - 1, o.d, o.h, o.mi, o.s);
  function fromUTC(ms, hasTime) {
    const d = new Date(ms);
    const day = `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`;
    return hasTime ? `${day} ${pad(d.getUTCHours())}:${pad(d.getUTCMinutes())}:${pad(d.getUTCSeconds())}` : day;
  }
  function addInterval(v, iv, sign) {
    const o = parseDT(v); if (!o || iv === null) return null;
    const m = String(iv).match(/^(-?\d+)\s+(\w+)$/); if (!m) return null;
    let n = +m[1] * sign; const u = m[2].toUpperCase();
    if (u === "MONTH" || u === "YEAR") {
      const months = u === "YEAR" ? n * 12 : n;
      let y = o.y, mo = o.mo - 1 + months; y += Math.floor(mo / 12); mo = ((mo % 12) + 12) % 12;
      const last = new Date(Date.UTC(y, mo + 1, 0)).getUTCDate();
      return fromUTC(Date.UTC(y, mo, Math.min(o.d, last), o.h, o.mi, o.s), o.hasTime);
    }
    const sec = { SECOND: 1, MINUTE: 60, HOUR: 3600, DAY: 86400, WEEK: 604800 }[u];
    if (!sec) return null;
    return fromUTC(toUTC(o) + n * sec * 1000, o.hasTime || sec < 86400);
  }
  const MONTHS = ["January","February","March","April","May","June","July","August","September","October","November","December"];
  const DAYS = ["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"];
  function dateFormat(v, f) {
    const o = parseDT(v); if (!o || f === null) return null;
    const wd = new Date(toUTC(o)).getUTCDay();
    return String(f).replace(/%([a-zA-Z%])/g, (_, k) => ({
      Y: o.y, y: pad(o.y % 100), m: pad(o.mo), c: o.mo, d: pad(o.d), e: o.d, H: pad(o.h), k: o.h,
      i: pad(o.mi), s: pad(o.s), S: pad(o.s), M: MONTHS[o.mo - 1], b: MONTHS[o.mo - 1].slice(0, 3),
      W: DAYS[wd], a: DAYS[wd].slice(0, 3), w: wd, "%": "%",
      h: pad(o.h % 12 || 12), p: o.h < 12 ? "AM" : "PM", T: `${pad(o.h)}:${pad(o.mi)}:${pad(o.s)}`,
    }[k] ?? k));
  }
  function utf8len(s) { return new TextEncoder().encode(String(s)).length; }
  const nul = (...a) => a.some((x) => x === null || x === undefined);

  function install(db) {
    const f = (name, fn) => db.create_function(name, fn);
    f("IF", (c, a, b) => (c && c !== "0" ? a : b));
    f("YEAR", (v) => { const o = parseDT(v); return o ? o.y : null; });
    f("MONTH", (v) => { const o = parseDT(v); return o ? o.mo : null; });
    f("DAY", (v) => { const o = parseDT(v); return o ? o.d : null; });
    f("DAYOFMONTH", (v) => { const o = parseDT(v); return o ? o.d : null; });
    f("HOUR", (v) => { const o = parseDT(v); return o ? o.h : null; });
    f("MINUTE", (v) => { const o = parseDT(v); return o ? o.mi : null; });
    f("SECOND", (v) => { const o = parseDT(v); return o ? o.s : null; });
    f("QUARTER", (v) => { const o = parseDT(v); return o ? Math.ceil(o.mo / 3) : null; });
    f("DAYOFWEEK", (v) => { const o = parseDT(v); return o ? new Date(toUTC(o)).getUTCDay() + 1 : null; });
    f("WEEKDAY", (v) => { const o = parseDT(v); return o ? (new Date(toUTC(o)).getUTCDay() + 6) % 7 : null; });
    f("DAYNAME", (v) => { const o = parseDT(v); return o ? DAYS[new Date(toUTC(o)).getUTCDay()] : null; });
    f("LAST_DAY", (v) => { const o = parseDT(v); return o ? fromUTC(Date.UTC(o.y, o.mo, 0), false) : null; });
    f("DATE_FORMAT", dateFormat);
    f("DATEDIFF", (a, b) => { const x = parseDT(a), y = parseDT(b); if (!x || !y) return null; return Math.round((Date.UTC(x.y, x.mo - 1, x.d) - Date.UTC(y.y, y.mo - 1, y.d)) / 86400000); });
    f("DATE_ADD", (v, iv) => addInterval(v, iv, 1));
    f("DATE_SUB", (v, iv) => addInterval(v, iv, -1));
    f("ADDDATE", (v, iv) => addInterval(v, typeof iv === "number" ? `${iv} DAY` : iv, 1));
    f("TIMESTAMPDIFF", (u, a, b) => {
      const x = parseDT(a), y = parseDT(b); if (!x || !y) return null; u = String(u).toUpperCase();
      if (u === "MONTH" || u === "YEAR" || u === "QUARTER") {
        let m = (y.y - x.y) * 12 + (y.mo - x.mo);
        const rest = (o) => ((o.d * 24 + o.h) * 60 + o.mi) * 60 + o.s;
        if (m > 0 && rest(y) < rest(x)) m--; if (m < 0 && rest(y) > rest(x)) m++;
        return u === "YEAR" ? Math.trunc(m / 12) : u === "QUARTER" ? Math.trunc(m / 3) : m;
      }
      const sec = { SECOND: 1, MINUTE: 60, HOUR: 3600, DAY: 86400, WEEK: 604800 }[u];
      return sec ? Math.trunc((toUTC(y) - toUTC(x)) / 1000 / sec) : null;
    });
    f("EXTRACT_PART", (u, v) => { const o = parseDT(v); if (!o) return null; return { YEAR: o.y, MONTH: o.mo, DAY: o.d, HOUR: o.h, MINUTE: o.mi, SECOND: o.s }[String(u).toUpperCase()] ?? null; });
    const now = () => { const d = new Date(); return fromUTC(d.getTime() - d.getTimezoneOffset() * 60000, true); };
    f("NOW", now); f("CURRENT_TIMESTAMP_FN", now);
    f("CURDATE", () => now().slice(0, 10));
    f("CONCAT", (...a) => (nul(...a) ? null : a.map(String).join("")));
    f("CONCAT_WS", (sep, ...a) => (sep === null ? null : a.filter((x) => x !== null && x !== undefined).map(String).join(sep)));
    f("LEFT", (s, n) => (nul(s, n) ? null : [...String(s)].slice(0, Math.max(0, n)).join("")));
    f("RIGHT", (s, n) => (nul(s, n) ? null : (n <= 0 ? "" : [...String(s)].slice(-n).join(""))));
    f("CHAR_LENGTH", (s) => (s === null ? null : [...String(s)].length));
    f("LENGTH", (s) => (s === null ? null : utf8len(s)));
    f("LPAD", (s, n, p) => { if (nul(s, n, p)) return null; s = [...String(s)]; if (s.length >= n) return s.slice(0, n).join(""); let pre = ""; while ([...pre].length < n - s.length) pre += p; return [...pre].slice(0, n - s.length).join("") + s.join(""); });
    f("RPAD", (s, n, p) => { if (nul(s, n, p)) return null; s = [...String(s)]; if (s.length >= n) return s.slice(0, n).join(""); let suf = ""; while ([...suf].length < n - s.length) suf += p; return s.join("") + [...suf].slice(0, n - s.length).join(""); });
    f("LOCATE", (sub, s, pos) => { if (nul(sub, s)) return null; const i = String(s).indexOf(String(sub), (pos || 1) - 1); return i + 1; });
    f("REPEAT", (s, n) => (nul(s, n) ? null : String(s).repeat(Math.max(0, n))));
    f("REVERSE", (s) => (s === null ? null : [...String(s)].reverse().join("")));
    f("ROUND", (x, d) => { if (x === null) return null; d = d || 0; const k = Math.pow(10, d); const r = Math.sign(x) * Math.round(Math.abs(x) * k + 1e-9) / k; return d <= 0 ? Math.round(r) : r; });
    f("INTDIV", (a, b) => (nul(a, b) || +b === 0 ? null : Math.trunc(a / b)));
    f("FLOOR", (x) => (x === null ? null : Math.floor(x)));
    f("CEIL", (x) => (x === null ? null : Math.ceil(x)));
    f("CEILING", (x) => (x === null ? null : Math.ceil(x)));
    f("POW", (a, b) => (nul(a, b) ? null : Math.pow(a, b)));
    f("POWER", (a, b) => (nul(a, b) ? null : Math.pow(a, b)));
    f("SQRT", (x) => (x === null || x < 0 ? null : Math.sqrt(x)));
    f("MOD", (a, b) => (nul(a, b) || +b === 0 ? null : a % b));
    f("SIGN", (x) => (x === null ? null : Math.sign(x)));
    f("TRUNCATE", (x, d) => { if (nul(x, d)) return null; const k = Math.pow(10, d); return Math.trunc(x * k) / k; });
    f("GREATEST", (...a) => (nul(...a) ? null : a.reduce((m, x) => (x > m ? x : m))));
    f("LEAST", (...a) => (nul(...a) ? null : a.reduce((m, x) => (x < m ? x : m))));
  }

  const api = { prepare, install, DOMAINS, split };
  if (typeof module !== "undefined" && module.exports) module.exports = api; else root.MySQLCompat = api;
})(typeof window !== "undefined" ? window : globalThis);
