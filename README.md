# [DIVE SDK](https://github.com/IDScanNet/DIVE-SDK-iOS) Demo for iOS

This sample application is meant to demonstrate how to use the iOS SDK with the DIVE API v5.
Everything the SDK needs is set in the code of the two screens, so you can see what goes where.

## What you need

- **A public key** from the DIVE portal. It starts with `pk` and is the only key that goes into an app.
  Never put a secret key into a mobile app.
- **An applicant.** The applicant is created by your backend with the DIVE API v5 (the secret key stays on the backend),
  the app only gets the applicant ID from it. See the [DIVE documentation](https://docs.idscan.net).
- **An integration** (only for the *DIVE Online SDK* screen). Create a bundle integration with the bundle id of your app in the DIVE portal.
  The licence key of the capture is bound to the integration, so the app must have this bundle id.

## Run

1. Open `DIVESDKDemo.xcodeproj`, the SDK is added as a Swift package.
2. Replace the `<# ... #>` placeholders in `DIVESDK_VC.swift` and `DIVEOnlineSDK_VC.swift` with your values.
3. Run the app on a device with iOS 15 or later and tap **Start**.

## Two ways to configure the capture

| Screen | File | How the capture is configured |
| --- | --- | --- |
| *DIVE SDK* | `DIVESDK_VC.swift` | The app passes the configuration (`ConfigDemo.json`): `prepare(applicantID:configuration:handler:)` |
| *DIVE Online SDK* | `DIVEOnlineSDK_VC.swift` | The configuration is loaded from the integration: `prepare(applicantID:integrationID:handler:)` |

In both cases `prepare` checks that the applicant is not completed, and then `start(from:)` opens the capture.
Every `start` needs its own `prepare`.

## The result

The SDK returns the raw result of the attempt to `diveSDKResult` and does not interpret it.
The code of this method shows how to handle each outcome: `Success`, `Fail` (with and without attempts left),
`InvalidData` and `Error`. The errors of the SDK itself (no network, the applicant is already completed and so on) come to `diveSDKError`.
