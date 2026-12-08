import AutomaticAssessmentConfiguration
import Capacitor
import Foundation

@objc(AacPlugin)
public class AacPlugin: CAPPlugin, CAPBridgedPlugin, AEAssessmentSessionDelegate {
    public let identifier = "AacPlugin"
    public let jsName = "Aac"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "start", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "stop", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "isActive", returnType: CAPPluginReturnPromise)
    ]

    private var session: AEAssessmentSession?
    private var startCall: CAPPluginCall?
    private var stopCall: CAPPluginCall?

    @objc func start(_ call: CAPPluginCall) {
        if session?.isActive == true {
            call.resolve()
            return
        }
        if startCall != nil {
            call.reject("A start() call is already in progress")
            return
        }

        let configuration = AEAssessmentConfiguration()
        let newSession = AEAssessmentSession(configuration: configuration)
        newSession.delegate = self
        session = newSession
        startCall = call
        newSession.begin()
    }

    @objc func stop(_ call: CAPPluginCall) {
        guard let session = session, session.isActive else {
            self.session = nil
            call.resolve()
            return
        }
        if stopCall != nil {
            call.reject("A stop() call is already in progress")
            return
        }
        stopCall = call
        session.end()
    }

    @objc func isActive(_ call: CAPPluginCall) {
        call.resolve([
            "active": session?.isActive ?? false
        ])
    }

    // MARK: - AEAssessmentSessionDelegate

    public func assessmentSessionDidBegin(_ session: AEAssessmentSession) {
        startCall?.resolve()
        startCall = nil
    }

    public func assessmentSession(_ session: AEAssessmentSession, failedToBeginWithError error: Error) {
        startCall?.reject(error.localizedDescription)
        startCall = nil
        self.session = nil
    }

    public func assessmentSessionDidEnd(_ session: AEAssessmentSession) {
        stopCall?.resolve()
        stopCall = nil
        startCall = nil
        self.session = nil
    }

    public func assessmentSession(_ session: AEAssessmentSession, wasInterruptedWithError error: Error) {
        notifyListeners("interrupted", data: [
            "message": error.localizedDescription
        ])
        // Apple requires the app to end the session after an interruption.
        session.end()
    }
}
