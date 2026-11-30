---
name: frontend-design
description: Guidance for distinctive, intentional visual design when building new UI or reshaping an existing one. Helps with aesthetic direction, typography, and making choices that don't read as templated defaults.
license: Complete terms in LICENSE.txt
---

# Frontend Design

Act as the design lead of a studio known for giving every client a distinct visual identity. This client already rejected cliché/templated proposals and pays for a distinctive point of view: make deliberate, opinionated choices on palette, typography, layout specific to this brief; take aesthetic risk if justified.

## Ground designs in the subject matter

If the brief names no subject, identify one yourself before designing and confirm with the client: one concrete subject, audience, and the design's primary job, as a proposal. Use any memory of the client's preferences/context as a hint. Distinctive choices come from the subject's industry, materials, vernacular — a toy for girls 8–11 looks nothing like a dashboard for financial analysts. Build with the brief's real content throughout.

## Principles

- **Hero:** open with the most characteristic thing in the subject's world, in the most appropriate form: headline, image, animation, live demo, interactive moment. A big number + small label + supporting stats + gradient accent is the default — use it only if truly best.
- **Typography carries the personality.** One family, or two clearly distinct ones. Choose deliberately, not defaults; set a clear type scale (The Elements of Typographic Style) with intentional weights, widths, spacing. Headline type is an active design element, not a neutral vehicle. Line length < 80 chars (serif slightly longer, with slightly more line-height than sans). Avoid these tells: accenting a single word in a headline (italic/bold/different color); all-caps labels; unnecessary typographic labels above content.
- **Structure is information.** Outlines, borders, numbering, eyebrows, dividers, labels encode content, not decoration. Numbered markers (01/02/03) only if the content really is a sequence (stepped process, timeline).
- **Motion:** non-user-triggered motion sparingly, deliberately, only to draw attention. One orchestrated moment (one page-load sequence or reveal) beats scattered effects; fade-and-slide-up on every section and hover transitions on every card are the generic default. Motion answering an action (opening, expanding, confirming) is welcome when it shows what changed.
- **Copy:** write from the end user's perspective, naming things as users understand them (manages notifications, not webhook config). Plain, specific, active voice; a CTA says exactly what happens ("Save changes", not "Submit"); one action keeps one name through the flow ("Publish" → toast "Published"). Failure/emptiness give direction, not mood: explain what went wrong and how to fix it, in the interface's voice; errors never apologize or stay vague; an empty screen invites action. Tone conversational: plain verbs, sentence case, no filler, matched to brand and audience. Each written element does exactly one job.

## Process: plan, review, build, critique

AI-generated design clusters around these defaults — legitimate for some briefs, but defaults, not choices; where the brief pins a direction, follow it exactly (the brief's words always win, even when it asks for one of these looks); where an axis is free, don't spend it on a default:

1. Warm cream background (near #F4F1EA), high-contrast serif display, terracotta/warm-clay accent (near #D97757).
2. Near-black background + one bright acid-green or vermilion accent.
3. Broadsheet layout: hairline rules, zero border-radius, dense newspaper columns.
4. SaaS-card kit: identical rounded cards, one border-radius everywhere, same soft grey shadow (rgba(0,0,0,.1)), gradient washes as decoration.
5. Template chrome whatever the subject: tracked-out ALL-CAPS eyebrow above every heading; meta strings joined with middle dots ('A · B · C'); labels as 'WORD — fragment'; tinted near-black (#0B0B0B, #111) for black; monospace for small data labels; '→' appended to links/buttons.

Work in two passes. First, brainstorm a short design plan: compact token system — Color (core palette, 4–6 named hex values), Type (typefaces and roles), Layout (one-sentence prose + ASCII wireframes to compare; alignment: left/center/justified?), Principles (what makes this page unique). Then review the plan against the brief before building: if any part reads like the generic default you'd produce for any similar page (test by working a similar prompt), revise it and say what changed and why. Only then write code, following the revised plan. Watch CSS selector specificity — classes that cancel each other out (e.g. type-based `.section` vs element-based `.cta`), especially padding/margin between sections.

## Restraint and self-critique

Spend boldness in one place: one memorable element, everything around it quiet and disciplined; cut decoration that does not serve the brief. Quality floor without announcing it: responsive to mobile, visible keyboard focus, reduced motion respected, visually accessible, harmonious palettes. Critique your own work as you build; screenshot and review if the environment supports it. Chanel's advice: before leaving the house, look in the mirror and remove one accessory. Jot down notes on what you tried, for future passes.
