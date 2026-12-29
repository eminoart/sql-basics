(async function () {
  const $ = (id) => document.getElementById(id);
  const NAMES = { shop: "새싹마켓", bank: "다온은행", game: "별빛농장", civic: "푸른시" };
  const sqlBox = $("sql"), statusEl = $("status"), resultEl = $("result"), domainEl = $("domain");
  const setStatus = (t, cls) => { statusEl.textContent = t; statusEl.className = cls || ""; };
  let SQL, db, current = null;
  const cache = {};

  async function loadText(d) {
    if (!cache[d]) cache[d] = (await (await fetch(`data/mini/${d}_mini.sql`)).text()).replace(/^SET NAMES.*$/m, "");
    return cache[d];
  }
  async function open(d) {
    if (db) db.close();
    db = new SQL.Database();
    MySQLCompat.install(db);
    db.exec(await loadText(d));
    current = d; domainEl.value = d;
    showSchema();
  }
  function showSchema() {
    const r = db.exec("SELECT name FROM sqlite_master WHERE type='table' ORDER BY rowid");
    const tables = r.length ? r[0].values.map((v) => v[0]) : [];
    $("schema").innerHTML = tables.map((t) => {
      const cols = db.exec(`PRAGMA table_info(${t})`)[0].values.map((c) => `${c[1]} <span style="opacity:.7">${c[2]}</span>`).join(", ");
      const n = db.exec(`SELECT COUNT(*) FROM ${t}`)[0].values[0][0];
      return `<p><strong>${t}</strong> (${n}행): ${cols}</p>`;
    }).join("");
  }
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
  function fmt(v) {
    if (v === null) return '<td class="null">NULL</td>';
    if (typeof v === "number") {
      const s = Number.isInteger(v) ? String(v) : String(Math.round(v * 10000) / 10000);
      return `<td class="num">${s}</td>`;
    }
    if (v instanceof Uint8Array) return "<td>(바이너리)</td>";
    return `<td>${esc(v)}</td>`;
  }
  function render(res) {
    if (!res) { resultEl.innerHTML = ""; return; }
    const head = "<tr>" + res.columns.map((c) => `<th>${esc(c)}</th>`).join("") + "</tr>";
    const rows = res.values.slice(0, 1000).map((r) => "<tr>" + r.map(fmt).join("") + "</tr>").join("");
    resultEl.innerHTML = `<table><thead>${head}</thead><tbody>${rows}</tbody></table>`;
  }
  async function run() {
    const src = sqlBox.value;
    const p = MySQLCompat.prepare(src);
    if (p.use && p.use !== current && MySQLCompat.DOMAINS.includes(p.use)) await open(p.use);
    else if (!p.use && p.domain && p.domain !== current) await open(p.domain);
    if (!p.stmts.length) { setStatus("실행할 문장이 없습니다.", "err"); render(null); return; }
    const t0 = performance.now();
    try {
      let last = null, changed = 0;
      for (const s of p.stmts) {
        const st = db.prepare(s);
        try {
          const columns = st.getColumnNames();
          if (columns.length) {
            const values = [];
            while (st.step()) values.push(st.get());
            last = { columns, values };
          } else { st.step(); changed += db.getRowsModified(); }
        } finally { st.free(); }
      }
      const ms = Math.round(performance.now() - t0);
      if (last) {
        render(last);
        const n = last.values.length;
        setStatus(`${NAMES[current]} 작은 판 · ${n}행${n > 1000 ? "(1,000행까지만 보여 줌)" : ""} · ${ms}ms`, "ok");
      } else {
        render(null);
        setStatus(`실행했습니다. 바뀐 행 ${changed}개 · ${ms}ms`, "ok");
      }
      if (/^\s*(CREATE|DROP|ALTER)\b/im.test(src)) showSchema();
    } catch (e) {
      render(null);
      const m = e.message;
      let hint = "";
      if (/no such table/.test(m)) hint = ` — 표 이름과 위의 '회사 데이터'를 확인하세요(지금: ${NAMES[current]}). '표와 열 보기'에 표 목록이 있습니다.`;
      else if (/no such column/.test(m)) hint = " — 열 이름의 철자와 별칭 접두어를 확인하세요. '표와 열 보기'에 열 목록이 있습니다.";
      else if (/no such function|syntax error/.test(m)) hint = " — MySQL에서는 되는 문법이라면 이 연습장이 흉내 내지 못하는 것일 수 있습니다. 내 PC의 MySQL에서 실행해 보세요.";
      setStatus(`오류: ${m}${hint}`, "err");
    }
  }

  async function loadExercises() {
    try {
      const data = await (await fetch("data/exercises.json")).json();
      $("count").textContent = `${data.same}개`;
      $("verified").textContent = `쿼리 목록: 작은 판에서 ${data.compared_with}와 결과를 맞춰 본 ${data.total}개 가운데 ${data.same}개(${data.generated}).`;
      const titles = {"0": "실습 환경", "1": "테이블과 첫 쿼리", "2": "WHERE와 정렬", "3": "함수와 CASE", "4": "집계와 GROUP BY", "5": "JOIN", "6": "서브쿼리·WITH·집합 연산", "7": "윈도우 함수", "8": "SQLD 지도와 Oracle 첫 실행", "9": "데이터 모델링", "10": "Oracle로 익히는 SQL 활용", "11": "관리 구문", "12": "SQLD 실전 1회분", "13": "코딩테스트 풀이 루틴", "14": "유형별 실전 세트와 타이머 모의 코테", "15": "AI에게 SQL 맡기기", "16": "네 사람의 직무 과제", "17": "AI와 튜닝"};
      const want = +new URLSearchParams(location.search).get("ch") || 1;
      $("exlist").innerHTML = "";
      for (const c of data.chapters) {
        const det = document.createElement("details");
        if (c.ch === want) { det.open = true; setTimeout(() => { const s = $("exlist").closest(".side"); if (s && c.ch !== 1) s.scrollTop = det.offsetTop - s.offsetTop; }, 0); }
        det.innerHTML = `<summary>${c.ch}장 ${esc(titles[c.ch] || "")} <span class="chip">${c.items.length}</span></summary>`;
        c.items.forEach((it, i) => {
          const b = document.createElement("button");
          b.className = "ex";
          const first = it.sql.split("\n")[0].slice(0, 60);
          b.innerHTML = `${esc(it.note || first)}<br><small>${NAMES[it.domain]} · 작은 판 ${it.rows}행</small>`;
          b.onclick = async () => {
            document.querySelectorAll("button.ex.on").forEach((x) => x.classList.remove("on"));
            b.classList.add("on");
            sqlBox.value = it.sql;
            if (it.domain !== current) await open(it.domain);
            run();
          };
          det.appendChild(b);
        });
        $("exlist").appendChild(det);
      }
    } catch (e) { $("exlist").textContent = "쿼리 목록을 불러오지 못했습니다."; }
  }

  try {
    SQL = await initSqlJs({ locateFile: (f) => `vendor/${f}` });
    await open("shop");
    $("run").disabled = false;
    setStatus("준비됐습니다. 쿼리를 쓰고 실행을 누르세요.");
  } catch (e) { setStatus("엔진을 불러오지 못했습니다: " + e.message, "err"); }
  $("run").onclick = run;
  $("reset").onclick = async () => { await open(current || "shop"); setStatus("작은 판 데이터를 처음 상태로 되돌렸습니다."); render(null); };
  domainEl.onchange = async () => { await open(domainEl.value); setStatus(`${NAMES[current]} 작은 판으로 바꿨습니다.`); render(null); };
  sqlBox.addEventListener("keydown", (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === "Enter") { e.preventDefault(); run(); }
    if (e.key === "Tab") { e.preventDefault(); const s = sqlBox.selectionStart; sqlBox.setRangeText("  ", s, sqlBox.selectionEnd, "end"); }
  });
  loadExercises();
})();
