#!/usr/bin/env python3
"""Scan text for AI-writing tells.

Rules come from Wikipedia's "Signs of AI writing" page plus the
user's own banned cadences. Standard library only.

Usage:
    python3 check_tells.py draft.md [more files ...]
    cat draft.md | python3 check_tells.py -

Each hit prints as:
    file:line:col  LEVEL  category  "matched text"  -> what to do

LEVEL is "tell" (fix it) or "check" (fine only if the word is literal or
was asked for). Fenced code blocks, `inline code` and a leading YAML
frontmatter block are skipped. Phrases are matched across hard-wrapped
lines: each paragraph or list item is scanned as one run of text.
Exit status is 1 if any "tell" was found, otherwise 0.
"""

import bisect
import re
import sys

TELL = "tell"
CHECK = "check"
I = re.IGNORECASE

RULES = []


def rule(level, category, pattern, fix, flags=I):
    RULES.append((level, category, re.compile(pattern, flags), fix))


# Sentence start: start of a text run (after list markers / quote marks) or after . ! ?
SS = r"(?:^\s*(?:[-*+>]\s+|\d+[.)]\s+)?|[.!?]\s+)"

# ---------------------------------------------------------------- punctuation
rule(TELL, "em dash", "—", "use a comma, colon, full stop or parentheses", 0)
rule(TELL, "en dash", "–", "write 'to' for ranges; otherwise a comma or colon", 0)
rule(TELL, "double-hyphen dash", r"(?<=\w) -- (?=\w)|(?<=[a-z])--(?=[a-z])",
     "use a comma, colon, full stop or parentheses", 0)
rule(CHECK, "curly quote", "[“”‘’]", "use straight quotes", 0)

# ---------------------------------------------------------------- vocabulary
VOCAB_TELL = [
    r"delv(?:e|es|ed|ing)", r"tapestr(?:y|ies)", r"testament", r"pivotal",
    r"crucial(?:ly)?", r"intricate(?:ly)?", r"intricac(?:y|ies)", r"interplay",
    r"meticulous(?:ly)?", r"garner(?:s|ed|ing)?", r"bolster(?:s|ed|ing)?",
    r"underscor(?:e|es|ed|ing)", r"showcas(?:e|es|ed|ing)",
    r"emphasi[sz](?:e|es|ed|ing)", r"enhanc(?:e|es|ed|ing)",
    r"foster(?:s|ed|ing)?", r"cultivat(?:e|es|ed|ing)", r"vibrant",
    r"profound(?:ly)?", r"enduring", r"realm", r"seamless(?:ly)?",
    r"empower(?:s|ed|ing|ment)?", r"game[- ]changer", r"cutting[- ]edge",
    r"ever[- ]evolving", r"groundbreaking", r"renowned", r"nestled",
    r"boast(?:s|ed|ing)?", r"exemplif(?:y|ies|ied|ying)",
    r"align(?:s|ed|ing)? with", r"resonat(?:e|es|ed|ing) with",
    r"valuable insights?", r"diverse array", r"natural beauty",
    r"in the heart of", r"rich (?:history|heritage|culture|tradition|tapestry|legacy)",
    r"key (?:role|takeaways?|insights?|factors?|players?|components?|aspects?|drivers?|moment|benefits?|features?|considerations?)",
]
for w in VOCAB_TELL:
    rule(TELL, "AI vocabulary", rf"\b{w}\b",
         "rewrite the sentence with a concrete claim (don't just swap in a synonym)")

VOCAB_CHECK = [
    r"landscape", r"navigat(?:e|es|ed|ing)", r"robust(?:ly|ness)?",
    r"leverag(?:e|es|ed|ing)", r"elevat(?:e|es|ed|ing)", r"unlock(?:s|ed|ing)?",
    r"harness(?:es|ed|ing)?", r"streamlin(?:e|es|ed|ing)", r"comprehensive",
    r"highlight(?:s|ed)?", r"commitment to", r"dive (?:deep )?into",
    r"enhancements?",  # literal in issue trackers ("feature enhancement")
]
for w in VOCAB_CHECK:
    rule(CHECK, "AI vocabulary (if figurative)", rf"\b{w}\b",
         "fine if literal; if figurative, say the plain thing")

rule(CHECK, "reflex transition", SS + r"(Additionally|Moreover|Furthermore)\b",
     "fine once in a while; cut it if it's a reflex")

# ---------------------------------------------------------------- constructions
rule(TELL, "copula avoidance", r"\b(?:serves?|served|serving|stands?|stood) as\b",
     "use 'is' / 'was'")
rule(CHECK, "copula avoidance", r"\b(?:functions?|acts?) as\b|\brepresents an?\b",
     "often just means 'is'")
rule(TELL, "inflated importance",
     r"\bplay(?:s|ed|ing)? an? (?:vital|pivotal|crucial|key|significant|important|central|major) role\b",
     "say what it actually does")
rule(TELL, "inflated importance",
     r"\bset(?:s|ting)? the stage\b|\bmark(?:s|ed|ing)? an? (?:shift|turning point|milestone|new era)\b"
     r"|\bevolving landscape\b|\bindelible mark\b|\bdeeply rooted\b|\bfocal point\b"
     r"|\breflect(?:s|ed|ing)? (?:a )?broader\b|\bpaving the way\b|\bturning point\b",
     "say what happened and let the reader judge")
rule(TELL, "negative parallelism",
     r"\bnot (?:just|only|merely|simply) [^.!?]{1,80}?\b(?:but|it's|it is)\b",
     "state the second half directly")
rule(TELL, "negative parallelism",
     r"\b(?:it's|it is|this is|that's|that is) not [^.!?]{1,60}?[,;:]\s*(?:it's|it is)\b",
     "state the second half directly")
rule(TELL, "negative parallelism",
     r"\bisn't (?:just )?(?:a|an|about) [^.!?]{1,60}?[.;,]\s*(?:it's|it is)\b",
     "state the second half directly")
rule(TELL, "negative parallelism", r"\bless about [^.!?]{1,60}? more about\b",
     "state the second half directly")
rule(TELL, "trailing -ing clause",
     r",\s+(?:highlighting|underscoring|emphasi[sz]ing|ensuring|reflecting|symboli[sz]ing"
     r"|contributing to|fostering|cultivating|encompassing|showcasing|solidifying"
     r"|reinforcing|cementing|marking)\b",
     "cut the clause, or make it its own sentence with a concrete claim")
rule(TELL, "staged reveal", r"\b(?:it )?turn(?:s|ed) out\b", "just state the fact")
rule(TELL, "staged reveal",
     SS + r"(?:The|And the|But the) (?:result|catch|kicker|answer|twist|problem|secret|truth|best part)\?",
     "just state the fact")
rule(TELL, "staged reveal", r"\bhere's the (?:thing|kicker|catch|twist)\b", "just state the fact")
rule(TELL, "vague attribution",
     r"\b(?:experts|observers|critics|analysts|commentators|industry reports?|some people|many developers|studies)"
     r"\s+(?:have\s+)?(?:argue|argued|say|said|note|noted|cited|suggest|suggested|believe|agree|show|shown|feel)\b",
     "name the source or drop the claim")
rule(CHECK, "notability padding",
     r"\b(?:independent coverage|profiled in|featured in|active social media presence|media outlets)\b",
     "only keep if the coverage itself is the point")
rule(TELL, "challenges formula",
     r"\bdespite (?:its|their|these|this|the) [^.!?]{0,60}\bfac(?:e|es|ed|ing)\b|\bfuture (?:outlook|prospects)\b",
     "only discuss a specific, real challenge")
rule(TELL, "summary closer",
     SS + r"(?:(?:In summary|In conclusion|To summari[sz]e|To sum up|In essence|All in all)\b|(?:Overall|Ultimately),)",
     "end on the last useful fact instead")
rule(TELL, "didactic disclaimer",
     r"\b(?:it's|it is) (?:important|crucial|critical|essential|worth) (?:to (?:note|remember|consider|mention)|noting)\b"
     r"|\bworth noting\b",
     "just state the caveat")
rule(CHECK, "didactic disclaimer", r"\bkeep in mind\b|\bmay vary\b", "just state the caveat")
rule(TELL, "knowledge hedging",
     r"\bas of my (?:last|latest) (?:knowledge |training )?(?:update|cutoff)\b"
     r"|\b(?:specific )?details (?:are|remain) (?:limited|scarce)\b"
     r"|\bnot widely (?:documented|available|disclosed|reported)\b"
     r"|\bbased on (?:the )?available information\b"
     r"|\bin the (?:provided|available) (?:sources|search results)\b"
     r"|\bmaintains? a low profile\b",
     "say exactly what is unknown, once")
rule(CHECK, "vague connection", r"\b(?:is|are|was|were) (?:closely )?associated with\b|\bhas ties to\b",
     "say what the connection actually is")

# ---------------------------------------------------------------- chatbot talk
rule(TELL, "chatbot opener",
     SS + r"(?:Certainly|Of course|Absolutely|Great question|Sure thing)\s*[!,.]",
     "start with the content")
rule(TELL, "chatbot talk",
     r"\byou're absolutely right\b|\bI hope this helps\b|\bfeel free to\b"
     r"|\bwould you like me to\b|\bis there anything else\b|\bin this (?:section|article|post),? we will\b"
     r"|\bas an AI(?: language model)?\b|\blet's (?:dive|delve) in(?:to)?\b|\bmore detailed breakdown\b",
     "cut it; ask a specific question only if you need an answer")
rule(TELL, "chatbot opener",
     SS + r"Here(?:'s| is) (?:a|an|the|your) (?:breakdown|summary|overview|quick|detailed|step-by-step|comprehensive|list|rundown)\b",
     "start with the content itself")
rule(CHECK, "chatbot talk", r"\bhappy to help\b",
     "fine in a real email; cut it as a stock closer")

# ---------------------------------------------------------------- tool leftovers
rule(TELL, "AI tool artifact",
     r"turn\d+(?:search|image|news|file)\d+|contentReference|oaicite|oai_citation"
     r"|\[(?:web|attached_file):\d+\]|grok[-_]card|attributableIndex|↩",
     "delete it")
rule(TELL, "AI tracking param",
     r"utm_source=(?:chatgpt\.com|openai|copilot\.com)|referrer=grok\.com",
     "strip the query parameter")
rule(TELL, "placeholder", r"\b\d{4}-XX-XX\b|\b(?:INSERT|PASTE)_[A-Z_]+", "fill it or flag it", 0)
rule(TELL, "placeholder",
     r"\[(?:Your|Insert|Company|Recipient|Name|Date|Title)\b[^\]]*\](?!\()",
     "fill it or flag it")
rule(CHECK, "let me know", r"\blet me know if\b",
     "fine for a specific ask (let me know if Tuesday works); cut it as a stock offer")
rule(CHECK, "subject line", r"^\s*Subject:", "only for real emails")

# ---------------------------------------------------------------- markdown structure
BOLD_LABEL = re.compile(r"^\s*(?:[-*+]|\d+[.)])\s+(?:\*\*[^*]{1,60}?\*\*|__[^_]{1,60}?__)\s*:"
                        r"|^\s*(?:[-*+]|\d+[.)])\s+\*\*[^*]{1,60}?:\*\*")
HEADING = re.compile(r"^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$")
HR = re.compile(r"^\s{0,3}(?:-{3,}|\*{3,}|_{3,})\s*$")
BOLD_SPAN = re.compile(r"\*\*[^*\n]+\*\*|__[^_\n]+__")
# U+FE0F (emoji presentation selector) is left out on purpose, so "⚠️" counts once.
EMOJI = re.compile("[\U0001F300-\U0001FAFF\U0001F000-\U0001F2FF☀-➿⭐⭕]")
SMALL = set("a an and as at but by for from in into of on or per the to vs via with is are be".split())
# A line that starts its own run of text instead of continuing the paragraph above.
RUN_START = re.compile(r"^\s*(?:[-*+]\s|\d+[.)]\s|#{1,6}\s|\|)")
QUOTE_MARK = re.compile(r"^\s*>\s?")


def title_case_heading(text):
    words = re.findall(r"[A-Za-z][A-Za-z'\-]*", text)
    rest = [w for w in words[1:] if w.lower() not in SMALL]
    # Ignore acronyms and camel/inner-cap names (PostgreSQL, FastAPI): likely proper nouns.
    rest = [w for w in rest if not w.isupper() and not any(c.isupper() for c in w[1:])]
    return len(rest) >= 2 and all(w[0].isupper() for w in rest)


def strip_inline_code(line):
    return re.sub(r"`[^`]*`", lambda m: " " * len(m.group(0)), line)


def frontmatter_end(lines):
    """Index of the first line after a leading YAML frontmatter block (0 if none)."""
    if lines and lines[0].strip() == "---":
        for i in range(1, len(lines)):
            if lines[i].strip() in ("---", "..."):
                return i + 1
    return 0


def scan(name, text):
    hits = []
    lines = text.splitlines()
    first = frontmatter_end(lines)
    in_fence, fence = False, ""
    para_bold, para_start = 0, first + 1
    prev_nonblank_hr = False
    prev_block = False          # previous line was a heading / table row / rule
    run = ""                    # current run of text (a paragraph or one list item)
    starts = []                 # (offset in run, line number, column shift) per joined line

    def flush():
        nonlocal run, starts
        if run:
            offsets = [s[0] for s in starts]
            for level, category, rx, fix in RULES:
                for mm in rx.finditer(run):
                    off, n, shift = starts[bisect.bisect_right(offsets, mm.start()) - 1]
                    hits.append((n, mm.start() - off + 1 + shift, level, category,
                                 " ".join(mm.group(0).split()), fix))
        run, starts = "", []

    for n, raw in enumerate(lines[first:], first + 1):
        stripped = raw.strip()
        m = re.match(r"^\s*(`{3,}|~{3,})", raw)
        if m:
            flush()
            if not in_fence:
                in_fence, fence = True, m.group(1)[0]
            elif m.group(1)[0] == fence:
                in_fence = False
            continue
        if in_fence:
            continue

        line = strip_inline_code(raw)

        if not stripped:
            flush()
            if para_bold > 2:
                hits.append((para_start, 1, CHECK, "scattered bold",
                             f"{para_bold} bold spans in one paragraph", "bold nothing by default"))
            para_bold, para_start, prev_block = 0, n + 1, False
            continue

        para_bold += len(BOLD_SPAN.findall(line))

        # Checks that only make sense one line at a time.
        if BOLD_LABEL.search(line):
            hits.append((n, 1, TELL, "bold-label bullet", stripped[:60],
                         "write the item as a plain sentence"))
        h = HEADING.match(line)
        if h:
            if title_case_heading(h.group(2)):
                hits.append((n, 1, CHECK, "title case heading", stripped[:60],
                             "use sentence case unless these are proper nouns"))
            if prev_nonblank_hr:
                hits.append((n, 1, CHECK, "rule before heading", stripped[:60],
                             "drop the horizontal rule"))
        for em in EMOJI.finditer(line):
            hits.append((n, em.start() + 1, TELL, "emoji", em.group(0), "remove it"))

        is_hr = bool(HR.match(raw))
        prev_nonblank_hr = is_hr
        if is_hr:
            flush()
            prev_block = True
            continue

        # Phrase rules run on whole runs of text, so a phrase broken by a line wrap is still seen.
        if not run or prev_block or RUN_START.match(line):
            flush()
            text_part, shift = line, 0
        else:
            q = QUOTE_MARK.match(line)  # a blockquote continuation: drop its ">" before joining
            shift = len(q.group(0)) if q else 0
            text_part = line[shift:]
            run += " "
        starts.append((len(run), n, shift))
        run += text_part
        prev_block = bool(h) or line.lstrip().startswith("|")

    flush()
    if para_bold > 2:
        hits.append((para_start, 1, CHECK, "scattered bold",
                     f"{para_bold} bold spans in one paragraph", "bold nothing by default"))

    hits.sort(key=lambda h: (h[0], h[1]))
    for line_no, col, level, category, match, fix in hits:
        print(f'{name}:{line_no}:{col}  {level:5}  {category}  "{match}"  -> {fix}')
    return hits


def main(argv):
    if not argv:
        print(__doc__.strip())
        return 2
    total_tell = total_check = 0
    for path in argv:
        if path == "-":
            name, text = "stdin", sys.stdin.read()
        else:
            name = path
            with open(path, encoding="utf-8") as fh:
                text = fh.read()
        hits = scan(name, text)
        total_tell += sum(1 for h in hits if h[2] == TELL)
        total_check += sum(1 for h in hits if h[2] == CHECK)
    print(f"\n{total_tell} tell(s), {total_check} check(s)")
    return 1 if total_tell else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
