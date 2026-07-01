export function homePageHTML() {
  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Field Invoice Assistant Backend</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; margin: 0; background: #f4f5f7; color: #111; }
    main { max-width: 760px; margin: 0 auto; padding: 48px 20px; }
    h1 { font-size: 40px; margin: 0 0 10px; }
    p { color: #5f6368; font-size: 17px; line-height: 1.5; }
    section { background: white; border-radius: 10px; padding: 20px; margin-top: 18px; box-shadow: 0 8px 28px rgba(0,0,0,.06); }
    code, a { color: #0b7285; }
    ul { padding-left: 20px; line-height: 1.9; }
    .pill { display: inline-block; padding: 4px 9px; border-radius: 999px; background: #e6fcf5; color: #087f5b; font-weight: 700; font-size: 13px; }
  </style>
</head>
<body>
  <main>
    <p class="pill">Backend running</p>
    <h1>Field Invoice Assistant</h1>
    <p>This is the local API server. The frontend is the native iPhone app in Xcode, not a web page.</p>
    <section>
      <h2>Useful URLs</h2>
      <ul>
        <li><a href="/health">/health</a> - server status</li>
        <li><a href="/auth/google">/auth/google</a> - connect Google Calendar and Gmail</li>
        <li><code>POST /realtime/session</code> - mint an OpenAI Realtime session</li>
        <li><code>GET /calendar/recent</code> - read today's Google Calendar events after auth</li>
        <li><code>POST /gmail/send</code> - send an approved invoice email after auth</li>
      </ul>
    </section>
    <section>
      <h2>Run Native App</h2>
      <p>Generate the Xcode project from <code>ios/project.yml</code>, then run the app on an iPhone or simulator.</p>
    </section>
  </main>
</body>
</html>`;
}
