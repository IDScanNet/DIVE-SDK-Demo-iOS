//
//  Alerts.swift
//  DIVESDKDemo
//
//  Created by AKorotkov on 13.11.2026.
//

import UIKit

extension UIViewController {
    func showOKAlert(title: String?, message: String?) {
        // The waiting alert closes asynchronously. Presenting before it is gone makes UIKit ignore the new alert
        // ("Attempt to present ... which is already presenting ...").
        self.dismissWaitingAlert {
            let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alertController, animated: true)
        }
    }
    
    func showWaitingAlert(message: String, for sec: TimeInterval? = nil) {
        if let alertController = self.currentWaitingAlertController() {
            UIView.transition(with: alertController.view, duration: 0.2, options: [.transitionCrossDissolve, .curveEaseInOut], animations: {
                alertController.message = message
            }, completion: nil)
        } else {
            let alertController = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alertController.view.tag = 938468347
            self.present(alertController, animated: true)
        }
        
        if let sec = sec {
            DispatchQueue.main.asyncAfter(deadline: .now() + sec) {
                self.dismissWaitingAlert()
            }
        }
    }
    
    func dismissWaitingAlert(completion: (() -> Void)? = nil) {
        guard let alertController = self.currentWaitingAlertController() else {
            completion?()
            return
        }

        if alertController.isBeingDismissed, let coordinator = alertController.transitionCoordinator {
            // Already closing: wait for the animation instead of dismissing a second time.
            coordinator.animate(alongsideTransition: nil) { _ in completion?() }
        } else {
            alertController.dismiss(animated: true, completion: completion)
        }
    }
    
    fileprivate func currentWaitingAlertController() -> UIAlertController? {
        guard let window = UIApplication.shared.keyWindow, let rootViewController = window.rootViewController else {
            return nil
        }
        
        var topController = rootViewController
        
        while let newTopController = topController.presentedViewController {
            topController = newTopController
        }
        
        if let alertController = topController as? UIAlertController {
            if alertController.actions.count == 0 && alertController.view.tag == 938468347 {
                return alertController
            }
        }
        
        return nil
    }
}
