# Encrypted rooms of Matrix

Rows PLT-308 to 311 and 326 of [platforms.md](platforms.md). Upstream runs mautrix on vodozemac; Blood has neither, so the two protocols are
written here on the curves, hashes and HKDF of `std.crypto`. Specifications: Olm v1 and Megolm v1 (matrix.org), client-server API "End-to-End Encryption".
This code has had no outside review.

**Switched off for now** (`E2EE_IS_READY` in `packages/platforms/matrix/config.blood`): a review found faults in it. Until they are mended a room with
encryption is told that this is not ported yet, whatever `MATRIX_E2EE_MODE` says.

## What a bot needs

| Part | For what | Where | Lines |
|---|---|---|---|
| AES-256 (CBC for messages, CTR for files) in bit planes, no table lookups | everything | `packages/olm/aes.blood` | 200 |
| Account: Ed25519 and Curve25519 identity, one-time keys, signatures over canonical JSON | be a device others can write to | `packages/olm/account.blood` | 180 |
| Olm v1: triple Diffie-Hellman, double ratchet, messages of type 0 and 1, late messages | take room keys, hand out room keys | `packages/olm/session.blood` | 320 |
| Megolm v1: ratchet of four parts, message, signature, shared and exported key | the messages of a room | `packages/olm/megolm.blood` | 230 |
| Files: AES-CTR, SHA-256 over the encrypted bytes | pictures, voice, documents | `packages/olm/file.blood` | 60 |
| Store: account, sessions, devices, outgoing room sessions, seen indexes | a restart | `packages/platforms/matrix/crypt_store.blood` | 100 |
| Device: key upload, one-time keys, device lists, claims, to-device events, room key requests | the traffic around it | `crypt_device.blood`, `crypt_receive.blood`, `crypt_send.blood` there | 620 |
| Cross-signing: recovery key, secret storage (HKDF, AES-CTR, HMAC), signature of the own device | Element shows the bot as verified | not built yet (PLT-310) | 300 |

## Rules

- Secrets are the account, both kinds of sessions and the seeds of the one-time keys. They lie in `<HERMES_HOME>/platforms/matrix/store/olm/keys.db` (SQLite,
  0600, folder 0700) and nowhere else, not encrypted again: whoever reads the folder also reads the access token. No error, log line or test output
  holds a key, a plaintext or a ratchet. The file of upstream (`crypto.db`, written by mautrix) is neither read nor changed.
- A message index is never used twice: the advanced session is written to the store before the message made with it leaves.
- A replay is refused: an Olm message key is used once; for Megolm the store remembers which event had an index, and another event with it is not shown.
- What is checked before anything is decrypted: version, MAC (constant time), for Megolm also the signature. A session that refused a message is unchanged.
- At most 2000 steps ahead in a chain, 40 kept keys of late messages for each chain, 5 receiving chains, 50 published one-time keys; a stranger's number never sets the size of an allocation.
- While encryption is on, a room with `m.room.encryption` never gets plaintext, also not when a key could not be handed out, and not when the room names an algorithm
  nobody here knows. The state once seen stays, a server cannot take it back. When the keys could not be set up, that room gets nothing (the bot goes on in
  the others in the optional mode, and does not start in the required one). Reactions are never encrypted; the server has to count them.
- A room key is taken only from an Olm message whose inner sender, recipient and recipient key fit, and only for the sender's device that sent it. One that
  somebody passes on is taken only when this bot asked for it, and only from the writer of the messages it opens.

## What is left out

Key backup on the server, emoji verification (SAS), dehydrated devices, libolm and mautrix stores (a bot that moves here is a new device and needs a
new access token), `MATRIX_E2EE_BACKEND` (there is one backend), Olm v2 and the drafts behind it. A broken Olm session is
not repaired with `m.dummy`; the next message of the other side begins a new one. Secrets are not wiped from memory after use: sessions are plain values here, not
`std.crypto.Secret`.

## For whoever sets it up

The access token has to belong to a device of its own, and that device is the bot for ever: a token of a device that Element uses is refused, because its keys are
known. With a password instead of a token `MATRIX_DEVICE_ID` has to be set, or every start is a new device. Without cross-signing (PLT-310) the bot shows as not verified.

## Proof

Known answers: AES from FIPS 197 and SP 800-38A, HKDF and the curves in `std.crypto`. Oracle: vodozemac 0.10.0, the version upstream pins. Recorded messages
from it are read here, and messages made here from fixed seeds were read by it; `packages/olm/oracle_tests.blood` holds both sides, and
`packages/olm/README.md` says how they were made.
