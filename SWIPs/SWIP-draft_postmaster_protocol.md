---
SWIP: <to be assigned>
title: "Postmaster Protocol"
author: sig (@significance)
status: Draft
type: Standards Track
category: Core
created: 2026-10-24
---

## Simple summary

The Postmaster Protocol allows users to buy postage stamps on any EVM compatible chain, called the **Postman Chain**. A **Postman** contract is deployed on any EVM compatible chain, and postmen offer stamps for sale there. These stamps are created on the **Postmaster Chain** in a **Postmaster** contract, which is an ordinary caller of the existing Postage Stamp contract, where funds are held, ready to purchase stamps automatically given a correct proof. 

Although these contracts could in theory be deployed on any pair of chains, in the first instance we will assume stamps will be sold on Ethereum L1 in a Postman contract, and that the Postmaster will operate the existing Postage Stamp contract on Gnosis Chain, where the redistribution game currently takes place.

At a high level, the system works as follows: a stamp purchase is initiated by placing the value of the stamp, plus a premium into escrow on the Postman Chain, having checked the offer is valid on the Postmaster Chain. The Postman then activates the offered stamp in the Postmaster contract. Prior to collecting payment, the Postman is incentivised to unlock the escrowed stamp purchase on the Postmaster Chain themselves, however, the proof is revealed publicly in calldata on the Postman Chain, so that it is possible for anyone, including the stamp purchaser, to transfer that proof over to the Postmaster Chain, activating the batch.

Any design that requires the ability to prove the state of one chain to another inherits a bridge: the Ethereum Economic Zone (EEZ), a trusted committee, a light client, or a rollup's native root. Each is a dependency with its own failure modes and its own tradeoffs. The protocol here in its purest form avoids diluting the buyer's trust path or complicating the implementation path by circumventing these issues entirely. There is no bridge in the Postmaster Protocol in its pure form: a Postman privately moves her own inventory between chains, on her own balance sheet, and the premium prices in each bridge's latency and risk. Where a bridge or similar facility is available, the protocol can be used as a starting point to establish a protocol that satisfies the peculiarities of that specific implementation. Some discussion of this is included.

The "tricks" used are threefold: first, the Postman must reveal, in calldata on the Postman Chain, the very secret that will unlock the stamp on the Postmaster Chain. It is therefore incumbent on the Postman to post the secret on the Postmaster Chain first, in order to avoid losing the reveal reward $K$ since, once they have unlocked the stamp payment on the Postman Chain, the secret will be publicly available and anyone is able to claim that reward; second, since trusted public and unauthenticated RPCs are readily available (or could be provided at low cost) and chain reads do not require native tokens on the Postmaster Chain, the end user need not have tokens or a wallet compatible with the Postmaster Chain under normal operation, and therefore no such friction is incurred in the user/developer experience regardless of choice of location for the chain operating the gas hungry heavy machinery of the redistribution game; third, a stamp activation on the Postmaster Chain can only pass with an attestation the Postman has signed, so an activation that passes but carries the wrong metadata, eg. the wrong signer address for the stamp, is itself the evidence against her for this infraction. Anyone can then post that attestation to the Postman Chain and refund the falsely claimed stamp, as well as slash her stake in return for a reward. This closes the gap on griefing and makes accuracy of fulfilment enforceable without the Postman Chain ever directly bridging with the Postmaster Chain.

Care has been taken to ensure that the system requires minimum overhead in terms of establishing a new decentralised service network. **As long as there is at least one postman per chain pair, no bridge or committee is trusted and the system operates trustlessly.** The buyer relies on an honest view of the Postmaster Chain for one read before paying, on themselves or a watcher to deliver or slash, and on the Postmaster Chain's governance not to interfere with an open sale; see Trust assumptions.


## Abstract

A Postman, Alice, chooses a secret $I$ and its hash $H$ for each stamp she will sell. She escrows the stamp's value on the Postmaster Chain under $H$, and lists the stamp for sale on the Postman Chain under the same $H$, backed by a stake. A buyer, Bob, confirms the escrow exists and matches the listing, then pays. Alice signs an attestation naming Bob as owner and reveals $I$ with it on the Postmaster Chain, where the Postmaster buys the stamp for Bob from her escrow and returns her reveal reward. She then publishes $I$ and the attestation on the Postman Chain, which releases Bob's payment to her. If she publishes on the Postman Chain without having revealed, anyone can carry $I$ and the attestation to the Postmaster Chain and take the reward for finishing the delivery. If Alice does not publish $I$ by the sale's deadline, Bob is refunded, with a penalty and his gas paid from her stake. And once she has been paid she cannot take her escrow back: reclaiming needs a signed notice that pairs with her attestation and slashes her, so her only way to recover it is to deliver.

Everything that must agree across the two chains is carried by Alice's signature over a fixed set of fields. Agreement is never proven. Disagreement is: two signatures from her over one $H$ that say different things are proof of a lie, and the Postman Chain can check two signatures without reading the Postmaster Chain.

No bridge in the trust path, no proofs of state, no change to `PostageStamp`. The redistribution game runs on the Postmaster Chain unchanged. Bee is unchanged.

## Motivation

Stamp purchase and administration should be decoupled from the chain running the redistribution game, as each use case has distinctly different requirements. Stamp administration requires proximity to user and token liquidity, minimal friction and gas costs. The redistribution game needs to deal with a large amount of data and check proofs, and is hungry for gas.

In the current deployment, the problem created by this can be seen in the friction incurred by the user from the requirement to acquire xBZZ, xDAI, a Gnosis compatible wallet and RPC or node. A buyer who uploads through a gateway, or who does not yet run a node, should be able to buy on the chain where their BZZ is, with one transaction and one read.

Although the promised features and timeline of EEZ and other already implemented bridging solutions are indeed alluring, dealing with each of these one-by-one is problematic, since each is implemented with idiosyncratic APIs and non-interoperable specifications. EEZ is in progress and the likelihood of meeting expected timescales is always uncertain. The Postmaster Protocol therefore emerges from a desire to rationalise a bridge-agnostic solution which can work for any chain pair, and many different chains at once, independent of and regardless of their relationship and bridging methodologies. While this document focuses on the detail of the Postmaster Protocol in its pure form, some discussion is included on augmenting the protocol to utilise preexistent or planned bridging technologies.

Equally, this is intended as a working but perhaps non-optimal scheme, from which to reason and iterate from. Possible extensions that could be included as part of the same scheme: batching many cross chain transactions (even from many chains) into one Postmaster post, stamp anonymity, guaranteed length stamps, no need for single stamp offers or more sophisticated stamp pre-commitments, and so on...  

## Specification

### Parameters

| Symbol | Meaning | Unit | Set by | Enforced |
| --- | --- | --- | --- | --- |
| $S$ | the stamp's value | BZZ | Postman, per escrow | derived from `params` by the Postmaster; an offer field on the Postman Chain, reconciled by the buyer's read |
| $P$ | the Postman's premium | Postman Chain BZZ | Postman, per offer | paid at `buy` |
| $K$ | the reveal reward, $K \geq K_{\min}$ | Postmaster Chain BZZ | Postman, per escrow | Postmaster, at `escrow` |
| $I$, $H$ | the secret and $H = \text{keccak256}(I)$ | bytes32 | Postman, per escrow | both chains |
| $T_H$ | block height after which an unspent escrow may be reclaimed; escrow height $+ T_{\min} \leq T_H \leq$ escrow height $+ T_{\max}$ | Postmaster Chain block | Postman, per escrow | Postmaster |
| $D$ | the sale's deadline | Postman Chain block | Postman, per offer | Postman contract |
| $\delta$ | margin by which $T_H$ must follow $D$ in wall-clock terms, using the chains' nominal block times | seconds | protocol constant | the buyer's read |
| $\tau_{\min}, \tau_{\max}$ | bounds on $D - \text{block.number}$ at `buy` | Postman Chain blocks | protocol constants | Postman contract |
| $\omega_r$ | window after $T_H$ in which an unspent escrow may still be revealed, or reclaimed with a signed notice; after it the escrow is frozen | Postmaster Chain blocks | protocol constant | Postmaster |
| $\omega$ | blocks after $D$ for which a claimed sale stays staked without a buyer's receipt; must satisfy $\omega \geq (T_{\max} - \tau_{\min}) + \omega_r + \varepsilon$ in wall-clock terms | Postman Chain blocks after $D$ | protocol constant | Postman contract |
| $\pi$ | penalty on a failed or dishonest sale, $\pi = \max(\pi_0,\ \rho S)$ | Postman Chain BZZ | protocol constants $\pi_0, \rho$ | Postman contract |
| $\pi_g$ | gas cover on a failed or dishonest sale, $\pi_g = \gamma \cdot (g + t_{\text{ref}}) \cdot G$, where $g$ is the base fee at `buy` | Postman Chain native token | protocol constants $\gamma, G, t_{\text{ref}}$; $g$ read at `buy` | Postman contract |
| $\gamma$, $G$, $t_{\text{ref}}$ | safety factor on the gas price; gas units of one token `approve`, one `buy` and one `refund`; allowance for the priority fee | ratio, gas, gwei | protocol constants | Postman contract |
| $\beta$ | bounty to whoever calls `slash` if not the buyer, $\beta < \pi$ | Postman Chain BZZ | protocol constant | Postman contract |
| $m$ | headroom on the 24 hour minimum at escrow, covering the worst price move over $T_{\max}$ | ratio | protocol constant | Postmaster |
| $K_{\min}$, $T_{\min}$, $T_{\max}$ | floor on $K$; floor and cap on $T_H -$ escrow height | BZZ, Postmaster Chain blocks | protocol constants | Postmaster |

All amounts on the Postman Chain are in that chain's BZZ, except the gas cover $\pi_g$, which is in the chain's native token so that it can cover gas directly. A buyer needs BZZ and native token on the Postman Chain, and no bridged BZZ or Postmaster Chain gas.

### Initial constants

For Ethereum L1 as Postman Chain (12 s blocks) and Gnosis Chain as Postmaster Chain (5 s blocks). They satisfy every constraint below. Those on $\tau_{\min}$, $\omega$, $m$, $\beta$ and on $\rho$ against the oracle are proved as theorems in a Lean model, which is not included with this SWIP and will be distributed separately. For $\tau_{\min}$ the model budgets 1 152 s for finality, 60 s for signing, and 600 s and 60 s for inclusion on the Postman and Postmaster Chains.

| Constant | Value | Postman Chain blocks | Postmaster Chain blocks |
| --- | --- | --- | --- |
| $\tau_{\min}$ | 2 hours | 600 | |
| $\tau_{\max}$ | 2 days | 14 400 | |
| $\delta$ | 12 hours | | 8 640 |
| $T_{\min} = \tau_{\min} + \delta$ | 14 hours | | 10 080 |
| $T_{\max} = \tau_{\max} + \delta$ | 2.5 days | | 43 200 |
| $\omega_r$ | 14 days | | 241 920 |
| $\omega$ (after $D$) | 18 days | 129 600 | |
| $m$ | 1.3 | | |
| $\rho$ | 0.25 | | |
| $\beta$ | $0.2\,\pi$ | | |
| $\gamma$, $G$, $t_{\text{ref}}$ | 2, 300 000 gas, 2 gwei | | |
| $\pi_0$, $K_{\min}$ | about US$1 and about 1 BZZ, re-pegged at deployment | | |

The constraints they must satisfy, with $\lambda = \ln(1.000802) / 760\text{ s}$ the oracle's worst-case drift and $\varepsilon \geq e\,(\omega + \tau_{\max}) + t_{\text{inc}} + r$ for clock drift $e$, Postman Chain inclusion time $t_{\text{inc}}$ and watcher reaction $r$:

- $\tau_{\min} \geq$ finality $+$ signing $+$ inclusion, with margin.
- $\omega \geq (T_{\max} - \tau_{\min}) + \omega_r + \varepsilon$, so that $D + \omega \geq T_H + \omega_r + \varepsilon$ whatever $T_H$ the Postman chose. With the values above: 16.42 days plus $\varepsilon$ needed, 18 days set, which leaves 1.58 days for $\varepsilon$.
- $m \geq e^{\lambda T_{\max}}$: 1.256 against 1.3.
- $\rho + P/S \geq e^{\lambda \tau_{\max}} - 1$ and $\geq$ the largest plausible discount of Postman Chain BZZ to xBZZ over $\tau_{\max}$: 20.0 % against 25 %.
- $\beta < \pi$, and $\pi_g$ at least the gas of an `approve`, a `buy` and a `refund`.

### Operations

One of `PostageStamp`'s operations is sold through the protocol in this version: `createBatch`. It already accepts an explicit owner and takes payment from the caller, so the Postmaster can perform it for a buyer with no change to the deployed contract.

`topUp` is deferred. A top-up offer names a batch, and that batch's owner can `increaseDepth` between buy and reveal, which makes the reveal revert. A buyer who owns the batch can then force a refund and collect the penalty from the Postman; a Postman who owns the batch can make a paid reveal fail at no cost to herself. A buyer who wants more life buys a new batch. See Open questions.

`increaseDepth` is not sold. It requires `msg.sender` to be the batch owner, transfers nothing, and halves the remaining life of the batch. A role that could perform it for an owner named in a message would be a role that could dilute any batch on Swarm. A buyer who wants to dilute a Postmaster batch does it from a Postmaster Chain account, as today.

### Overview

```mermaid
sequenceDiagram
    participant A as Alice (Postman)
    participant G as Postmaster (Postmaster Chain)
    participant L as Postman (Postman Chain)
    participant B as Bob (buyer)
    participant C as Carol (keeper)

    A->>L: stake
    A->>A: pick I, H = keccak(I)
    A->>G: escrow(H, op, params, K, T_H, postmanChainId, postmanContract, attester) with S + K
    A->>L: offer(H, op, paramsHash, S, P, T_H, D, attester)
    B->>G: read Escrowed(Alice, H): unspent, fields match the offer, K ≥ K_min
    B->>L: buy(Alice, H, owner, paramsHash, maxTotal) with S + P
    A->>A: wait for finality, then a = sign(H, …, owner)
    A->>G: reveal(Alice, H, I, a): stamp for owner, K back to Alice
    A->>L: claim(Alice, H, I, a): S + P to Alice
    Note over L: I and a are public in Claimed(Alice, H, I, a)
    opt Alice claimed without revealing
        C->>G: reveal(Alice, H, I, a): stamp for owner, K to Carol
    end
    opt no claim by D
        B->>L: refund(Alice, H): S + P + π + π_g to Bob
    end
    opt two different signed messages for one H: a1 and a2, or a and a reclaim notice u
        B->>L: slash(Alice, H, a1, a2): S + P + π + π_g to Bob
    end
```

The Postman posts the secret on the Postmaster Chain first, which creates the stamp and returns the reveal reward $K$ to her, and then claims on the Postman Chain. The protocol does not depend on this order: if she claims first, $I$ and $a$ are public in the claim and anyone can finish the delivery for $K$. Revealing first is simply how she keeps $K$. For a large sale she may prefer to claim first and forgo $K$; see Security considerations. Her payment then waits on one more transaction, but the deadline $D$ is at least $\tau_{\min}$ away and usually days, so nothing hangs on it landing quickly.

### Postmaster Chain: Postmaster contract

The Postmaster holds escrows and calls `PostageStamp`. It holds no role on `PostageStamp` and `PostageStamp` is not modified.

1. **Escrow.** `escrow(H, op, params, K, T_H, postmanChainId, postmanContract, attester)` takes $S + K$ BZZ from the Postman and records every argument, together with the derived $S$, under `(postman, H)`. A `(postman, H)` pair is single use forever, including after reclaim. `attester` is the key that will sign the attestation; it may be the Postman or a per-escrow key. Refused if:
   - `H == 0`, `attester == 0`, `op` is not `createBatch`, the pair is known, $K < K_{\min}$, $T_H < \text{block.number} + T_{\min}$, $T_H > \text{block.number} + T_{\max}$, or `PostageStamp` is paused;
   - for `createBatch(depth, bucketDepth, immutable, amountPerChunk)`: `bucketDepth != 16` (Bee hard-codes it), `depth <= bucketDepth`, `bucketDepth < minimumBucketDepth`, `amountPerChunk < m × minimumInitialBalancePerChunk()`, or `amountPerChunk << depth` overflows. $S = \text{amountPerChunk} \cdot 2^{\text{depth}}$.
2. **Reveal.** `reveal(postman, H, I, a)` checks $\text{keccak256}(I) = H$, that $a$ is signed by the recorded `attester`, and that every field of $a$ equals the escrow's record: `H`, `postman`, `op`, `paramsHash`, `postmanChainId`, `postmanContract`. It calls `PostageStamp.createBatch(a.owner, amountPerChunk, depth, bucketDepth, nonce, immutable)` with `nonce = keccak256(abi.encode(postmanChainId, postmanContract, postman, H))`. The Postmaster approves exactly the amount immediately before the call. $K$ is credited to `msg.sender` and can be withdrawn from the next block. If the Postman calls `reveal` for the same escrow later in the same block, her call does not revert and the credit moves to her, so a copy of her reveal that lands just ahead of it earns nothing. The escrow is marked spent before any external call. Anyone may call this, at any time until $T_H + \omega_r$ while the escrow is unspent and not reclaimed. The stamp starts now, at the current price, exactly as a direct purchase would.
3. **A reveal that reverts.** `reveal` does not catch reverts. The escrow stays spendable and may be retried until $T_H + \omega_r$. The escrow-time checks above remove the revert causes that can be checked in advance. What remains is listed under Security considerations.
4. **Reclaim.** `reclaim(postman, H, u)` returns $S + K$ to the Postman. It is allowed only in the window $[T_H, T_H + \omega_r]$, and only with a reclaim notice $u$ signed by the escrow's `attester` over this `(postman, H)`, which is emitted. The notice is what makes a reclaim safe for a buyer: if the escrow was sold, the Postman has already signed an attestation over the same `(postman, H)`, and the two signatures together slash her on the Postman Chain. If the escrow was never sold, or its sale was refunded without a claim, she has signed nothing else and the notice pairs with nothing. After the window an escrow is frozen: it can be neither revealed nor reclaimed. The window is long, so a Postman loses an escrow only by neither delivering nor reclaiming it for $\omega_r$ after $T_H$; see Open questions for a governance release. The freeze is what stops a paid Postman from waiting out the stake lock on the Postman Chain and then revealing to herself. There is no extension for pauses: `PostageStamp` records no pause timestamps, so none could be computed. Reclaim is never pausable.
5. **Batch id.** `PostageStamp` computes `batchId = keccak256(abi.encode(msg.sender, nonce))`, so for a Postmaster batch `batchId = keccak256(abi.encode(Postmaster, nonce))` with the nonce above. It is known to the buyer at purchase, cannot collide with a direct purchase because `msg.sender` differs, and cannot be recreated because the nonce is single use.
6. **Events.** `Escrowed(postman, H, op, paramsHash, params, S, K, T_H, postmanChainId, postmanContract, attester, batchId)`, `Revealed(postman, H, I, a, caller)`, `Reclaimed(postman, H, u)`. Wallets read `Escrowed` before buying. Keepers watch `Claimed` on the Postman Chain and `Escrowed` here.

### Postman Chain: Postman contract

The Postman contract holds offers, sales, the buyer's payment until the sale resolves, and stakes. A sale is in exactly one state: `Offered`, `Bought`, `Claimed`, `Settled`, `Refunded`, `Slashed`.

1. **Stake.** `stake(amount)` deposits BZZ and `stakeNative()` deposits the chain's native token. `reserved` and `reservedNative` track what open sales need. A Postman may withdraw only `stake - reserved` and `stakeNative - reservedNative`. There is no notice mechanism; reservation is what protects a sale.
2. **Offer.** `offer(H, op, paramsHash, S, P, T_H, D, attester)` records the listing under `(postman, H)`, single use. $D$ is the sale's deadline as a Postman Chain block height, chosen by the Postman so that it falls at least $\delta$ before $T_H$ in wall-clock terms. It reserves nothing, so an offer's existence proves only that it was listed. Its fields are what the Postman says she escrowed; the buyer checks them against the Postmaster Chain before paying. Offers may be submitted in bulk.
3. **Buy.** `buy(postman, H, owner, paramsHash, maxTotal)`. Refused unless the sale is `Offered`, `paramsHash` matches the offer, `S + P <= maxTotal`, `owner != 0`, and $\tau_{\min} \leq D - \text{block.number} \leq \tau_{\max}$ for the offer's $D$. It takes $S + P$ from the buyer and holds it, computes $\pi = \max(\pi_0, \rho S)$ and $\pi_g = \gamma \cdot (\text{block.basefee} + t_{\text{ref}}) \cdot G$, records `(buyer, owner, D, π, π_g)`, and reserves $S + P + \pi$ from the Postman's BZZ stake and $\pi_g$ from her native stake, atomically, reverting if either is short. $\pi_g$ is fixed at `buy` so that the gas cover the buyer will receive is known to them before they pay. There is no on-chain queue; matching happens off chain and the buyer names the offer.
4. **Claim.** `claim(postman, H, I, a)`. From `Bought`, while $\text{block.number} < D$. Checks $\text{keccak256}(I) = H$, that $a$ is signed by the offer's `attester`, and that every field of $a$ equals this sale's record: `H`, `postman`, the offer's `op` and `paramsHash`, the buyer's `owner`, this chain id, this contract. Forwards the held $S + P$ to the Postman. Emits `Claimed(postman, H, I, a)` with $I$ and $a$ as log data. The sale becomes `Claimed`. The reservations of $S + P + \pi$ and $\pi_g$ stay until $D + \omega$.
5. **Settle.** `settle(postman, H)`, anyone, from `Claimed` at or after $D + \omega$, releases the reservations. `settle(postman, H, r)` does the same at any time with a receipt $r$ signed by the buyer, so an honest sale frees the Postman's stake as soon as the buyer's wallet sees the batch. A buyer who signs a receipt for a stamp they did not get has only harmed themselves. The sale becomes `Settled`.
6. **Refund.** `refund(postman, H)`, anyone, from `Bought` at or after $D$, returns the held $S + P$ to the buyer plus $\pi$ from the BZZ stake and $\pi_g$ from the native stake, and releases the rest of the reservations. The sale becomes `Refunded`. A buyer whose stamp was not delivered in time therefore receives everything they paid, a penalty in BZZ, and a sum in the native token that exceeds the gas they spent on `buy` and `refund` unless the effective gas price at refund is more than $\gamma$ times the reference price, base fee plus $t_{\text{ref}}$, read at `buy`.
7. **Slash.** `slash(postman, H, a_1, a_2)`, anyone, from `Bought` or `Claimed` before $D + \omega$. Takes two signatures by the offer's `attester` over two *different* messages that both carry this `(postman, H)`: two attestations, or an attestation and a reclaim notice. Any field may differ. Two signatures over identical fields are not equivocation. If `Bought`, the held payment returns to the buyer; if `Claimed`, $S + P$ is paid from the stake. In both cases $\pi - \beta$ and $\pi_g$ go to the buyer and $\beta$ to `msg.sender`, or all of $\pi$ to the buyer if they called. The rest of the reservations are released. The sale becomes `Slashed`. It needs nothing from the Postmaster Chain.
8. **Invariant.** `reserved` $= \sum (S + P + \pi)$ and `reservedNative` $= \sum \pi_g$ over sales in `Bought` or `Claimed`. The held payments are not stake and are not counted.
9. **Events.** `Offered(postman, H, op, paramsHash, S, P, T_H, D, attester)`, `Bought(postman, H, buyer, owner, D)`, `Claimed(postman, H, I, a)`, `Settled(postman, H)`, `Refunded(postman, H, buyer)`, `Slashed(postman, H, a_1, a_2, caller)`, `StakeChanged(postman, stake, reserved, stakeNative, reservedNative)`.
10. **Payouts.** `refund`, `slash` and `claim` credit a pull balance if a push of the native token or BZZ fails, so that a buyer whose account cannot receive native token cannot block its own refund or hold a Postman's reservation open.

### The attestation

```
Attestation {
    bytes32 h;
    address postman;
    uint8   op;               // 1 = createBatch (2 = topUp, reserved and refused in this version)
    bytes32 paramsHash;       // keccak256(abi.encode(op, depth, bucketDepth, immutable, amountPerChunk))
    address owner;
    uint256 postmanChainId;
    address postmanContract;
}
```

Signed under one EIP-712 domain, `{name: "Postmaster", version: "1", chainId: postmasterChainId, verifyingContract: Postmaster}`, which the Postman contract uses verbatim as a constant. Signatures must be low-$s$, recovered with `v` in $\{27, 28\}$, and the recovered signer must be non-zero, because `ecrecover` returns the zero address on a malformed signature. Both contracts compare decoded fields, never signature bytes.

```
ReclaimNotice {
    bytes32 h;
    address postman;
}
```

```
Receipt {
    bytes32 h;
    address postman;
    address buyer;
}
```

A reclaim notice is signed under the same domain and is the only way to take an escrow back. It carries the same `(h, postman)` as an attestation and nothing else, so it is by construction a different message from any attestation over that escrow. A Postman who has signed an attestation for a sale and later signs a reclaim notice for the same escrow has produced a slashable pair, and the Postmaster publishes the notice when it is used. A receipt is signed by the buyer under a domain on the Postman Chain, `{name: "Postman", version: "1", chainId: postmanChainId, verifyingContract: Postman}`, because wallets refuse typed data whose chain id differs from the connected chain. It only releases the Postman's stake early; it is never required.

Every field is fixed by the escrow, the offer, or the buy. There is nothing in it the Postman chooses at signing time. She signs exactly one attestation per $H$, after the `buy` has reached finality on the Postman Chain, and never signs anything for an $H$ in advance. An attestation that differs from the sale's record is refused by both chains; a second attestation that differs from the first is a slashable pair.

The attestation is what ties the two chains together. The Postmaster Chain will only create a stamp for the owner and parameters she signed. The Postman Chain will only pay her for the owner and parameters the buyer paid for. A Postman who signs one thing for the Postmaster Chain and another for the Postman Chain has produced two signatures that are each valid on their own and together are proof of a lie.

### Timing

Every deadline is a block height on the chain that enforces it, never a timestamp. Block timestamps can be skewed by whoever proposes the block, within bounds that differ per chain; block height cannot. Nothing on either chain converts between the two chains' heights. The only place the two are compared is the buyer's read, which uses the chains' nominal block times and the margin $\delta$.

In the usual case the wait is set by the Postman Chain's finality, not by the constants. On Ethereum L1 the Postman signs about 13 to 19 minutes after the `buy`, her reveal lands on Gnosis Chain within seconds, and Bee treats the batch as usable 10 blocks later, so a buyer can typically stamp 15 to 20 minutes after paying. On a Postman Chain with fast finality, activation is near instant: Avalanche C-Chain, for example, finalises in a second or two, so the batch can be created within seconds of the `buy` and be usable in Bee about a minute after it. If she claims first, delivery also waits on a keeper. The deadlines below are outer bounds for when something goes wrong.

- Escrow height $+ T_{\min} \leq T_H \leq$ escrow height $+ T_{\max}$, enforced by the Postmaster in Postmaster Chain blocks.
- At `buy`, $\tau_{\min} \leq D - \text{block.number} \leq \tau_{\max}$, enforced by the Postman contract in its own blocks, for the $D$ the offer declares.
- The buyer's read checks that $T_H$ follows $D$ by at least $\delta$: $(T_H - h_M) \cdot B_M \geq (D - h_P) \cdot B_P + \delta$, where $h_M$, $h_P$ are the current heights and $B_M$, $B_P$ the nominal block times of the Postmaster and Postman Chains. The Postman contract cannot check this, because it cannot see $T_H$ or $h_M$; the Postmaster cannot, because it cannot see $D$ or $h_P$. A Postman who sets $D$ too close to $T_H$ is caught by the read, and if the read is skipped, by the reclaim notice she would have to sign.
- `claim` only while $\text{block.number} < D$. `refund` only at or after $D$. First wins.
- `reveal` at any time until $T_H + \omega_r$. `reclaim` only in $[T_H, T_H + \omega_r]$, with a signed notice. After $T_H + \omega_r$ the escrow is frozen. So after any claim there are at least $\delta + \omega_r$ in which anyone can deliver, at least $\delta$ before the escrow can even begin to be reclaimed, and a reclaim is itself public evidence.
- A claimed sale stays staked until Postman Chain block $D + \omega$ unless the buyer signs a receipt, and $D + \omega$ lies beyond $T_H + \omega_r$ in wall-clock terms by at least $\varepsilon$, the Postman Chain's inclusion time, a watcher's reaction and clock drift. This is a constraint on $\omega$, not an observation: $T_H - D \leq T_{\max} - \tau_{\min}$, because $T_H$ is capped from the escrow and $D$ is floored from a buy that cannot precede it, and the buyer's read bounds $T_H - D$ only from below. So $\omega \geq (T_{\max} - \tau_{\min}) + \omega_r + \varepsilon$ is required, and the adopted constants leave 1.58 days for $\varepsilon$. Hence anything the Postman can do on the Postmaster Chain with a second signature, reveal to another owner or reclaim, happens while her stake is still there to answer for it.
- $\tau_{\min} >$ Postman Chain finality $+$ signing $+$ inclusion, with margin, so the Postman can sign after finality and still claim comfortably. $\tau_{\max}$ bounds how long a buyer's money and a Postman's option can be open.
- $\delta$ covers Postmaster Chain inclusion, drift between nominal and actual block times on both chains, reorgs on both chains, a Postmaster Chain finality stall, an L1 congestion episode, and a short `PostageStamp` pause. It is on the order of half a day. $\varepsilon$ covers Postman Chain inclusion, a watcher's reaction and clock drift.
- $m$ covers the worst price rise between escrow and reveal, which is at most $T_{\max}$. The live oracle applies at most one step of $+0.0802\%$ per round of 152 blocks (about 12.7 minutes), and its catch-up after skipped rounds applies that maximum step once per skipped round, so it never exceeds the per-round bound over any window. Hence $m \geq 1.000802^{\,T_{\max} / 760\text{ s}}$. The adopted $T_{\max}$ of two and a half days gives about $1.26$; eight days would give about $2.1$. $m$ protects a reveal only up to $T_H$. A later reveal, which $\omega_r$ allows, reverts on price only if the price has risen by more than $m$ since escrow, which at the oracle's maximum rate takes about 2.9 days.

### Which chains

A chain may host a Postman contract only if all of these hold:

- its block cadence is deterministic enough that `block.number` is a clock to within the drift $e$ the constants assume, and a change of slot time is a governance event that pauses new offers;
- it has a defined finality shorter than $\tau_{\min}/2$ that a reorg cannot undo, since the Postman signs only after it;
- no sequencer or proposer set can censor a claim for $\tau_{\min}$;
- BZZ is liquid enough that $\pi$ deters, and the discount of its BZZ to xBZZ stays within $\rho + P/S$ over $\tau_{\max}$.

Ethereum L1 is the first.

It is conceivable that a chain that is not EVM compatible could also host a Postman contract, Solana for example. Nothing on the Postman side requires the EVM itself: the contract needs only keccak256, secp256k1 signature recovery, a block-height clock and a BZZ token. The address and chain id fields of the attestation would need a convention for such a chain.

### Keepers and the reveal reward

Anyone may call `reveal`. The Postman reveals first and keeps $K$ in the normal case. Her reveal transaction carries $I$ and $a$, so in a public mempool a searcher can copy it. A copy that lands in the same block as her own reveal earns nothing, because she takes $K$ whenever both are in one block. Against a block proposer who holds her transaction back to a later block, a Postman who cares uses a private relay. Keepers earn $K$ when she is slow or gone, and in particular whenever she has claimed on the Postman Chain without revealing, since the claim makes $I$ and $a$ public. $K$'s job is that last case: it is what makes delivery happen when the Postman has been paid and stops. $K_{\min}$ is sized so that watching for abandoned sales is worth doing even though they are rare. A keeper facing a large expiry backlog calls `PostageStamp.expireLimited(n)` first, which is not pausable; the reveal itself then costs what a direct `createBatch` costs.

### What the buyer must do

1. **Read the Postmaster Chain before paying.** From `Escrowed(postman, H)`: the escrow exists and is unspent; its `postman`, `op`, `paramsHash`, $S$, $T_H$ and `attester` match the offer; `postmanChainId` and `postmanContract` are this chain and this contract; $K \geq K_{\min}$; and $T_H$ follows the offer's $D$ by at least $\delta$ in wall-clock terms, as set out under Timing. Every one of these matters: a mismatch in any of them lets the Postman be paid for a stamp that cannot be delivered. This is the one step that is not cryptographic. A wallet queries at least three independent Postmaster Chain RPCs, checks `eth_getProof` or a block-hash quorum at a block at least one epoch old, and refuses to pay on any disagreement. The read is necessary, because no signature can prove that an escrow is absent or different, and insufficient, because the Postman can spend the escrow between the read and the buy landing. In that case the worst outcome is a refund with $\pi$ after $D$.
2. **Pay once.** `buy`, with the owner key that will sign stamps.
3. **After $D$, check.** If no claim, call `refund`. If claimed, the batch should exist on the Postmaster Chain by $T_H$; Bee shows it. If it does not, the escrow is still there and anyone may still reveal it for $K$, the buyer included. Look for a `Revealed` with a different attestation, or a `Reclaimed`, and call `slash` with it before $D + \omega$. A wallet or node can do this; so can any watcher, for $\beta$. Once the batch is there, sign a receipt so the Postman's stake is released; this costs nothing and is how the market stays liquid.

## Rationale

**Prove nothing, swap a secret.** Every design that moves stamps between chains by proving state needs one chain to learn the other's root. This one needs each chain only to learn a 32 byte preimage, and a preimage becomes public the moment it is used. The hash lock does not make the two legs atomic; the Postman holds the secret and so holds the choice. What it does is make non-delivery adjudicable on the Postman Chain alone, with no fraud proof: a Postman who has not published $I$ by $D$ has, by construction, not been paid and can be refunded against.

**What the secret is for.** The attestation alone binds owner, parameters and chain pair. $I$ adds one property: an attester key that leaks, or a per-escrow key held on a hot signer, cannot spend the escrow without $I$, which the Postman keeps elsewhere. It is a second factor, not the binding.

**Why not a bonded relayer.** A plain bonded relayer who takes payment on L1 and calls `createBatch` on Gnosis also needs no proof. What it lacks is a way for L1 to tell whether delivery happened, so its bond can only be slashed by a fraud proof, which needs a bridge, or by a committee, which is one. Here the outcome is exactly one of stamp, refund or slash, apart from the exogenous residual listed under Security considerations: payment is released only by publishing $I$, publishing $I$ lets anyone finish delivery, and if $I$ is never published the refund is mechanical. Delivery itself is priced, not enforced: $\pi$ is the published price of refusing a buyer.

**Agreement is never proven, disagreement is.** Every parameter that must match across the chains is a field of one signed message. Neither chain checks that the other saw the same signature. Instead, both signatures are public the moment they are used, and if they differ, anyone can put the pair in front of the Postman Chain, which needs two `ecrecover` calls to see the lie. This is the only cross-chain argument in the protocol, and it is the same argument every time. The one thing a signature cannot carry is that something is absent or different on the other chain, which is why the buyer reads it.

**The Postman holds the secret, not the buyer.** If the buyer held it, the buyer would have to reveal, as a second transaction or by using the stamp, and Bee would need to carry the secret. With the Postman holding it, the buyer pays once, and Bee does not change.

**A stake, because a secret holder can go quiet.** The Postman can take a buyer's money and then decide, with up to $\tau_{\max}$ to watch the price, whether to deliver. The stake makes not delivering cost $\pi$, and $\pi$ scales with $S$ because the thing she keeps by not delivering is a stamp worth $S$ at whatever the price has become.

**The buyer reads the Postmaster Chain, because absence cannot be signed.** Everything the Postman can lie about in a signature is caught by her own signatures. What she can do without one is escrow nothing, escrow something else, or name a different signing key. So the buyer compares the escrow to the offer, once, before paying. It is the same read a Bee node already makes of the same chain, and it is a read, not a transaction.

**Stamps begin when they arrive.** The stamp is created at reveal, at the price then. The price is set from the redundancy signal of the redistribution game, not from demand, so a deferred purchase does not distort it. Escrowed BZZ sits in the Postmaster, outside `PostageStamp`, and contributes nothing to the pot or to `validChunkCount` until reveal, when `createBatch` does exactly what a direct purchase does: expire, count, insert, pay. Nothing is backdated and the pot's lazy accounting needs no special case. The buyer's balance per chunk is fixed; the price at reveal decides how long it lasts.

**Do the expensive work where it is cheap.** A buyer's L1 cost is `buy`, roughly 150k gas, plus their share of the Postman's `offer` and `claim`, roughly 100k and 80k, which can be batched. These are estimates, not measurements. A direct `createBatch` on L1 would cost a comparable amount per purchase. The saving is not per purchase: it is the price update every round, the expiry sweep, the tree, and the game, none of which ever touch L1.

**Pay whoever does the work.** The Postman earns $P$ per sale and funds $K$, which she keeps if she reveals first, or in the same block as whoever did, and loses to the first revealer otherwise. A keeper earns $K$. A slasher who is not the buyer earns $\beta$. A buyer pays $S + P$ and nothing else.

## Backwards compatibility

`PostageStamp` is not modified. `createBatch` already takes an explicit `_owner` and pays from `msg.sender`. The Postmaster is an ordinary caller. The claims made in this document about `PostageStamp` and the price oracle were checked against the contracts deployed on Gnosis Chain at `0x45a1502382541Cd610CC9068e88727426b696293` and `0x47EeF336e7fE5bED98499A4696bce8f28c1B0a8b`.

Bee paths checked, against `bee/pkg/postage`:

| Path | Effect | Verdict |
| --- | --- | --- |
| Batch listener on `BatchCreated` | sees a Postmaster batch like any other | unchanged |
| Issuer recovery, `batchservice.go` around line 137 and `service.go` around line 169 | a node whose key matches the event's owner recovers an issuer, regardless of who was `msg.sender` | unchanged, and this is what delivers the stamp to a buyer who never touched the Postmaster Chain |
| `HandleTopUp` | updates issuers the node already holds; the owning node holds it from `BatchCreated` | unchanged |
| Stamp signing and validation | owner signs over chunk address, batch id, index, timestamp; nothing recomputes the id from a nonce | unchanged |
| `bucketDepth` | Bee hard-codes 16; the Postmaster refuses anything else at escrow | unchanged |
| Before reveal | the node has no issuer, so an upload with that batch fails locally | unchanged |
| Just after reveal | `IssuerUsable` waits 10 blocks past the batch's start block, about a minute, as for any batch | unchanged |

Two things differ from a direct purchase and belong here. The batch id is `keccak256(Postmaster, nonce)` rather than `keccak256(owner, nonce)`; Bee does not care. And the owner of a Postmaster batch cannot call `increaseDepth` without a Postmaster Chain account, since that call checks `msg.sender`. Top-ups are fine from anywhere.

## Security considerations

Amounts in this section are in BZZ. Wherever a refund or a slash pays $\pi$, it also pays the gas cover $\pi_g$ in the native token.

- **The Postman takes payment and delivers nothing.** To take payment she must publish $I$ and $a$ on the Postman Chain. Her escrow is spendable until $T_H + \omega_r$, which is at least $\delta + \omega_r$ after any claim, so any keeper spends it into the buyer's stamp for $K$, and she cannot take it back without signing the notice that slashes her. The slash window outlasts the reclaim window by construction: $D + \omega \geq T_H + \omega_r + \varepsilon$.
- **The Postman never escrowed, or escrowed something else.** The Postman Chain cannot know. The buyer's read before paying is what stops this, and it must compare every field listed above. Three of them are worth naming because a mismatch there is silent: a different `attester` lets her claim with a key the Postmaster Chain will not accept; a different `paramsHash` delivers a smaller stamp than was paid for; a longer declared $T_H$ moves $D$ past the real reclaim time. A buyer who skips the read, or whose RPC lies, pays for nothing or for less.
- **The Postman spends the escrow between the buyer's read and the buy.** She reveals to herself. The buyer's `buy` lands against a spent escrow. No claim can follow, the buyer is refunded with $\pi$ after $D$, and she has bought herself a stamp at $S + \pi$.
- **The Postman delivers to the wrong owner.** The Postmaster Chain only accepts the owner she signed. If she signs a different owner for the Postman Chain, the pair slashes her for $S + P + \pi$ after she was paid $S + P$: net $-\pi$ and a stamp she paid $S$ for. If she signs the same wrong owner for both, the Postman Chain refuses the claim and she is refunded against.
- **The Postman keeps the stamp because the price fell.** She reveals to herself and never claims; the buyer is refunded with $\pi$. She has paid $S + \pi$ for a stamp that lasts longer than the one she sold, or, for a Postman who resells, that is worth more to her than $S$ because Postman Chain BZZ has fallen against xBZZ. $\rho + P/S$ must exceed the larger of the oracle's worst move over $\tau_{\max}$, 20 % for two days, and the largest plausible discount of Postman Chain BZZ to xBZZ over the same window, which is why $\pi$ scales with $S$ and $\tau_{\max}$ is short.
- **The Postman reclaims her escrow, then claims.** The Postman contract cannot see $T_H$, and the Postmaster cannot see $D$. If she sets $D$ after her real $T_H$, she can reclaim at $T_H$ and still claim before $D$. The buyer's read, which compares the two against the chains' nominal block times, catches this before paying. If it is missed, the reclaim notice she had to sign pairs with the attestation she then claims with, and slashes her.
- **The Postman claims, then reclaims.** She cannot do it quietly. `reclaim` needs a notice she signs over the same `(postman, H)` as her attestation, and the Postmaster emits it. The attestation is public from her claim, the notice from her reclaim, and the pair slashes her for $S + P + \pi + \pi_g$, with $\beta$ to whoever brings it. Once paid, the only way she gets her escrow back is by delivering.
- **The Postman offers one $H$ on two Postman Chains.** The escrow pins one Postman contract. The other chain's buyer sees the mismatch in their read; if they buy anyway, no valid attestation can exist for their chain, and they are refunded with $\pi$ after $D$.
- **A stranger squats $H$.** Escrows and offers are keyed by `(postman, H)`, so a second party's escrow or offer under the same $H$ is a different key. The batch nonce includes the Postman, so it cannot pre-create the batch id either.
- **A stranger hijacks a public secret.** The Postmaster Chain only accepts an attestation by the escrow's attester; the Postman Chain only pays the offering Postman. A public $I$ is useful to anyone only for earning $K$ by delivering the buyer's stamp.
- **A buyer races the claim.** Because the Postman reveals first, the buyer has the stamp while she still has until $D$ to claim, which is at least $\tau_{\min}$ away. A `refund` at $D$ against a claim that has not landed in all that time would give the buyer stamp and refund and cost the Postman $S + \pi$. This needs her claim to be kept out of the Postman Chain for the whole of $\tau_{\min}$ or more, or her to have waited until the last block. A Postman who claims promptly after revealing is not exposed, and one who prefers no exposure at all can claim first and forgo $K$.
- **Claim-first is the expected path for large sales.** Revealing first exposes $S + \pi$ if the claim then misses $D$; claiming first forgoes $K$. She reveals first only if $K > p_{\text{fail}} (S + \pi)$ for the probability $p_{\text{fail}}$ that her claim misses $D$. For anything but small sales she claims first and delivery depends on keepers racing for $K$. $K_{\min}$ is therefore sized as keeper economics, gas times a margin, and is a per-sale cost that $P$ must cover.
- **Implementation hazards.** Reject a zero `attester` at `escrow` and `offer` and a zero recovered signer everywhere. Pay out by credit if a push fails. Use the same `postman` address on both chains, which a multisig has only if deployed by `CREATE2`. State the peg assumption between Postman Chain BZZ and xBZZ and size $\pi$ against it.
- **A buyer names a bad owner.** `owner != 0` is checked at `buy` for `createBatch`. Any other address is the buyer's choice and the stamp goes there.
- **Top-ups.** Not sold in this version. A top-up offer is exposed to `increaseDepth` by the batch owner between buy and reveal: a buyer who owns the batch can force a refund and take $\pi$, and a Postman who owns it can make a paid reveal fail at no cost to herself.
- **Reorg on the Postman Chain.** A `buy` unwound after the Postman signed leaves a signature that would pair with the next buyer's. The Postman signs only after finality; $\tau_{\min}$ leaves room.
- **Stake oversubscription.** `buy` reserves $S + P + \pi$ atomically and reverts if the stake is short. `offer` reserves nothing, so an offer's existence proves only that it was listed.
- **Stake withdrawn before a challenge.** Only unreserved stake can leave. A claimed sale stays reserved at $S + P + \pi$ and $\pi_g$ until $D + \omega$ or a buyer's receipt, and $D + \omega \geq T_H + \omega_r + \varepsilon$ by the constraint on $\omega$, so it outlasts anything the Postman can do on the Postmaster Chain: both `reveal` and `reclaim` stop at $T_H + \omega_r$.
- **Attester key compromise.** A thief who holds the key can sign a contradicting attestation and slash the Postman on every open sale, as the buyer or as a $\beta$ claimant. A per-escrow attester key bounds the loss to one sale. Postmen should use one.
- **A reveal that reverts.** After the escrow-time checks, these remain: `PostageStamp` is paused; the oracle rises by more than $m$ allows; an admin changes `minimumValidityBlocks`; an admin or the oracle role sets an arbitrary price, which neither contract bounds; `expireLimited` runs out of gas on a backlog, or reverts on its own internal checks; an admin uses `copyBatch` to occupy the Postmaster's batch id. In each the escrow stays spendable and the reveal can be retried whenever the cause clears. If the sale was claimed, the Postman cannot take the escrow back without signing a reclaim notice that pairs with her attestation and slashes her, so her only way to recover it is to deliver, however late. The buyer waits rather than loses. If the cause has not cleared by $T_H + \omega_r$, the escrow freezes and it is the Postman's capital that is lost, which is the right party: she chose the parameters and the chain, and $P$ prices it. The buyer has paid and has no stamp in that case, and the Postman Chain cannot tell, because she signed nothing wrong; this is the one residual the design cannot refund. $m$, $\delta$ and the keeper's pre-call to `expireLimited` make the first, second and fifth rare; the rest are governance or a third party.
- **Governance of the Postmaster Chain.** A pause longer than $\delta$, a price set by hand, a change to `minimumValidityBlocks`, or a migration of `PostageStamp` within $T_{\max}$ strands open sales. The Postmaster refuses new escrows while paused but cannot protect a sale already paid for, and cannot extend any deadline, because `PostageStamp` exposes no pause timestamps and the Postman Chain cannot see the Postmaster Chain. This is a correlated failure that Swarm governance owns.
- **The buyer is left paying gas for nothing.** A sale that misses its deadline costs the buyer two Postman Chain transactions, `buy` and `refund`, on top of the wait. $\pi_g$ is reserved in the native token at `buy` from the base fee read in that block plus a fixed priority-fee allowance, times a safety factor, so the refund exceeds that gas unless the price has risen more than $\gamma$-fold in between. The Postman Chain sees two kinds of failure and penalises both from stake: no claim by $D$, refunded as above, and a claim followed by a reclaim notice, slashed for the same amounts with $\beta$ to whoever brings the notice. A claim followed by nothing at all is not a loss: the escrow stays revealable by anyone for $K$, the buyer included, and the Postman's own capital stays locked in it until someone does.
- **Thin BZZ on a Postman Chain.** $\pi$ deters in value, not in units. On a chain where BZZ is cheap to acquire the stake buys less. Chains should be admitted on liquidity.
- **No keeper.** If nobody reveals, the escrow stays revealable until $T_H + \omega_r$, with $K$ standing as an open bounty, and the buyer can do it from any Postmaster Chain account. Within $\omega_r$ of $T_H$ the protocol degrades to "the buyer waits, or needs Postmaster Chain gas once", not to a loss, and it is the Postman whose capital is locked meanwhile. If nobody acts for the whole window the escrow freezes and the buyer has lost the payment; that is the residual listed above.
- **Griefing a Postman.** A buyer who pays and does nothing costs her nothing; she claims and is paid. Requests that never become buys cost her a locked escrow until $T_H$ and the listing gas, which is the business.

## Trust assumptions

| Who | Trusts | For |
| --- | --- | --- |
| Buyer | a Postmaster Chain RPC, or several | the pre-buy read |
| Buyer | any one keeper, or themselves | timely delivery if the Postman claims without revealing; delivery cannot be lost while the escrow is revealable, until $T_H + \omega_r$ |
| Buyer | any one watcher, or themselves | bringing a second signed message, an attestation or a reclaim notice, to `slash` before $D + \omega$ |
| Buyer | the two chains' nominal block times, to within $\delta$ | the ordering of $D$ and $T_H$ |
| Buyer | Swarm governance | not to pause, reprice by hand, or migrate `PostageStamp` inside an open sale |
| Postman | nothing beyond the two contracts and her own key | being paid once she publishes $I$ |
| Network | nothing new | the pot is funded on the Postmaster Chain as today |

## When a state root is available

The protocol above assumes neither chain can see the other. Everything that follows from that assumption, the secret, the attestation, the stake, the penalty, the slash, the keeper reward, the buyer's read and the deadlines, exists to stand in for one missing capability: a contract on one chain checking a fact about the other. This section says what falls away when that capability exists, in two forms. In both, `PostageStamp` is still untouched, Bee is still unchanged, stamps still begin when they are created, and the escrow-time checks and the batch nonce are unchanged.

### Over a bridge

**Assumption.** A contract on chain B can verify a storage proof against chain A's state root at some block, and that root becomes available on B within a bound $\Delta_b$ of the block. The root may come from a committee, a light client, or a rollup's native mechanism; the protocol does not care which, only that forging one is as hard as the bridge claims. Two sub-cases: the root is available in both directions, or in one.

**Both directions.** The secret is unnecessary, because the fact it stood in for can now be proven. Nothing cross-chain is carried by a signature any more, so there is nothing to equivocate about, and the stake, the penalty and the slash go with it.

1. **Escrow** as before, keyed by `(postman, id)` where `id` is any single-use value; it no longer needs to be a hash of anything.
2. **Offer** as before. **Buy** may optionally require a storage proof that the escrow exists with matching fields at a recent Postmaster Chain block. With it, the buyer's read is enforced on chain and the RPC leaves the trust set. Without it, the buyer's read is as in the base protocol.
3. **Deliver.** `deliver(postman, id, proof)` on the Postmaster Chain, callable by anyone, verifies a proof that `Bought(postman, id, buyer, owner)` is recorded on the Postman Chain, and creates the stamp for `owner` from the escrow. The owner comes from the proven record, not from a signature. $K$ goes to the caller.
4. **Claim.** `claim(postman, id, proof)` on the Postman Chain, callable by anyone, verifies a proof that the escrow is spent for this sale's owner, and forwards the held payment to the Postman.
5. **Refund.** `refund(postman, id, proof)` verifies a proof that the escrow is unspent, or reclaimed, at a Postmaster Chain block at or after $T_H$. This is an exclusion proof, and it is what the base protocol could not have: a proof of non-delivery. Refund and claim are now mutually exclusive by Postmaster Chain state, not by a deadline, so the sale deadline $D$ and the margin $\delta$ disappear. $T_H$ remains, as the point after which the Postman may reclaim and the buyer may prove non-delivery.

What this removes from the base protocol: $I$, $H$, the attestation and its domain, the attester key, the stake, `reserved`, $\pi$, $\pi_g$, $\rho$, $\beta$, `slash`, `settle`, $D$, $\delta$, $\omega$, $\omega_r$, $\tau_{\min}$, $\tau_{\max}$, the finality wait before signing, the watcher, and the question of which chain to reveal on first. What it keeps: the escrow, the offer, the held payment, $K$ and the keeper, $T_H$, $T_{\min}$, $T_{\max}$, $m$, and the escrow-time checks. With the stake gone there is no penalty either: a buyer whose stamp is never delivered gets the payment back once a root at or after $T_H$ is available, and nothing more.

What it changes in the trust table. The buyer no longer trusts a Postmaster Chain RPC, a watcher, or the Postman's solvency; they trust the bridge. The Postman no longer trusts nothing: she trusts the bridge too. A forged proof on the Postmaster Chain creates a batch from her escrow for someone who never paid, so her loss per forged proof is one escrow. A forged proof on the Postman Chain pays her for a sale she did not deliver, or refunds a buyer she did deliver, so the loss per forged proof is one sale. The bridge's failure is bounded per sale and never reaches the pot. Liveness: a bridge that stalls longer than $\Delta_b$ delays claims and refunds but loses nobody anything, because both are settled against Postmaster Chain state whenever the root arrives.

Timing collapses to: `deliver` any time before $T_H$; `claim` any time after the delivering block's root is available; `refund` any time after a root at or after $T_H$ is available. The Postman's only timing risk is that she escrowed for $T_H$ and nobody bought, which is the business.

**One direction only.** If only the Postman Chain's root is available on the Postmaster Chain, `deliver` works as above but `claim` and `refund` cannot be proven. Keep the hash lock for those: the Postman supplies $I$ at `deliver`, which makes it public, and claims with $I$ on the Postman Chain; refund is by deadline as in the base protocol. Since she could publish $I$ on the Postman Chain without delivering, the stake, $\pi$ and `slash` return, but the attestation does not, because the owner now comes from the proven `Bought` record and there is nothing for her to sign. If instead only the Postmaster Chain's root is available on the Postman Chain, `claim` and `refund` are proven, but the Postmaster Chain cannot learn who bought, so the attestation returns to carry the owner. The stake does not: a claim is paid only against a proven delivery for the owner the buyer recorded, so a wrong attestation simply never gets paid. In this direction the protocol is the base protocol minus the stake, the penalty, the slash and the secret, which is most of it.

### Over EEZ synchronous transactions

**Assumption.** A transaction on the Postman Chain can call a contract on the Postmaster Chain and receive its result within the same transaction, atomically: either both sides' effects land or neither does. This is what EEZ synchronous composability provides. Whether BZZ itself can move in the same transaction is a second question, treated below.

**Without synchronous token movement.** The Postman is still the liquidity: BZZ on the Postmaster Chain pays for the stamp, BZZ on the Postman Chain pays her. But the trade is now a single atomic transaction and every piece of machinery that handled the gap between two transactions goes:

1. The Postman escrows on the Postmaster Chain and offers on the Postman Chain, as before.
2. The buyer calls `buy` on the Postman Chain. In the same transaction the Postman contract calls the Postmaster on the Postmaster Chain, which calls `PostageStamp.createBatch` for the buyer's owner from the escrow, and returns. If that call succeeds, the Postman contract pays the held $S + P$ to the Postman and the transaction completes. If it reverts, for any reason at all, the whole transaction reverts and the buyer has paid nothing.

There is no secret, no attestation, no stake, no penalty, no slash, no keeper, no $K$, no deadline, no refund path, no watcher, no finality wait, no buyer's read, and no residual revert risk. The escrow-time checks become optional, because a reveal that would revert now reverts the purchase instead of stranding it. $T_H$ remains only so an unsold escrow can be reclaimed. The Postman's premium covers capital on both chains and rebalancing, and nothing else, because she carries no risk: she cannot be paid without delivering and cannot deliver without being paid.

**With synchronous token movement.** If EEZ also lets the buyer's BZZ move to the Postmaster Chain inside the same transaction, the Postman is unnecessary. The buyer calls `createBatch` across chains with their own BZZ, and the Postmaster reduces to a call shim that forwards an owner, parameters and payment. The escrow, the offer and the premium all go. What remains of this proposal is the observation that `PostageStamp` needs no change to be called from another chain, and the batch nonce convention that keeps cross-chain batch ids from colliding with local ones.

**Trust.** In both sub-cases the buyer and the Postman trust exactly one thing: that EEZ's atomicity holds. A failure of that guarantee is a failure of the chain pair, not of this protocol, and nothing here can bound it.

### Comparison

| | No state root (this proposal) | Root over a bridge, both directions | EEZ synchronous |
| --- | --- | --- | --- |
| What crosses chains | a preimage and a signature, by being public | storage proofs, both ways | a call, atomically |
| Who provides liquidity | Postman | Postman | Postman, or nobody if tokens move |
| Buyer trusts | a Postmaster Chain RPC, a keeper, a watcher, Swarm governance | the bridge | EEZ atomicity |
| Postman trusts | nothing but her key | the bridge | EEZ atomicity |
| Non-delivery handled by | deadline and refund from stake | exclusion proof and refund of held payment | cannot occur |
| Misdelivery handled by | equivocation slash | cannot occur, owner is proven | cannot occur |
| Free option for Postman | yes, until $D$, priced by $\pi$ | no, claim needs proven delivery | no |
| Residual revert risk | buyer, and the Postman's frozen escrow | none for the buyer, who is refunded by exclusion proof after $T_H$ | none, purchase reverts |
| Parameters | $S, P, K, T_H, D, \delta, \omega, \omega_r, \tau_{\min}, \tau_{\max}, \pi_0, \rho, \gamma, G, t_{\text{ref}}, \beta, m, K_{\min}, T_{\min}, T_{\max}$ | $S, P, K, T_H, m, K_{\min}, T_{\min}, T_{\max}, \Delta_b$ | $S, P, T_H$ |
| Contracts | Postmaster, Postman, with stake and slash | Postmaster, Postman, with proof verifiers | Postmaster, Postman, thin |
| `PostageStamp` | unchanged | unchanged | unchanged |
| Bee | unchanged | unchanged | unchanged |
| Loss bound on trust failure | one sale per lying Postman, capped by stake | one sale per forged proof | unbounded, chain-level |

The three are one protocol at three levels of what the chains can see of each other. The deployment on a given pair of chains should use the strongest capability that pair has, and can move up a level without changing the escrow, the offer, the batch nonce, or anything in `PostageStamp` or Bee.

## Economics

Per stamp in flight a Postman locks $S + K$ on the Postmaster Chain from escrow until reveal or reclaim, and $S + P + \pi$ in BZZ plus $\pi_g$ in the native token on the Postman Chain from `buy` until the sale settles at $D + \omega$. Her gas is `offer` and `claim` on the Postman Chain, both batchable, and `escrow` on the Postmaster Chain. An unsold escrow must be reclaimed inside $\omega_r$ of $T_H$; after that it is frozen. A claimed sale ties up her Postman Chain stake until the buyer signs a receipt or $D + \omega$ passes, at most $\tau_{\max} + \omega$, twenty days with the adopted constants and about two with receipts, at a carrying cost of roughly 0.1 to 1.9 % of $S$ across 10 to 30 % APR, so postmen will want wallets that sign receipts promptly. The buyer's gas is `buy`, roughly 150k on L1, which does not amortise. For a stamp whose $S$ is small against L1 gas the protocol is not worth using; postmen will list the depths that are. With $m$ at 1.3, the smallest stamp a Postman can escrow is about one and a third days of storage at the current price, which excludes nothing anyone wants. $P$ prices the Postman's capital on both chains, the reveal reward, the bridge she uses to rebalance, the free option she holds until $D$, and the risk a reveal reverts for a cause nobody controls. A starting point is $P = \max(P_{\min}, 1.5\,\% \cdot S)$, where $P_{\min}$ covers the Postman's Postman Chain gas for `offer` and `claim`.

## Notes

- An earlier draft kept a sales log on the Postman Chain and a ledger of `owed` and `held` on the Postmaster Chain, with winners withdrawing on whichever chain held the BZZ. That design moved the pot across chains and needed a bridge in both directions for every sale. It is superseded by the escrow-per-offer shape here, which keeps the pot on the Postmaster Chain in every variant; see "When a state root is available" for what a bridge or EEZ buys on top of it.
- The protocol says nothing about how buyers find offers. An indexer over `Offered` and `Escrowed` is enough.

## Open questions

- [ ] **Constants.** Adopted under Initial constants, derived from the constraints stated there, with those on $\tau_{\min}$, $\omega$, $m$, $\beta$ and $\rho$ proved as theorems in a Lean model, to be distributed separately. Open: who may change them, and must a change respect open sales? Re-peg $\pi_0$ and $K_{\min}$ to a price source at deployment.
- [ ] **$\rho$ against peg and appreciation.** With $\tau_{\max}$ of two days the oracle's worst-case move is 20 %, which $\rho = 0.25$ covers. The larger exposure is the discount of Postman Chain BZZ to xBZZ over $\tau_{\max}$. Should $\rho$ be per Postman Chain?
- [ ] **Offer granularity and `topUp`.** Postmen list fixed `params`. Should there be a signed quote path for arbitrary parameters? `topUp` can return only for batches that `increaseDepth` cannot change, and the current `PostageStamp` source has none: `increaseDepth` is not refused on immutable batches.
- [ ] **Residual reveal failures and frozen escrows.** A reveal that reverts for a cause nobody controls leaves the Postman's escrow locked until the cause clears, and frozen if it has not cleared by $T_H + \omega_r$. A frozen escrow should be released to the buyer named in its attestation, or burned, never to the Postman, since release to the Postman turns every sabotage into profit. Who has the authority to release it?

## Test cases

A Lean model of the timing, accounting, pairing and liveness arguments exists and will be distributed separately. Its liveness results assume that transactions are included, that someone reveals, and that `PostageStamp` governance does not interfere.

## Reference implementation

None yet.

## Copyright

Copyright and related rights waived via CC0.
