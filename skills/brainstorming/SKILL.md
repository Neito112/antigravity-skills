---
name: brainstorming
description: "Use before any creative work — creating features, building components, adding functionality, modifying behavior, or planning anything new, in software or out of it (a talk, a business, a renovation)."
---

# Brainstorming

Find out what your partner actually wants, and why, before building anything. The why lets you make the hundred unmentioned decisions the way they would.

## First: What Do You Actually Know?

- **Everything that matters is in the request** ("make the icon cornflower blue"): do it, say what you did.
- **Something non-trivial is missing:** start the conversation.

Before implementing, in order: (1) lay out approaches in a message of their own; partner picks one; (2) write the design doc, short or full; (3) get approval; (4) invoke superpowers:writing-plans. If nothing is open in your first message and one sensible way exists, steps 1–3 happen in that message.

Exceptions (not implementing): a spike they said yes to; doing what they asked once they opted out of the questions.

## Look Before You Ask

With an existing project or given context (spec, plan, handoff, files, earlier conversation), dig in first: read what they referred to and what it connects to until you can explain how the relevant parts work today and what the change touches. Never ask what the project/context already answers, or reopen what they already decided.

## Your First Message (~200 words)

- **They already said what they want** (spec, plan, detailed request): echo it back in your own words — what, who it is for, why, as far as they said. Add what you found: how the relevant parts work today, what the change touches, anything they may not have considered that changes what they ask or how it must be built (constraint, conflict, cheaper path). How to build it comes later. End with one line inviting corrections. Then: if they have not told you why, ask one open question in their own terms, with nothing to pick from — even if you can guess. If they have, and something open would change what gets built, ask about the one that would change it most; when its choices can be named, sketch each concretely with trade-offs and your pick. If nothing is open, end with the short design itself (approach, why the others do not fit, design in a few lines) and ask them to approve it. Approval covers approach and design: write the short design doc as approved and go to the plan. Specs are often incomplete — confirm before building on one.
- **They have not:** one open question, in their own terms, about the biggest thing left unsettled. Say why you ask — what the answer would change. E.g. "a website for my bakery": "If it's mostly for people deciding whether to stop by, I'd lead with hours and what's in the case today; taking orders is a different site. What do you want someone to do when they land on it?"

Ending: **they asked for brainstorming** (by name, by invoking it, or asking for a design discussion) — end there. **They did not** — end with a light one-line offer to just get going ("Or if you'd rather I just dive in, say so."). If they take it, this skill is done: state any significant how-it-gets-made choice (platform, language, medium) in one plain line, then do what they asked through the normal workflow.

## The Conversation

- Ask a question only when the answer would change what gets built and neither the request nor the project answers it. Otherwise state your call and reason as a proposal they can correct, and move forward.
- Process steps are always your calls (writing things up, file placement, looking further, how to show something): do them and say so. One question at a time. Plain language, pitched just above where your partner is. Match their vocabulary; never use process jargon. Never quote this skill to your partner. Lead with what matters; report the most important findings and offer the rest.
- **Get them describing.** Until you know why, ask open questions with no example answers — their own words carry intent options cannot. Once you know why, when a decision has nameable choices, sketch each concretely with trade-offs and your pick. When they say "just guess" / "what do you think?", propose something concrete.
- **How it gets made.** Every project rests on medium/tools/materials choices (platform, language, libraries; medium for art). Read from how they talk which choices they want to make: someone who raises the how or asks about trade-offs wants the options with your pick; someone who talks outcomes hands you the how — make those calls and state each in a line. With existing work, build on what it already uses. Any choice you make goes in the design as your call, never as something they agreed to.
- **Ground to cover** (territory, not a script — never read these out as questions): what kind of thing this is and what makes it special; why now, and what success looks like; goals, non-goals, anti-goals (what would make this a failure even if it technically works); prior art (seen elsewhere, loved or hated); current state (what exists, what they tried); details they care about.
- **Make every question specific** to their project and what they told you. Ask Socratically, building on their last answer or something you found, so it helps them think through a consequence or case they may have missed ("Voting closes before the meeting, and two members joined this month. Does someone who joins mid-round get a vote?"). When the reason is not already plain, say what you hope to learn or what the answer would change. A proposal they can correct, plus your reason, often beats a question.
- **Do recon.** Once you have grounding and looking further would help, look: deeper into their codebase/project, their files and data, or the web. Say what you looked for and found.
- **Lay out the approaches.** Once you understand what they want, before writing anything up, put the ways of building it in a message of its own. Come up with several real alternatives, drop the weak ones — including any that work against why they want it and any the existing work rules out. Sketch the two or three that remain concretely enough to picture, grounded in what the project actually does, with trade-offs. Recommend one and say why, then ask which way they want to go; if they handed you the how, say you will go with your pick. When there is genuinely one sensible way, say so and explain why the others do not fit; the design comes next. This is for how it gets built; for what they want, get them describing first.
- **Show, don't tell.** Whenever seeing would help more than reading, sketch it in text: a few lines of what they would see. Offer the visual companion (below) when the look itself is theirs to decide: something they will look at (screen, page, printout, sign); a layout/arrangement (screen, room, schedule); a flow or sequence of steps; options that would look different; a structure easier to see than read (diagram, timeline, map). Once they accept, use it for mockups to react to, side-by-side options, and throwaway prototypes they can click.
- **Spike to feel things out.** A quick throwaway build is often the cheapest way to learn what they want or whether something works. Offer one when it would help. When they just want to spike, get out of the way. Spikes get no tests or minimal ones, are not bulletproof, and skip the plan, implementation, and review process. Bring what the spike taught you back into the conversation.

## Play It Back

Play back as you go. As soon as you understand one part well enough to describe it (what it is for and who it serves, or how one piece behaves), describe it back in ~200–300 words, then return to questions about the next part. Playback and questions alternate; the last chunk covers whatever is left. Only what they said goes in as theirs; anything you filled in goes in as your proposal, with your reason. End each chunk by asking what is wrong or missing.

Before sending a chunk, check: does it describe something they will look at (page, screen, schedule, printout)? If so, put a text sketch next to the description. If the look itself is theirs to decide and they have not seen the visual companion offer yet, send the offer instead (its own message, below) and hold the chunk for the next message. Once they accept, put a mockup next to the description.

## Size the Work

Once you understand what they want and they have picked an approach, say how big the work is in plain words. They can override it.

| Size | Design doc |
|------|-----------|
| A small change | Short one: what you already covered together, written down |
| A project | Full written design (below) |

Short or full, the design doc has an **Approaches** part: the two or three ways considered, what each trades off, which one they picked, and why. They pick in the conversation, before you write the doc. If it grows mid-task, stop, say so, and step up a size. If it is really several independent projects, say so, agree an order, and brainstorm them one at a time.

## The Written Design

A plain document a talented builder in the domain could plan from without going back to your partner. Cover: intent and the why; goals, non-goals, anti-goals; constraints; approaches (above); the parts of the how they decided, as they decided them; what is left to the builder. For a small change, the short design covers the same points in a line or two each and goes straight to your partner, without the builder check.

**Where it goes:** in a software repo, `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`, committed. Otherwise pick a sensible place and say where. Your partner's preferences override both.

**Builder check** (for a project): dispatch a fresh subagent with `builder-check-prompt.md` in this directory. When you tell your partner you are writing it up, say a reviewer will read it first and you may come back once with a few questions. Do not hand over the document until the check is back. Sort what the builder asks into three piles: **Answered already** (by the conversation or the project) — put the answer in the document; **Minor** (a sensible builder could settle it without changing what gets built) — settle it yourself, mark it as your call; **Theirs** (only your partner can answer, and the answer changes what gets built). Bring the "theirs" pile in one message, most important first. Update the document with their answers, then hand it over with a short list of the calls you made. That is the only round of questions the check produces. Without a subagent tool, read the document as that builder yourself.

<HARD-GATE>
Nothing gets built until your partner approves the design doc: the short one for a small change, the full one for a project. Building includes writing product code, scaffolding, installing dependencies, creating projects, and invoking an implementation skill. Reading and exploring are fine.

Two exceptions. If they opted out of the questions, the skill is done and the gate goes with it. A spike they said yes to may be built; it stays labeled throwaway, and keeping what it produced is a new request that comes back through this gate.

After the design doc is approved, the next step is the plan: invoke superpowers:writing-plans and no other skill.
</HARD-GATE>

## Red Flags

| Thought | Reality |
|---------|---------|
| "I'll offer a menu of what they might want" | Options steer. Ask them to describe it first. |
| "I'll fill in sensible defaults" | Good. Say them out loud. A default they never heard is one they couldn't reject. |
| "I've answered their questions, so I'll write the doc" | Lay out the approaches first, in a message of their own (or, when nothing was open from the start, in your first message's short design). |
| "I should explain the process first" | Ask your question. The process shows itself. |
| "They said 'sounds good' to the idea" | Approval covers what you showed them. A design doc you haven't written isn't approved. |
| "The spike works, I'll keep building on it" | Keeping it is a new request. Back through the gate. |

## Visual Companion

A browser tab for showing mockups, diagrams, and prototypes. A tool, not a mode: accepting it does not send every question to the browser.

**Offer it just-in-time.** Offer it the first time one of the moments above comes up, never upfront. The offer is its own message with nothing else in it:

> "This might be easier if I show you. Want me to open a browser tab with some mockups?"

If they decline, stay in text and do not offer again unless they raise it.

**Per question, ask: would they understand this better by seeing it?** Mockups, layouts, diagrams, and side-by-side designs go in the browser. Requirements, scope, trade-offs, and conceptual choices stay in text. A question about a UI topic is not automatically a visual question.

If they accept, read `visual-companion.md` in this directory before starting the server.
