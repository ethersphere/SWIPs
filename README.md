# SWIPs and SRCs

[![](data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIxOTkiIGhlaWdodD0iMjAiIHJvbGU9ImltZyIgYXJpYS1sYWJlbD0iQ29tbXVuaXR5IENoYW5uZWwgZm9yIFNXSVBzIj48dGl0bGU+Q29tbXVuaXR5IENoYW5uZWwgZm9yIFNXSVBzPC90aXRsZT48ZmlsdGVyIGlkPSJibHVyIj48ZmVHYXVzc2lhbkJsdXIgc3RkRGV2aWF0aW9uPSIxNiIvPjwvZmlsdGVyPjxsaW5lYXJHcmFkaWVudCBpZD0icyIgeDI9IjAiIHkyPSIxMDAlIj48c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiNiYmIiIHN0b3Atb3BhY2l0eT0iLjEiLz48c3RvcCBvZmZzZXQ9IjEiIHN0b3Atb3BhY2l0eT0iLjEiLz48L2xpbmVhckdyYWRpZW50PjxjbGlwUGF0aCBpZD0iciI+PHJlY3Qgd2lkdGg9IjE5OSIgaGVpZ2h0PSIyMCIgcng9IjMiLz48L2NsaXBQYXRoPjxnIGNsaXAtcGF0aD0idXJsKCNyKSI+PHJlY3Qgd2lkdGg9IjAiIGhlaWdodD0iMjAiIGZpbGw9IiM1NTUiLz48cmVjdCB4PSIwIiB3aWR0aD0iMTk5IiBoZWlnaHQ9IjIwIiBmaWxsPSJ3aGl0ZSIvPjxyZWN0IHdpZHRoPSIxOTkiIGhlaWdodD0iMjAiIGZpbGw9InVybCgjcykiLz48L2c+PGcgZmlsbD0iI2ZmZiIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZm9udC1mYW1pbHk9IlZlcmRhbmEsR2VuZXZhLERlamFWdSBTYW5zLHNhbnMtc2VyaWYiIHRleHQtcmVuZGVyaW5nPSJnZW9tZXRyaWNQcmVjaXNpb24iIGZvbnQtc2l6ZT0iMTEwIj48aW1hZ2UgeD0iNSIgeT0iMyIgd2lkdGg9IjE0IiBoZWlnaHQ9IjE0IiBocmVmPSJkYXRhOmltYWdlL3N2Zyt4bWw7YmFzZTY0LFBITjJaeUJtYVd4c1BTSWpOVGcyTlVZeUlpQnliMnhsUFNKcGJXY2lJSFpwWlhkQ2IzZzlJakFnTUNBeU5DQXlOQ0lnZUcxc2JuTTlJbWgwZEhBNkx5OTNkM2N1ZHpNdWIzSm5Mekl3TURBdmMzWm5JajQ4ZEdsMGJHVStSR2x6WTI5eVpEd3ZkR2wwYkdVK1BIQmhkR2dnWkQwaVRUSXdMak14TnlBMExqTTJPVGhoTVRrdU56a3hNeUF4T1M0M09URXpJREFnTURBdE5DNDRPRFV4TFRFdU5URTFNaTR3TnpReExqQTNOREVnTUNBd01DMHVNRGM0TlM0d016Y3hZeTB1TWpFeExqTTNOVE10TGpRME5EY3VPRFkwT0MwdU5qQTRNeUF4TGpJME9UVXRNUzQ0TkRRM0xTNHlOell5TFRNdU5qZ3RMakkzTmpJdE5TNDBPRFk0SURBdExqRTJNell0TGpNNU16TXRMalF3TlRndExqZzNOREl0TGpZeE56Y3RNUzR5TkRrMVlTNHdOemN1TURjM0lEQWdNREF0TGpBM09EVXRMakF6TnlBeE9TNDNNell6SURFNUxqY3pOak1nTUNBd01DMDBMamc0TlRJZ01TNDFNVFV1TURZNU9TNHdOams1SURBZ01EQXRMakF6TWpFdU1ESTNOME11TlRNek5DQTVMakEwTlRndExqTXhPU0F4TXk0MU56azVMakE1T1RJZ01UZ3VNRFUzT0dFdU1EZ3lOQzR3T0RJMElEQWdNREF1TURNeE1pNHdOVFl4WXpJdU1EVXlPQ0F4TGpVd056WWdOQzR3TkRFeklESXVOREl5T0NBMUxqazVNamtnTXk0d01qazBZUzR3TnpjM0xqQTNOemNnTUNBd01DNHdPRFF5TFM0d01qYzJZeTQwTmpFMkxTNDJNekEwTGpnM016RXRNUzR5T1RVeUlERXVNakkyTFRFdU9UazBNbUV1TURjMkxqQTNOaUF3SURBd0xTNHdOREUyTFM0eE1EVTNZeTB1TmpVeU9DMHVNalEzTmkweExqSTNORE10TGpVME9UVXRNUzQ0TnpJeUxTNDRPVEl6WVM0d056Y3VNRGMzSURBZ01ERXRMakF3TnpZdExqRXlOemRqTGpFeU5UZ3RMakE1TkRNdU1qVXhOeTB1TVRreU15NHpOekU0TFM0eU9URTBZUzR3TnpRekxqQTNORE1nTUNBd01TNHdOemMyTFM0d01UQTFZek11T1RJM09DQXhMamM1TXpNZ09DNHhPQ0F4TGpjNU16TWdNVEl1TURZeE5DQXdZUzR3TnpNNUxqQTNNemtnTUNBd01TNHdOemcxTGpBd09UVmpMakV5TURJdU1EazVMakkwTmk0eE9UZ3hMak0zTWpndU1qa3lOR0V1TURjM0xqQTNOeUF3SURBeExTNHdNRFkyTGpFeU56WWdNVEl1TWprNE5pQXhNaTR5T1RnMklEQWdNREV0TVM0NE56TXVPRGt4TkM0d056WTJMakEzTmpZZ01DQXdNQzB1TURRd055NHhNRFkzWXk0ek5qQTBMalk1T0M0M056RTVJREV1TXpZeU9DQXhMakl5TlNBeExqazVNekpoTGpBM05pNHdOellnTUNBd01DNHdPRFF5TGpBeU9EWmpNUzQ1TmpFdExqWXdOamNnTXk0NU5EazFMVEV1TlRJeE9TQTJMakF3TWpNdE15NHdNamswWVM0d056Y3VNRGMzSURBZ01EQXVNRE14TXkwdU1EVTFNbU11TlRBd05DMDFMakUzTnkwdU9ETTRNaTA1TGpZM016a3RNeTQxTkRnMUxURXpMalkyTURSaExqQTJNUzR3TmpFZ01DQXdNQzB1TURNeE1pMHVNREk0Tm5wTk9DNHdNaUF4TlM0ek16RXlZeTB4TGpFNE1qVWdNQzB5TGpFMU5qa3RNUzR3T0RVM0xUSXVNVFUyT1MweUxqUXhPU0F3TFRFdU16TXpNaTQ1TlRVMUxUSXVOREU0T1NBeUxqRTFOeTB5TGpReE9Ea2dNUzR5TVRBNElEQWdNaTR4TnpVM0lERXVNRGsxTWlBeUxqRTFOamdnTWk0ME1Ua2dNQ0F4TGpNek16SXRMamsxTlRVZ01pNDBNVGc1TFRJdU1UVTJPU0F5TGpReE9EbDZiVGN1T1RjME9DQXdZeTB4TGpFNE1qVWdNQzB5TGpFMU5qa3RNUzR3T0RVM0xUSXVNVFUyT1MweUxqUXhPU0F3TFRFdU16TXpNaTQ1TlRVMExUSXVOREU0T1NBeUxqRTFOamt0TWk0ME1UZzVJREV1TWpFd09DQXdJREl1TVRjMU55QXhMakE1TlRJZ01pNHhOVFk0SURJdU5ERTVJREFnTVM0ek16TXlMUzQ1TkRZZ01pNDBNVGc1TFRJdU1UVTJPQ0F5TGpReE9EbGFJaTgrUEM5emRtYysiLz48ZyB0cmFuc2Zvcm09InNjYWxlKC4xKSI+PGcgYXJpYS1oaWRkZW49InRydWUiIGZpbGw9IiNjY2MiPjx0ZXh0IHg9IjEwODUiIHk9IjE1MCIgZmlsbC1vcGFjaXR5PSIuOCIgZmlsdGVyPSJ1cmwoI2JsdXIpIiB0ZXh0TGVuZ3RoPSIxNzEwIj5Db21tdW5pdHkgQ2hhbm5lbCBmb3IgU1dJUHM8L3RleHQ+PHRleHQgeD0iMTA4NSIgeT0iMTUwIiBmaWxsLW9wYWNpdHk9Ii4zIiB0ZXh0TGVuZ3RoPSIxNzEwIj5Db21tdW5pdHkgQ2hhbm5lbCBmb3IgU1dJUHM8L3RleHQ+PC9nPjx0ZXh0IHg9IjEwODUiIHk9IjE0MCIgdGV4dExlbmd0aD0iMTcxMCIgZmlsbD0iIzMzMyI+Q29tbXVuaXR5IENoYW5uZWwgZm9yIFNXSVBzPC90ZXh0PjwvZz48L2c+PC9zdmc+)](https://discord.com/channels/799027393297514537/1239813439136993280)[ ](https://discord.com/channels/799027393297514537/1239813439136993280)

### Papers about Swarm: proposals and requests for comments.

This repository keeps two series of papers.

| Series | What it is | Folder |
| - | - | - |
| **SWIP**, Swarm Improvement Proposal | Proposes a change to Swarm: a protocol rule, a contract change, or a process. | [`SWIPs/`](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/SWIPs) |
| **SRC**, Swarm Request for Comments | Informs or argues but does not propose a change: research, an analysis, a report or a position. | [`SRCs/`](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/SRCs) |


How to write one, and what happens to it, is explained in **[SWIP-54**](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/SWIPs/swip-54.md) ([PDF](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/SWIPs/swip-54.pdf)). Please read it first. This page is only a summary.

## TLDR;

1. **Write it down briefly.** Start from a [template](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates). Say what you observe, what you want instead, and why it matters.

2. **Leave the number open.** Write `tbd`. The SWIP Editor of the Swarm Foundation assigns the number. Do not pick your own.

3. **Show it around.** Take in what people say. So far your paper is a *work in progress*.

4. **Open a pull request** when your paper is a *draft*: you have shown it to many people, processed what they said, reviewed it in full, and expect no further change.

5. **Keep talking.** Communication with people, not the pull request, moves a paper forward.

## What a pull request means

A pull request creates no expectation. It does not make anyone obliged to review, merge or build what it contains. It sits here in a visible space, ready to be shared and picked up.

What moves a paper forward is that you lobby for it. Talk to the community and to Swarm Foundation researchers directly: on Discord, on a call or in person. Find those who would have to build your proposal or would have to live with it. Ask them what is missing.

The Swarm Foundation has set priorities. A good paper may not fit them right now. There are also different opinions in the community and in the Foundation: one yes is not a decision, one no is not the end.

## What every paper has

| Part | In one line |
| - | - |
| Header | Number, title, release, author, status, type, topic, category, method, date created. |
| Abstract | The whole paper in about 100 to 200 words. |
| Status quo | How things are today, facts with sources. Required for SWIPs only. |
| Intended outcome | What would be different if the proposal was implemented. Required for SWIPs only. |
| *Middle part* | Rationale, approach, specification: arranged as it suits the content best. |
| Conclusion | What was demonstrated, what you ask for, and what stays open. |
| AI Disclaimer | The tools used and, if the paper was not much reworked, the original prompt. |


Form is generally not the main point, but it helps processing. The important part is that a reader can understand what you propose. Aim at a main text under 2,000 words and move the heavy bulk out to attachments.

Use AI anywhere it helps. But a paper must be fully human-reviewed: as the author you have read every sentence, checked every number and source, and are able to discuss all of it.

## Files

| Example Path | Contents |
| - | - |
| `SWIPs/swip-54.md` | The original of a SWIP. It may also be `.odt` or `.tex`. |
| `SWIPs/swip-54.pdf` | A PDF made from the original, at the same release. Welcome, not required. |
| `SWIPs/assets/swip-54/` | Attachments: code, data, figures, slides. |
| `SRCs/src-4.md`, `SRCs/assets/src-4/` | The same for SRCs. |
| [`templates/`](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates) | A starting point for a new paper in Markdown, OpenDocument and LaTeX. |


## Numbers

The person who is the SWIP Editor of the Swarm Foundation assigns the SWIP and SRC numbers, currently brainiac 5 ([b5@ethswarm.org](mailto:b5@ethswarm.org)). Until then a paper carries `tbd`. A number names a paper and nothing more.

Both series have gaps, because some papers are internal to the Foundation and not in this repository yet, and some have been rescinded. No number is used twice.

## Security

Please do not describe an unfixed weakness of the network in a pull request or an issue. Send it to the SWIP Editor in private.

## Licence

Every paper in this repository is in the public domain. Copyright and related rights are waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).

