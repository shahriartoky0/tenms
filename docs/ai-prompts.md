# AI prompt log

Every prompt given to an AI coding agent on this project, **one by one, verbatim, oldest first** — an
assessment deliverable (brief → Deliverables). Append-only; see `CLAUDE.md` §8. Choices made in the
agent's multiple-choice questions are recorded under the prompt they belong to.

Tool: Claude Code (Claude Opus 5.5). Developer: TaghyeerShahriarToky (`shahriartoky555`).

---

## 10-Dec-2026 — Session 1: Claude Team Kit setup

### 1
> Set up the Claude Team Kit — follow BOOTSTRAP.md.

- Answer to "Team Lead or developer?": **Team Lead**.

### 2
> yes, go to T2

- Answer to "Identity values?": **Use as-is** (`shahriartoky555`, from git config).

### 3
> yes, go to T3 — draft it from the code

### 4
> follow the @"docs/Assessment Brief (1).pdf" and finish the project setup

- Scope: **Kit rollout only** (app build is a separate task).
- Stack conflict: **Follow the brief** (riverpod_annotation codegen, freezed, easy_localization).
- Mock delay: **5 s, one constant**.
- Plan approved (finish T3–T8 aligned to the brief).

### 5
> restarted, identity block shows file — tick T8

### 6
> Remove any unncessary files and keep the instruction in gitignore as this is an assessment to be submitted

- Kit / AI-tooling files: **Untrack + gitignore** (kept on disk).
- docs/: **Keep, drop templates**.
- Unused starter code: **Remove while building notices**.
- Plan approved.

### 7
> Fix the core , remove the unnecessary widgets that are not needed on the project follwoing (@instruction/assessment)

- Scope: **Foreign files + unused kit** (remove copied-in onesapp files and the auth/paging/unused
  widgets the brief doesn't need).
- Plan approved.

### 8
> Set up Plumb (https://github.com/tathagat22/plumb-mcp), the Figma MCP server, for this project. Follow these steps in order and tell me what you did at each one.
> 1. Check prerequisites: Node 20+ (`node -v`) and npm. If Node is older than 20, stop and tell me how to upgrade.
> 2. Install Plumb globally: `npm install -g plumb-mcp`.
> 3. Run `plumb-mcp init` from the project root. It detects Claude Code and writes the MCP config (for Claude Code that's `.mcp.json` here).
> 4. Show me the Figma plugin manifest path it printed: `echo "$(npm root -g)/plumb-mcp/figma-plugin/manifest.json"`.
> 5. Stop and tell me to sideload the plugin in Figma desktop: Plugins → Development → Import plugin from manifest…, then run Plumb and click “Pair with Plumb”.
> 6. After I restart Claude Code and pair, call `plumb_status`. Success means `connected: true` with a screen count. Then call `plumb_outline` and list my screens.

### 9
> yes, add .mcp.json to gitignore

### 10
> plumb_status

### 11
> paired now, check plumb_status again

### 12
> Use plumb_outline to see the screens. Then, extract the global design tokens (colors, fonts, text styles, spacing) from the Figma file. Generate a lib/core/theme/ for ThemeData setup and  constants/apptextstyles that perfectly matches Figma. Do not build any UI screens yet.

- Palette conflict (Figma vs brief): **Brief palette wins** (primary `#0891B2`, error `#E5484D`).
- Fonts: **Lexend + Noto Bengali** bundled.
- Contrast (`#0891B2` vs white ≈ 3.7:1): **Pure brief, accept contrast**.
- Plan approved.

### 13
> Looking at the Figma screens, identify the reusable UI elements (e.g., primary buttons, text fields, app bars, cards). Extract them using plumb_node and build them as reusable Flutter Widgets in a lib/core/widgets/ folder. Use the ThemeData we just created.

- Notice card: **Generic card in core** (`AppListCard`).
- Buttons: **Restyle AppButton** (no second button system).
- Plan approved.

### 14
> Now using plumb build the screens properly .. make sure the project architecture is properly maintained

- Time labels: **Full timestamps, relative** ("2 h ago", "Yesterday").
- Bonuses: **Category chips + Attachment chip + Swipe read/unread + undo**.
- Debug footer: **Footer, always shown** (later deferred — it belongs to the data layer).

### 15
> No data layer work needs to done only the presentation layer for now

- Scope: **Static UI only, no domain** (sample data in presentation).
- **Revert the data-side edits**.
- Plan approved.

### 16
> i added an image in images/app_logo .. use this as app logo throughout the app ( handling both ios and andriod )

- Plan approved (launcher icons + native splash via generators, `AppLogo` widget in header + not-found page).

### 17
> *(pasted Gradle output)* `android/app/build.gradle.kts:8:21: Unresolved reference 'util'` … `Unresolved reference 'load'` … `Unresolved reference 'getProperty'` … BUILD FAILED in 3s

- Fixed directly (pasted build error, no plan needed).

### 18
> Now for the data and domain layer .. Implement them properly with the project architecture followed .. keep the environments properly .. test and give me the final output

- Scope: **Yes, wire it end-to-end** (codegen notifier replaces the page State; delete `sample/`).
- Environments: **All mock, debug tools everywhere**.
- Swipe-to-unread: **Add POST /notices/{id}/unread to mock**.
- Plan approved.

### 19
> I have made the data domain implementation .. be a senior flutter dev to scutiny the codebase .. fix if found any anomaly .. Also remove unnecessary comments made by you..

- Plan approved.

### 20
> I could not understand the flow .. the app always says could not load notices .. how to see the mock data and the flow then

- Plan approved (cause: `assets/mock/` missing from `pubspec.yaml`).

### 21
> Keep the docs in the GitHub ignore as well ..along with the AI .md files that have been created

- Prompt log: **Keep ai-prompts.md tracked** (required deliverable); rest of `docs/` ignored.

### 22
> Make me a flow where if I push the code or merge in the production branch in the GitHub the .apk will be built and the link would be displayed .. is it doable or feasible to do

- Trigger branch: **master (Recommended)**.
- Link: **GitHub Release (Recommended)**.
- Plan approved.

### 23
> Fix the animate_x file and use animation where necessary keeping the best UX .. Also for the refresh indicator , use a Binance like refresh indicator and for the loader icon use the app logo itself ( around that would be a spinner in the app primary color while the logo being scaled a little  )  look weather it is done properly or not

### 24
> follow this artifact for logging the API calls properly (link to a private Claude artifact — URL and share key redacted)

- Plan approved: log in `BaseRemoteDataSource.callApi` with 📍 call-site lines (Riverpod controller layer),
  injected `Logger`, remove `LoggingInterceptor`.

### 25
> The spinner is taking unnecessarily full width it should be properly rounded with the logo. Also the image of the logo should be a bit larger.

- Plan approved (cause: the refresh sliver forced full width onto the loader).

### 26
> how does the fail next load work

### 27
> when two fail button both are selected , the later button goes to the next line without proper alignment .. fix this issue optimally

- Plan approved (armed toggle recolours only; same size as unarmed).

### 28
> Should this not be saved in the local storage and pull to refresh reflects to the correct state being selected .. RN also resets that loaading mock data everytime

- Persist: **Debug fail switches** only.
- Brief rule: **Keep skeletons every launch** (no list cache).
- Plan approved.

### 29
> Be a senior dev to judge the work against the assessment .. Scrutiny and tell me the result

- Review only (no code changes); findings and fix order presented.

### 30
> The flow seems a bit incorrect. When any of the fail button is tapped , the state should be saved and on pull to refresh, the selected state should be shown.clicking the selected button clears the states and on pull to refresh the data is shown .. on a app restart everything sets to the primary state .. Does this flow properly comply with the instruction brief .. if it does .. implement it properly

- Fail mode: **Fail once, per brief (Recommended)**.
- Pull-to-refresh failure: **Full error screen (Recommended)** — only for debug-switch failures.
- Plan approved.

### 31
> The failed button state resets immediately when pull to rerfresh is performed but the state should change when the page loading ends.. Also once I have seen the message there is no way to unseen the message ( No way to reevaluate ). Should there be a way to reload the messages ( with unseen status ) according to the doc

- Reset reads: **Swipe is enough (Recommended)** — no new control.
- Plan approved.

### 32
> fix the bugs first, skip the git stuff

### 33
> yes do the accessibility fixes

### 34
> I have added some new images .. use them as logos and also fix and use the assetimageview (rename the file and class to a suitable one )

- Plan approved: images → category tiles (megaphone/camera/document), empty + error discs; `AssetImageView` →
  `core/widgets/app_asset_image.dart` `AppAssetImage`.

### 35
> is the dark mode skipped .. or is it prescribed in the doc ?

### 36
> add the theme toggle and dim the images in dark mode

- Plan approved.

### 37
> Be a senior dev to judge the work against the assessment .. Scrutiny and tell me the result

- Review only (second pass); findings and fix order presented.

### 38
> yes fix the 1 2

- Read as steps 1 (code fixes) and 2 (README, redact the share key, fix this log's numbering) of the review.

### 35
> keep bootstrap and claude.md at the git ignore

### 36
> No remove them from git ignore

- Which files: **CLAUDE.md + BOOTSTRAP.md** (track them again).

### 37
> The first header everything should be lined in one row ( Adjust the sizing ).. in bengali it does stay in one row but in english it comes to second line

- Plan approved.

### 39
> The appshots contains the screenshots and recording link them up and make fully ready . I will just merge it to the master

- Plan approved: README gallery and recording link; launcher screenshot removed; local-only files untracked; committed and pushed to `improvements`.

### 40
> which artifact key of claude was included that went wrong ? how did it happen

### 41
> give me the link

### 42
> what is the empty .. ?

### 43
> no i will handle git

### 44
> skip the empty screenshot I have added the other ones

- README: added opened / save failed / all caught up screenshots; noted why Empty has none.

### 45
> do a final review against the brief

- Verdict: every Must have and bonus met; fixed README debug-switch wording, pubspec description/comment, a stale doc comment.
