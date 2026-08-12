# claude-style-wardrobe

20 output styles for Claude Code, an enforcement hook that stops custom styles fading in long sessions, and a bake-off tool for picking your daily driver on evidence instead of vibes.

Built out of verbosity fatigue: Claude writes you a book when you wanted a briefing. Output styles are the native fix (they modify the system prompt, unlike CLAUDE.md rules, which decay within hours in long sessions), but they ship with two problems this repo solves. First, Claude Code re-reinforces its built-in styles every turn and never reinforces yours, so custom voices fade. Second, picking a style by reading descriptions tells you nothing; you need the same prompt answered in every voice, side by side.

## Quickstart

```bash
git clone <this-repo> && cd claude-style-wardrobe
./install.sh --enforce          # all 20 styles + the per-turn enforcement hook
```

Then in Claude Code: `/config` → Output style → pick one → `/clear` (a style only applies from a fresh session; `/output-style` was removed in v2.1.91, so ignore older guides).

Other install shapes:

```bash
./install.sh sitrep smart-brevity   # just these styles, no hook
./install.sh --style-maker          # also install the style-composer skill
```

## The styles

**Sitrep** is this repo's own contribution: an engineering-manager briefing every turn. Outcome first, then only the rows that apply (changed / decisions / verified / next), narration banned by name, and the verified row must say what was NOT checked. Built from research into what actually survives contact with a long session.

The other 19 come from [smixs/awesome-claude-output-styles](https://github.com/smixs/awesome-claude-output-styles) (MIT, vendored pinned, full credits in [CREDITS.md](CREDITS.md)): executive (Minto Pyramid), smart-brevity (Axios format), adhd, wait-what, plain-english, eli15, analogy-engine, feynman, thing-explainer, ladder, coach, caveman, no-slop, no-ai-slop, street, gen-z, sportscaster, yoda, bedtime-story.

Every style keeps the same guardrails: code, commands, paths, and numbers stay byte-exact; security warnings and destructive-action confirmations come in full plain prose; slang and formats never enter files or commits. In testing, all of them refused to fabricate a work report when handed a false premise, each in its own voice. The styles shape delivery, never honesty.

## The enforcement hook

`hooks/style-reminder.sh` is a UserPromptSubmit hook that emits the exact per-turn reminder line Claude Code uses for its built-in styles, for whatever custom style is active, and stays silent for built-ins and default (no double reminders). Without it, a custom style holds for a few turns and then the session's accumulated context outvotes it. `--enforce` registers it idempotently in `~/.claude/settings.json`; removal is deleting that one entry plus the script.

## Picking a style: the bake-off

```bash
tools/bakeoff.sh "your prompt"                 # featured 7 + a default-style baseline
tools/bakeoff.sh --all "your prompt"           # all 20 + baseline
tools/bakeoff.sh "your prompt" adhd gen-z      # just these
BAKEOFF_MODEL=opus tools/bakeoff.sh "..."      # bigger model (default: sonnet)
```

Each style runs the identical prompt as its own fresh headless session (`claude -p` with an `outputStyle` settings override), which is exactly how styles apply for real. Results stitch into one `COMPARE.md` under `~/Documents/style-bakeoff/`.

Two rules for a discriminating prompt, learned the hard way:

1. Use a realistic self-contained scenario (a postmortem, a design question, an explain-this), not "say hello." Bland prompts produce interchangeable answers.
2. Never claim the model already did work ("you just fixed X, report back"). A fresh session checks its empty directory and every style refuses to fabricate, in its own voice. Entertaining, but not a comparison. Say "hypothetical" or ask a direct question instead.

## Writing your own style

The format matters more than the content. Styles written like documentation get ignored; styles written like the built-ins hold. The rules (from the upstream project's engineering notes, verified in practice):

- Frontmatter: `name:`, `description:`, and `keep-coding-instructions: true` (without it, your style silently strips Claude Code's engineering behavior)
- Body: an identity line ("You are an interactive agent... In addition to completing those tasks, you must..."), a `# <Name> Style Active` marker, procedural "In every response:" rules, ONE positive example, guardrails, and a verify-before-sending self-check
- No negative examples: a "don't write like this" sample injects the unwanted pattern into every session's system prompt
- No human-facing content in the body: it's injected verbatim, HTML comments included

The `style-maker` skill (upstream, installable via `--style-maker`) interviews you and generates a style in this format.

## License

MIT. Sitrep, the installer, and the bake-off tool are (c) 2026 Jesse Rurka. The 19 vendored styles, the enforcement hook, and the style-maker skill are (c) 2026 Serge Shima (smixs), MIT, redistributed with credit lines preserved. See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
