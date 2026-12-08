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
    private var isEnding = false

    @objc func start(_ call: CAPPluginCall) {
        if startCall != nil {
            call.reject("start() already in progress")
            return
        }
        if isEnding || stopCall != nil {
            call.reject("stop() already in progress")
            return
        }
        if session?.isActive == true {
            call.resolve()
            return
        }

        let newSession = AEAssessmentSession(configuration: AEAssessmentConfiguration())
        newSession.delegate = self
        session = newSession
        startCall = call
        newSession.begin()
    }

    @objc func stop(_ call: CAPPluginCall) {
        if startCall != nil {
            call.reject("start() already in progress")
            return
        }
        if stopCall != nil {
            call.reject("stop() already in progress")
            return
        }
        guard let session = session, session.isActive else {
            self.session = nil
            isEnding = false
            call.resolve()
            return
        }

        stopCall = call
        // Already ending after an interruption: just wait for didEnd.
        guard !isEnding else { return }
        isEnding = true
        session.end()
    }

    @objc func isActive(_ call: CAPPluginCall) {
        call.resolve(["active": session?.isActive == true])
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
        isEnding = false
    }

    public func assessmentSessionDidEnd(_ session: AEAssessmentSession) {
        // Defensive: begin should have finished (or failed) before end, but never leave a hanging promise.
        startCall?.reject("Assessment session ended before start() completed")
        startCall = nil
        stopCall?.resolve()
        stopCall = nil
        self.session = nil
        isEnding = false
    }

    public func assessmentSession(_ session: AEAssessmentSession, wasInterruptedWithError error: Error) {
        notifyListeners("interrupted", data: ["message": error.localizedDescription])
        // Apple: hide sensitive UI, then end(). Interruption applies to an active session.
        guard !isEnding else { return }
        isEnding = true
        session.end()
    }
}
