# Use Native Swift With Thin Node Backend

We will build the hackathon app as a native SwiftUI iPhone app backed by a thin Node/Express service. SwiftUI owns AI Mode, Google sign-in handoff, invoice preview, and local PDF generation; the backend owns OpenAI Realtime session minting, Google Calendar reads, and Gmail delivery so API keys and provider tokens stay off the client.

## Considered Options

- All-native iOS: simpler deployment, but riskier for API key handling and Gmail delivery.
- Web app/PWA: faster UI iteration, but weaker for the native voice-first iPhone demo and PDF preview feel.
- Full backend app: powerful, but too much infrastructure for the hackathon scope.

## Consequences

- The demo can feel fully native while keeping sensitive provider calls server-side.
- The backend must expose a small tool API for calendar matching, invoice email preparation, and Gmail delivery.
