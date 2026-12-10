# AI prompt log

Every prompt given to an AI coding agent on this project, **one by one, verbatim, oldest first** — an
assessment deliverable (brief → Deliverables). Append-only; see `CLAUDE.md` §8. Choices made in the
agent's multiple-choice questions are recorded under the prompt they belong to.

Tool: Claude Code (Claude Opus 5.5). Developer: TaghyeerShahriarToky (`shahriartoky555`).

> **How this log was built.** The work ran across 8 Claude Code terminals, several of them open at the
> same time. Each terminal appended its own prompts here, so a few were missed and the numbering
> collided. On 10-Dec-2026 the log was rebuilt from the terminals' saved session transcripts: every
> prompt is listed in the order it was sent, with its local time (UTC+6) and the terminal it was
> typed in (numbered by first use). Left out: `/clear` commands, "request interrupted" markers and
> background-task notifications, which are not prompts. Artifact links are redacted because they
> carried a private share key. A pasted Gradle build log (#17) is summarised rather than copied in full.

---

## 10-Dec-2026

### 1 · 11:19 · terminal 1
> Set up the Claude Team Kit — follow BOOTSTRAP.md.

- Answer to "Team Lead or developer?": **Team Lead**.

### 2 · 11:21 · terminal 1
> yes, go to T2

- Answer to "Identity values?": **Use as-is** (`shahriartoky555`, from git config).

### 3 · 11:21 · terminal 1
> yes, go to T3 — draft it from the code

### 4 · 11:24 · terminal 1
> follow the @"docs/Assessment Brief (1).pdf" and finish the project setup

- Scope: **Kit rollout only** (app build is a separate task).
- Stack conflict: **Follow the brief** (riverpod_annotation codegen, freezed, easy_localization).
- Mock delay: **5 s, one constant**.
- Plan approved (finish T3–T8 aligned to the brief).

### 5 · 11:36 · terminal 2
> restarted, identity block shows file — tick T8

### 6 · 11:39 · terminal 2
> Remove any unncessary files and keep the instruction in gitignore as this is an assessment to be submitted

- Kit / AI-tooling files: **Untrack + gitignore** (kept on disk).
- docs/: **Keep, drop templates**.
- Unused starter code: **Remove while building notices**.
- Plan approved.

### 7 · 11:47 · terminal 3
> Fix the core , remove the unnecessary widgets that are not needed on the project follwoing (@instruction/assessment)

- Scope: **Foreign files + unused kit** (remove copied-in onesapp files and the auth/paging/unused
  widgets the brief doesn't need).
- Plan approved.

### 8 · 12:06 · terminal 4
> Set up Plumb (https://github.com/tathagat22/plumb-mcp), the Figma MCP server, for this project. Follow these steps in order and tell me what you did at each one.
> 1. Check prerequisites: Node 20+ (`node -v`) and npm. If Node is older than 20, stop and tell me how to upgrade.
> 2. Install Plumb globally: `npm install -g plumb-mcp`.
> 3. Run `plumb-mcp init` from the project root. It detects Claude Code and writes the MCP config (for Claude Code that's `.mcp.json` here).
> 4. Show me the Figma plugin manifest path it printed: `echo "$(npm root -g)/plumb-mcp/figma-plugin/manifest.json"`.
> 5. Stop and tell me to sideload the plugin in Figma desktop: Plugins → Development → Import plugin from manifest…, then run Plumb and click “Pair with Plumb”.
> 6. After I restart Claude Code and pair, call `plumb_status`. Success means `connected: true` with a screen count. Then call `plumb_outline` and list my screens.

### 9 · 12:08 · terminal 4
> yes, add .mcp.json to gitignore

### 10 · 12:25 · terminal 4
> plumb_status

### 11 · 12:28 · terminal 4
> paired now, check plumb_status again

### 12 · 12:35 · terminal 4
> Use plumb_outline to see the screens. Then, extract the global design tokens (colors, fonts, text styles, spacing) from the Figma file. Generate a lib/core/theme/ for ThemeData setup and  constants/apptextstyles that perfectly matches Figma. Do not build any UI screens yet.

- Palette conflict (Figma vs brief): **Brief palette wins** (primary `#0891B2`, error `#E5484D`).
- Fonts: **Lexend + Noto Bengali** bundled.
- Contrast (`#0891B2` vs white ≈ 3.7:1): **Pure brief, accept contrast**.
- Plan approved.

### 13 · 12:43 · terminal 4
> Looking at the Figma screens, identify the reusable UI elements (e.g., primary buttons, text fields, app bars, cards). Extract them using plumb_node and build them as reusable Flutter Widgets in a lib/core/widgets/ folder. Use the ThemeData we just created.

- Notice card: **Generic card in core** (`AppListCard`).
- Buttons: **Restyle AppButton** (no second button system).
- Plan approved.

### 14 · 12:48 · terminal 4
> Now using plumb build the screens properly .. make sure the project architecture is properly maintained

- Time labels: **Full timestamps, relative** ("2 h ago", "Yesterday").
- Bonuses: **Category chips + Attachment chip + Swipe read/unread + undo**.
- Debug footer: **Footer, always shown** (later deferred — it belongs to the data layer).

### 15 · 12:58 · terminal 4
> No data layer work needs to done only the presentation layer for now

- Scope: **Static UI only, no domain** (sample data in presentation).
- **Revert the data-side edits**.
- Plan approved.

### 16 · 13:01 · terminal 5
> i added an image in images/app_logo .. use this as app logo throughout the app ( handling both ios and andriod )

- Plan approved (launcher icons + native splash via generators, `AppLogo` widget in header + not-found page).

### 17 · 13:13 · terminal 5
> *(pasted Gradle output)* `android/app/build.gradle.kts:8:21: Unresolved reference 'util'` … `Unresolved reference 'load'` … `Unresolved reference 'getProperty'` … BUILD FAILED in 3s

- Fixed directly (pasted build error, no plan needed).

### 18 · 13:23 · terminal 5
> Now for the data and domain layer .. Implement them properly with the project architecture followed .. keep the environments properly .. test and give me the final output

- Scope: **Yes, wire it end-to-end** (codegen notifier replaces the page State; delete `sample/`).
- Environments: **All mock, debug tools everywhere**.
- Swipe-to-unread: **Add POST /notices/{id}/unread to mock**.
- Plan approved.

### 19 · 13:41 · terminal 4
> I have made the data domain implementation .. be a senior flutter dev to scutiny the codebase .. fix if found any anomaly .. Also remove unnecessary comments made by you..

- Plan approved.

### 20 · 13:48 · terminal 4
> I could not understand the flow .. the app always says could not load notices .. how to see the mock data and the flow then

- Plan approved (cause: `assets/mock/` missing from `pubspec.yaml`).

### 21 · 13:54 · terminal 4
> Keep the docs in the GitHub ignore as well ..along with the AI .md files that have been created

- Prompt log: **Keep ai-prompts.md tracked** (required deliverable); rest of `docs/` ignored.

### 22 · 13:57 · terminal 4
> Fix the animate_x file and use animation where necessary keeping the best UX .. Also for the refresh indicator , use a Binance like refresh indicator and for the loader icon use the app logo itself ( around that would be a spinner in the app primary color while the logo being scaled a little  )

- Stopped partway in this terminal. The same request was sent again at 14:32 in terminal 7 (#26), where the work was finished.

### 23 · 14:19 · terminal 6
> Make me a flow where if I push the code or merge in the production branch in the GitHub the .apk will be built and the link would be displayed .. is it doable or feasible to do

- Trigger branch: **master (Recommended)**.
- Link: **GitHub Release (Recommended)**.
- Plan approved.

### 24 · 14:26 · terminal 6
> floow this artifact to implement proper logging (link to a private Claude artifact — URL and share key redacted)

- Stopped partway in this terminal. The same request was sent again at 14:30 in terminal 2 (#25).

### 25 · 14:30 · terminal 2
> follow this artifact for logging the API calls properly (link to a private Claude artifact — URL and share key redacted)

- Plan approved: log in `BaseRemoteDataSource.callApi` with 📍 call-site lines (Riverpod controller layer),
  injected `Logger`, remove `LoggingInterceptor`.

### 26 · 14:32 · terminal 7
> Fix the animate_x file and use animation where necessary keeping the best UX .. Also for the refresh indicator , use a Binance like refresh indicator and for the loader icon use the app logo itself ( around that would be a spinner in the app primary color while the logo being scaled a little  )  look weather it is done properly or not

### 27 · 15:04 · terminal 2
> The spinner is taking unnecessarily full width it should be properly rounded with the logo. Also the image of the logo should be a bit larger.

- Plan approved (cause: the refresh sliver forced full width onto the loader).

### 28 · 15:10 · terminal 2
> how does the fail next load work

### 29 · 15:12 · terminal 7
> when two fail button both are selected , the later button goes to the next line without proper alignment .. fix this issue optimally

- Plan approved (armed toggle recolours only; same size as unarmed).

### 30 · 15:13 · terminal 2
> Should this not be saved in the local storage and pull to refresh reflects to the correct state being selected .. RN also resets that loaading mock data everytime

- Persist: **Debug fail switches** only.
- Brief rule: **Keep skeletons every launch** (no list cache).
- Plan approved.

### 31 · 15:16 · terminal 7
> Be a senior dev to judge the work against the assessment .. Scrutiny and tell me the result

- Review only (no code changes); findings and fix order presented.

### 32 · 15:32 · terminal 2
> The flow seems a bit incorrect. When any of the fail button is tapped , the state should be saved and on pull to refresh, the selected state should be shown.clicking the selected button clears the states and on pull to refresh the data is shown .. on a app restart everything sets to the primary state .. Does this flow properly comply with the instruction brief .. if it does .. implement it properly

- Fail mode: **Fail once, per brief (Recommended)**.
- Pull-to-refresh failure: **Full error screen (Recommended)** — only for debug-switch failures.
- Plan approved.

### 33 · 15:54 · terminal 2
> The failed button state resets immediately when pull to rerfresh is performed but the state should change when the page loading ends.. Also once I have seen the message there is no way to unseen the message ( No way to reevaluate ). Should there be a way to reload the messages ( with unseen status ) according to the doc

- Reset reads: **Swipe is enough (Recommended)** — no new control.
- Plan approved.

### 34 · 15:58 · terminal 7
> fix the bugs first, skip the git stuff

### 35 · 16:11 · terminal 7
> yes do the accessibility fixes

### 36 · 16:15 · terminal 2
> I have added some new images .. use them as logos and also fix and use the assetimageview (rename the file and class to a suitable one )

- Plan approved: images → category tiles (megaphone/camera/document), empty + error discs; `AssetImageView` →
  `core/widgets/app_asset_image.dart` `AppAssetImage`.

### 37 · 16:25 · terminal 2
> is the dark mode skipped .. or is it prescribed in the doc ?

### 38 · 16:28 · terminal 2
> add the theme toggle and dim the images in dark mode

- Plan approved.

### 39 · 16:37 · terminal 7
> Be a senior dev to judge the work against the assessment .. Scrutiny and tell me the result

- Review only (second pass); findings and fix order presented.

### 40 · 16:50 · terminal 7
> yes fix the 1 2

- Read as steps 1 (code fixes) and 2 (README, redact the share key, fix this log's numbering) of the review.

### 41 · 16:56 · terminal 2
> keep bootstrap and claude.md at the git ignore

### 42 · 16:59 · terminal 2
> No remove them from git ignore

- Which files: **CLAUDE.md + BOOTSTRAP.md** (track them again).

### 43 · 17:10 · terminal 2
> The first header everything should be lined in one row ( Adjust the sizing ).. in bengali it does stay in one row but in english it comes to second line

- Plan approved.

### 44 · 17:36 · terminal 7
> The appshots contains the screenshots and recording link them up and make fully ready . I will just merge it to the master

- Plan approved: README gallery and recording link; launcher screenshot removed; local-only files untracked; committed and pushed to `improvements`.

### 45 · 17:38 · terminal 2
> which artifact key of claude was included that went wrong ? how did it happen

### 46 · 17:40 · terminal 2
> give me the link

### 47 · 17:40 · terminal 7
> no i will handle git

### 48 · 17:43 · terminal 7
> what is the empty .. ?

### 49 · 17:45 · terminal 7
> skip the empty screenshot I have added the other ones

- README: added opened / save failed / all caught up screenshots; noted why Empty has none.

### 50 · 17:45 · terminal 7
> do a final review against the brief

- Verdict: every Must have and bonus met; fixed README debug-switch wording, pubspec description/comment, a stale doc comment.

### 51 · 17:48 · terminal 7
> how do I revoke the artifact link

### 52 · 17:57 · terminal 7
> The video should be able to be played from the readme file .. RN it cant be played even from inside the folder and file ..

### 53 · 17:58 · terminal 7
> yes install ffmpeg and compress it

- ffmpeg via winget (user scope); recording re-encoded H.264 720p 30 fps, 23 MB → 3.2 MB; README video slot for a GitHub user-attachments link.

### 54 · 17:59 · terminal 8
> why ai.prompts.md is in the directory .. is it wasntd by requirement doc

- Answered: yes, the brief's Deliverables ask for "AI usage log in the README: All prompts in a file one by one"; no change.

### 55 · 18:01 · terminal 7
> speed it up to fit 30 seconds

- Re-encoded from the original: 99.5 s sped up ×3.3 to 30.0 s, 720p 30 fps H.264, 1.7 MB.

### 56 · 18:03 · terminal 8
> Many prompts are missing from that .. maybe it did not catch up to all the termnials I worked through .. should I include a note for this

- Checked the local Claude Code transcripts (8 terminals) and offered to rebuild this log from them instead of only adding a note.

### 57 · 18:04 · terminal 8
> yes rebuild it from the transcripts

- Rebuilt this file from the 8 saved transcripts: added 3 missing prompts (#22, #24, #57), put every prompt in time order and fixed the repeated numbers. The notes under each prompt were kept.

