//
//  DIVESDK_VC.swift
//  DIVESDKDemo
//
//  Created by AKorotkov on 28.09.2023.
//

import Foundation
import UIKit
import DIVESDK

/// The configuration of the capture is passed by the app (`ConfigDemo.json`).
class DIVESDK_VC: UIViewController, DIVESDKDelegate {

    // Put your values here.
    // The public key (it starts with "pk") is the only key that goes into an app. Never put the secret key here.
    private let publicKey = <# Put your public key here #>
    // The applicant is created by your backend with DIVE API v5, the app gets the applicant ID from it.
    private let applicantID = <# Put the applicant ID here #>

    private var sdk: DIVESDK?

    override func viewDidLoad() {
        super.viewDidLoad()

        self.sdk = DIVESDK(token: self.publicKey, delegate: self)
    }

    @IBAction func startAction(_ sender: Any) {
        guard let sdk = self.sdk, let configuration = loadJson(filename: "ConfigDemo") else { return }

        // `prepare` checks that the applicant is not completed and creates the capture with your configuration.
        // Every `start` needs its own `prepare`; `start` can be called right in the handler.
        self.showWaitingAlert(message: "⚙️\n\nPreparing")
        sdk.prepare(applicantID: self.applicantID, configuration: configuration) { [weak self] error in
            guard let self = self else { return }

            // `start` presents screens, so wait until the waiting alert is gone
            self.dismissWaitingAlert {
                if let error = error {
                    self.showOKAlert(title: "❗️\nError", message: error.localizedDescription)
                } else {
                    sdk.start(from: self)
                }
            }
        }
    }

    private func openResult(result: [String : Any]) {
        if let theJSONData = try? JSONSerialization.data(withJSONObject: result, options: [.prettyPrinted]) {
            let theJSONText = String(data: theJSONData, encoding: .utf8)

            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let resultVC = storyboard.instantiateViewController(withIdentifier: "Result_VC") as! Result_VC
            resultVC.loadView()
            resultVC.textView.text = theJSONText
            self.navigationController?.pushViewController(resultVC, animated: true)
        }
    }

    // MARK: - DIVESDKDelegate

    func diveSDKDataPrepaired(sdk: IDIVESDK, data: DIVESDKData) {
        sdk.close()

        //You can do something with the captured data and decide whether to send it.
        self.showWaitingAlert(message: "💭\n\nUploading data")
        sdk.sendData(data: data)
    }

    func diveSDKResult(sdk: IDIVESDK, result: [String : Any]) {
        self.dismissWaitingAlert()

        // The SDK returns the raw result of the attempt and does not interpret it:
        // here the app decides what to do for each outcome.
        switch result["decision"] as? String {
            case "Success":
                // The verification is passed: continue your flow, for example let the user in.
                print("DIVE: success")
            case "Fail":
                // The verification is not passed. `applicant.attemptsLeft` says whether the user can try again:
                // more than 0 - offer another attempt (`prepare` and `start` again),
                // 0 - there are no attempts left, the applicant is completed,
                // `nil` (`null` in the response) - the number of attempts is not limited.
                let attemptsLeft = (result["applicant"] as? [String : Any])?["attemptsLeft"] as? Int
                print("DIVE: fail, attempts left: \(attemptsLeft.map { String($0) } ?? "unlimited")")
            case "InvalidData":
                // The images were not accepted (for example the document can not be read).
                // Show the messages to the user and offer to capture again.
                let errors = result["invalidDataErrors"] as? [[String : Any]] ?? []
                let messages = errors.compactMap { $0["message"] as? String }
                print("DIVE: invalid data: \(messages)")
            default:
                // "Error": the server could not process the attempt. Show a message and try again later.
                print("DIVE: error")
        }

        self.openResult(result: result)
    }

    func diveSDKSendingDataProgress(sdk: IDIVESDK, progress: Float, requestTime: TimeInterval) {
        let progressPercent = "\(round((progress * 100) * 100) / 100.0)%"
        let progressStr = progress == 1 ? "Validation" : "Uploading data: \(progressPercent)"
        self.showWaitingAlert(message: "💭\n\n\(progressStr)")
    }

    func diveSDKError(sdk: IDIVESDK, error: Error) {
        // The errors of the SDK itself: no network, the applicant is already completed, a wrong key and so on.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.showOKAlert(title: "❗️\nError", message: error.localizedDescription)
        }
    }
}
