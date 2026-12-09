---
SWIP: <to be assigned>
title: Swarm Provider API — Storage Extension (site-funded batches)
author: Florian Glatz (@heckerhut)
discussions-to: https://discord.com/channels/799027393297514537/1239813439136993280
status: Draft
type: Standards Track
category: Interface
created: 2026-11-29
requires: <Swarm Provider API SWIP>
---

## Simple Summary

An extension to the [Swarm Provider API (`window.swarm`)](./swip-draft_provider_api.md)
that lets a website **fund storage for the user's own node**. The site learns
which address should own the batches it buys, hands the node a batch once it is
paid for, and optionally names a relay that pushes the node's chunks, so the
node needs no tokens at all. The user's node keeps owning the batch and signing
every stamp.

## Abstract

The core API keeps postage away from web pages on purpose: "dApps do not manage
batches", and a publish fails with `no-usable-stamps` when the node has none.
That is right for most sites. It leaves no way, though, for a storage provider to
give the user storage it paid for, say by card. Today the user has to hold xBZZ
and xDAI and buy a batch, or hand their content to the provider, who then
controls it.

This extension adds the missing handshake. It specifies:

- **`swarm_getStorageOwner`**: disclose the address that should own batches
  bought for this user at this origin. The site creates a batch with that
  `owner` and pays for it; the PostageStamp contract allows owner and payer to
  differ.
- **`swarm_addBatch`**: hand the node a batch the site paid for. The node checks
  on chain that it owns the batch and that the batch is funded, then uses it for
  publishing. An optional **relay** endpoint makes the node upload through the
  relay instead of pushing itself.
- **`swarm_getStorageStatus`**: report, for the batches this origin added, the
  space used, the expiry and the relay, so the site can show "2.1 GB of 7.7 GB
  used, paid until …".
- **`swarm_signIn`**: sign the user in to the site with the key that owns their
  storage. The implementation builds an [EIP-4361](https://eips.ethereum.org/EIPS/eip-4361)
  message bound to the requesting origin and signs it; it never signs data the
  page chose.

The user keeps the batch whatever the site does: the batch belongs to their key,
anyone can top it up, and the content stays theirs. With a relay, a node with no
tokens and no chequebook can publish on such a batch.

## Motivation

Storage on Swarm is prepaid in xBZZ, on Gnosis Chain, with gas in xDAI. Asking a
web user to hold two tokens on a chain they've never heard of, just to keep a
site or a set of files online, loses almost everyone. Storage providers can take
card payments and buy stamps for the user, but with the core API alone they can
only do it **custodially**: the provider owns the batch, so it signs the stamps,
so the user's content has to pass through the provider's node.

Swarm doesn't need that. A batch's owner and its payer are separate on chain, and
anyone can top up any batch. All that's missing is a consented way for the page
to learn the owner address and to hand the paid batch back. Two more gaps follow
from the same use case:

- **Pushing chunks costs bandwidth.** A node without a funded chequebook gets
  frozen out by peers once the free allowance is used up. The provider can run
  a **relay** that accepts chunks the node stamped itself, pushes them, and pays
  the network.
- **The site needs to know who the user is**, to attach the subscription to the
  right key across devices and visits. Signing in with the key that owns the
  storage makes that link without a password, and without the site learning
  anything it doesn't already have.

### Design Goals

- **The user owns the storage.** The node owns every batch and signs every
  stamp; no key leaves it. Leaving the provider leaves the data alive.
- **No new tokens for the user.** With a relay, a node with no xDAI, no xBZZ and
  no chequebook publishes on a batch it owns.
- **Consent and least disclosure.** The owner address is disclosed only with
  consent; app-scoped owner keys are preferred, so sites can't link the user.
- **No generic signer.** Sign-in signs a message the implementation built for
  this origin, never page-chosen bytes. A postage stamp signs a bare 32-byte
  digest, so a generic signer would let a page forge stamps.

## Specification

This document is an **extension**. It adds methods, error reasons, capability
fields and a permission tier to the core Swarm Provider API. It changes no core
semantics. An implementation of this extension MUST also conform to
the core specification.

### Feature Detection

An implementation of this extension MUST include the string `"storage"` in
`swarm_getCapabilities().features`:

```javascript
const caps = await window.swarm.getCapabilities()
if (caps.features?.includes('storage')) {
  // site-funded batches are available
}
```

`swarm_getCapabilities` is additionally extended with storage limits (see
[Limits](#limits)) and the identity modes the implementation can use as batch
owners:

```javascript
{
  // core fields …
  storageOwnerModes: string[],   // e.g. ["bee-wallet"] or ["app-scoped", "bee-wallet"]
}
```

`storageOwnerModes` uses the core [identity mode](./swip-draft_provider_api.md#identity-model)
names. `app-scoped` here means the node can stamp with the origin's app-scoped
key, which needs more than one stamping key in the node.

**`canPublish` with a relay.** A usable batch the origin added counts like any
other usable batch. With a relay, the node needs no chequebook and no tokens to
publish on it, since the relay pays for the push. It still needs a chain
connection to read and adopt the batch, so `canPublish` stays `false` for the
core reasons, `ultra-light-mode` included.

### Methods

#### `swarm_getStorageOwner`

Returns the address that should own batches the site buys for this user.

**Params:** None.

**Result:**

```javascript
{
  owner: string,          // EIP-55 checksummed address
  identityMode: string    // "app-scoped" or "bee-wallet"
}
```

- With `app-scoped`, the owner is a key dedicated to this origin. An
  implementation whose keys come from a recovery phrase SHOULD derive it like
  the core [app-scoped keys](./swip-draft_provider_api.md#deriving-app-scoped-keys),
  with the label `swarm-provider/storage-owner/v1\n` in place of
  `swarm-provider/publisher-key/v1\n` and `n = 0`, so restoring the phrase
  restores the ownership of the site's batches.
- With `bee-wallet`, the owner is the node's wallet; every site that asks sees
  the same address. The consent prompt SHOULD say so.
- The answer MUST be stable for an origin: a site that bought a batch for an
  owner relies on getting the same owner later.

**Errors:** `4001` (rejected), `4100` (`not_connected`).

---

#### `swarm_addBatch`

Hands the node a batch the site paid for.

**Params:**

```javascript
{
  batchId: string,   // 64 hex characters
  relay?: string     // "wss://…/chunks/stream", see Relays
}
```

**Result:**

```javascript
{
  added: true,
  batch: StorageBatch   // as in swarm_getStorageStatus
}
```

The implementation MUST, before using the batch:

1. read the batch from the PostageStamp contract and check that its owner is
   the address `swarm_getStorageOwner` discloses to **this origin**;
2. check that the batch is funded (not expired) and has a depth and bucket depth
   the node can stamp with;
3. if `relay` is given, check that it is a `wss:` URL (a `ws:` URL MAY be
   accepted for loopback hosts only, for testing);
4. check that the node doesn't hold the batch already, unless this origin
   added it. A batch the user bought, or one another origin added, is refused
   with the same `batch_in_use` answer, so the reply doesn't say whose it is.

It then registers the batch, remembers which origin added it, and uses it for
publishing by its own batch-selection policy. Adding a batch this origin added
before is not an error: the call updates the relay and returns `added: true`.
That is how a site changes its relay, or retries after the node didn't answer.

The implementation MUST NOT run these checks for an origin without the storage
grant. That origin gets the grant prompt first: a `not_batch_owner` answer
would otherwise tell it whether a batch belongs to the address the grant
protects.

**Prompt:** the first add of a batch MUST prompt ("*storage.example* added
7.7 GB of storage, paid until …, uploaded through *relay.storage.example*"),
whatever auto-approve says. Batch owners are public on chain, so a site with
auto-approve could otherwise watch for batches bought for the user and add one
another site paid for, before that site does. A re-add of a batch this origin
added MAY skip the prompt when auto-approve (storage) is on.

**Errors:**

| Code | `data.reason` | When |
|---|---|---|
| `-32602` | `invalid_batch_id` | Not 64 hex characters. |
| `-32602` | `batch_not_found` | No such batch on chain. |
| `-32602` | `not_batch_owner` | The batch exists but is owned by another address. |
| `-32602` | `batch_expired` | The batch's balance has run out. |
| `-32602` | `invalid_relay` | Not an acceptable relay URL. |
| `-32602` | `batch_in_use` | The node holds the batch already, and this origin didn't add it. |
| `-32602` | `limit_exceeded` | The origin has added `maxStorageBatchesPerOrigin` batches. |
| `4001` | | The user rejected the prompt. |
| `4100` | `not_connected`, `storage_not_granted` | |
| `4100` | `batch_not_approved` | A first add that no prompt answered. |
| `4900` | `node-stopped`, `node-not-ready` | The node can't read the chain now. |

---

#### `swarm_getStorageStatus`

Reports the batches this origin added.

**Params:** None.

**Result:**

```javascript
{
  batches: StorageBatch[]
}

// StorageBatch
{
  batchId: string,
  owner: string,
  depth: number,
  capacityBytes: number,       // effective capacity at the node's default redundancy
  usedBytes: number,           // chunks the node stamped with the batch × 4096, each chunk once
  fullness?: number,           // 0 to 1: how full the batch's fullest collision bucket is
  expiresAt: string | null,    // ISO 8601, at today's storage price; approximate
  relay: string | null,
  usable: boolean,             // the node would stamp with it now
  reason: string | null        // when not usable: "propagating", "expired", "full", "relay-unreachable", …
}
```

An origin sees only the batches it added. Expiry is an estimate: the storage
price can change, and the site may top the batch up.

`usedBytes` is what was stored: a chunk stamped again (a re-upload, a retry)
counts once. `fullness` is how close the batch is to full. A batch takes no new
chunks once any one of its collision buckets is full, so `fullness` reaches 1
before or after `usedBytes` reaches `capacityBytes`, depending on how the
chunks fell. One chunk in a fresh batch makes its bucket 1/2^(depth −
bucketDepth) full. A site SHOULD show `usedBytes` as the space used, and use
`fullness` to warn that the batch is nearly full. An implementation that can't
tell the bucket fill leaves `fullness` out.

`propagating` is a batch bought or added moments ago, which the network
learns of within about 70 seconds. It is not an error: a provider SHOULD
accept uploads with it, and a site can say the storage is being set up.

**Errors:** `4100` (`not_connected`, `storage_not_granted`).

---

#### `swarm_signIn`

Signs the user in to the site with the key that owns their storage.

**Params:**

```javascript
{
  nonce: string,            // from the site's server: at least 8 alphanumeric characters
  expirationTime?: string   // RFC 3339, optional
}
```

**Result:**

```javascript
{
  message: string,     // the EIP-4361 message that was signed
  signature: string,   // 65-byte EIP-191 signature, r ‖ s ‖ v, 0x-prefixed hex
  address: string      // the storage owner, EIP-55 checksummed
}
```

The implementation builds the message itself, as [EIP-4361](https://eips.ethereum.org/EIPS/eip-4361)
lays it out:

| Field | Value |
|---|---|
| `scheme` | omitted for `https`; otherwise the origin's scheme |
| `domain` | the requesting origin's host (and non-default port) |
| `address` | the storage owner for this origin |
| `statement` | `Sign in with the key that owns your Swarm storage.` (fixed) |
| `URI` | the requesting origin (`scheme://host[:port]`) |
| `Version` | `1` |
| `Chain ID` | `100` (Gnosis Chain, where batches live) |
| `Nonce` | `params.nonce` |
| `Issued At` | now, RFC 3339 UTC |
| `Expiration Time` | `params.expirationTime`, if given |
| `Resources` | `urn:swarm-provider:storage-owner` |

It signs the message with the storage-owner key using EIP-191 `personal_sign`.
Pages MUST NOT be able to choose any other field. The fixed resource lets a
server tell storage-owner sign-in apart from Ethereum-wallet SIWE, which signs
with a different key.

A server verifies the message as for any EIP-4361 sign-in:
- the domain and URI are its own origin;
- the nonce is one it issued and hasn't seen used;
- the message isn't too old;
- the signature recovers to `address`.

**Prompt:** each call MAY prompt ("Sign in to *storage.example* as …?"), unless
auto-approve (storage) is on.

**Errors:** `-32602` (`invalid_params` for a bad nonce or time), `4001`,
`4100` (`not_connected`, `storage_not_granted`).

### Relays

A relay is a server, run by the storage provider, that speaks the
`bee-chunk-stream-v1` WebSocket protocol on `/chunks/stream`. It takes
`PutRequest`s that carry **pre-signed stamps**, pushes the chunks into Swarm and
pays the network for it.

- **Signing stays with the user.** The node chunks, encrypts if asked, and
  stamps every chunk locally, as for a direct upload. Only the push is
  delegated. The relay can't stamp for the user: it has no owner key.
- **Per batch.** A batch added with a `relay` is uploaded through it. Other
  batches are pushed directly as before.
- **No silent fallback.** If the relay can't be reached, the implementation
  MUST NOT fall back to a direct push the node can't pay for. It retries with
  backoff, and reports `relay-unreachable` in the batch's status if that fails.
- **Durability.** An upload through a relay counts as complete once the relay
  reports it stored. Until relays can report that, it counts as complete once
  every chunk is acknowledged.
- **Relays see what they push.** A relay receives the chunks' content in
  transit. Content that should stay private SHOULD be uploaded encrypted, and
  implementations MAY encrypt by default for relay-backed batches.

### Limits

`swarm_getCapabilities().limits` is extended with:

| Limit | Recommended Default | Notes |
|---|---|---|
| `maxStorageBatchesPerOrigin` | 16 | Batches one origin may add. A further `swarm_addBatch` is `-32602 limit_exceeded`. |

### Permission Model

This extension adds one tier:

| Tier | Methods | Grant needed | Prompt |
|---|---|---|---|
| **Storage** | `swarm_getStorageOwner`, `swarm_getStorageStatus` | connection + storage grant | the first storage-tier call acquires the grant; then never |
| | `swarm_addBatch`, `swarm_signIn` | connection + storage grant | the first call acquires the grant; then per call, unless auto-approve (storage). Auto-approve never answers a batch's first add. |

- **Storage grant.** It is separate from the publish and feed grants. It
  discloses a stable owner address, and with `bee-wallet` one shared with other
  sites. On rejection, the method MUST reject with `4001`.
- **Permission manifests.** The core manifest's `storage` capability grants the
  connection, the storage grant and storage auto-approve in one step. A batch's
  first add still prompts.
- **Revocation.** On disconnect, or when only the storage grant is revoked, the
  batches the origin added stay with the node: the user owns them and the
  content on them. The implementation stops reporting them to the origin and
  SHOULD keep using them, and the user MAY remove them in the node's settings.
  It MUST keep recording which origin added them, so no other origin can add
  them, and move them to its relay, while the first is away. Once the origin is
  connected and granted storage again, `swarm_getStorageStatus` lists them
  again, and they count toward its limit.

## Rationale

### Why does the site pay and the user own?

That is what the contract already allows, and it gives the user what custodial
storage can't: the content stays theirs. If the site disappears, the batch
keeps running until its balance ends, and the user, or another provider, can
top it up. Nothing about the content depends on the site.

### Why must the batch's owner match the disclosed owner?

A node only stamps with batches it owns, so a batch owned by anyone else is
useless to it. Checking against the owner disclosed *to this origin*, not just
any key the node holds, means an origin can only add batches it was told to
buy. It can't make the node adopt and report a batch some other site set up.

### Why is the relay named in `swarm_addBatch`?

The site that pays for the batch also runs, or pays for, the relay that pushes
its chunks. Binding the relay to the batch keeps that pairing explicit, and lets
the prompt name who will see the chunks in transit. Other batches keep pushing
directly.

### Why can't a site add a batch the node already holds?

Adding a batch binds it to the relay the site names, and the relay sees every
chunk uploaded on it. If any site with the storage grant could add a batch the
node already holds, it could move the user's own uploads, or another
provider's, onto its relay. So only the origin that added a batch may add it
again, and a batch's first add always asks the user.

### Why does the implementation build the sign-in message?

A sign-in signature from the storage-owner key is worth a lot: that key owns the
user's batches. If a page could choose the signed text, it could choose text
that looks like a stamp digest, or like another site's sign-in. Fixing every
field except the nonce and an expiry makes the signature mean exactly one thing:
"this key signs in to this origin, now".

### Why a fixed statement?

So the page can't put words in the user's mouth. The prompt shows the
implementation's own text and the origin.

### Why Chain ID 100?

Batches, and so the owner's on-chain identity for this purpose, live on Gnosis
Chain. A server can reject a sign-in for any other chain as not meant for it.

## Backwards Compatibility

This extension adds methods and a feature string. Pages that don't use it are
unaffected. Implementations that don't implement it report no `"storage"`
feature; calls to its methods reject with `4200`.

## Security Considerations

- **Linkability.** With `bee-wallet`, every site that asks sees the same
  address and can link the user across sites, and to the node's on-chain
  history. Implementations SHOULD prefer `app-scoped` owners where they can
  stamp with them, and SHOULD say so in the prompt when they can't.
- **Relay trust.**
  - A relay can refuse, delay or drop chunks.
  - It can't alter them: chunks are content-addressed or signed.
  - It can't stamp new ones: it has no owner key.
  - It sees unencrypted content in transit.

  The batch's status makes a failing relay visible, and the content stays on
  the user's node, so it can be uploaded again.
- **Relay URLs from pages.** A page could name a hostile relay, so the prompt
  SHOULD show its host. `wss:` is required off loopback, so the relay's identity
  is checked by TLS.
- **Relay rebinding.** A batch stays bound to the relay of the origin that
  added it: other origins get `batch_in_use`, also while that origin is
  disconnected, and a first add always prompts. See
  [the rationale](#why-cant-a-site-add-a-batch-the-node-already-holds).
- **Owner probing.** `swarm_addBatch` reads a batch's owner only for an origin
  that holds the storage grant. Otherwise a site could test addresses against
  batches on chain and learn the owner without the grant's prompt.
- **No generic signing.** `swarm_signIn` signs only the message it built.
  Neither it nor any other method signs page-supplied bytes with the
  storage-owner key.
- **Batch exhaustion.** `maxStorageBatchesPerOrigin` bounds how many batches an
  origin can make the node track and check on chain.
- **Expiry.** A site that stops paying lets its batches expire, and content
  stamped only on them becomes unretrievable once that happens. Implementations
  SHOULD warn before a batch expires. They MAY offer to re-stamp pinned content
  onto another batch.

## Test Cases

### Feature Detection

- `swarm_getCapabilities().features` includes `"storage"`, and
  `storageOwnerModes` lists at least one mode, both before
  `swarm_requestAccess`.

### Storage Owner

- Two calls from the same origin return the same `owner`.
- With `app-scoped`, two origins get different owners.

### Adding a Batch

- A batch created with `owner = swarm_getStorageOwner().owner` and funded:
  `swarm_addBatch` returns `added: true`, and `swarm_getStorageStatus` lists it
  as usable.
- A batch owned by another address: `-32602 not_batch_owner`.
- An unknown batch ID: `-32602 batch_not_found`.
- A `relay` of `http://example.com/chunks/stream`: `-32602 invalid_relay`.
- A batch the node already holds that no origin added (the user's own):
  `-32602 batch_in_use`.
- A batch origin A added, added by origin B: `-32602 batch_in_use`, also after
  A is disconnected.
- Origin A adds its batch again with a new relay: `added: true`, and the status
  shows the new relay.
- With auto-approve (storage) on, a batch's first add still prompts.
- An origin without the storage grant calls `swarm_addBatch` with a batch owned
  by another address. It gets the grant prompt; rejecting it gives `4001`, not
  `not_batch_owner`.

### Publishing Through a Relay

- A node with no xDAI, no xBZZ and no chequebook adds a batch with a relay.
  `canPublish` becomes `true`. `swarm_publishData` succeeds, and the reference
  is retrievable from an unrelated node.
- With the relay unreachable, the upload does not complete, and the batch's
  status reports `relay-unreachable`. Nothing is pushed directly.

### Sign-In Message

Origin `https://storage.example`, owner key `0xac0974be…f2ff80` (the well-known
first test key of Foundry's anvil, address
`0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`), nonce `8f3a2c1d9e7b4a60`, issued
at `2026-11-29T12:00:00Z`. The message is these lines, joined by single line
feeds, with no trailing newline:

```
storage.example wants you to sign in with your Ethereum account:
0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266

Sign in with the key that owns your Swarm storage.

URI: https://storage.example
Version: 1
Chain ID: 100
Nonce: 8f3a2c1d9e7b4a60
Issued At: 2026-11-29T12:00:00Z
Resources:
- urn:swarm-provider:storage-owner
```

Its EIP-191 signature (deterministic, RFC 6979) is:

```
0xc89c8332bf0d94987fc1dc3490b18edac0ec4cf4ef96af01e29802fb3218d0ac
  6b86ccc92ae384d493018698ce7f2d54bf158ab8c1adc6f2ff3d62c5704c065c1c
```

## Implementation

In [Ant](https://github.com/freedom-hq/ant) v0.5.80:
- **Relay, server side:** freedom-hq/ant#352. Allowlisted batches, bee's full
  stamp check against the batch owner, per-batch limits and metering.
- **Relay upload mode in the node:** freedom-hq/ant#353.
- **Adopting a batch paid for the node** (`POST /v0/storage/connect`):
  freedom-hq/ant#354.
- **The relay checks that what it pushed is stored, and re-pushes what isn't:**
  freedom-hq/ant#355.

In Freedom Browser, solardev-xyz/freedom-browser#1416 (from #1405): the methods
and their prompts.

**A storage provider using them:** pinnow (card-paid storage for Freedom
users).

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
