# CDIVO iOS SDK

Identity verification inside your iOS app. The applicant photographs an
identity document and takes a selfie with a head-turn liveness check that runs
on the phone. They also do whatever else your verification level asks for: an
email or phone code, a proof of address, a questionnaire. Your app makes one
call and gets a typed result back. Your backend gets the final verdict by
webhook.

- **Full guide:** [cdivo.com/docs](https://www.cdivo.com/docs)
- **Console** (sign-up, levels, keys): [console.cdivo.com](https://console.cdivo.com)
- **Support:** info@cdivo.com

## How it fits together

1. Your **backend** creates the applicant with a signed `POST /v1/applicant`.
   It gets back an `access_token`.
2. Your **app** asks your backend for that token and passes it to the SDK when
   it calls `IdVerification.launch`.
3. The SDK runs the steps of the applicant's **level**, which you set up in
   the console. Steps already done are skipped, so a returning applicant
   carries on where they left off.
4. When the flow closes, your app gets a `VerificationOutcome`.
5. Your backend gets a [webhook](https://www.cdivo.com/docs/webhooks) when the
   outcome settles. Act on the webhook, not on the app's result.

Your secret key never leaves your server. The app only holds a short-lived
token.

## Requirements

| | Minimum |
|---|---|
| iOS | 15.0 |
| Xcode | 26 |
| CDIVO | A workspace: sign up at [console.cdivo.com](https://console.cdivo.com). Your app key and secret key are on the console's **Dev Credentials** page. |

The SDK has no third-party dependencies. It uses Apple's frameworks only
(URLSession, CryptoKit, AVFoundation, Vision, SwiftUI).

## Installation

### Swift Package Manager

In Xcode, choose **File → Add Package Dependencies…**, enter

```
https://github.com/Cdivo/cdivo-ios-sdk
```

choose **Up to Next Minor Version** from `0.1.1`, and add the **CdivoSDK**
library to your app target.

Or in a `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Cdivo/cdivo-ios-sdk", .upToNextMinor(from: "0.1.1")),
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "CdivoSDK", package: "cdivo-ios-sdk"),
    ]),
]
```

### Info.plist

Add one usage description:

```bash
plutil -insert NSCameraUsageDescription -string "Lets you photograph your ID document and take a short face scan." YourApp/Info.plist
```

Nothing else is needed. The face video is recorded without sound, so the SDK
never asks for the microphone, and photos and PDFs are picked with the system
pickers, which need no photo-library permission.

Run on a **real iPhone** to go through the flow: the Simulator has no camera.

### Device checks (App Attest)

Every photo, selfie and document the SDK uploads carries an Apple App Attest
proof over the exact bytes sent, so CDIVO can tell they came from a genuine
copy of your app on a real iPhone. In Xcode, add the **App Attest** capability
to your app target and set its environment to `production`:

```xml
<key>com.apple.developer.devicecheck.appattest-environment</key>
<string>production</string>
```

Wherever App Attest isn't available, the flow still works and the uploads go
without a proof; how CDIVO treats that is a workspace setting. The proof never
holds the flow up: if Apple is slow to answer, the upload goes without it.

## Usage

### 1. Your backend hands out the token

Add an endpoint to your backend, behind your app's own sign-in. It runs the
signed handshake and returns the access token. Calling `POST /v1/applicant`
again for someone you already created returns that applicant with a new
token, so one endpoint covers both cases.

```js
// Node (Express). APP_KEY and SECRET_KEY come from the console's Dev Credentials.
const crypto = require('crypto');

app.post('/kyc/token', requireSignedInUser, async (req, res) => {
  const externalId = String(req.user.id); // your own id for this person
  const nonce = String(Math.floor(Date.now() / 1000));
  const message = Buffer.from(`${APP_KEY}${externalId}${nonce}`).toString('base64');
  const signature = crypto.createHmac('sha256', SECRET_KEY).update(message).digest('hex');

  const r = await fetch('https://api.cdivo.com/v1/applicant', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Cd-Api-Key': APP_KEY,
      'Cd-Nonce': nonce,
      'Cd-Api-Signature': signature,
    },
    body: JSON.stringify({ external_id: externalId, email: req.user.email }),
  });
  const j = await r.json();
  if (!r.ok || j.flag === false) return res.status(502).json({ code: j.code });
  res.json({ access_token: j.access_token });
});
```

The signing is the same in every language. See
[Authentication](https://www.cdivo.com/docs/authentication) for Python and PHP,
and [Create an applicant](https://www.cdivo.com/docs/applicant-create) for
every field.

### 2. Launch the flow

```swift
import CdivoSDK

let config = IdVerificationConfig(
    userId: user.id, // the external_id your backend created the applicant with
    // Called when the flow opens, and again whenever a token expires.
    // Return a NEW token each time.
    getAccessToken: {
        var request = URLRequest(url: URL(string: "https://your-backend.example.com/kyc/token")!)
        request.httpMethod = "POST"
        request.setValue("Bearer <your session token>", forHTTPHeaderField: "Authorization")
        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        return json?["access_token"] as? String ?? ""
    }
)
```

From UIKit:

```swift
let outcome = await IdVerification.launch(from: viewController, config: config)
```

From SwiftUI:

```swift
Button("Verify my identity") { verifying = true }
    .idVerification(isPresented: $verifying, config: config) { outcome in
        handle(outcome)
    }
```

The flow is presented full screen with its own navigation, and releases the
camera when it closes.

### 3. Read the outcome

```swift
switch outcome {
case .passed(_, let document, _):
    print("Verified:", document?.name ?? "")
case .inReview:
    print("Submitted. The verdict reaches your backend by webhook.")
case .failed(let reason, _, _):
    print("Not verified:", reason ?? "")
case .cancelled:
    print("Closed before anything was submitted.")
case .prefilled(let document, _):
    print("Document read for your profile form:", document.name ?? "")
}
```

| Outcome | Meaning |
|---|---|
| `.passed` | Verified. `document` carries what was read off the identity document. |
| `.inReview` | Submitted, with no final verdict yet: still being checked, or waiting for a manual review. |
| `.failed` | Not verified, and no retry is left (or the applicant chose not to retry). `reason` is safe to show. |
| `.cancelled` | Closed before anything was submitted. |
| `.prefilled` | A profile-prefill level: the document was read and nothing was verified. Fill your form from `document`. |

The outcome is for your app's screens. **Grant access on the webhook**, or on
[Status & result](https://www.cdivo.com/docs/status) read from your backend,
never on what the app reports.

### Expired tokens

A token lives ten minutes after its last call, and an hour at most. When the
server refuses one, the SDK calls `getAccessToken` again and retries the call.

### Binding the token to your app (optional)

If your backend forwards the app's `Cd-Device-Type` (`ios`) and
`Cd-Bundle-Id` headers with the handshake, the token works only from that
platform and app. Pass the same values to the SDK:

```swift
IdVerificationConfig(
    userId: user.id,
    getAccessToken: { … },
    deviceType: "ios",
    bundleId: Bundle.main.bundleIdentifier
)
```

A mismatch is refused with `DEVICE_MISMATCH` or `BUNDLE_MISMATCH`.

## Sandbox

A sandbox key pair gives you sandbox applicants. Nothing is read off the
document and no face is matched, so a check settles in under a second. Head
turns are the exception: they are measured as in production.

- Checks pass by default. Declare a name ending in `fail` or `review`, for
  example `"Unhappy Path fail"`, and that applicant settles that way every
  time.
- Email and SMS codes are not delivered. With `enableLogging` on, the Xcode
  console shows each response, and the code is in its `sandbox_code`.

Going live is a change of key on your backend and nothing else. See
[Environments](https://www.cdivo.com/docs/environments).

## Options

| `IdVerificationConfig` | Default | |
|---|---|---|
| `baseUrl` | `https://api.cdivo.com` | CDIVO's API, for sandbox and production alike. Leave it out unless you were given another address. |
| `userId` | required | The applicant's `external_id`. |
| `getAccessToken` | required | Returns a new access token each time it is called. |
| `deviceType` | `ios` | See *Binding the token*. |
| `bundleId` | none | See *Binding the token*. |
| `enableLogging` | `true` | Logs every request and response under the `IdVerification` category. **Debug builds only**: release builds never log. Tokens and codes are masked; photos are never logged. |
| `liveDocumentCapture` | `false` | Beta. The camera finds the card, outlines it, takes the photo once the card is held steady, and straightens it. The shutter button still works. If the phone can't run it, the usual camera opens. |

## What the SDK takes care of

- Camera permission: it asks when a photo is due. After a refusal it explains
  why, with a button to your app's page in Settings.
- Keeps the screen on during captures and uploads, and turns brightness up for
  the selfie.
- Holds the screen in portrait while the flow is open.
- A VPN check, when your level refuses VPN connections.
- Resuming: a returning applicant is asked only for what is still missing.
- Photos are deleted when the flow closes.
- Ships Apple's privacy manifest (`PrivacyInfo.xcprivacy`), which Xcode merges
  into your app's privacy report.

## License

See [LICENSE](LICENSE).
