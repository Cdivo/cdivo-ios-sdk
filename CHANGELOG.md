# Changelog

## 0.1.0

First release.

- Document capture: country and document choice, front and back with review
  and crop, gallery upload where the level allows it.
- Live document capture (`liveDocumentCapture`, off by default): finds the
  document, takes the photo once it is held steady, and straightens it.
- Face check: head turns checked on the phone, or one still selfie on a
  passive level.
- Proof of address, questionnaires (file answers may be a photo or a PDF),
  email and phone codes.
- Live status, retakes, resubmission and adding a document after
  verification.
- A typed `VerificationOutcome` for your app; the verdict reaches your backend
  by webhook.
- Device proof: each upload carries an Apple App Attest assertion over the
  bytes sent (add the App Attest capability to your app).
- Requests name the phone model and iOS version in their User-Agent, so the
  CDIVO console can show which phone a capture came from.
