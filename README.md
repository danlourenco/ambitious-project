# Ambitious Project

A shared skill for Codex and Claude Code that helps turn an open-ended idea into something you can try, critique and improve.

Inspired by Thomas Ricouard’s [Building a photorealistic browser game with GPT-6.3 Astra](https://developers.openai.com/blog/building-afterlight-with-astra), the story of Afterlight. The [skill](skills/ambitious-project/SKILL.md) adapts lessons from that project into a workflow for creative and technical work. The [Afterlight notes](skills/ambitious-project/references/afterlight.md) explain which ideas carried over.

## How we ended up building a game engine

I asked Codex to read the Afterlight article and think about how its lessons might apply to a project of mine. I was already recreating the McCallister house from *Home Alone* in Unity.

**Codex proposed that we build our own game engine for the browser.**

That was the part that caught me off guard. I already had an engine. But every time I wanted to see how a change felt, I had to wait for a Unity rebuild. What if we could use the work I’d already done on the house and walk through it in a browser while we were still making decisions?

We narrowed the proposal to one experiment. Could we take the existing house measurements and models, build a first-person WebGPU prototype, and make the walk from the front entrance to the staircase feel convincing? That gave us a way to judge the idea before committing to a whole engine.

| Unity · earlier build | WebGPU · running in Chrome |
| --- | --- |
| [![Unity view from the foyer entrance toward the staircase and landing window](docs/images/foyer-unity.png)](docs/images/foyer-unity.png) | [![WebGPU view of the same staircase and landing window from the foyer entrance](docs/images/foyer-webgpu.png)](docs/images/foyer-webgpu.png) |

We placed the browser camera at the same spot as the Unity camera, facing the same direction with a 60° vertical field of view. Follow the stair rail up to the landing window to see how closely the spaces line up. The lighting and furnishings changed between builds. Click either image to inspect the full 1920 × 1080 capture.

Once I could walk around, I realized I’d been describing the project as a viewer because that was the tool I thought I needed. What I wanted was the feeling I remembered from exploring *Myst* and *The Manhole*. I’ve never been inside the McCallister house. I know it through a camera that always cuts away. Now I could turn around, follow my curiosity and stay as long as I wanted.

That changed what we built next. We worked on how movement felt, how light carried from room to room and what you could discover by interacting with the house. We also built [Mission Control](skills/ambitious-project/references/mission-control.md) so I could stop anywhere, leave feedback and come back to the same view to judge the result.

That back-and-forth is what I wanted to capture in this skill. Codex suggested a direction I hadn’t considered. Together we found a small enough experiment to try it. Trying it helped me explain what I’d wanted all along, and that changed the direction again.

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
