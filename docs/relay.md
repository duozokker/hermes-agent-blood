# Relay

A relay lets one bot account serve several gateways. A connector, a program of its own, holds the bot's token; the gateway
dials out to it and gets only the messages that belong to it. Nothing has to be reachable from the internet on the gateway's
side. Hermes has no connector built in and no address of one: you name yours.

```sh
GATEWAY_RELAY_URL=wss://connector.example/relay
GATEWAY_RELAY_PLATFORMS=telegram,slack
GATEWAY_RELAY_ID=my-gateway
GATEWAY_RELAY_SECRET=…
```

The same settings exist in `config.yaml` as `gateway.relay_url`, `gateway.relay_platforms` and so on. The place decides what
happens to other channels:

- **In the environment** the relay is the only way in. Channels with a token of their own stay off, because a second way in
  would bring messages twice. `GATEWAY_RELAY_ALLOW_DIRECT_PLATFORMS=true` keeps them.
- **In `config.yaml`** the relay comes beside the channels you already have.

`platforms.relay.enabled: false` turns it off in both cases.

Without a secret, and with `gateway.idp.token_url` (and `client_id`, `client_secret`, `scope`) set, the gateway asks that
server for an identity token and the connector for a key at each start.

Who may write is decided by the connector: a message it hands over is from somebody the bot is bound to. For that reason a
scheduled job reaches only chats this gateway knows: the home channel, the channel directory and its own conversations.
A message is written to the store before the connector is told that it arrived, so one that a stopped gateway left comes again.
`hermes send` to a platform behind the relay is not ported yet.
