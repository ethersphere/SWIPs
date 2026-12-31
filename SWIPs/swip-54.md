---
swip: 54
title: SWIPs and SRCs
release: 0.3
author: brainiac 5 <b5@ethswarm.org>
status: draft
type: meta
topic: process
category: admin / public
method: AI-assisted
created: 2026-12-30
updated: 2026-12-31
replaces: SWIP-0
---

# SWIP-54: Swarm Improvement Proposal and Swarm Request for Comments

## Abstract

Swarm keeps two series of papers. A Swarm Improvement Proposal (SWIP) proposes a change to the Swarm protocol. A Swarm Request for Comments (SRC) informs or argues but does not propose a change. This document explains how to write them, get them accepted, and how they are processed. It replaces SWIP-0.

There are only a few rules: every paper has a header, an 'abstract', a 'conclusion' and an 'AI disclaimer'. A SWIP also has the 'status quo' section, and the 'intended outcome'. The middle part varies according to purpose. The format must be Markdown, OpenDocument or LaTeX. The Swarm Foundation's SWIP Editor assigns numbers to the documents when they are accepted.

Form is generally not the main point but it helps processing. The important part is that a reader can understand what you propose. That's why a paper should be as brief as possible and additional information placed into attachments.

The paper should be proposed as a pull request (PR) only after collecting feedback and the assumption is that it will not change anymore. The PR per se does not establish reason for the expectation that the paper will be accepted or read. Communication is the key to make it move forward.

This document was generated with the help of AI.


## 1. Status quo

The previous guidance on SWIPs, SWIP-0, was a descendant of Ethereum's EIP-1, taking inspiration from Python's PEPs [SWIP-0]. It described structure and categories SWIPs should have and their purpose and process.

Practice has moved on and SWIPs are used in a different way today, more similar to how the Internet Engineering Task Force (IETF) used the original Requests for Comments (RFCs) that define the standards of the Internet.

SWIPs are primarily created internally at the Swarm Foundation, where they serve as a mandatory basis to focus the dialog between researchers and are discussed and circulated for months before they stabilize in the state required to be published. But unlike RFCs, which are not changed by a single letter after publishing, SWIPs keep getting updated when new insights are won or a concept evolves. This has stalled the publishing process that demands a final draft state. SWIPs are so central to the Swarm research workflow, however, that freezing them because they were prematurely thought to be ready is not an option.

On the other hand, SWIPs contributed from the community have not been taken up by Swarm Foundation researchers in the way contributors expected, which led to frustration. Practical reasons are that the Swarm Foundation has to set priorities and a contributed SWIP might not fit the main topics at a given time. The complex structure that SWIP-0 mandated also created the opposite effect: SWIPs turned up free form, which made processing more involved.

Today, with the advent of AI it is not obvious anymore whether a polished paper is the result of a genuine effort and thought. Open source is traditionally cruel to excited newcomers and the prospect of reading and evaluating AI-written papers has not increased motivation to process SWIP PRs.


## 2. Intended outcome

- One short set of rules that matches what people do.
- The same rough structure in every paper to make navigation easier for humans.
- Authors know what a pull request means and what response to expect.
- Shorter papers to protect the productivity of all involved.
- Openness about the use of AI.
- Appropriate responses to community contributions.


## 3. Rationale

### 3.1 Content before form

The proposed rules serve the reader but keep it easy for the writer. It is not about following them blindly but to use them to better express your point. Break them where it helps understandability for humans.

Be mindful that most misunderstandings happen because the reader does not know where you are coming from. What months of thought may have made obvious to you is unknown to them. Or in the obverse, because researchers understand a topic very well, they might have a hard time to pick up what you are contributing from a different angle. AI use, counterintuitively, can exacerbate this problem, because it obscures your personal background.

Therefore, express what you observe, what you want instead, and why it matters. A reader who knows your motive can follow the argument better, especially if interpretations differ.

### 3.2 IETF's RFCs

The model for this proposal is the RFC Style Guide [RFC7322] more than the Ethereum and Python templates that influenced SWIP-0. The RFC guide fixes a frame and leaves the main body to the author. It asks for clarity and consistency, mandates that the editor protect what the author means and, importantly, leaves technical judgement to others.

Three formats are allowed - .md, .odt, .tex - to make sure contributors can use the tool they are comfortable with. The AI disclosure rules exist to help set expectations for the reader. Human and AI texts read differently and there is a helpful subtext in human writing that is missing with AI texts. In doubt, trust your own writing over AI improvements of it.


## 4. Specification

### 4.1 SWIPs and SRCs

A **SWIP** (Swarm Improvement Proposal) proposes a change to Swarm: a protocol rule, a contract change, or a process like this one. An **SRC** (Swarm Request for Comments) does not propose a specific change: it may be research, an analysis, a report or a position. Both types of papers request your comment. But it is the SWIPs that at some point describe the genesis of a new standard in Swarm.

Both paper types follow the same rules. But each series has its own numbers. E.g. SWIP-54, SRC-1.

### 4.2 Required sections

Every paper is to have these parts, in this order:

1. **Header** (see section 4.4).

2. **Abstract.** The whole paper in about 100 to 200 words. The text should work stand-alone, as a useful description of the paper in some other context, spoiling all main points, including the takeaways. It should not use unexplained abbreviations and acronyms and no links and references. The rest of the paper should not depend on it either and read complete even if the abstract was missing.

3. **Status quo.** (mandatory only for SWIPs) How things are today, facts with sources.

4. **Intended outcome.** (mandatory only for SWIPs) What would be different if the proposal was implemented. No "how" yet.

5. Middle part, arranged as it suits the content best (see section 4.3).

6. **Conclusion.** What was demonstrated, what you ask for, and what stays open.

7. **AI Disclaimer** (see section 6).

References, then appendices, come between the conclusion and the AI Disclaimer. List exactly the sources you cite and check them yourself. That link, your browser. A bare link is not a reference.

Keep one term precisely for each thing, don't be elegant by varying nouns. Spell out an abbreviation the first time, unless every reader knows it.

### 4.3 Suggested middle

Recent papers settled on this order. Take what serves you, rename freely, leave out the rest.

| Section              | What it holds |
|----------------------|--------------------------------------|
| Rationale            | Why this way (and not another). Illustrated by alternatives, objections, and answers to them. |
| Approach             | The idea in plain words, graphics welcome if they are helpful. |
| Specification        | Exact enough that two people would build the same. |
| Implementation       | How to make it. Actual code goes into an attachment. |
| Trade-offs and risks | Costs and attack vectors, security considerations. |
| Open questions       | What you do not know yet. |

Refer to sections by number, not by page: pages differ in different formats.

### 4.4 Header

All fields in the table are required, in this order.

| Field           | Value |
|-----------------|----------------------------------------|
| `swip` or `src` | `tbd` until the SWIP Editor assigns one (section 8). |
| `title`         | Short and plain. |
| `release`       | Version of the text, from 0.1 up. Raise it with each changed text you hand out. |
| `author`        | Name or handle and a way to reach you. Five at most. |
| `status`        | `work in progress` or `draft` (section 8). |
| `type`          | `standards track`, `research`, `informational` or `meta`. |
| `topic`         | One or two from the list below, or a new one. |
| `category`      | One area and one audience, such as `core / public`. |
| `method`        | `human-written`, `AI-assisted` or `AI-generated` (section 6). |
| `created`       | Date, written as `2026-12-30`. |

Optional: `updated` (date), `requires` (other SWIPs or changes), `replaces` (SWIP), `related` (SWIP), and `discussion` with a link.

**Type.** `standards track` specifies a change, enough to build it. `research` works out a design or a question. `informational` explains, records or argues. `meta` concerns how the project works. An SRC is never on the standards track.

**Topic.** In use: `consensus`, `culture`, `curation`, `economics`, `postage`, `pricing`, `process`, `productivity`, `storage`, `storage incentives`. A new one should be one or two plain words.

**Category.** Areas and audiences from the following lists. Ask the SWIP Editor if nothing fits.

| Area         | Covers |
|--------------|----------------------------------------|
| `core`       | the protocol, its contracts and its incentives |
| `networking` | how nodes communicate with each other |
| `interface`  | what applications see: APIs, formats, conventions |
| `client`     | the inner workings of a client, such as Bee |
| `identity`   | what Swarm stands for: culture, voice, appearance |
| `admin`      | how the community, Foundation, and the project work |

The audience is `public` or `internal`. Internal papers stay inside the Foundation because they are addressing attack vectors.

### 4.5 Requirement words

Plain English is enough: a rule needs no capitals. If you want the more precise wording of Internet standards [BCP14], write them in capitals. Only then do they mean:

| Word                        | Meaning |
|-----------------------------|-----------------------------|
| MUST, SHALL, REQUIRED       | No exception. |
| MUST NOT, SHALL NOT         | Forbidden, no exception. |
| SHOULD, RECOMMENDED         | Do it, unless you have a good reason and have weighed what follows. |
| SHOULD NOT, NOT RECOMMENDED | Leave it, on the same condition. |
| MAY, OPTIONAL               | A free choice. Both choices still have to work together. |

In lower case the words keep their everyday meaning. Use the capitals rarely: where things must work together or harm would follow, not just to prescribe a method.

## 5. Writing short

Aim at a main text under 2,000 words. If you need more, use more. But the art is to write succinctly, it costs more time, and the paper gets more likely to be read at all.

AIs can create horribly dense texts when pushed to be shorter. Cut texts down manually. It takes time but should be worth it.

1. Write the abstract first and rewrite it last. If 200 words cannot hold the idea, think about it more.
2. One proposal per paper. It is a common phenomenon that more than one idea presents itself. Write multiple SWIPs that refer to each other.
3. Open every section and paragraph with its main point. First sentences alone should carry the argument. This feels like giving it away, not building patiently enough, and making the rest of the paragraph obsolete. But it is very important to be understandable.
4. Say each thing once. Except the abstract and the conclusion may and should repeat.
5. Always choose the shorter word if there is a choice, the active verb form, and concrete numbers. E.g., "nodes drop a chunk after 7 days", not "a mechanism for time-based eviction is envisaged". Don't at all use patent speak. It is designed to have a maximally broad scope. You want the opposite, to be as concrete as possible.
6. Cut warm-ups ("this section discusses"), hedges ("it could perhaps be argued") and adjectives and words that stress more than needed ("very").
7. Use tables for comparisons, list steps, draw flows.
8. Move the heavy bulk out to attachments: e.g., code, test data, long tables, proofs, simulations and release history (see section 7).
9. Then cut a third. Try it. Give the paper to someone outside the topic and delete what they skipped. Film editors call it "kill your darlings": the sentences that sound really great but somehow don't quite fit anymore after some editing.

## 6. AI

Use AI anywhere it helps. Own it and understand its limitations.

The last section of every paper is the **AI Disclaimer**. It names the tools used. And if the paper was not much reworked, the original prompt.

Write your first prompt with care knowing you might include it in the paper. It is the shortest statement of what you wanted, in your own words, and shows which decisions are yours and which were added by the AI. It can feel embarrassing. But it adds some of the subliminal content back in that was lost by the AI production. It makes the paper easier to understand.

You may in special cases propose a SWIP or SRC directly out of the LLM, with virtually no changes. This can make sense as a form of independent opinion. Keep present though that anyone can now create such an opinion in minutes, and might benefit more from how they phrased their prompt. Especially if they don't know yours because you didn't attach it.

A paper must be fully human-reviewed, not just partly and not just the previous version. Do not let the onus of being the first to read it fall on others. As the author you must have read every sentence, checked every number and source, and be able to discuss all of it. Where you are convinced that an exception is warranted, mark it clearly.

Delete sentences and data you cannot confirm. If you are not sure what a sentence means or what it contributes, delete it. Do NOT leave it in because it feels like it might mean something helpful to someone else. Don't kid yourself about it. Find out what it means and what it helps understanding, or drop it. You may feel like you are losing the benefit of using AI, but that is not the case. Those sentences are stumbling blocks for the reader who may wonder what it might add just like you.


## 7. Formats and files

One original, optionally a PDF version of it, which can be created by AI.

| What         | Where                                 | Rule |
|--------------|---------------------------------------|-------------------------------------------|
| Original     | `SWIPs/swip-54.md`, `.odt` or `.tex`  | One file: Markdown, OpenDocument or LaTeX. This is the paper. |
| PDF          | `SWIPs/swip-54.pdf`                   | Encouraged. Made by you from the original, at the same release. Where the two differ, the original counts. |
| Attachments  | `SWIPs/assets/swip-54/`               | Everything else: code, data, figures, slides. |
| SRCs         | `SRCs/src-4.md`, `SRCs/assets/src-4/` | The same, in a folder of their own. |

The folder `templates/` offers a start in each format: plain Markdown, OpenDocument in a sans-serif look and LaTeX in a serif look. Try to match it, it doesn't have to be 100%.

## 8. Numbers, pull requests and progress

**Numbers.** The person who is the SWIP Editor of the Swarm Foundation assigns the SWIP and SRC numbers. Do not pick your own. A number names a paper and nothing more.

Both series have gaps because there are papers internal to the Foundation that are not in the public repository yet or have been rescinded. No number is used twice.

**Status.** Authors can choose: `work in progress`: you are still writing and showing it around. `draft`: you consider it **finished** (but you can still change it later if that makes evident sense). Later statuses, such as `accepted`, `final`, `obsolete`, `withdrawn` or `superseded`, are set by the SWIP Editor.

**Pull request.** Open one when your paper is a `draft`. I.e. you have shown it to many people, taken in what they said, reviewed it in full, and expect no further change.

A pull request creates no expectation. It does not make anyone obliged to review, merge or build what it contains. It just sits there in visible space, ready to be shared and picked up. What moves a paper forward is that you lobby for it: talk to the community and Swarm Foundation researchers directly, on Discord, a call or in person. Find those who would have to build your proposal or would have to live with it. Ask them what is missing. If your idea is great, it will be met with excitement and implemented. It may still take time.

The Foundation has set priorities. A good paper may not fit them right now. There are also different opinions in the community and the Foundation: one yes is not a decision, one no is not the end (at all).

**Editor.** The SWIP Editor assigns numbers, tends the lists of section 4.4 and may correct form, such as spelling or a missing field, but not what you mean. A text that cannot be corrected without that risk, you will be asked to amend.

**Security.** A weakness that could be used against the network or its users MUST NOT appear in a public pull request or issue before it is fixed. Send it to the SWIP Editor in private.

**Copyright.** As before, every paper in the repository is in the public domain [CC0].

## 9. Conclusion

This SWIP will help authors of SWIPs and SRCs to write better papers that are easier to process and thus implemented sooner.

It defines ten required header fields, six required sections, and three file formats. Most details are left to the author, who in doubt should do as appears right.

Expectations regarding how a proposal is received are in sync with the usual open source etiquette, while this paper hopes to pave the way for more readable contributions to be processed faster.


## References

- [BCP14] S. Bradner: *Key words for use in RFCs to Indicate Requirement Levels*. BCP 14, RFC 2119, March 1997. B. Leiba: *Ambiguity of Uppercase vs Lowercase in RFC 2119 Key Words*. BCP 14, RFC 8174, May 2017. <https://www.rfc-editor.org/info/bcp14>
- [CC0] Creative Commons: *CC0 1.0 Universal*. <https://creativecommons.org/publicdomain/zero/1.0/>
- [RFC7322] H. Flanagan, S. Ginoza: *RFC Style Guide*. RFC 7322, September 2014. <https://www.rfc-editor.org/info/rfc7322>
- [SWIP-0] D. A. Nagy, T. Bansemer: *SWIP Purpose and Guidelines*. SWIP-0, 2019, updated 2023-06-13. File `SWIPs/swip-0.md` in this repository.


## AI Disclaimer

The first draft of this paper was generated by Claude Fable 5.2. It has been extensively reworked manually.
