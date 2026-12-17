# Ambitious Project

A shared skill for Codex and Claude Code that helps turn an open-ended idea into something you can try, critique and improve.

Inspired by Thomas Ricouard’s [Building a photorealistic browser game with GPT-6.3 Astra](https://developers.openai.com/blog/building-afterlight-with-astra), the story of Afterlight. The [skill](skills/ambitious-project/SKILL.md) adapts lessons from that project into a workflow for creative and technical work. The [Afterlight notes](skills/ambitious-project/references/afterlight.md) explain which ideas carried over.

## What it helped build

The project that shaped this skill started with a wish. What would it feel like to explore the McCallister house from *Home Alone* at your own pace, lingering wherever the film would normally cut away?

We used that question to guide an ongoing first-person WebGPU prototype. The project and the skill evolved together. Here are three examples of how the workflow influenced what we built.

### Walk through a doorway

A still image of the polished floor looked convincing. Walking from the foyer into the living room exposed a problem. The reflection of the distant den windows disappeared halfway through the doorway. Checking the view before, during and after the crossing helped us fix the interruption. That experience became a general rule in the skill. Test the transition as well as the destination.

### Sit down in the den

The den grew from a room to look at into a place to spend time. You can walk up to a chair, sit down, watch a clip on the CRT television and stand back up. Background music quiets when the TV plays. Testing the whole sequence brought camera framing, playback, audio and movement into one reviewable experience.

### Return to the exact spot that needs work

We built an in-app feedback system called Mission Control. A note saves the screenshot, camera pose and lighting settings. A local worker can pick up related notes together, report progress and replay the saved views in Chrome on Apple Metal. The reviewer can jump back to the viewpoint without reloading, drag a divider between captures, request another pass or approve the result.

That work informed the [Mission Control guidance](skills/ambitious-project/references/mission-control.md). One lesson matters especially for creative work. A screenshot difference tells you where something changed. Deciding whether it feels better still takes judgment.

This repository contains the skill, templates, references and validation scenarios. The house prototype, its assets, media and local automation stay in the separate project.

## Install

```sh
git clone https://github.com/danlourenco/ambitious-project.git
cd ambitious-project
./scripts/install.sh
```

On macOS or Linux, append `codex` or `claude` for a single client. The installer links the same folder into [Codex](https://developers.openai.com/codex/skills/) at `~/.agents/skills/` and [Claude Code](https://code.claude.com/docs/en/skills) at `~/.claude/skills/` or the configured `CLAUDE_CONFIG_DIR/skills/`. Existing unrelated entries are protected. Changes to the source apply through both links.

## Try it

Open a fresh session. In Codex, try

```text
$ambitious-project Build an editor where rearranging a long essay feels effortless.
```

In Claude Code, try

```text
/ambitious-project Build an editor where rearranging a long essay feels effortless.
```

Use `./scripts/uninstall.sh` with the same optional client before moving the checkout. It removes only matching links.

## Verify

Run `./tests/validate.sh` with Python 3 available for isolated installation, removal, conflict and link checks. Use [behavioral scenarios](tests/scenarios.md) to assess actual responses in each client. The [templates](skills/ambitious-project/assets/templates/) are optional and can be adapted to the project's existing documentation.
