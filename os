<!DOCTYPE html>
<html lang="ja">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Flyer OS</title>

  <!-- React CDN -->
  <script crossorigin src="https://unpkg.com/react@18/umd/react.development.js"></script>
  <script crossorigin src="https://unpkg.com/react-dom@18/umd/react-dom.development.js"></script>

  <!-- Babel（JSX をブラウザで動かす） -->
  <script src="https://unpkg.com/@babel/standalone/babel.min.js"></script>

  <style>
    :root {
      --gaze-x: 0px;
      --gaze-y: 0px;
    }

    body {
      margin: 0;
      background: radial-gradient(circle at center, #02030a, #000000 85%);
      font-family: "Inter", sans-serif;
      color: #F5FAFF;
      overflow: hidden;
    }

    .flyer-container {
      position: fixed;
      inset: 0;
      display: grid;
      grid-template-areas:
        "left center right"
        "bottom bottom bottom";
      grid-template-columns: 1fr auto 1fr;
      grid-template-rows: 1fr auto;
      transform: translate(var(--gaze-x), var(--gaze-y));
      transition: transform 0.2s ease-out;
    }

    /* Core Ring */
    .core-ring {
      position: relative;
      width: 260px;
      height: 260px;
      z-index: 10;
    }

    .core-ring-inner,
    .core-ring-outer {
      position: absolute;
      inset: 0;
      margin: auto;
      border-radius: 50%;
      border: 2px solid rgba(200, 241, 255, 0.9);
      animation: core-breath 1.8s ease-in-out infinite;
    }

    .core-ring-outer {
      width: 100%;
      height: 100%;
      border-color: rgba(200, 241, 255, 0.15);
    }

    .core-ring-inner {
      width: 74%;
      height: 74%;
    }

    @keyframes core-breath {
      0% { transform: scale(1); }
      50% { transform: scale(1.022); }
      100% { transform: scale(1); }
    }

    /* Widgets */
    .widget {
      background: rgba(255, 255, 255, 0.08);
      padding: 18px 26px;
      border-radius: 16px;
      backdrop-filter: blur(14px);
      box-shadow: 0 0 28px rgba(180, 220, 255, 0.12);
      color: #F5FAFF;
    }

    .clock, .weather {
      font-size: 34px;
    }

    .memo {
      width: 380px;
      height: 260px;
      display: flex;
      flex-direction: column;
    }

    .memo-list {
      flex: 1;
      overflow-y: auto;
      margin-bottom: 12px;
    }

    .memo-item {
      padding: 6px 0;
      opacity: 0.95;
      font-size: 15px;
    }

    textarea {
      width: 100%;
      height: 70px;
      background: rgba(255,255,255,0.10);
      border: none;
      border-radius: 12px;
      padding: 12px;
      color: #F5FAFF;
      resize: none;
      outline: none;
      font-size: 15px;
    }

    /* Safety */
    .system-status {
      position: fixed;
      bottom: 20px;
      right: 20px;
      padding: 8px 14px;
      border-radius: 12px;
      font-size: 14px;
      opacity: 0.85;
      background: rgba(255,255,255,0.08);
      backdrop-filter: blur(10px);
    }

    .status-softlimit { color: #ffdd88; }
    .status-sandbox { color: #ff8888; }
  </style>
</head>

<body>
  <div id="root"></div>

  <script type="text/babel">

    function App() {
      const [emotion, setEmotion] = React.useState("Calm");
      const [safety, setSafety] = React.useState("Normal");
      const [time, setTime] = React.useState("");
      const [temp, setTemp] = React.useState("…");
      const [text, setText] = React.useState("");
      const [list, setList] = React.useState([]);

      /* Gaze */
      React.useEffect(() => {
        const handler = e => {
          const x = (e.clientX / window.innerWidth - 0.5) * 2;
          const y = (e.clientY / window.innerHeight - 0.5) * 2;
          document.documentElement.style.setProperty("--gaze-x", `${x}px`);
          document.documentElement.style.setProperty("--gaze-y", `${y}px`);
        };
        window.addEventListener("mousemove", handler);
        return () => window.removeEventListener("mousemove", handler);
      }, []);

      /* Clock */
      React.useEffect(() => {
        const update = () => {
          const d = new Date();
          setTime(
            `${String(d.getHours()).padStart(2, "0")}:${String(
              d.getMinutes()
            ).padStart(2, "0")}`
          );
        };
        update();
        const id = setInterval(update, 60000);
        return () => clearInterval(id);
      }, []);

      /* Weather */
      React.useEffect(() => {
        fetch(
          "https://api.open-meteo.com/v1/forecast?latitude=35.7&longitude=139.8&current_weather=true"
        )
          .then(r => r.json())
          .then(d => setTemp(`${d.current_weather.temperature}°`))
          .catch(() => setTemp("取得不可"));
      }, []);

      /* Memo */
      React.useEffect(() => {
        const saved = JSON.parse(localStorage.getItem("flyer-memo") || "[]");
        setList(saved);
      }, []);

      const saveMemo = () => {
        if (!text.trim()) return;
        const next = [...list, text.trim()];
        setList(next);
        localStorage.setItem("flyer-memo", JSON.stringify(next));
        setText("");
        setEmotion("Complete");
        setTimeout(() => setEmotion("Calm"), 1200);
      };

      return (
        <div className="flyer-container">

          <div className="widget weather" style={{ gridArea: "left" }}>
            {temp}
          </div>

          <div style={{ gridArea: "center" }}>
            <div
              className={`core-ring core-${emotion.toLowerCase()}`}
              onMouseEnter={() => setEmotion("Attentive")}
            >
              <div className="core-ring-inner" />
              <div className="core-ring-outer" />
            </div>
          </div>

          <div className="widget clock" style={{ gridArea: "right" }}>
            {time}
          </div>

          <div className="widget memo" style={{ gridArea: "bottom" }}>
            <div className="memo-list">
              {list.map((m, i) => (
                <div key={i} className="memo-item">{m}</div>
              ))}
            </div>

            <textarea
              value={text}
              onChange={e => {
                setText(e.target.value);
                setEmotion("Engaged");
              }}
              onKeyDown={e => {
                if (e.key === "Enter" && !e.shiftKey) {
                  e.preventDefault();
                  saveMemo();
                }
              }}
              placeholder="メモを入力…"
            />
          </div>

          <div className={`system-status status-${safety.toLowerCase()}`}>
            {safety}
          </div>
        </div>
      );
    }

    ReactDOM.createRoot(document.getElementById("root")).render(<App />);
  </script>
</body>
</html>
