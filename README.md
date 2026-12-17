# Ambitious Project

A shared skill for Codex and Claude Code that helps turn an open-ended idea into something you can try, critique and improve.

## How this skill came to be

It started with an article, a question, and a response that completely changed my expectations of what I could build with an AI coding agent.

I’d been recreating the McCallister house from *Home Alone* in Unity when I came across Thomas Ricouard’s [Building a photorealistic browser game with GPT-6.3 Astra](https://developers.openai.com/blog/building-afterlight-with-astra).

### The prompt

I opened a fresh repository in Codex. Here’s the question I asked, lightly edited for clarity and privacy.

> I have an ambitious project. I want to recreate the experience of freely exploring the McCallister house from *Home Alone* in the browser. I’ve already built a version in Unity. Looking at the techniques used in Afterlight, how far could we push that experience with WebGPU?

### The response

Codex read the article, investigated my Unity project and came back with a detailed technical proposal. These excerpts preserve the original wording apart from a local path. The performance targets were goals for the project.

> I think we can build something genuinely exceptional here. And after looking through your existing Unity project and reading the [Afterlight article](https://developers.openai.com/blog/building-afterlight-with-astra), I think you have an enormous head start.
>
> **My recommendation is to build a bespoke, WebGPU-native rendering engine specifically designed for photorealistic architectural exploration.** We can reuse the substantial measurement, geometry, and reconstruction work you've already done in Unity, while developing an entirely new rendering pipeline for the browser.
>
> I'd approach this with the ambition of building a browser-based UE5-quality architectural experience.

Then it described what it might feel like to play.

> Imagine opening a URL and finding yourself standing outside the house on a snowy December evening.
>
> - Thousands of individually illuminated Christmas lights.
> - Warm tungsten light spilling through translucent curtains onto the snow.
> - Reflections of neighboring houses in the windows.
> - Snow accumulating along rooflines, hedges, and window ledges.
> - Visible breath in the cold.
> - Soft shadows shifting as branches move in the wind.
> - The sound of distant traffic muffled by snowfall.

What followed was an engineering plan covering rendering architecture, lighting, asset pipelines, performance and a strategy for building the experience incrementally. It ended with a challenge.

> The biggest mistake would be measuring success by how quickly we can get the entire house running in a browser. We already have a browser viewer in the other repository.
>
> Our benchmark should be how close we can get a single interactive frame to a professionally produced architectural visualization.
>
> Then we make it run at 60 FPS.
>
> Then we make it work throughout the entire house.
>
> **That's the project I'd build.**

<details>
<summary><strong>Read the complete original proposal</strong></summary>

[Open the full WebGPU design proposal](docs/original-proposal.md) · December 16, 2026

All 13 sections and the final recommendation are preserved. Private project identifiers and a file listing have been removed or generalized.

</details>

### My response

I’d asked how far we could push browser graphics. I hadn’t expected Codex to propose building a game engine around a single house. My reply ended with two words.

> Let's cook.

### And so we did.

We chose the walk from the front entrance to the staircase as our first experiment. Here’s that view in both engines.

| Unity · earlier build | WebGPU · running in Chrome |
| --- | --- |
| [![Unity view from the foyer entrance toward the staircase and landing window](docs/images/foyer-unity.png)](docs/images/foyer-unity.png) | [![WebGPU view of the same staircase and landing window from the foyer entrance](docs/images/foyer-webgpu.png)](docs/images/foyer-webgpu.png) |

*The same camera position, orientation and 60° vertical field of view. The Unity capture comes from an earlier build. Click either image to inspect the full 1920 × 1080 render.*

We built a custom WebGPU renderer, a GPU-accelerated lighting pipeline and a first-person experience you can explore with a controller. We also built [Mission Control](skills/ambitious-project/references/mission-control.md) so I could stop anywhere, leave feedback and watch an agent work on it. When the work is ready, I can return to the same viewpoint and compare the two renders.

The project continues to evolve.

### Why I created this skill

What fascinated me most was the way Codex approached the problem. It investigated what I already had, recognized an opportunity I hadn’t considered and gave me a concrete way to judge the idea. Could we make one walk through the foyer feel convincing?

Trying it helped me explain what I’d wanted all along. In the film, the camera always cuts away. Now I could turn around, follow my curiosity and stay as long as I wanted. That feeling of discovery became the standard we used to decide what to build next.

I wanted to preserve that back-and-forth. So I asked Codex to study the methodology behind Afterlight, examine what made our collaboration successful and distill those lessons into a reusable skill for entirely different projects.

**Ambitious Project is the result.**

Explore the [skill](skills/ambitious-project/SKILL.md), [Afterlight notes](skills/ambitious-project/references/afterlight.md), [templates](skills/ambitious-project/assets/templates/) and [validation scenarios](tests/scenarios.md). The house prototype, its assets, media and local automation stay in the separate project.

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
