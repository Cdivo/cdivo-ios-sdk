# Changelog

## 0.1.1

No change to the public API: apps on 0.1.0 update without code changes.

- Proof of address, redesigned: the applicant picks the country and the kind
  of document the level accepts, then takes a photo (a live camera with a
  page guide, when `liveDocumentCapture` is on) or uploads a file, PDF
  included (shown with a preview of its first page), checks it and sends it.
- Email and phone steps: the address or number on file is filled in and can
  be changed; the phone number is formatted for its country; the code is
  typed into six boxes, with "Change" and a resend timer.
- Steps run strictly in the order the level sets. The flow opens on the
  country only when the identity document is the level's first step;
  otherwise the country is asked when the document step comes.
- The overview names the step still owed in the level's order.
- Live document capture: a single stray face reading on the back of a card
  no longer asks for it to be turned over again.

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
