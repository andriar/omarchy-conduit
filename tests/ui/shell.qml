// Loads one Conduit panel under a minimal bar. @PLUGIN@ is replaced by run.sh.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

ShellRoot {
  id: root
  property var widget: null

  QtObject {
    id: fakeBar
    property string position: "top"
    property bool vertical: false
    property int barSize: 28
    property color foreground: Commons.Color.foreground
    property color barForeground: Commons.Color.foreground
    property color urgent: Commons.Color.urgent
    property string fontFamily: Style.font.family
    property bool foregroundAnimationEnabled: false
    property var activePopout: null
    property var clickTargets: []
    function barSizeFor(n) { return 28 }
    function requestPopout(k) { activePopout = k }
    function releasePopout(k) { activePopout = null }
    function popoutCardFor(k) { return null }
    function notePopoutCard(a, b) {}
    function targetBelongsToWindow(a, b) { return true }
    function registerClickTarget(t) {}
    function unregisterClickTarget(t) {}
    function showTooltip(a, b) {}
    function hideTooltip(a) {}
    function switchPanelFrom(a, b) { return false }
    function moduleWidgets(n) { return [root.widget] }
    function run(c) {}
  }

  PanelWindow {
    anchors { top: true; left: true; right: true }
    implicitHeight: 28
    color: Commons.Color.background
    Item { id: host; anchors.right: parent.right; anchors.rightMargin: 200; width: 120; height: 28 }
  }

  Component.onCompleted: {
    var c = Qt.createComponent("file://@PLUGIN@/Panel.qml")
    if (c.status !== Component.Ready) { console.log("HARNESS_ERROR " + c.errorString()); return }
    root.widget = c.createObject(host, { bar: fakeBar, height: 28 })
    root.widget.anchors.right = host.right
  }

  IpcHandler {
    target: "harness"
    function ping(): void { if (!root.widget) throw new Error("not loaded") }
    function open(): void { root.widget.open() }
  }
}
