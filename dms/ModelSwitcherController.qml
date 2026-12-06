import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Item {
    id: root

    property int pollInterval: 2
    property bool notificationsEnabled: true

    property string modelState: "loading"
    property bool ready: false
    property bool busy: false
    property string pendingAction: ""
    property string detail: "Reading model state…"
    property string message: ""

    readonly property bool ableToRun: !busy
    readonly property string visualState: busy ? "busy" : !ready && modelState !== "off" ? "loading" : modelState
    readonly property string compactLabel: {
        if (busy)
            return pendingAction === "off" ? "Stopping…" : "Starting…";
        switch (modelState) {
        case "qwen4": return ready ? "Qwen4" : "Qwen…";
        case "swift": return ready ? "Swift 1.5" : "Swift…";
        case "off": return "Models off";
        case "error": return "Model error";
        default: return "Loading…";
        }
    }
    readonly property string iconName: {
        if (busy)
            return "hourglass_top";
        if (modelState === "off")
            return "power_settings_new";
        if (modelState === "error")
            return "warning";
        return "memory";
    }

    signal notificationRequested(string title, string body, bool isError)

    function notify(title, body, isError) {
        if (notificationsEnabled)
            notificationRequested(title, body, !!isError);
    }

    function applyStatus(output) {
        try {
            const payload = JSON.parse(output);
            modelState = String(payload.state || "error");
            ready = payload.ready === true;
            detail = String(payload.detail || "Model state unavailable");
            return true;
        } catch (error) {
            modelState = "error";
            ready = false;
            detail = "Invalid model-switch status output";
            return false;
        }
    }

    function refresh() {
        if (busy || statusProcess.running)
            return;
        statusProcess.output = "";
        statusProcess.errorOutput = "";
        statusProcess.command = ["model-switch", "status"];
        statusProcess.running = true;
    }

    function selectModel(target) {
        if (busy || (target === modelState && ready))
            return;
        busy = true;
        pendingAction = target;
        message = "";
        actionTimeout.restart();
        actionProcess.output = "";
        actionProcess.errorOutput = "";
        actionProcess.command = ["model-switch", target];
        actionProcess.running = true;
    }

    Process {
        id: statusProcess
        property string output: ""
        property string errorOutput: ""
        running: false
        stdout: StdioCollector {
            onStreamFinished: statusProcess.output = text || "";
        }
        stderr: StdioCollector {
            onStreamFinished: statusProcess.errorOutput = text || "";
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.modelState = "error";
                root.ready = false;
                root.detail = errorOutput.trim() || "Could not read model state";
            } else {
                root.applyStatus(output);
            }
        }
    }

    function completeAction(exitCode) {
        if (actionProcess.completionEmitted)
            return;
        actionProcess.completionEmitted = true;

        const action = pendingAction;
        actionTimeout.stop();
        busy = false;
        pendingAction = "";
        if (exitCode !== 0) {
            modelState = "error";
            ready = false;
            detail = actionProcess.errorOutput.trim() || "Model action failed";
            message = detail;
            notify("Model switch failed", detail, true);
        } else {
            applyStatus(actionProcess.output);
            const label = action === "qwen4" ? "Qwen4" : action === "swift" ? "Swift 1.5" : "Models off";
            notify(label, action === "off" ? "Both model services stopped." : label + " is starting.", false);
        }
        refresh();
    }

    Process {
        id: actionProcess
        property string output: ""
        property string errorOutput: ""
        property bool completionEmitted: false
        property bool exitObserved: false
        running: false
        stdout: StdioCollector {
            onStreamFinished: actionProcess.output = text || "";
        }
        stderr: StdioCollector {
            onStreamFinished: actionProcess.errorOutput = text || "";
        }
        onExited: (exitCode, exitStatus) => {
            exitObserved = true;
            root.completeAction(exitCode);
        }
        onRunningChanged: {
            if (!running) {
                if (!exitObserved)
                    root.completeAction(127);
                exitObserved = false;
            } else {
                completionEmitted = false;
                exitObserved = false;
            }
        }
    }

    Timer {
        id: actionTimeout
        interval: 180000
        repeat: false
        onTriggered: {
            if (actionProcess.running)
                actionProcess.signal(15);
            root.busy = false;
            root.pendingAction = "";
            root.modelState = "error";
            root.ready = false;
            root.detail = "Model action timed out";
            root.notify("Model switch timed out", root.detail, true);
            root.refresh();
        }
    }

    Timer {
        interval: Math.max(1, root.pollInterval) * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
