---
SWIP: <to be assigned>
title: Chunk RPC
author: Calin Martinconi (@martinconic), Akrem Chabchoub
discussions-to: <URL>
status: Draft
type: Standards Track
category: Interface
created: 2026-12-04
---

# Chunk RPC

## Simple Summary

An RPC contract to put chunks into a Swarm node and get chunks out of it.

## Abstract

This SWIP defines two operations, `Get` and `Put`, with their messages, a typed receipt and typed errors. It fixes what they mean, not how they are carried: any transport can bind them.

## Motivation

A bee node today carries far more than the protocol. It carries files, manifests, feeds, encryption, access control and stamping, and serves all of it through a large REST API. All of that needs a node only to read and write chunks.

A small chunk contract lets that functionality live outside the node: in another repository, a browser, a wasm module or an app. The node's surface shrinks, the layers above it can be released on their own schedule, and callers can own their stamps and keys. Today stamping with the node's key ties every upload to the node's identity.

## Specification

The contract is described in protobuf. The description fixes the operations, their messages and their meaning. It does not prescribe a transport: gRPC, another RPC framework, file IPC, or a direct in-process call are all valid bindings.

```proto
syntax = "proto3";
package swarm.chunk.v1;

service ChunkService {
  rpc Get(GetRequest) returns (GetResponse);
  rpc Put(PutRequest) returns (PutResponse);
}

enum Code {
  CODE_UNSPECIFIED = 0; CODE_NOT_FOUND = 1; CODE_UNAVAILABLE = 2;
  CODE_INVALID = 3; CODE_INTERNAL = 4;
}

enum Reason {
  REASON_UNSPECIFIED = 0; INVALID_CHUNK_ADDRESS = 1; INVALID_CHUNK_DATA = 2;
  STAMP_INVALID = 3; OWNER_MISMATCH = 4; BUCKET_MISMATCH = 5; INVALID_INDEX = 6;
  STORAGE_NOT_FOUND = 7; NOT_USABLE = 8; CHAIN_DISABLED = 9;
  NO_PEER_FOUND = 10; COULD_NOT_SYNC = 11;
}

message ChunkError { bytes address = 1; string message = 2; Code code = 3; Reason reason = 4; }

message Chunk       { bytes address = 1; bytes data = 2; }

message GetRequest  { bytes address = 1; }
message GetResponse { oneof result { Chunk chunk = 1; ChunkError error = 2; } }

message PutRequest  { bytes data = 1; bytes stamp = 2; bytes address = 3; }
message Receipt     { bytes address = 1; bytes storer = 2; bytes signature = 3; bytes nonce = 4; uint32 storage_radius = 5; }
message PutResponse { oneof result { Receipt receipt = 1; ChunkError error = 2; } }
```

**Chunk data.**
- CAC: `span ‖ payload`.
- SOC: `id ‖ signature ‖ span ‖ payload`.

**Address.** 32 bytes, not all zero; otherwise the operation is `INVALID`.

**Get.**
- The node looks locally, then on the network.
- It returns only data that verifies against the address.

**Put.**
- The chunk arrives already stamped: stamps are issued by the caller, not by the node.
- The data MUST be a valid CAC or SOC for `address`; the address decides which.
- The node MUST check the stamp on reception, before pushing: its signature, its bucket, and a batch the node knows to be usable. It does not trust the stamp blindly. A bad stamp, or an unknown or expired batch, is `INVALID`; a batch not usable yet is `UNAVAILABLE`.
- The put succeeds only once a storer within its storage radius has taken custody. A receipt from outside that radius is not success: the put fails.
- The receipt's `storer` is the overlay recovered from the receipt signature. If the node is itself the storer, it signs the receipt with its own key, in the same form.

**Errors.** A failed operation returns a `ChunkError` carrying the address it concerns:

| code | meaning | caller |
|---|---|---|
| `NOT_FOUND` | responsible peers were asked; none had the chunk | may retry later |
| `UNAVAILABLE` | no usable peer, postage not yet synced, a batch not usable yet, or the chunk could not be synced | may retry later |
| `INVALID` | bad address, data or stamp, an unknown or expired batch, or a node with the chain disabled | must not retry unchanged |
| `INTERNAL` | anything else, including timeouts | may retry |

`CODE_UNSPECIFIED` is treated as `INTERNAL`.

`reason` refines the code; the code alone decides whether to retry. The node sets a reason when one applies, otherwise `REASON_UNSPECIFIED`. A caller treats an unknown reason as unspecified. `message` is for people: callers must not parse it.

Reasons are named after the errors bee returns today:

| reason | bee error | code |
|---|---|---|
| `INVALID_CHUNK_ADDRESS` | `invalid chunk address` | `INVALID` |
| `INVALID_CHUNK_DATA` | `invalid chunk data` | `INVALID` |
| `STAMP_INVALID` | `invalid stamp` | `INVALID` |
| `OWNER_MISMATCH` | `owner mismatch` | `INVALID` |
| `BUCKET_MISMATCH` | `bucket mismatch` | `INVALID` |
| `INVALID_INDEX` | `invalid index` | `INVALID` |
| `STORAGE_NOT_FOUND` | `storage: not found`, for the stamp's batch | `INVALID`; `UNAVAILABLE` while postage syncs |
| `NOT_USABLE` | `not usable`: the batch is too new, or expired | `UNAVAILABLE` when too new; `INVALID` when expired |
| `CHAIN_DISABLED` | `chain disabled` | `INVALID` |
| `NO_PEER_FOUND` | `no peer found` | `UNAVAILABLE` |
| `COULD_NOT_SYNC` | `pusher: could not sync chunk` | `UNAVAILABLE` |

A `ChunkError` is a reply from the node. A binding reports its own failures (node unreachable, caller's deadline or cancel, undecodable message) in its own way, never as a `ChunkError`; after such a failure the outcome of a `Put` is unknown.

**Bulk forms.** A binding MAY carry many operations at once (streams, batches). If it does, every item keeps the semantics above:
- replies are keyed by address and may arrive in any order;
- a failed item does not end the others.

## Rationale

- **Names.** In Swarm everything is a chunk, so the operations are plain `Get` and `Put`.
- **Shape.** The messages follow vertex's chunk service, minus its `HasChunk` method, its chunk type, and the stamp and serving-peer fields on retrieval.
- **Only what is needed.** Nothing needs those through this contract yet; the address already tells a CAC from a SOC. Methods and fields can be added later without breaking anything, while removing them cannot. A local existence check (bee's `HEAD /chunks`) and caching control are left for later.
- **No capacity error.** The contract has no "busy" code: bee has no hard cap on requests, and planning for one has adverse side effects.
- **No transport here.** Which transports fit which workloads (memory, throughput, language support) is being measured. Different uses may need different bindings: a large local upload is not a browser read. The contract stays the same across them.
- **No stamping in the node.** A "stamp this for me" call would only move today's coupling into the contract. Stamp issuance belongs with the caller.
- **Stamp checked on entry.** In bee, storers check stamps and forwarding nodes don't. Checking on entry gives the caller an immediate `INVALID` instead of a failed push after the chunk has crossed the network. bee already does this for pre-signed stamps on `/chunks/stream`; `POST /chunks` checks only the signature today, so the bucket check is new there.
- **Receipts.** A receipt from outside the storage radius already counts as failure in bee's pusher; the contract says so. Signing a receipt with the node's own key when it stores the chunk keeps every success verifiable in the same way.
- **Status codes.** `NOT_FOUND` and `UNAVAILABLE` follow bee's current meaning.
- **Reasons.** Codes stay coarse so retry stays simple; a reason tells the caller what to fix without parsing `message`. A batch too new or a chunk that could not be synced may succeed later unchanged, so they are `UNAVAILABLE`. A binding failure is not `UNAVAILABLE`: a caller retrying "no peers" must not retry a dead node forever. A reason field follows gRPC's error model (a coarse code plus a machine-readable reason, [AIP-193](https://google.aip.dev/193)); it is an enum, not a string, so this SWIP stays the one list, and it lives in the reply, not in gRPC status details, so every binding carries it. More codes would blur the retry rule; parsing `message` is fragile.
- **Out of scope.** Tags, deferred uploads and node-side stamping are not part of this contract. They move out of the node together with the rest of the API above chunks.

## Backwards Compatibility

bee's HTTP API is unchanged; this contract is additional.

## Test Cases

1. A CAC and a SOC, validly stamped, are put with a receipt (also when the node itself is the storer) and retrieved unchanged with `Get`.
2. A wrong address, an all-zero address, a bad stamp, or an expired batch is `INVALID`, and nothing is pushed.
3. A put that only gets a receipt from outside the storage radius fails with `UNAVAILABLE` and `COULD_NOT_SYNC`.
4. A put with a batch too new to use is `UNAVAILABLE` with `NOT_USABLE`.

## Implementation

- **bee:** `/chunks/stream` already implements both operations over WebSocket, without receipts. Returning receipts needs changes in bee:
  - the pusher discards the receipt;
  - pushsync's `Receipt` type has no storage radius;
  - a direct upload whose batch has expired is currently reported as a success.
- **vertex:** has a similar chunk service over gRPC.

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
