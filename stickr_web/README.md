# Stickr privacy and account support

Static Angular 22 pages for Nightfall Studio. Contact:
nightfall.project.info@gmail.com. English and Bosnian routes are pre-rendered.

## Run locally

Use a current Node 22.x release. From `stickr_web`:

```powershell
npm.cmd ci
npm.cmd start
```

For the deployment output and checks:

```powershell
npm.cmd run build
npm.cmd test
```

Routes: `/`, `/privacy`, `/delete-account`, `/bs/`, `/bs/privacy`,
`/bs/delete-account`. Output: `dist/stickr-web/browser`. Policy text is in the HTML
before JavaScript. Fonts and their licences are local under `public/fonts`.
There is no runtime server, Firebase SDK, admin key, analytics or form service.

## Manual Vercel deployment

Import the repository with **Root Directory = `stickr_web`**. Use Angular,
Node 22.x, install command `npm ci`, build command `npm run build` and output
directory `dist/stickr-web/browser`. `vercel.json` supplies the latter settings
and security headers. No environment variables or secrets are needed.
The build also hashes prerendered inline scripts for CSP; keep the `postbuild`
step and avoid adding a conflicting `script-src` or `default-src` HTTP header.

The production pages must be public, with no Vercel login/deployment protection.
Directly open and refresh both policy/deletion routes in both languages. Check
email drafts, copy-email fallback, mobile layout and keyboard focus. The build
checker covers rendered content, local assets and email links; browser preview
was unavailable in the agent environment. No SPA catch-all rewrite is needed.

Put the deployed `/privacy` and `/delete-account` URLs into Play Console.

## Connect the app after you know the domain

From the Flutter repository root:

```powershell
flutter build appbundle --release --dart-define=STICKR_PUBLIC_URL=https://YOUR-DEPLOYED-DOMAIN
```

Use the deployed origin, not a policy path. HTTPS is required; no credentials,
query or fragment are accepted. Bosnian app links use `/bs/`. Account IDs/emails
are not added to website URLs. A user-chosen email draft can contain a reference;
the app never sends it automatically.

Until the domain is configured, Privacy shows the support address and explains
the missing website. Authenticated deletion requests and support-email fallback
work without a domain. Do not publish the phone release with an empty URL.

## Copy and operations

All bilingual copy: `src/app/content.ts`. Review it when practices change and
update its effective date deliberately. Deletion is manual: the page opens an
email draft or gives a copyable address, and never claims an email was sent.

See [the deletion procedure](../docs/account-deletion.md) and
[the data inventory](../docs/privacy-inventory.md). A support-inbox/request-queue
review routine is required. The publisher chose a 13+ audience for this release;
under-13s are not part of the intended audience. The app does not ask for or
verify age, and the policy says so. Set Play Console target groups consistently
(13–15, 16–17 and 18+ if targeting all people aged 13 and over). Google reviews
the actual app and store listing as well as these selections; the age declaration
alone does not establish compliance. See the release decisions in the data
inventory. Content/artwork rights remain a release check.
