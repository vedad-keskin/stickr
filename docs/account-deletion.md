# Manual account deletion

Publisher: Nightfall Studio. Public inbox: nightfall.project.info@gmail.com.
The Angular site contains no administrator credentials or automatic deletion API.

## Receive and verify

Check the support inbox and authenticated request queue regularly. A request
recorded in the app counts even if the person cannot open email. The app does
not send email automatically. Reply with verification/expected completion timing
when a contact address is available, and confirm completion. Handle verified
requests without undue delay and within applicable legal deadlines.

Use Node 22 and the globally installed Firebase CLI, from the repository root:

```powershell
firebase.cmd login:add
node scripts/fulfil_account_deletion.cjs --list
node scripts/fulfil_account_deletion.cjs --uid USER_UID
```

Use project owner vedad.ribery@gmail.com for CLI access; this is separate from
the public support inbox. Tokens remain in CLI-managed storage and memory.
Never put a service-account key or token in the Angular project.

The UID preview is read-only. It shows the project, linked email if any, request
presence and processing marker. Do not identify an account by username alone:
names can be duplicated.

An immutable `deletionRequests/{uid}/requestedAt` record proves the request was
made from an authenticated session for that exact UID, including anonymous
guests. The client cannot list all requests, replace them or remove them.

For an outside-app request without that record, find the Google-linked account
in Firebase Authentication and independently verify control of its existing
verified mailbox. Send a one-use confirmation challenge to the address already
recorded in Firebase and validate the response. An incoming From header, supplied
email address, username or UID is not ownership proof. Do not request passwords,
sign-in tokens or identity documents. Review lost, unlinked guests individually;
an account reference alone does not establish ownership. Contacting support
does not require reinstalling the app.

Parents/guardians may also ask to review, delete or stop collection of their
child's data. Verify the relevant account and parental authority before sharing
information or acting. Do not use the mailbox flag to imply parental authority
or parental consent: it attests only to independently verified mailbox control.
Stickr's intended audience for this release is 13+; concerns about a younger
child's information must still be reviewed rather than dismissed based on that
declaration.

## Fulfil deliberately

After reviewing the preview and ownership evidence, repeat the exact UID:

```powershell
node scripts/fulfil_account_deletion.cjs --uid USER_UID --confirm USER_UID
```

Only if there is no authenticated request, and **after** independent mailbox
verification, the operator can attest to that verification with:

```powershell
node scripts/fulfil_account_deletion.cjs --uid USER_UID --confirm USER_UID --verified-email VERIFIED_LINKED_EMAIL
```

This flag does not send a challenge or prove mailbox control for you. The script
also checks that it matches the account's verified Firebase email.

The procedure performs these repeatable steps:

1. Write a private `deletedAccounts/{uid}` processing marker. Rules block old
   tokens and queued writes to the user's collection before data is removed.
2. Disable the Auth account and invalidate earlier refresh sessions.
3. Remove `users/{uid}`, including profile, all albums and legacy cards.
4. Delete Firebase Authentication last.
5. Remove the request and mark the minimal private deletion record complete.

If interrupted, rerun the same confirmed command. `--list` includes processing
markers even if Auth or the request is already gone. Missing Auth does not block
data cleanup; completed jobs can be repeated. Do not remove a processing marker
or re-enable the account to resume. An abandoned process is not completion:
the operator must review and retry interrupted jobs.

The retained marker contains only former UID, status and time, not an email,
username or collection content. The public policy discloses this security record.
Honour a verified withdrawal before processing starts; an administrator may
remove its still-pending request from the console. After deletion the original
cloud account cannot be restored by this tool.

## Remaining device copies and provider data

Cloud deletion cannot remotely wipe every phone. Ask the user to clear Stickr's
app storage or uninstall on each device to remove SharedPreferences/Firebase
offline caches and authentication state. Uninstalling alone does not delete cloud
data. Old tokens cannot recreate data through the marker, but a disconnected
installation may still display a cache.

Keep support correspondence only as needed to resolve/document the request and
meet applicable obligations. Provider security logs/backups use provider
retention processes: https://firebase.google.com/support/privacy. Do not promise
that every backup disappears immediately.

## Checks

```powershell
node scripts/fulfil_account_deletion_test.cjs
```

Tests cover interruption at each destructive step, retries, ordering and ownership
rejection using disposable in-memory state. The rules audit also exercises real
anonymous-user requests/isolation in local emulators. No production account is
deleted in those tests. The CLI adapter uses documented Identity Toolkit admin
REST endpoints; live fulfilment remains a deliberate operator action. No automatic
worker, outgoing email service or public administrator endpoint is included.
