# Google Chat

Create your own Google Cloud project and enable the Chat API. Configure the Chat app under **Google Chat API → Configuration**. For Pub/Sub, also enable the Pub/Sub API, create a topic and pull subscription, allow the Chat publisher to publish to the topic, and grant the subscriber service account access to that subscription.

Set `GOOGLE_CHAT_PROJECT_ID` and `GOOGLE_CHAT_SUBSCRIPTION_NAME` (the full `projects/P/subscriptions/S` path). For HTTP delivery, leave the subscription unset. Set `GOOGLE_CHAT_HTTP_EVENTS_URL` to the public HTTPS address ending in `/api/platforms/google_chat/events`, `GOOGLE_CHAT_HTTP_EVENTS_AUDIENCE` to the expected ID token audience (defaults to that URL), and `GOOGLE_CHAT_HTTP_EVENTS_SERVICE_ACCOUNT_EMAIL` to the comma-separated list of trusted sender emails. The gateway must proxy the callback to the bound loopback port and preserve the Authorization header and body.

Set `GOOGLE_CHAT_SERVICE_ACCOUNT_JSON` to a private key file path or inline service-account JSON in the selected profile. The gateway also accepts `service_account_json` in the platform configuration and falls back to `GOOGLE_APPLICATION_CREDENTIALS`. Its `GatewayCredentials` layer supplies `google_chat.Credentials.access_token()`. Other hosts must supply the Chat bot scope and, when pulling, the Pub/Sub scope. Discovery of application default credentials is still open. Keep each profile's credentials separate.

Use `google_chat.destination(chat, reply_to, metadata)` for scheduled sends. The adapter recognizes explicit thread metadata and avoids reusing the last interactive thread for a cron delivery. Use `google_chat.standalone(config, chat, text, thread_id)` for one service-account send without a listener.

## Registering a desktop OAuth client for file uploads

1. Configure the OAuth consent screen in your project and add your account as a test user if required.
2. In Google Cloud Console, open **APIs & Services → Credentials → Create credentials → OAuth client ID**. Choose **Desktop app**.
3. Download the client JSON. Keep it private and outside the checkout. Save it in the active profile as `google_chat_user_client_secret.json` with mode 0600.
4. Add your email to `GOOGLE_CHAT_ALLOWED_USERS`. In a direct message send `/setup-files start`. The app requests only `https://www.googleapis.com/auth/chat.messages.create` with PKCE. After consent the browser fails to load `http://localhost:1` as expected. Send `/setup-files` followed by the full redirect URL in the same private conversation within ten minutes.
5. Check status with `/setup-files` or disconnect with `/setup-files revoke`. Pending grants expire on restart. The app writes private files under `google_chat_user_tokens/` and supports the legacy single-user `google_chat_user_token.json`.

No registered client ships with the port. For file delivery, call `send_files_as` with the current turn's authenticated email. The kit adapter can also recover it from a reply to the original message. Without a bound sender it checks only the legacy token. The setup commands are available in Chat. CLI integration remains open.
