---
name: figures-slides-papers
description: Vignesh's rules for anything visual or paper-shaped, split out of ~/.dotfiles/agents/AGENTS.md to keep that file short. Covers figures, plots, diagrams (draw.io, Excalidraw), tables, videos, slides and talks, posters, project and update pages, LaTeX papers, BibTeX and citations, and literature reports and related work. Load it before making, editing or reviewing any of these, or when he asks for a figure, deck, poster, page, paper section or literature report.
---

# Figures, slides and papers

The rules in `~/.dotfiles/agents/AGENTS.md` (working, answers in chat, writing, code) still apply. These
add what is specific to visual and paper work.


## Figures

The feel: clean, symmetric, compact, visual first, true to the real system. The picture should
carry the idea before the caption is read.

Do:
- Show the idea on real data (arrows and boxes drawn on a real frame), not in words or equations.
- Draw data as visual units, e.g. token sequences as small coloured squares grouped by role.
- One palette across all figures, reused on borders, tokens, arrows, labels and legends. Mark
  frozen and trained parts.
- Draw the real components from the code with their real names, including easily hidden ones.
- Group modules with light dashed brackets. Show one clear path and keep fuller versions as backups.
- Short panel titles and small number tags instead of sentences. Every explanation goes in the
  caption under the figure, never in the figure. No sentences, notes or verdict text inside it.
- Edits as a small annotation with an arrow, outputs as simple tokens or marks on the input.
- Qualitative panels: two runs from the same start side by side, outcome as a short label, obvious
  episodes, small objects zoomed and labelled once. One or two figures per section.
- Plots use the document's font, label the lines directly where they fit, and mark the one point
  the text talks about.
- Every colour, line, mark and shape has a stated meaning, in a legend, a key or the caption.
- Anything that can be a table is a table. Results with a few numbers per arm are a table image.
  Training curves stay plots.
- Draw things as what they are: cameras as frustums, images as photo stacks, an MLP as an MLP,
  transformer layers with the tokens flowing through them.
- Show ground truth and how close we get. A figure of a problem also shows the fix, as baseline,
  ours and ground truth.
- A figure must show the finding. If it does not, say so and switch format. Pair an abstract plot
  with the images or video it measures.
- His figure style, taken from the draw.io figures he approved: white background, Helvetica 12 to
  15 pt in #222222. Plain blocks are light grey (#E6E6E6 fill, #8a8a8a 1 px border, slightly
  rounded). Arrows are #333333 at 1.5 px. The one part the figure is about is orange (#C4501F
  border on #FBE1D6 fill), outputs and good results are green (#14825A on #D3F0E4), a second
  accent is blue (#2A78D6), and secondary text is #555555. Groups get a light dashed border.
- His slide and page style, from his decks: white, Lato (Verdana, Helvetica as fallbacks), text
  #1a1a1a, muted #5a5a5a, faint #8a8a8a, rules #e6e6e6, boxes #fafafa, accents blue #1772d0,
  orange #f09228, green #3f8f3a, red #b3261e, equations in Latin Modern Math.
- draw.io for method and architecture diagrams, added as pages of one file. Excalidraw for thinking
  maps, which may be messy but start from a START HERE box, with labelled arrows and a key.
- Split an overloaded figure into several small ones. Labels fit on one line. Photos keep their
  aspect ratio.
- Tables bold the best value in each column, colour only real wins, and live in their own LaTeX
  file pulled in with \input.
- Pick the cases you show by absolute error, not by percentage.
- Videos: few colours, no grain, one picture per beat, the source of each claim in a corner.

Avoid: text or math inside figures (math he asks for goes in the text or md beside it), asymmetry,
crossing, slanted or edge-hugging arrows, wasted white space, inputs taller than the main blocks,
dark heavy fills, guessed labels, copying another paper's style, check and cross marks, emoji and
other symbol glyphs, plain labelled boxes, invented geometry, people's names, credits or provenance,
run names and internal IDs, labels that carry no difference ("8 more", "fresh"), "lower is better"
notes, columns, footnotes or charts that repeat what is shown, matplotlib boxes, hand-drawn wobble,
cropped, stretched or upscaled photos, photos of other people in videos.

Process: fix each named defect exactly, apply reviewer comments point by point, re-render and
inspect the export yourself (clipping, overlaps, page collisions) before showing him, export with a
margin, give PDF and PNG.


## Talks and slides

From Matt Might, Jia-Bin Huang, Michael Ernst and Kristen Grauman (sources at the end of this
section).

The story:
- A talk is one idea and the path to it, not the paper. Ask what the listener must understand and
  cut the rest. If you plan to skip a slide, remove it.
- Pitch to the people in the room. Explain what they cannot know, and do not explain their own work
  back to them.
- Show the problem on real data right after the title, as a video or an example. No outline slide.
- About one slide a minute. Split a slide that runs past a minute, cut what is not needed, and keep
  the rest as backup slides after the end.
- Before building, ask him what story he wants, how he feels about it and how it should end. Agree
  the outline, write the explainer md first, then the slides from it. Never end on "Thank you" or
  "Questions?".

The slides:
- A title is a real claim in plain words or a plain label such as "Wang et al., Fig. 4". Never a
  slogan or metaphor, never "Results" or "Method". No title used twice.
- Slide text is plain and understated, the way a careful researcher states what is on the slide.
  The usual AI signs are out: slogans, puffed-up importance, lists of three, "-ing" summary tails,
  "from X to Y" ranges, "not just X but Y", vague praise, and labelled lines like "Why:".
- One idea and at most two papers per slide. Every word on a slide is one he will say.
- A deck about a paper uses the paper's own figures and sentences. On a personal deck, do not force
  an argument or quotes, and do not quote him on his own slides.
- No dates, credit lines, timestamps or interface hints on slides. Sources go in the notes. Strip
  the notes before publishing, and publish only what he presented.
- For his own method, show what is trained and what is frozen, the loss, the units, the train and
  test split, and whether it works at deployment.
- A colour code goes only on the slide that needs it. Questions for the host are few and general.
  Author lists bold him, with the right equal-contribution marks.
- Framing slides (talk title, the problem, the research overview) get short Title Case phrases in
  the style of Qianqian Wang's talks: "Learning to Perceive the 4D World", "The Underlying 4D World",
  "Prior Art: Piecemeal Problem-Solving", "Toward Unified, Holistic 4D Perception". Labels in figures
  are two to four words, parallel ("Cost per Object", "Cost per Pixel", "Predicted Cost").
- At most three one-line pieces of text, no full sentences except quotes. The script goes in the
  speaker notes, not on the slide.
- Images, videos and diagrams over text. Every image belongs to the talk.
- Say how to read each plot: the axes, what each line is, where to look. Never paste a paper table,
  keep the few numbers that matter and mark them.
- Point with a box, arrow or circle that appears on a click, never with the mouse or a laser. When
  one thing matters, dim the rest.
- Build a complex diagram one step at a time, with every element at the same place between steps.
- Math only when a picture, an example or words cannot carry it, a few symbols, one equation per
  slide.
- Videos are local files that start and stop with the slide. No YouTube embeds.
- One palette and one font across the talk, white space, no transitions or decoration.
- Iterate in a format that reloads live (typst watch or an HTML deck). His PI gets a rendered PDF.

Delivery:
- Rehearse aloud and timed, about ten times for an important talk, the opening most. Record one run
  and watch it for slow slides and rough transitions.
- Plan the sentence that moves from each slide to the next.
- Put answers to likely questions in the talk or in backup slides. Repeat a question before
  answering it. "I don't know" is a fine answer.

Sources: https://matt.might.net/articles/academic-presentation-tips/,
https://twitter.com/jbhuang0604/status/1397058827405742085,
https://homes.cs.washington.edu/~mernst/advice/giving-talk.html,
https://www.cc.gatech.edu/~parikh/citizenofcvpr/static/slides/grauman_preparing_clear_talks.pdf


## Literature reports and related work

- Only papers published at an A or A* venue, or released by a well-known lab, occupy a place in
  the report. A/A* means CVPR, ICCV, ECCV, NeurIPS, ICML, ICLR, AAAI, ICRA, IROS, RSS, CoRL, or the
  journals T-RO, IJRR, RA-L, TPAMI and Science Robotics. Well-known labs are groups such as Google
  DeepMind, Physical Intelligence, NVIDIA, Meta FAIR, AI2, TRI, OpenAI, and the top university
  robot-learning groups. Other preprints go in a short "concurrent preprints" list, never in the main
  text, and never count as prior art that stops an idea.
- Verify each venue from DBLP, OpenReview or the proceedings, not from the paper's own header or a
  README. Write the venue as "CoRL 2022" or "preprint (Physical Intelligence)".
- Quote the paper instead of paraphrasing it. Each entry carries the paper's own statement of the
  problem and of its conclusion, verbatim, checked against the PDF by script.
- Each family gets an architecture diagram drawn by us in draw.io, in one palette across the report,
  with frozen and trained parts marked. Paper figures are cropped and credited, never redrawn as if
  they were ours.
- Show how the work connects. Keep one database of papers (venue, lab, builds-on, compared-against)
  and generate the lineage graph from it, so the graph and the text cannot disagree. Every node in
  the graph links to its entry.
- Cover the field's direction, not only its members. Each chapter ends with what the line of work
  is converging on, what it has stopped doing, and which numbers show it.
- Span the full period asked for (by default 2020 to now), in chronological order inside each
  family.


## LaTeX, citations, pages

- Never change a venue's margins, fonts or line spacing. Cut text before squeezing spacing. Use
  \centering in floats. Wrapped floats go before a plain paragraph, high on the page.
- BibTeX from DBLP (published version), then the venue, then arXiv. Trim long author lists with
  "and others", brace acronyms in titles. No empty or unresolved references in a finished draft.
- Project pages: abstract first, then big media with short captions, nothing not in the paper,
  anonymous during review down to the git author. Small assets simple and friendly.
- Update pages are one page with a navbar and a section per experiment, not per date. Every page
  loads locally with its CSS and videos, works on a phone, reuses his site CSS, has square corners,
  and is light by default with a dark toggle. Share pages have no limitations section or
  compute-credit lines.
