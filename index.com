<!doctype html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover" />
<meta name="color-scheme" content="light" />
<link rel="icon" href="data:," />
<title>學習報告</title>
<style>
  * { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
  html, body { margin: 0; padding: 0; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "PingFang TC", "PingFang HK",
      "Microsoft JhengHei", "Noto Sans TC", sans-serif;
    background: #e8e8e6;
    color: #111;
  }
  button { font-family: inherit; cursor: pointer; }
  .view { display: none; }
  .view.active { display: block; }

  /* ============ 1. 溫習筆記頁（白底黑字，像 PDF） ============ */
  #study { padding: 28px 16px calc(40px + max(env(safe-area-inset-bottom, 0px), var(--bottom-padding, 0px))); }
  .paper {
    max-width: 920px; margin: 0 auto; background: #fff; color: #111;
    padding: 52px 60px 44px;
    box-shadow: 0 2px 6px rgba(0,0,0,.12), 0 18px 44px rgba(0,0,0,.14);
  }
  .paper .kicker {
    display: inline-block; background: #111; color: #fff;
    font-size: 13px; font-weight: 700; letter-spacing: .04em;
    padding: 4px 14px 4px 10px; margin-bottom: 26px;
  }
  .paper h1 {
    font-size: clamp(26px, 4.6vw, 38px); font-weight: 800; line-height: 1.25;
    margin: 0 0 8px; letter-spacing: .01em;
  }
  #secret-word { user-select: none; -webkit-user-select: none; touch-action: manipulation; }
  .paper .subtitle { font-size: 15px; color: #444; margin: 0 0 30px; }
  .rule-box {
    border: 1.5px solid #111; padding: 16px 20px; margin: 0 0 34px;
    font-size: 16px; line-height: 1.75;
  }
  .rule-box b { font-weight: 800; }
  .rule-box .steps { margin: 6px 0 0; padding-left: 22px; }
  .paper h2 {
    font-size: 19px; font-weight: 800; margin: 36px 0 6px;
    padding-bottom: 6px; border-bottom: 2px solid #111;
  }
  .paper h2:first-of-type { margin-top: 0; }
  .paper h3 { font-size: 15.5px; font-weight: 700; margin: 20px 0 8px; }
  .paper p { font-size: 15.5px; line-height: 1.8; margin: 8px 0; }
  .paper table { width: 100%; border-collapse: collapse; margin: 10px 0 16px; font-size: 15px; }
  .paper th, .paper td {
    border: 1px solid #999; padding: 9px 14px; text-align: left;
    line-height: 1.6; vertical-align: top;
  }
  .paper th { background: #efefef; font-weight: 700; }
  .paper td.word, .paper th.word { width: 30%; font-weight: 600; }
  .paper .u { text-decoration: underline; text-underline-offset: 3px; }
  .paper ul { margin: 8px 0 14px; padding-left: 24px; font-size: 15.5px; line-height: 1.85; }
  .trap { background: #f6f6f4; border: 1px solid #ccc; padding: 14px 20px; margin: 14px 0; }
  .trap p { margin: 5px 0; }
  .wrong { color: #b3261e; }
  .right { color: #146c2e; }
  .mnemonic { font-size: 15.5px; line-height: 1.85; margin: 10px 0; }
  .mnemonic b { background: #fff3b0; padding: 0 4px; font-weight: 700; }
  details.answers { margin-top: 14px; border-top: 1px solid #bbb; padding-top: 12px; }
  details.answers summary {
    font-size: 15px; font-weight: 700; cursor: pointer; min-height: 36px;
    display: flex; align-items: center;
  }
  details.answers ol { font-size: 15.5px; line-height: 1.9; padding-left: 24px; margin: 8px 0; }
  .paper .pageno { text-align: center; color: #777; font-size: 13px; margin-top: 44px; }
  @media (max-width: 640px) {
    #study { padding: 0 0 calc(24px + max(env(safe-area-inset-bottom, 0px), var(--bottom-padding, 0px))); background: #fff; }
    .paper { box-shadow: none; padding: 34px 20px 32px; }
    .paper table { font-size: 14px; }
    .paper th, .paper td { padding: 8px 10px; }
    .paper p, .paper ul, .mnemonic { font-size: 15px; }
  }

  /* ============ 2. 計算機（iOS 風格） ============ */
  #calc { background: #000; min-height: 100dvh; }
  .calc-wrap {
    max-width: 440px; margin: 0 auto; min-height: 100dvh;
    display: flex; flex-direction: column; justify-content: flex-end;
    padding: 18px 22px calc(26px + max(env(safe-area-inset-bottom, 0px), var(--bottom-padding, 0px)));
    position: relative;
  }
  .back-quiet {
    position: absolute; top: calc(14px + env(safe-area-inset-top, 0px)); left: 18px;
    background: none; border: none; color: #8e8e93; font-size: 15px;
    min-height: 40px; min-width: 64px; text-align: left; padding: 8px 4px;
  }
  .back-quiet:active { color: #fff; }
  .calc-display {
    color: #fff; text-align: right; font-weight: 300;
    font-size: 88px; line-height: 1.1; padding: 0 8px 14px;
    white-space: nowrap; overflow: hidden;
    font-variant-numeric: tabular-nums;
  }
  .calc-display.small { font-size: 62px; }
  .calc-display.xsmall { font-size: 46px; }
  .calc-grid {
    display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px;
  }
  .calc-btn {
    border: none; border-radius: 999px; aspect-ratio: 1 / 1;
    font-size: clamp(28px, 8vw, 36px); font-weight: 500;
    display: flex; align-items: center; justify-content: center;
    touch-action: manipulation; user-select: none; -webkit-user-select: none;
    transition: filter .08s ease, background .12s ease, color .12s ease;
  }
  .calc-btn:active { filter: brightness(1.55); }
  .calc-btn.num { background: #333; color: #fff; }
  .calc-btn.fn { background: #a5a5a5; color: #000; font-size: clamp(24px, 7vw, 32px); }
  .calc-btn.op { background: #ff9f0a; color: #fff; font-size: clamp(32px, 9vw, 42px); }
  .calc-btn.op.active-op { background: #fff; color: #ff9f0a; }
  .calc-btn.zero {
    grid-column: span 2; aspect-ratio: auto; justify-content: flex-start;
    padding-left: 34px;
  }

  /* ============ 3. 娛樂空間 / 維基頁（iOS 主畫面風格） ============ */
  .home {
    min-height: 100dvh; color: #fff; position: relative; overflow: hidden;
    background:
      radial-gradient(110% 70% at 85% -10%, rgba(255, 122, 89, .55), rgba(255,122,89,0) 55%),
      radial-gradient(90% 65% at -10% 30%, rgba(64, 110, 255, .6), rgba(64,110,255,0) 58%),
      radial-gradient(120% 80% at 60% 115%, rgba(150, 60, 220, .55), rgba(150,60,220,0) 60%),
      linear-gradient(165deg, #1b2a6b 0%, #3b2a7a 45%, #7a2a63 78%, #b03a4b 100%);
  }
  .home-inner {
    max-width: 760px; margin: 0 auto; min-height: 100dvh;
    display: flex; flex-direction: column;
    padding: calc(16px + env(safe-area-inset-top, 0px)) 22px
             calc(22px + max(env(safe-area-inset-bottom, 0px), var(--bottom-padding, 0px)));
  }
  .statusbar {
    display: flex; justify-content: space-between; align-items: center;
    font-size: 15px; font-weight: 600; padding: 2px 8px 0;
    text-shadow: 0 1px 4px rgba(0,0,0,.35);
  }
  .status-icons { display: flex; align-items: center; gap: 7px; }
  .home-nav { display: flex; justify-content: space-between; margin-top: 14px; }
  .home-nav button {
    background: rgba(255,255,255,.18); color: #fff; border: none;
    border-radius: 999px; font-size: 13.5px; font-weight: 600;
    min-height: 38px; padding: 8px 16px;
    backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px);
  }
  .home-nav button:active { background: rgba(255,255,255,.34); }
  .home-date { margin: 30px 6px 4px; text-shadow: 0 1px 6px rgba(0,0,0,.35); }
  .home-date .dow { font-size: 17px; font-weight: 600; opacity: .92; }
  .home-date .big { font-size: 44px; font-weight: 800; line-height: 1.15; letter-spacing: .01em; }
  .app-grid {
    display: grid; grid-template-columns: repeat(4, 1fr);
    gap: 30px 14px; margin-top: 34px; padding: 0 4px;
  }
  @media (min-width: 700px) {
    .app-grid { gap: 38px 22px; }
  }
  .app {
    display: flex; flex-direction: column; align-items: center; gap: 7px;
    text-decoration: none; color: #fff; min-height: 44px;
    touch-action: manipulation;
  }
  .app .icon {
    width: clamp(62px, 16vw, 84px); height: clamp(62px, 16vw, 84px);
    border-radius: 23%;
    display: flex; align-items: center; justify-content: center;
    box-shadow: 0 6px 18px rgba(0,0,0,.32), inset 0 1px 0 rgba(255,255,255,.28);
    overflow: hidden; position: relative; flex: none;
    transition: transform .1s ease, filter .1s ease;
  }
  .app:active .icon { transform: scale(.92); filter: brightness(.85); }
  .app .name {
    font-size: 12.5px; font-weight: 500; text-align: center; line-height: 1.25;
    text-shadow: 0 1px 5px rgba(0,0,0,.55); white-space: nowrap;
    letter-spacing: -.01em;
  }
  @media (min-width: 700px) { .app .name { font-size: 13.5px; } }
  .app .icon svg { width: 72%; height: 72%; display: block; }
  .icon-douyin { background: #0a0a12; }
  .icon-bilibili { background: linear-gradient(160deg, #ff8fb3, #fb7299 60%, #f45b8c); }
  .icon-fotmob { background: linear-gradient(160deg, #12c46a, #009444 65%, #007a37); }
  .icon-badminton { background: linear-gradient(160deg, #22b8e6, #0b7fc4 65%, #075e9e); }
  .icon-crazy { background: linear-gradient(160deg, #8b3dff, #5b21d6 65%, #4310a8); }
  .icon-google { background: #fff; }
  .icon-baidu { background: #fff; }
  .icon-muse { background: linear-gradient(155deg, #2b2b33, #000 70%); }
  .icon-wiki { background: linear-gradient(170deg, #ffffff, #e9e9ec); }
  .home-spacer { flex: 1; }
  .page-dots { display: flex; justify-content: center; gap: 8px; margin: 30px 0 14px; }
  .page-dots span { width: 8px; height: 8px; border-radius: 50%; background: rgba(255,255,255,.45); }
  .page-dots span.on { background: #fff; }
  .dock {
    background: rgba(255,255,255,.22); border-radius: 30px;
    backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px);
    display: flex; justify-content: space-around; align-items: center;
    padding: 14px 10px; gap: 8px;
  }
  .dock .app .name { display: none; }
  .dock .app .icon { width: clamp(56px, 14vw, 72px); height: clamp(56px, 14vw, 72px); }

  /* 維基百科單獨頁：只有一個圖示 */
  #wiki .app-grid { grid-template-columns: repeat(4, 1fr); }
</style>
</head>
<body>

<!-- ================= 1. 溫習筆記 ================= -->
<section id="study" class="view active" aria-label="英文 Connectives 溫習">
  <div class="paper">
    <span class="kicker">1. Using connectives</span>
    <h1>英文 <span id="secret-word">Connectives</span> 溫習</h1>
    <p class="subtitle">中二英文 · 第一學期溫習筆記 · 結果 / 目的 / 原因 / 補充 / 對比</p>

    <div class="rule-box">
      <b>做題兩步：</b>
      <ol class="steps">
        <li>先看兩句之間的<b>關係</b>：結果、目的、原因、補充，還是對比？</li>
        <li>再看連接詞後面接<b>完整句子</b>（主語 + 動詞），還是<b>名詞短語</b>（名詞 / -ing）？</li>
      </ol>
    </div>

    <h2>1.1 Showing a result and a purpose（結果與目的）</h2>
    <table>
      <tr><th>Result（結果）</th><th>Purpose（目的）</th></tr>
      <tr>
        <td>so<br>as a result<br>consequently<br>therefore</td>
        <td>so that</td>
      </tr>
    </table>
    <table>
      <tr><th class="word">連接詞</th><th>例句</th></tr>
      <tr><td class="word">so</td><td>Eric ate too much, <span class="u">so</span> he felt sick.</td></tr>
      <tr><td class="word">as a result</td><td>Sam felt tired. <span class="u">As a result</span>, he took a nap.</td></tr>
      <tr><td class="word">consequently</td><td>I got up late. <span class="u">Consequently</span>, I missed the bus.</td></tr>
      <tr><td class="word">therefore</td><td>Jo apologised. <span class="u">Therefore</span>, she wasn’t punished.</td></tr>
      <tr><td class="word">so that</td><td>I invited Sue <span class="u">so that</span> you could meet her.</td></tr>
    </table>
    <p class="mnemonic"><b>so</b> = 「所以」（已經發生的結果）；<b>so that</b> = 「為了」（想達到的目的，後面常用 can / could）。</p>
    <div class="trap">
      <p><span class="wrong">✗</span> My dad was terribly sick, <span class="u">so that</span> he gave me all his money.</p>
      <p><span class="right">✓</span> My dad was terribly sick, <span class="u">so</span> he gave me all his money.</p>
    </div>

    <h2>1.2 Showing a reason（原因）</h2>
    <table>
      <tr><th>+ a clause（完整句子）</th><th>+ a noun phrase（名詞短語）</th></tr>
      <tr>
        <td>because<br>since<br>as</td>
        <td>because of<br>due to<br>owing to</td>
      </tr>
    </table>
    <table>
      <tr><th class="word">連接詞</th><th>例句</th></tr>
      <tr><td class="word">because</td><td>We are having a party <span class="u">because</span> it is Mum’s birthday.</td></tr>
      <tr><td class="word">since</td><td>Everyone is staying indoors tonight <span class="u">since</span> there is a big thunderstorm outside.</td></tr>
      <tr><td class="word">as</td><td>Tim joined a gym <span class="u">as</span> he wanted to get fit.</td></tr>
      <tr><td class="word">because of</td><td>They like the drama series <span class="u">because of</span> the exciting storyline.</td></tr>
      <tr><td class="word">owing to</td><td><span class="u">Owing to</span> bad weather, I missed my flight to London.</td></tr>
      <tr><td class="word">due to</td><td>He was late for school <span class="u">due to</span> the traffic jam in Sheung Shui.</td></tr>
    </table>
    <div class="trap">
      <p><span class="wrong">✗</span> She is famous <span class="u">because</span> her beauty. → <span class="right">✓</span> She is famous <span class="u">because of</span> her beauty.</p>
      <p><span class="wrong">✗</span> He failed <span class="u">due to</span> he was lazy. → <span class="right">✓</span> He failed <span class="u">since</span> he was lazy.</p>
    </div>

    <h2>1.3 Making an additional point（補充）</h2>
    <table>
      <tr><th>Pair（成對使用）</th><th>Non-pair（單獨使用）</th></tr>
      <tr>
        <td>not only … but also<br>both … and</td>
        <td>also<br>besides<br>in addition</td>
      </tr>
    </table>
    <table>
      <tr><th class="word">連接詞</th><th>例句</th></tr>
      <tr><td class="word">not only … but also</td><td>Today it is <span class="u">not only</span> wet <span class="u">but also</span> windy.</td></tr>
      <tr><td class="word">both … and</td><td>Alex likes <span class="u">both</span> literature <span class="u">and</span> science.</td></tr>
      <tr><td class="word">also</td><td>Jenny behaves badly. She is <span class="u">also</span> very rude.</td></tr>
      <tr><td class="word">besides</td><td>I can’t afford this dress. <span class="u">Besides</span>, I don’t like it.</td></tr>
      <tr><td class="word">in addition</td><td>The journey is long. <span class="u">In addition</span>, it’s very tough.</td></tr>
    </table>
    <p class="mnemonic"><b>both … and</b> 連接兩個主語 → 動詞用<b>複數</b>：Both the movie and the play <span class="u">were</span> good.<br>
    <b>not only … but also</b> 連接兩個主語 → 動詞跟<b>第二個</b>主語：Not only the movie but also the play <span class="u">was</span> good.</p>

    <h2>1.4 Showing a contrast (1)（對比一）</h2>
    <table>
      <tr><th>+ a clause（完整句子）</th><th>轉折（新一句）</th></tr>
      <tr>
        <td>although<br>even though（語氣最強）<br>though（較口語）</td>
        <td>however<br>nonetheless</td>
      </tr>
    </table>
    <table>
      <tr><th class="word">連接詞</th><th>例句</th></tr>
      <tr><td class="word">although / even though / though</td><td><span class="u">Although</span> he has got a good job now, he still complains.</td></tr>
      <tr><td class="word">however</td><td>The meal was tasty. <span class="u">However</span>, it made me ill.</td></tr>
      <tr><td class="word">nonetheless</td><td>Candy eats a lot. <span class="u">Nonetheless</span>, she stays slim.</td></tr>
    </table>
    <div class="trap">
      <p><b>不要用 although … but：</b></p>
      <p><span class="wrong">✗</span> <span class="u">Although</span> she is young, <span class="u">but</span> she knows many things.</p>
      <p><span class="right">✓</span> <span class="u">Although</span> she is young, she knows many things.</p>
    </div>

    <h2>1.5 Showing a contrast (2)（對比二）</h2>
    <table>
      <tr><th>+ noun / -ing（名詞短語）</th><th>+ a clause（完整句子）</th></tr>
      <tr>
        <td>despite<br>in spite of</td>
        <td>despite the fact that<br>yet</td>
      </tr>
    </table>
    <table>
      <tr><th class="word">連接詞</th><th>例句</th></tr>
      <tr><td class="word">in spite of</td><td><span class="u">In spite of</span> the heavy rain, they went for a hike.</td></tr>
      <tr><td class="word">despite</td><td><span class="u">Despite</span> feeling tired, Sam finished his task seamlessly.</td></tr>
      <tr><td class="word">despite the fact that</td><td><span class="u">Despite the fact that</span> she studied hard, she failed the test.</td></tr>
      <tr><td class="word">yet</td><td>The phone is very old, <span class="u">yet</span> it still works perfectly.</td></tr>
    </table>
    <div class="trap">
      <p><b>沒有 “despite of”；despite / in spite of 後面不能直接接完整句子：</b></p>
      <p><span class="wrong">✗</span> In spite of he was sick, he went to school.</p>
      <p><span class="right">✓</span> <span class="u">Despite the fact that</span> he was sick, he went to school.</p>
      <p><span class="right">✓</span> <span class="u">In spite of</span> being sick, he went to school.</p>
    </div>

    <h2>Check your understanding!（練習）</h2>
    <ol style="font-size:15.5px; line-height:2; padding-left:24px; margin:10px 0;">
      <li>I was lost, ______ I bought a street map. (so / so that)</li>
      <li>He cried ______ he was sad. (because / because of)</li>
      <li>______ heavy rain, he got wet. (Due to / Since)</li>
      <li>______ John ______ Mary are clever. (both … and / not only … but also)</li>
      <li>Although he is strong, ______ he cannot pull out the sword. (but / ×)</li>
      <li>The idea is fine. ______, the idea is costly. (However / Although)</li>
      <li>______ the bad weather, the outdoor concert was not cancelled. (In spite of / Despite the fact that)</li>
      <li>She is afraid of heights, ______ she decided to go skydiving. (despite / yet)</li>
    </ol>
    <details class="answers">
      <summary>查看答案</summary>
      <ol>
        <li><b>so</b> — 迷路是原因，買地圖是結果。</li>
        <li><b>because</b> — 後面是完整句子 he was sad。</li>
        <li><b>Due to</b> — 後面是名詞短語 heavy rain。</li>
        <li><b>Both … and</b> — 動詞 are 是複數。</li>
        <li><b>×</b> — although 不能配 but。</li>
        <li><b>However</b> — 新一句開頭表轉折。</li>
        <li><b>In spite of</b> — 後面是名詞短語 the bad weather。</li>
        <li><b>yet</b> — 前後兩個完整句子表對比。</li>
      </ol>
    </details>

    <p class="pageno">— 1 —</p>
  </div>
</section>

<!-- ================= 2. 計算機 ================= -->
<section id="calc" class="view" aria-label="計算機">
  <div class="calc-wrap">
    <button class="back-quiet" data-nav="study" aria-label="返回溫習頁">‹ 溫習</button>
    <div class="calc-display" id="calc-display">0</div>
    <div class="calc-grid" id="calc-grid">
      <button class="calc-btn fn" data-key="ac" id="btn-ac">AC</button>
      <button class="calc-btn fn" data-key="neg">+/−</button>
      <button class="calc-btn fn" data-key="pct">%</button>
      <button class="calc-btn op" data-key="div" aria-label="除">÷</button>

      <button class="calc-btn num" data-key="7">7</button>
      <button class="calc-btn num" data-key="8">8</button>
      <button class="calc-btn num" data-key="9">9</button>
      <button class="calc-btn op" data-key="mul" aria-label="乘">×</button>

      <button class="calc-btn num" data-key="4">4</button>
      <button class="calc-btn num" data-key="5">5</button>
      <button class="calc-btn num" data-key="6">6</button>
      <button class="calc-btn op" data-key="sub" aria-label="減">−</button>

      <button class="calc-btn num" data-key="1">1</button>
      <button class="calc-btn num" data-key="2">2</button>
      <button class="calc-btn num" data-key="3">3</button>
      <button class="calc-btn op" data-key="add" aria-label="加">+</button>

      <button class="calc-btn num zero" data-key="0">0</button>
      <button class="calc-btn num" data-key="dot">.</button>
      <button class="calc-btn op" data-key="eq" aria-label="等於">=</button>
    </div>
  </div>
</section>

<!-- ================= 3. 娛樂空間 ================= -->
<section id="fun" class="view home" aria-label="娛樂空間">
  <div class="home-inner">
    <div class="statusbar">
      <span class="clock">9:41</span>
      <span class="status-icons" aria-hidden="true">
        <svg width="18" height="12" viewBox="0 0 18 12" fill="#fff"><rect x="0" y="7" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.5" width="3" height="9.5" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1" opacity=".45"/></svg>
        <svg width="17" height="12" viewBox="0 0 17 12" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"><path d="M1.5 4.2a10 10 0 0 1 14 0"/><path d="M4 7a6.4 6.4 0 0 1 9 0"/><circle cx="8.5" cy="10" r="1.3" fill="#fff" stroke="none"/></svg>
        <svg width="27" height="13" viewBox="0 0 27 13"><rect x=".7" y=".7" width="21" height="11.6" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="1.1"/><rect x="2.4" y="2.4" width="15" height="8.2" rx="1.8" fill="#fff"/><path d="M24.6 4.4v4.2a2.3 2.3 0 0 0 0-4.2z" fill="#fff" fill-opacity=".55"/></svg>
      </span>
    </div>
    <div class="home-nav">
      <button data-nav="calc">‹ 計算機</button>
      <button data-nav="study">溫習頁</button>
    </div>
    <div class="home-date">
      <div class="dow" data-date-dow>星期三</div>
      <div class="big" data-date-big>12月30日</div>
    </div>

    <div class="app-grid">
      <a class="app" href="https://www.douyin.com" target="_blank" rel="noopener">
        <span class="icon icon-douyin">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <path d="M40 8v30.5a10.5 10.5 0 1 1-7.4-9.9" fill="none" stroke="#25f4ee" stroke-width="6.5" stroke-linecap="round" transform="translate(-2.4 1.6)"/>
            <path d="M40 8v30.5a10.5 10.5 0 1 1-7.4-9.9" fill="none" stroke="#fe2c55" stroke-width="6.5" stroke-linecap="round" transform="translate(2.4 -1.2)"/>
            <path d="M40 8v30.5a10.5 10.5 0 1 1-7.4-9.9" fill="none" stroke="#fff" stroke-width="6.5" stroke-linecap="round"/>
            <path d="M40 8c1.2 6.8 5.4 11.4 12 12.6" fill="none" stroke="#fff" stroke-width="6.5" stroke-linecap="round"/>
          </svg>
        </span><span class="name">抖音</span>
      </a>

      <a class="app" href="https://www.bilibili.com" target="_blank" rel="noopener">
        <span class="icon icon-bilibili">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <path d="M20 14l8 9M44 14l-8 9" stroke="#fff" stroke-width="4.6" stroke-linecap="round"/>
            <rect x="10" y="22" width="44" height="32" rx="9" fill="#fff"/>
            <circle cx="24" cy="36" r="3.4" fill="#fb7299"/>
            <circle cx="40" cy="36" r="3.4" fill="#fb7299"/>
            <path d="M26 46c2 2 4 3 6 3s4-1 6-3" fill="none" stroke="#fb7299" stroke-width="3.4" stroke-linecap="round"/>
          </svg>
        </span><span class="name">Bilibili</span>
      </a>

      <a class="app" href="https://www.fotmob.com" target="_blank" rel="noopener">
        <span class="icon icon-fotmob">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <circle cx="32" cy="32" r="21" fill="#fff"/>
            <path d="M32 21l8.5 6.2-3.2 10H26.7l-3.2-10z" fill="#009444"/>
            <path d="M32 11v10M51 25.5l-10.5 1.7M44 49l-6.8-11.8M20 49l6.8-11.8M13 25.5l10.5 1.7" stroke="#009444" stroke-width="3.2" stroke-linecap="round"/>
          </svg>
        </span><span class="name">FotMob</span>
      </a>

      <a class="app" href="https://www.badmintoncn.com" target="_blank" rel="noopener">
        <span class="icon icon-badminton">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <g stroke="#fff" stroke-width="3.4" stroke-linecap="round">
              <path d="M24 40L12 14M29 42L24 12M34 42l2-30M39 40l10-25"/>
              <path d="M14.5 26h34" stroke-width="2.6" opacity=".75"/>
            </g>
            <path d="M20 42h23l-2.4 8a10 10 0 0 1-18.2 0z" fill="#fff"/>
            <path d="M20.8 47.5h21.4" stroke="#0b7fc4" stroke-width="2.8"/>
          </svg>
        </span><span class="name">中羽在線</span>
      </a>

      <a class="app" href="https://www.crazygames.com" target="_blank" rel="noopener">
        <span class="icon icon-crazy">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <path d="M18 24h28a12 12 0 0 1 11.6 15.2l-1.7 6A7 7 0 0 1 44.4 49l-4.2-4.4H23.8L19.6 49a7 7 0 0 1-11.5-3.8l-1.7-6A12 12 0 0 1 18 24z" fill="#fff"/>
            <path d="M21 31v10M16 36h10" stroke="#5b21d6" stroke-width="4" stroke-linecap="round"/>
            <circle cx="43" cy="33" r="3" fill="#ffcf3f"/>
            <circle cx="49.5" cy="39.5" r="3" fill="#ff5c8a"/>
          </svg>
        </span><span class="name">CrazyGames</span>
      </a>

      <a class="app" href="https://www.google.com" target="_blank" rel="noopener">
        <span class="icon icon-google">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <path d="M54.5 32.6c0-2-.2-3.9-.6-5.7H32v10.8h12.7a10.9 10.9 0 0 1-4.7 7.1v5.9h7.6c4.5-4.1 6.9-10.2 6.9-18.1z" fill="#4285f4"/>
            <path d="M32 55c6.4 0 11.7-2.1 15.6-5.7L40 43.4c-2.1 1.4-4.9 2.3-8 2.3-6.1 0-11.3-4.1-13.2-9.7H11v6.1C14.9 50 23 55 32 55z" fill="#34a853"/>
            <path d="M18.8 36a14.4 14.4 0 0 1 0-8V21.9H11a24 24 0 0 0 0 20.2z" fill="#fbbc05"/>
            <path d="M32 18.3c3.5 0 6.6 1.2 9 3.5l6.7-6.7C43.7 11.3 38.4 9 32 9c-9 0-17.1 5-21 12.9l7.8 6.1C20.7 22.4 25.9 18.3 32 18.3z" fill="#ea4335"/>
          </svg>
        </span><span class="name">Google</span>
      </a>

      <a class="app" href="https://www.baidu.com" target="_blank" rel="noopener">
        <span class="icon icon-baidu">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <g fill="#306eff">
              <ellipse cx="19" cy="24" rx="5.4" ry="8" transform="rotate(-18 19 24)"/>
              <ellipse cx="30" cy="17" rx="5.6" ry="8.4" transform="rotate(-5 30 17)"/>
              <ellipse cx="41.5" cy="18.5" rx="5.4" ry="8" transform="rotate(10 41.5 18.5)"/>
              <ellipse cx="50" cy="27" rx="4.8" ry="7" transform="rotate(24 50 27)"/>
              <path d="M32 31c8.6 0 16 6.8 16 14 0 5.4-4.6 8.6-9.6 7.6-2.2-.5-4-1-6.4-1s-4.2.5-6.4 1C20.6 53.6 16 50.4 16 45c0-7.2 7.4-14 16-14z"/>
            </g>
            <circle cx="42.5" cy="40" r="3" fill="#de0f17"/>
          </svg>
        </span><span class="name">百度</span>
      </a>

      <a class="app" href="https://muse.ai" target="_blank" rel="noopener">
        <span class="icon icon-muse">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <defs>
              <linearGradient id="muse-g" x1="0" y1="0" x2="1" y2="1">
                <stop offset="0" stop-color="#ffd97a"/>
                <stop offset=".55" stop-color="#ff8a5c"/>
                <stop offset="1" stop-color="#c86bff"/>
              </linearGradient>
            </defs>
            <path d="M32 7c2.2 13.8 6.4 20.6 18 24-11.6 3.4-15.8 10.2-18 24-2.2-13.8-6.4-20.6-18-24 11.6-3.4 15.8-10.2 18-24z" fill="url(#muse-g)"/>
            <circle cx="47" cy="14" r="3.4" fill="#fff"/>
          </svg>
        </span><span class="name">Muse</span>
      </a>

      <a class="app" href="https://zh.wikipedia.org" target="_blank" rel="noopener">
        <span class="icon icon-wiki">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <circle cx="32" cy="30" r="19" fill="none" stroke="#9a9aa2" stroke-width="3"/>
            <path d="M14.5 22h35M14.5 38h35M32 11v38M21 15.5c-4 8.6-4 20.4 0 29M43 15.5c4 8.6 4 20.4 0 29" fill="none" stroke="#b9b9c0" stroke-width="2.4"/>
            <text x="32" y="39" text-anchor="middle" font-family="Georgia, 'Times New Roman', serif" font-size="24" font-weight="700" fill="#2b2b30">W</text>
          </svg>
        </span><span class="name">維基百科</span>
      </a>

      <a class="app" href="kfzb.app'' target="_blank" rel="noopener">
        <span class="icon" style="background:linear-gradient(160deg,#0a2a6b,#041e4d)">
          <svg viewBox="0 0 64 64" aria-hidden="true"><text x="32" y="41" text-anchor="middle" font-size="19" font-weight="700" fill="#fff">F+</text></svg>
        </span><span class="name">sports</span>
      </a>

      <a class="app" href="https://souju3.com/" target="_blank" rel="noopener">
        <span class="icon" style="background:linear-gradient(160deg,#e60012,#8f000b)">
          <svg viewBox="0 0 64 64" aria-hidden="true"><text x="32" y="41" text-anchor="middle" font-size="19" font-weight="700" fill="#fff">M+</text></svg>
        </span><span class="name">搜劇ai</span>
      </a>
    </div>

    <div class="home-spacer"></div>
    <div class="page-dots" aria-hidden="true"><span class="on"></span><span></span></div>
  </div>
</section>

<!-- ================= 4. 維基百科（只有一個圖示） ================= -->
<section id="wiki" class="view home" aria-label="維基百科">
  <div class="home-inner">
    <div class="statusbar">
      <span class="clock">9:41</span>
      <span class="status-icons" aria-hidden="true">
        <svg width="18" height="12" viewBox="0 0 18 12" fill="#fff"><rect x="0" y="7" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.5" width="3" height="9.5" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1" opacity=".45"/></svg>
        <svg width="17" height="12" viewBox="0 0 17 12" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"><path d="M1.5 4.2a10 10 0 0 1 14 0"/><path d="M4 7a6.4 6.4 0 0 1 9 0"/><circle cx="8.5" cy="10" r="1.3" fill="#fff" stroke="none"/></svg>
        <svg width="27" height="13" viewBox="0 0 27 13"><rect x=".7" y=".7" width="21" height="11.6" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="1.1"/><rect x="2.4" y="2.4" width="15" height="8.2" rx="1.8" fill="#fff"/><path d="M24.6 4.4v4.2a2.3 2.3 0 0 0 0-4.2z" fill="#fff" fill-opacity=".55"/></svg>
      </span>
    </div>
    <div class="home-nav">
      <button data-nav="calc">‹ 計算機</button>
      <button data-nav="study">溫習頁</button>
    </div>
    <div class="home-date">
      <div class="dow" data-date-dow>星期三</div>
      <div class="big" data-date-big>12月30日</div>
    </div>

    <div class="app-grid">
      <a class="app" href="https://zh.wikipedia.org" target="_blank" rel="noopener">
        <span class="icon icon-wiki">
          <svg viewBox="0 0 64 64" aria-hidden="true">
            <circle cx="32" cy="30" r="19" fill="none" stroke="#9a9aa2" stroke-width="3"/>
            <path d="M14.5 22h35M14.5 38h35M32 11v38M21 15.5c-4 8.6-4 20.4 0 29M43 15.5c4 8.6 4 20.4 0 29" fill="none" stroke="#b9b9c0" stroke-width="2.4"/>
            <text x="32" y="39" text-anchor="middle" font-family="Georgia, 'Times New Roman', serif" font-size="24" font-weight="700" fill="#2b2b30">W</text>
          </svg>
        </span><span class="name">維基百科</span>
      </a>
    </div>

    <div class="home-spacer"></div>
    <div class="page-dots" aria-hidden="true"><span class="on"></span></div>
  </div>
</section>

<script>
(function () {
  "use strict";

  var views = {
    study: document.getElementById("study"),
    calc: document.getElementById("calc"),
    fun: document.getElementById("fun"),
    wiki: document.getElementById("wiki")
  };
  var currentView = "study";

  function showView(name) {
    for (var k in views) views[k].classList.toggle("active", k === name);
    currentView = name;
    window.scrollTo(0, 0);
    document.body.style.background = name === "study" ? "#e8e8e6" : "#000";
    if (name === "fun" || name === "wiki") updateClock();
  }

  document.querySelectorAll("[data-nav]").forEach(function (btn) {
    btn.addEventListener("click", function () { showView(btn.getAttribute("data-nav")); });
  });

  /* ---- 隱藏入口：「Connectives」連點兩次（500ms 內） ---- */
  var secretWord = document.getElementById("secret-word");
  var lastTap = 0;
  secretWord.addEventListener("click", function () {
    var now = Date.now();
    if (now - lastTap <= 500) {
      lastTap = 0;
      showView("calc");
    } else {
      lastTap = now;
    }
  });

  /* ---- 主畫面時鐘與日期 ---- */
  function updateClock() {
    var d = new Date();
    var hh = d.getHours() % 12; if (hh === 0) hh = 12;
    var mm = String(d.getMinutes()).padStart(2, "0");
    document.querySelectorAll(".clock").forEach(function (el) { el.textContent = hh + ":" + mm; });
    var dows = ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"];
    document.querySelectorAll("[data-date-dow]").forEach(function (el) { el.textContent = dows[d.getDay()]; });
    document.querySelectorAll("[data-date-big]").forEach(function (el) {
      el.textContent = (d.getMonth() + 1) + "月" + d.getDate() + "日";
    });
  }
  updateClock();
  setInterval(updateClock, 20000);

  /* ---- 計算機 ---- */
  var display = document.getElementById("calc-display");
  var acBtn = document.getElementById("btn-ac");
  var current = "0";        // 目前輸入（原始字串，無千分位）
  var previous = null;      // 上一個數值
  var operator = null;      // 'add' | 'sub' | 'mul' | 'div'
  var waiting = false;      // 按了運算鍵，等下一個數
  var justEqual = false;    // 剛按了 =

  function formatNumber(str) {
    if (str === "錯誤") return str;
    var neg = str.charAt(0) === "-";
    var body = neg ? str.slice(1) : str;
    var parts = body.split(".");
    var intPart = parts[0];
    if (/^\d+$/.test(intPart) && intPart.length > 3) {
      intPart = intPart.replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }
    var out = (neg ? "-" : "") + intPart;
    if (parts.length > 1) out += "." + parts[1];
    return out;
  }

  function render() {
    var text = formatNumber(current);
    display.textContent = text;
    display.classList.toggle("small", text.length > 7 && text.length <= 10);
    display.classList.toggle("xsmall", text.length > 10);
    acBtn.textContent = (current !== "0" || operator) ? "C" : "AC";
    document.querySelectorAll(".calc-btn.op[data-key]").forEach(function (b) {
      b.classList.toggle("active-op", waiting && b.getAttribute("data-key") === operator);
    });
  }

  function compute(a, b, op) {
    var r;
    switch (op) {
      case "add": r = a + b; break;
      case "sub": r = a - b; break;
      case "mul": r = a * b; break;
      case "div": r = b === 0 ? NaN : a / b; break;
      default: r = b;
    }
    if (!isFinite(r) || isNaN(r)) return null;
    // 消除浮點誤差，最多 10 位有效數字
    r = parseFloat(r.toPrecision(10));
    return r;
  }

  function inputDigit(d) {
    if (current === "錯誤" || justEqual) {
      current = d; previous = null; operator = null; justEqual = false; waiting = false;
    } else if (waiting) {
      current = d; waiting = false;
    } else if (current === "0") {
      current = d;
    } else if (current.replace(/[-.]/g, "").length < 12) {
      current += d;
    }
    render();
  }

  function inputDot() {
    if (current === "錯誤" || justEqual) {
      current = "0."; previous = null; operator = null; justEqual = false; waiting = false;
    } else if (waiting) {
      current = "0."; waiting = false;
    } else if (current.indexOf(".") === -1) {
      current += ".";
    }
    render();
  }

  function setOperator(op) {
    if (current === "錯誤") return;
    justEqual = false;
    var value = parseFloat(current);
    if (operator && !waiting && previous !== null) {
      var r = compute(previous, value, operator);
      if (r === null) { current = "錯誤"; previous = null; operator = null; render(); return; }
      current = String(r);
      previous = r;
    } else {
      previous = value;
    }
    operator = op;
    waiting = true;
    render();
  }

  function pressEqual() {
    // 隱藏代碼：直接輸入數字再按 =
    if (!operator && previous === null && !waiting) {
      if (current === "201310") { resetCalc(); showView("fun"); return; }
      if (current === "456") { resetCalc(); showView("wiki"); return; }
    }
    if (operator && previous !== null) {
      var r = compute(previous, parseFloat(current), operator);
      if (r === null) {
        current = "錯誤";
      } else {
        current = String(r);
      }
      previous = null;
      operator = null;
      waiting = false;
      justEqual = true;
    }
    render();
  }

  function resetCalc() {
    current = "0"; previous = null; operator = null; waiting = false; justEqual = false;
    render();
  }

  function pressKey(key) {
    if (/^[0-9]$/.test(key)) { inputDigit(key); return; }
    switch (key) {
      case "dot": inputDot(); break;
      case "ac":
        if (current !== "0" && !waiting && !justEqual) {
          current = "0"; render();
        } else {
          resetCalc();
        }
        break;
      case "neg":
        if (current !== "0" && current !== "錯誤") {
          current = current.charAt(0) === "-" ? current.slice(1) : "-" + current;
          render();
        }
        break;
      case "pct":
        if (current !== "錯誤") {
          current = String(parseFloat((parseFloat(current) / 100).toPrecision(10)));
          render();
        }
        break;
      case "add": case "sub": case "mul": case "div":
        setOperator(key); break;
      case "eq": pressEqual(); break;
    }
  }

  document.getElementById("calc-grid").addEventListener("click", function (e) {
    var btn = e.target.closest("[data-key]");
    if (btn) pressKey(btn.getAttribute("data-key"));
  });

  document.addEventListener("keydown", function (e) {
    if (currentView !== "calc") return;
    var map = { "+": "add", "-": "sub", "*": "mul", "x": "mul", "/": "div",
                "=": "eq", "Enter": "eq", ".": "dot", "%": "pct", "Escape": "ac" };
    if (/^[0-9]$/.test(e.key)) { pressKey(e.key); }
    else if (map[e.key]) { e.preventDefault(); pressKey(map[e.key]); }
    else if (e.key === "Backspace") {
      e.preventDefault();
      if (!waiting && !justEqual && current.length > 1 && current !== "錯誤") {
        current = current.slice(0, -1);
        if (current === "-" || current === "") current = "0";
        render();
      } else if (!waiting) { current = "0"; render(); }
    }
  });

  render();
})();
</script>
</body>
</html>
