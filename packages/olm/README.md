# hermes.olm

Olm v1 and Megolm v1 in Blood: what a Matrix device needs to read and write encrypted rooms. Curves, hashes and HKDF come from `std.crypto`; AES-256
in CBC and CTR stands here, because `std.crypto` has it only inside AES-GCM. **This code has had no outside review.**

The package reads no file, asks no server and writes no log. Its caller stores what a call changed before the result leaves:
see [docs/port/matrix-encryption.md](../../docs/port/matrix-encryption.md).

| File | What |
|---|---|
| `aes.blood` | AES-256 in bit planes, CBC, CTR |
| `olm.blood` | the reasons of a refusal, message fields, signatures, canonical JSON |
| `account.blood` | the keys of the device and its one-time keys |
| `session.blood` | Olm: one device to another |
| `megolm.blood` | Megolm: one sender to a room |
| `file.blood` | files |

## The oracle

`oracle_tests.blood` holds a talk with vodozemac 0.10.0, the version upstream pins. Both sides took turns: vodozemac wrote, this package read it and
answered from fixed secrets, vodozemac read the answer and wrote again. So every recorded text of vodozemac is read here, and every text this package makes
is, byte for byte, one that vodozemac has read.

To make it again, take the wheel whose hash stands in upstream's `uv.lock` and use its `Account`, `Session`, `GroupSession` and `InboundGroupSession`. The fixed
secrets are 32 times the same byte: signing key 11, identity 22, one-time key 33, ratchet keys 44, 68 and 69, the own session 55 and 66, room key 77 (all hexadecimal).
