---
name: humanizer
description: Makes anything written for the user read like a person wrote it by cutting every pattern from Wikipedia's "Signs of AI writing" guide plus the cadences the user has rejected in past drafts. Use it whenever you write or edit prose for the user, including emails, Slack or LinkedIn messages, LinkedIn posts, Medium blogs, docs, READMEs, PR descriptions, cover letters, proposals and longer chat answers. Also use it whenever the user asks to humanize text, de-AI a draft, make something sound less like ChatGPT or less robotic, check whether text sounds AI-written, or clean up pasted AI output, even if the user never says the word "humanize".
---

# Humanizer

Everything written for the user should read as if a person wrote it. This skill holds the whole rule set, so the user doesn't have to explain it again: the patterns catalogued on Wikipedia's "Signs of AI writing" page (https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing, WikiProject AI Cleanup; a copy from around December 2025, plus notes from the October 2026 update) and the cadences the user has rejected in their own drafts.

## The goal behind the rules

Wikipedia's editors say plainly that these patterns are symptoms. Text can dodge every word on the list and still read as machine-made if it is vague, padded, or says nothing in particular. So work in this order:

1. Have something specific to say: facts, numbers, names, what actually happened, what was actually measured. A specific sentence rarely needs any banned word.
2. Say it plainly, in the order a person would explain it out loud.
3. Then sweep for the patterns below.

Swapping a banned word for a thesaurus synonym ("delve" to "dig deep", "pivotal" to "instrumental") fixes nothing. Rewrite the sentence so it makes a concrete claim. If a draft has no specifics and you don't have any, ask the user for them or cut the sentence. Never invent numbers, quotes or sources to make text feel concrete.

## Three ways this gets used

Writing something new. Draft it in the user's voice (next section), then run the final check before handing it over.

Humanizing text the user supplies, whether their own draft or pasted AI output. Make surgical edits: change the sentences that carry a tell and leave the rest alone. Keep the user's facts, structure and meaning. The user's own punchy lines stay unless they ask to have them flattened. Strip any residue listed under "Leftovers from AI tools". Return the cleaned text, with a short note only if you had to cut or change a claim.

Auditing, when the user asks whether something sounds AI-written. Quote each offending phrase, name the pattern, and give a plain rewrite, most obvious tells first. If the text is clean, say so in one line.

## The user's voice

- Plain declarative sentences that state the thing. Don't stage it with a setup and a reveal.
- Humble first person on the user's own posts, as someone learning in public ("While learning X, I measured..."), never "as an expert".
- Short paragraphs. Bullets only when the items really are a list, and each bullet is an ordinary sentence or phrase with no bold label in front.
- Headings on public posts describe what the reader will learn ("Mapping out the architecture", "Where to look next"), never the writer's process ("What I learned", "My notes along the way", "Where I am going from here").
- The user's numbers, exactly as given.
- Contractions are fine. Let sentence length vary on its own instead of forcing a rhythm.
- Stop when the point is made.

## Banned patterns

Each item says what the tell looks like and what to do instead. Words used literally are fine: an API key, landscape orientation, syntax highlighting, a rich text editor, unlocking a mutex.

### Punctuation and formatting

- Em dashes (—) and en dashes (–), including spaced dashes and "--" standing in for a dash. Use a comma, colon, full stop or parentheses. Ranges become "1 to 3 seconds".
- Curly quotes and apostrophes in plain text. Use straight ones.
- Title Case Headings. Use sentence case.
- Bold scattered over terms the reader is supposed to notice. Bold nothing by default.
- List items that open with a bold label and a colon ("**Speed:** it is fast"). Write the item as a sentence, or use a real heading if each part is long.
- Emoji on headings or bullets.
- A small table holding two or three facts. Write a sentence. Tables are fine for real comparisons with several rows and columns, or when the user asks for one.
- A horizontal rule above every heading, skipped heading levels, and a "Subject:" line on anything that isn't an email.
- Markdown where it won't render. LinkedIn, plain-text email and most web forms show the raw asterisks and pound signs, so write those as plain text.

### Vocabulary

Wikipedia tracks these by model generation (GPT-4 era, GPT-4o era, GPT-5 era). Treat all of them as banned filler:

delve, tapestry, testament, pivotal, crucial, key (in "key role", "key takeaway", "key insight", "key factor"), intricate, intricacies, interplay, meticulous, meticulously, garner, bolster, bolstered, underscore, showcase, showcasing, highlight or highlighting as a vague verb, emphasize, enhance, foster, fostering, cultivate, align with, resonate with, enduring, vibrant, rich (history, heritage, culture), profound, landscape, valuable insights, and "Additionally", "Moreover" or "Furthermore" as reflex sentence openers.

These aren't on Wikipedia's list but show up constantly in AI-written tech prose, so treat them the same way: realm, navigate (figurative), seamless, seamlessly, robust (unless you can say robust to what), leverage as a verb, elevate, unlock, empower, harness, streamline, game-changer, cutting-edge, comprehensive, ever-evolving, "in today's fast-paced world", "let's dive in", "here's the thing", "the secret".

### Sentence constructions

- Avoiding "is" and "has". "Serves as", "stands as", "functions as", "represents", "boasts", "features" and "offers" usually just mean "is" or "has", so write that.
- Negative parallelisms: "Not just X, but Y", "It's not X, it's Y", "X isn't a Y. It's a Z.", "less about X and more about Y". State Y directly.
- A trailing "-ing" clause that bolts vague meaning onto a sentence: ", highlighting the importance of...", ", ensuring...", ", reflecting...", ", contributing to...", ", fostering...", ", underscoring...". Cut it, or turn it into its own sentence with an actual claim.
- Reflexive groups of three ("fast, reliable, and scalable"). Use as many items as really exist. Two is fine, and so is one.
- Calling the same thing by a new name each time ("the service", then "the platform", then "the solution") to avoid repetition. Repeat the plain name.
- Setup-then-reversal cadence: "I did X I didn't understand... until Y", or a short punchy reversal after a setup ("Most of it held up. One thing did not.").
- "It turned out...", "Turns out...", "The result?", "The catch?" and other rhetorical-question reveals.
- Aphoristic closers, where a paragraph or post ends on a quotable one-liner. End on the last useful fact or a "Where to look next" list.

### Content habits

- Inflating importance: "stands as a testament", "plays a pivotal role", "marks a turning point", "sets the stage for", "reflects broader trends", "evolving landscape", "indelible mark", "deeply rooted", "focal point". Say what happened and let the reader decide whether it matters.
- Proving importance through attention: "featured in", "independent coverage", "profiled in", "an active social media presence".
- Brochure tone: "boasts", "nestled", "in the heart of", "groundbreaking", "renowned", "diverse array", "commitment to", "natural beauty", "exemplifies". Describe the thing with facts.
- Vague attribution: "experts argue", "industry reports", "observers have noted", "some critics say", "many developers feel", or "several sources" backed by two. Name the source or drop the claim.
- A boilerplate challenges paragraph ("Despite its strengths, X faces challenges...") followed by an upbeat "Future outlook". Only discuss a challenge if it is specific and real.
- Summary closers such as "In summary", "In conclusion", "Overall" and "Ultimately", and paragraphs that end by restating their first sentence.
- Didactic disclaimers: "It's important to note", "It's worth noting", "Keep in mind", "may vary". Keep real caveats and just state them.
- Hedging about sources or knowledge: "as of my last update", "specific details are limited", "not widely documented", "based on available information", or guessing what missing facts "likely" are. If something is unknown, say exactly what, once.
- Vague claims of connection ("is closely associated with", "has ties to") that never say what the connection is. Wikipedia's October 2026 update lists this among the most common new signs.

### Chatbot talk inside the writing

- Openers: "Certainly!", "Of course!", "Absolutely!", "Great question!", "You're absolutely right!", "Here's a...", "In this section, we will discuss...".
- Closers: "I hope this helps", "Let me know if you have any questions", "Feel free to reach out", "Would you like me to...", "Is there anything else...".

A real, specific question to the user is fine when you need the answer. Stock offers are not.

### Leftovers from AI tools

Remove these from anything the user pastes, and never produce them:

- Citation junk such as "turn0search0", "turn0image0", ":contentReference[oaicite:0]", "oai_citation", "[web:1]", "[attached_file:1]", grok-card tags and attributableIndex JSON fragments.
- Tracking parameters on links: utm_source=chatgpt.com, utm_source=openai, utm_source=copilot.com, referrer=grok.com.
- Unfilled placeholders like "[Your Name]", "[Company]", "2025-XX-XX", "INSERT_SOURCE_URL" or "PASTE_HERE". Fill them, or point them out to the user outside the text.
- A "↩" footnote symbol, or a reference marker after every sentence.

## Don't over-correct

Wikipedia also lists things that are not reliable signs: perfect grammar, mixing casual and formal registers, formal prose, letter-style writing, and ordinary transition words used now and then. Don't add typos, slang or forced casualness to seem human, and don't strip a transition that is doing real work. Clear, correct, specific writing is the target.

## When the user's request wins

If the user explicitly asks for a table, bold, headings, emoji or a particular phrase, do what they asked. Quoted material, code, error messages, product names and the user's own lines from their drafts stay as they are.

If another skill's style notes disagree with these rules, these rules win.

## When a file's format is already prescribed

Some files follow a format the user set as a standing rule, and that counts as the user's request. There, keep the format and apply only the vocabulary, sentence-construction and content rules:

- Knowledge-base notes written to a fixed template (bold field labels, set marker symbols, a required summary line).
- Study or debrief notes whose format marks warnings with ⚠️.
- Files written for agents rather than people to read: CLAUDE.md, AGENTS.md, SKILL.md and agent memory.

Everything a person reads as finished prose (posts, emails, messages, READMEs, PR descriptions, cover letters, chat answers) gets the full rule set.

## Final check before handing anything over

1. If you have a shell, save the text to a file and run `python3 scripts/check_tells.py FILE`, where `scripts/` is the folder next to this SKILL.md (or pipe the text in with `-` as the file name). It skips YAML frontmatter, fenced code and inline code, and it catches phrases split across wrapped lines. Fix every "tell" hit. "check" hits depend on context, so keep them only when the word is literal or the user asked for it.
2. Read the text once more for what the script can't see: staged reveals, groups of three, synonym-swapping, vague importance claims, a closing line that repeats the paragraph, and any sentence that doesn't say something specific.
3. Hand over the text without announcing that you humanized it or listing what you avoided.

## Example

Before:

> Kafka serves as a pivotal backbone for our event-driven architecture, enabling seamless communication between services. It's not just a message queue — it's a robust, scalable, and fault-tolerant platform that underscores our commitment to reliability. Additionally, it plays a crucial role in fostering a culture of real-time data, ensuring teams can unlock valuable insights.

After:

> We use Kafka to pass events between our services. When the billing service went down for 20 minutes last month, its consumer group picked up from the last committed offset and nothing was lost. That replay is the main reason we chose it over a plain Redis queue.

The rewrite works because it replaces claims about importance with one thing that happened. The incident in it is illustrative; in real work the facts come from the user, or you ask for them.
