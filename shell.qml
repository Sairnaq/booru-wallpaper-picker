import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
  id: root

  // Theme & Visual Styling (Noctalia Modern Dark Palette)
  readonly property color colorBg: "#161922"
  readonly property color colorCardBg: "#1c202c"
  readonly property color colorSelectedBg: "#282e3f"
  readonly property color colorText: "#c0caf5"
  readonly property color colorTextMuted: "#7982a9"
  readonly property color colorAccent: "#7aa2f7"
  readonly property color colorAccentGlow: "#3d59a1"
  readonly property color colorBorder: "#2f3549"
  readonly property color colorScrim: "#cc090b10"

  // State
  property bool opened: true
  property string screenResStr: "1920×1080"
  property string screenRatioLabel: "16:9"
  property bool autoFitEnabled: true

  property string currentProvider: "konachan"
  property string searchText: "landscape"
  property string activeColor: ""
  property int currentPage: 1
  property bool isSfw: true
  property int selectedIndex: 0
  property int columns: 4
  property string statusMessage: ""
  property bool isLoading: false

  // Preview Lightbox State
  property var previewItem: null
  property bool isPreviewOpen: false

  // Tag suggestions state
  property var suggestions: []
  property bool showSuggestions: false

  property string manager: Quickshell.env("HOME") + "/.local/share/booru-wallpaper-picker/booru-manager"

  readonly property var colorSwatches: [
    { "id": "", "name": "All", "hex": "#888888" },
    { "id": "green", "name": "Green", "hex": "#9ece6a" },
    { "id": "blue", "name": "Blue", "hex": "#7aa2f7" },
    { "id": "purple", "name": "Purple", "hex": "#bb9af7" },
    { "id": "red", "name": "Red", "hex": "#f7768e" },
    { "id": "gold", "name": "Yellow", "hex": "#e0af68" },
    { "id": "pink", "name": "Pink", "hex": "#ff9e3b" },
    { "id": "cyan", "name": "Cyan", "hex": "#7dcfff" },
    { "id": "orange", "name": "Orange", "hex": "#ff9e3b" },
    { "id": "dark", "name": "Monochrome", "hex": "#414868" },
    { "id": "white", "name": "White", "hex": "#c0caf5" }
  ]

  readonly property var quickTags: ["landscape", "scenic", "fantasy", "nature", "forest", "mountains", "castle", "cyberpunk", "dragon", "sky"]
  readonly property var providers: [
    { "id": "konachan", "name": "Konachan" },
    { "id": "yandere", "name": "yande.re" },
    { "id": "danbooru", "name": "Danbooru" },
    { "id": "gelbooru", "name": "Gelbooru" },
    { "id": "zerochan", "name": "Zerochan" }
  ]

  // LayerShell properties
  visible: root.opened
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  WlrLayershell.namespace: "noctalia-booru-picker"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  exclusionMode: ExclusionMode.Ignore

  function toggle() {
    root.opened = !root.opened
    if (root.opened) {
      screenProc.running = true
      if (booruModel.count === 0) {
        root.triggerSearch(root.searchText, 1)
      }
      Qt.callLater(function() { searchInput.forceActiveFocus() })
    }
  }

  function dismiss() {
    root.opened = false
    root.isPreviewOpen = false
    root.showSuggestions = false
  }

  function openPreview(item) {
    if (!item) return
    root.previewItem = item
    root.isPreviewOpen = true
  }

  function closePreview() {
    root.isPreviewOpen = false
    root.previewItem = null
  }

  function previewNext() {
    if (booruModel.count === 0) return
    root.selectedIndex = (root.selectedIndex + 1) % booruModel.count
    root.previewItem = booruModel.get(root.selectedIndex)
  }

  function previewPrev() {
    if (booruModel.count === 0) return
    root.selectedIndex = (root.selectedIndex - 1 + booruModel.count) % booruModel.count
    root.previewItem = booruModel.get(root.selectedIndex)
  }

  function setColorFilter(c) {
    root.activeColor = (root.activeColor === c) ? "" : c
    root.currentPage = 1
    root.selectedIndex = 0
    root.closePreview()
    root.triggerSearch(root.searchText, 1)
  }

  function setProvider(p) {
    root.currentProvider = p
    root.currentPage = 1
    root.selectedIndex = 0
    root.closePreview()
    root.triggerSearch(root.searchText, 1)
  }

  function toggleSfw() {
    root.isSfw = !root.isSfw
    root.currentPage = 1
    root.closePreview()
    root.triggerSearch(root.searchText, 1)
  }

  function toggleAutoFit() {
    root.autoFitEnabled = !root.autoFitEnabled
    root.currentPage = 1
    root.closePreview()
    root.triggerSearch(root.searchText, 1)
  }

  function triggerSearch(tags, page) {
    if (searchProc.running) searchProc.running = false
    root.isLoading = true
    root.showSuggestions = false
    root.closePreview()
    root.currentPage = page || 1
    var colorMsg = root.activeColor ? (" [" + root.activeColor.toUpperCase() + "]") : ""
    root.statusMessage = "Searching " + root.currentProvider + colorMsg + "... (Page " + root.currentPage + ")"
    searchProc.command = [
      "python3", root.manager, "search",
      "--provider", root.currentProvider,
      "--tags", tags,
      "--color", root.activeColor,
      "--page", String(root.currentPage),
      "--limit", "24",
      "--sfw", root.isSfw ? "1" : "0",
      "--auto-fit", root.autoFitEnabled ? "1" : "0"
    ]
    searchProc.running = true
  }

  function loadNextPage() {
    root.triggerSearch(root.searchText, root.currentPage + 1)
  }

  function loadPrevPage() {
    if (root.currentPage > 1) {
      root.triggerSearch(root.searchText, root.currentPage - 1)
    }
  }

  function addQuickTag(tag) {
    var cur = searchInput.text.trim()
    if (!cur || cur === "landscape") {
      searchInput.text = tag
    } else {
      var parts = cur.split(",").map(function(s) { return s.trim() })
      if (parts.indexOf(tag) === -1) {
        searchInput.text = cur + ", " + tag
      }
    }
    root.searchText = searchInput.text
    root.triggerSearch(root.searchText, 1)
  }

  function selectSuggestion(sugTag) {
    var cur = searchInput.text
    var parts = cur.split(",")
    parts[parts.length - 1] = " " + sugTag
    searchInput.text = parts.join(",").trim() + ", "
    root.showSuggestions = false
    searchInput.forceActiveFocus()
  }

  function applyWallpaper(item) {
    if (!item) return
    root.statusMessage = "Applying wallpaper (" + item.id + ")..."
    downloadProc.command = [
      "python3", root.manager, "download",
      "--url", item.file_url || item.sample_url,
      "--id", String(item.id),
      "--provider", item.provider || root.currentProvider,
      "--set-wallpaper"
    ]
    downloadProc.running = true
  }

  function downloadOnly(item) {
    if (!item) return
    root.statusMessage = "Downloading image (" + item.id + ") to ~/Pictures/Wallpapers/Booru..."
    downloadProc.command = [
      "python3", root.manager, "download",
      "--url", item.file_url || item.sample_url,
      "--id", String(item.id),
      "--provider", item.provider || root.currentProvider
    ]
    downloadProc.running = true
  }

  function openSourceLink(url) {
    if (!url) return
    Quickshell.execDetached(["xdg-open", url])
  }

  ListModel { id: booruModel }

  Process {
    id: screenProc
    command: ["python3", root.manager, "screen-info"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          var info = JSON.parse(text || "{}")
          if (info.resolution_str) {
            root.screenResStr = info.resolution_str
            root.screenRatioLabel = info.ratio_label
          }
        } catch (e) {}
      }
    }
  }

  Process {
    id: searchProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.isLoading = false
        try {
          var items = JSON.parse(text || "[]")
          booruModel.clear()
          for (var i = 0; i < items.length; i++) {
            booruModel.append(items[i])
          }
          root.selectedIndex = 0
          var colDesc = root.activeColor ? (" (" + root.activeColor + ")") : ""
          if (items.length === 0) {
            root.statusMessage = "No results found for '" + root.searchText + "'" + colDesc + "."
          } else {
            root.statusMessage = "Found " + items.length + " wallpapers tailored for " + root.screenResStr + colDesc + " (Page " + root.currentPage + ")."
          }
        } catch (e) {
          root.statusMessage = "Error parsing results: " + e
        }
      }
    }
  }

  Process {
    id: suggestProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          root.suggestions = JSON.parse(text || "[]")
          root.showSuggestions = root.suggestions.length > 0
        } catch (e) {
          root.suggestions = []
          root.showSuggestions = false
        }
      }
    }
  }

  Process {
    id: downloadProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          var res = JSON.parse(text || "{}")
          if (res.status === "success") {
            if (res.wallpaper_set) {
              root.statusMessage = "✨ Wallpaper set successfully: " + res.filename
            } else {
              root.statusMessage = "💾 Saved to " + res.path
            }
          } else {
            root.statusMessage = "Failed: " + (res.message || "Unknown error")
          }
        } catch (e) {
          root.statusMessage = "Action complete."
        }
      }
    }
  }

  Component.onCompleted: {
    screenProc.running = true
    root.triggerSearch(root.searchText, 1)
  }

  // Dark Dimmed Scrim Background
  Rectangle {
    anchors.fill: parent
    color: root.colorScrim
    MouseArea { anchors.fill: parent; onClicked: root.dismiss() }
  }

  // Centered Noctalia Frosted Glass Main Window
  Rectangle {
    id: mainCard
    width: Math.min(1280, root.width - 64)
    height: Math.min(880, root.height - 64)
    anchors.centerIn: parent
    color: root.colorBg
    radius: 16
    border.color: root.colorBorder
    border.width: 1

    MouseArea { anchors.fill: parent; onClicked: { root.showSuggestions = false } }

    Item {
      id: keyScope
      anchors.fill: parent
      anchors.margins: 16
      focus: true

      Keys.priority: Keys.BeforeItem
      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
          if (root.isPreviewOpen) {
            root.closePreview()
            event.accepted = true
          } else if (root.showSuggestions) {
            root.showSuggestions = false
            event.accepted = true
          } else {
            root.dismiss()
            event.accepted = true
          }
        } else if (root.isPreviewOpen) {
          if (event.key === Qt.Key_Left) {
            root.previewPrev()
            event.accepted = true
          } else if (event.key === Qt.Key_Right) {
            root.previewNext()
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.applyWallpaper(root.previewItem)
            event.accepted = true
          }
        } else if (event.key === Qt.Key_PageDown) {
          root.loadNextPage()
          event.accepted = true
        } else if (event.key === Qt.Key_PageUp) {
          root.loadPrevPage()
          event.accepted = true
        }
      }

      // ================= GRID VIEW =================
      Column {
        anchors.fill: parent
        spacing: 12
        visible: !root.isPreviewOpen

        // Top Header
        Row {
          width: parent.width
          height: 36
          spacing: 10

          Text {
            text: "🌌 Booru Wallpaper Picker"
            color: root.colorText
            font.pixelSize: 18
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
          }

          Rectangle {
            height: 20
            width: 1
            color: root.colorBorder
            anchors.verticalCenter: parent.verticalCenter
          }

          // Provider selector pills
          Row {
            spacing: 6
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
              model: root.providers
              delegate: Rectangle {
                width: provText.implicitWidth + 16
                height: 26
                radius: 13
                color: root.currentProvider === modelData.id ? root.colorSelectedBg : "transparent"
                border.color: root.currentProvider === modelData.id ? root.colorAccent : root.colorBorder
                border.width: 1

                Text {
                  id: provText
                  anchors.centerIn: parent
                  text: modelData.name
                  color: root.currentProvider === modelData.id ? "#ffffff" : root.colorTextMuted
                  font.pixelSize: 11
                  font.bold: root.currentProvider === modelData.id
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.setProvider(modelData.id)
                }
              }
            }
          }

          Item { width: 4; height: 1 }

          // Auto-Fit Display Indicator
          Rectangle {
            width: fitText.implicitWidth + 16
            height: 26
            radius: 13
            color: root.autoFitEnabled ? root.colorSelectedBg : "transparent"
            border.color: root.autoFitEnabled ? root.colorAccent : root.colorBorder
            border.width: 1
            anchors.verticalCenter: parent.verticalCenter

            Text {
              id: fitText
              anchors.centerIn: parent
              text: "🖥️ " + (root.autoFitEnabled ? ("Fit: " + root.screenResStr + " (" + root.screenRatioLabel + ")") : "Fit: Off")
              color: root.autoFitEnabled ? root.colorAccent : root.colorTextMuted
              font.pixelSize: 10
              font.bold: true
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: root.toggleAutoFit()
            }
          }

          // SFW Toggle
          Rectangle {
            width: sfwText.implicitWidth + 16
            height: 26
            radius: 13
            color: root.isSfw ? "#1c3826" : "#4a1e28"
            border.color: root.isSfw ? "#9ece6a" : "#f7768e"
            border.width: 1
            anchors.verticalCenter: parent.verticalCenter

            Text {
              id: sfwText
              anchors.centerIn: parent
              text: root.isSfw ? "🛡️ SFW" : "🔥 NSFW"
              color: "#ffffff"
              font.pixelSize: 10
              font.bold: true
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: root.toggleSfw()
            }
          }
        }

        // Search Bar & Filters
        Column {
          width: parent.width
          spacing: 8
          z: 10

          Item {
            width: parent.width
            height: 42
            z: 10

            Rectangle {
              anchors.fill: parent
              radius: 10
              color: root.colorCardBg
              border.color: searchInput.activeFocus ? root.colorAccent : root.colorBorder
              border.width: 1

              Row {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                  text: "🔍"
                  anchors.verticalCenter: parent.verticalCenter
                  font.pixelSize: 14
                }

                TextInput {
                  id: searchInput
                  width: parent.width - 160
                  height: parent.height
                  verticalAlignment: TextInput.AlignVCenter
                  color: root.colorText
                  font.pixelSize: 14
                  text: root.searchText
                  selectByMouse: true

                  onTextChanged: {
                    if (text.length >= 2) {
                      var activeChunk = text.split(",").pop().trim()
                      if (activeChunk.length >= 2) {
                        suggestProc.command = ["python3", root.manager, "suggest", "--provider", root.currentProvider, "--query", activeChunk]
                        suggestProc.running = true
                      } else {
                        root.showSuggestions = false
                      }
                    } else {
                      root.showSuggestions = false
                    }
                  }

                  onAccepted: {
                    root.showSuggestions = false
                    root.searchText = text.trim() || "landscape"
                    root.triggerSearch(root.searchText, 1)
                  }
                }

                Text {
                  text: "Separate tags with commas"
                  color: root.colorTextMuted
                  font.pixelSize: 10
                  anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                  text: root.isLoading ? "⏳" : "↵ Enter"
                  color: root.colorAccent
                  font.bold: true
                  font.pixelSize: 11
                  anchors.verticalCenter: parent.verticalCenter
                }
              }
            }

            // Suggestions Dropdown
            Rectangle {
              id: suggestPopup
              visible: root.showSuggestions && root.suggestions.length > 0
              anchors.top: parent.bottom
              anchors.topMargin: 4
              anchors.left: parent.left
              anchors.leftMargin: 32
              width: 320
              height: Math.min(220, suggestCol.implicitHeight + 12)
              radius: 8
              color: root.colorCardBg
              border.color: root.colorAccent
              border.width: 1
              clip: true
              z: 100

              Column {
                id: suggestCol
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4

                Repeater {
                  model: root.suggestions
                  delegate: Rectangle {
                    width: parent.width
                    height: 24
                    radius: 4
                    color: sugMouse.containsMouse ? root.colorSelectedBg : "transparent"

                    Row {
                      anchors.fill: parent
                      anchors.leftMargin: 8
                      anchors.rightMargin: 8
                      spacing: 8

                      Text {
                        width: parent.width - 60
                        text: (modelData.name || "").replace(/_/g, " ")
                        color: sugMouse.containsMouse ? root.colorAccent : root.colorText
                        font.pixelSize: 11
                        font.bold: sugMouse.containsMouse
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                      }

                      Text {
                        text: modelData.count ? ("(" + modelData.count + ")") : ""
                        color: root.colorTextMuted
                        font.pixelSize: 9
                        anchors.verticalCenter: parent.verticalCenter
                      }
                    }

                    MouseArea {
                      id: sugMouse
                      anchors.fill: parent
                      hoverEnabled: true
                      cursorShape: Qt.PointingHandCursor
                      onClicked: root.selectSuggestion(modelData.name)
                    }
                  }
                }
              }
            }
          }

          // Color Palette Swatches
          Row {
            width: parent.width
            spacing: 6

            Text {
              text: "🎨 Color:"
              color: root.colorTextMuted
              font.pixelSize: 11
              font.bold: true
              anchors.verticalCenter: parent.verticalCenter
            }

            Repeater {
              model: root.colorSwatches
              delegate: Rectangle {
                width: colPillText.implicitWidth + 24
                height: 24
                radius: 12
                color: root.activeColor === modelData.id ? root.colorSelectedBg : "transparent"
                border.color: root.activeColor === modelData.id ? modelData.hex : (swatchMouse.containsMouse ? modelData.hex : root.colorBorder)
                border.width: root.activeColor === modelData.id ? 2 : 1

                Row {
                  anchors.centerIn: parent
                  spacing: 5

                  Rectangle {
                    width: 10
                    height: 10
                    radius: 5
                    color: modelData.hex
                    visible: modelData.id !== ""
                    anchors.verticalCenter: parent.verticalCenter
                  }

                  Text {
                    id: colPillText
                    text: modelData.name
                    color: root.activeColor === modelData.id ? "#ffffff" : root.colorTextMuted
                    font.pixelSize: 10
                    font.bold: root.activeColor === modelData.id
                    anchors.verticalCenter: parent.verticalCenter
                  }
                }

                MouseArea {
                  id: swatchMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.setColorFilter(modelData.id)
                }
              }
            }
          }

          // Quick Tag Chips
          Row {
            width: parent.width
            spacing: 6
            Text {
              text: "Tags:"
              color: root.colorTextMuted
              font.pixelSize: 10
              anchors.verticalCenter: parent.verticalCenter
            }
            Repeater {
              model: root.quickTags
              delegate: Rectangle {
                width: chipText.implicitWidth + 12
                height: 20
                radius: 10
                color: "transparent"
                border.color: root.colorBorder
                border.width: 1

                Text {
                  id: chipText
                  anchors.centerIn: parent
                  text: "+" + modelData
                  color: root.colorTextMuted
                  font.pixelSize: 9
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.addQuickTag(modelData)
                }
              }
            }
          }
        }

        // Image Gallery Grid
        Rectangle {
          width: parent.width
          height: parent.height - 200
          color: "transparent"
          z: 1

          GridView {
            id: grid
            anchors.fill: parent
            clip: true
            cellWidth: width / root.columns
            cellHeight: 180
            model: booruModel

            delegate: Item {
              width: grid.cellWidth
              height: grid.cellHeight

              Rectangle {
                id: itemCard
                anchors.fill: parent
                anchors.margins: 6
                radius: 10
                color: root.selectedIndex === index ? root.colorSelectedBg : root.colorCardBg
                border.color: root.selectedIndex === index ? root.colorAccent : root.colorBorder
                border.width: root.selectedIndex === index ? 2 : 1

                Image {
                  id: previewImg
                  anchors.fill: parent
                  anchors.margins: 3
                  source: model.preview_url || model.sample_url || ""
                  fillMode: Image.PreserveAspectCrop
                  asynchronous: true
                  mipmap: true

                  Rectangle {
                    anchors.fill: parent
                    color: "#111"
                    visible: previewImg.status !== Image.Ready
                    Text {
                      anchors.centerIn: parent
                      text: previewImg.status === Image.Loading ? "⏳ Loading..." : "📷 No Preview"
                      color: root.colorTextMuted
                      font.pixelSize: 10
                    }
                  }
                }

                // Fit Badge (Top Right)
                Rectangle {
                  anchors.top: parent.top
                  anchors.right: parent.right
                  anchors.margins: 6
                  height: 18
                  width: badgeText.implicitWidth + 8
                  radius: 9
                  color: "#e6000000"
                  visible: !!model.fit_badge

                  Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: model.fit_badge || ""
                    color: "#9ece6a"
                    font.pixelSize: 8
                    font.bold: true
                  }
                }

                // Resolution & Tags overlay (Bottom)
                Rectangle {
                  anchors.bottom: parent.bottom
                  anchors.left: parent.left
                  anchors.right: parent.right
                  height: 26
                  color: "#e610131a"

                  Row {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 6

                    Text {
                      text: (model.width || "?") + "×" + (model.height || "?")
                      color: root.colorAccent
                      font.pixelSize: 9
                      font.bold: true
                    }

                    Text {
                      width: parent.width - 70
                      text: (model.tags || "").replace(/_/g, " ")
                      color: "#c0caf5"
                      font.pixelSize: 9
                      elide: Text.ElideRight
                    }
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onEntered: root.selectedIndex = index
                  onClicked: {
                    root.selectedIndex = index
                    root.openPreview(model)
                  }
                }
              }
            }
          }
        }

        // Footer Navigation
        Row {
          width: parent.width
          height: 32
          spacing: 12
          z: 1

          Text {
            width: parent.width - 280
            text: root.statusMessage || ("Click wallpaper to preview • Tailored for " + root.screenResStr)
            color: root.colorAccent
            font.pixelSize: 12
            font.bold: true
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
          }

          Row {
            spacing: 8
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
              width: 90
              height: 28
              radius: 6
              color: root.currentPage > 1 ? root.colorSelectedBg : "#1a1d26"
              border.color: root.currentPage > 1 ? root.colorAccent : root.colorBorder
              border.width: 1
              opacity: root.currentPage > 1 ? 1.0 : 0.4

              Text {
                anchors.centerIn: parent
                text: "← Prev Page"
                color: root.colorText
                font.pixelSize: 11
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: root.currentPage > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: if (root.currentPage > 1) root.loadPrevPage()
              }
            }

            Text {
              text: "Page " + root.currentPage
              color: root.colorText
              font.bold: true
              anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
              width: 90
              height: 28
              radius: 6
              color: root.colorSelectedBg
              border.color: root.colorAccent
              border.width: 1

              Text {
                anchors.centerIn: parent
                text: "Next Page →"
                color: root.colorText
                font.pixelSize: 11
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.loadNextPage()
              }
            }
          }
        }
      }

      // ================= FULLSCREEN INSPECTION LIGHTBOX =================
      Item {
        id: previewLightbox
        anchors.fill: parent
        visible: root.isPreviewOpen && !!root.previewItem

        Column {
          anchors.fill: parent
          spacing: 10

          // Top Header in Lightbox
          Row {
            width: parent.width
            height: 36
            spacing: 12

            Rectangle {
              width: 80
              height: 30
              radius: 6
              color: root.colorSelectedBg
              border.color: root.colorAccent
              border.width: 1
              anchors.verticalCenter: parent.verticalCenter

              Text {
                anchors.centerIn: parent
                text: "← Back"
                color: "#ffffff"
                font.bold: true
                font.pixelSize: 12
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.closePreview()
              }
            }

            Text {
              text: "Wallpaper Inspection & Details"
              color: root.colorText
              font.pixelSize: 16
              font.bold: true
              anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
              height: 20
              width: 1
              color: root.colorBorder
              anchors.verticalCenter: parent.verticalCenter
            }

            // Resolution Badge
            Rectangle {
              height: 24
              width: resDetailText.implicitWidth + 14
              radius: 12
              color: "#1c2b3e"
              border.color: root.colorAccent
              border.width: 1
              anchors.verticalCenter: parent.verticalCenter

              Text {
                id: resDetailText
                anchors.centerIn: parent
                text: (root.previewItem ? ((root.previewItem.width || "?") + "×" + (root.previewItem.height || "?") + " • " + (root.previewItem.fit_badge || "")) : "")
                color: "#7aa2f7"
                font.pixelSize: 11
                font.bold: true
              }
            }

            Item { width: 10; height: 1 }

            // Navigation Arrows
            Row {
              spacing: 6
              anchors.verticalCenter: parent.verticalCenter

              Rectangle {
                width: 32
                height: 28
                radius: 6
                color: root.colorSelectedBg
                border.color: root.colorBorder
                border.width: 1

                Text {
                  anchors.centerIn: parent
                  text: "◀"
                  color: root.colorText
                  font.pixelSize: 11
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.previewPrev()
                }
              }

              Text {
                text: (root.selectedIndex + 1) + " / " + booruModel.count
                color: root.colorTextMuted
                font.pixelSize: 11
                anchors.verticalCenter: parent.verticalCenter
              }

              Rectangle {
                width: 32
                height: 28
                radius: 6
                color: root.colorSelectedBg
                border.color: root.colorBorder
                border.width: 1

                Text {
                  anchors.centerIn: parent
                  text: "▶"
                  color: root.colorText
                  font.pixelSize: 11
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.previewNext()
                }
              }
            }
          }

          // High-Res Image Viewport
          Rectangle {
            width: parent.width
            height: parent.height - 110
            radius: 12
            color: "#10131a"
            border.color: root.colorBorder
            border.width: 1
            clip: true

            Image {
              id: fullImage
              anchors.fill: parent
              anchors.margins: 4
              source: root.previewItem ? (root.previewItem.sample_url || root.previewItem.file_url || root.previewItem.preview_url || "") : ""
              fillMode: Image.PreserveAspectFit
              asynchronous: true
              mipmap: true

              Rectangle {
                anchors.fill: parent
                color: "#10131a"
                visible: fullImage.status !== Image.Ready
                Text {
                  anchors.centerIn: parent
                  text: fullImage.status === Image.Loading ? "⏳ Loading High-Resolution Artwork..." : "📷 Unable to load preview"
                  color: root.colorTextMuted
                  font.pixelSize: 14
                }
              }
            }
          }

          // Bottom Action Control Bar
          Row {
            width: parent.width
            height: 48
            spacing: 12

            // Left: Artist & Tag metadata
            Column {
              width: parent.width - 430
              anchors.verticalCenter: parent.verticalCenter
              spacing: 2

              Text {
                text: "Artist: " + (root.previewItem ? (root.previewItem.author || "Unknown") : "") + " • Engine: " + (root.previewItem ? (root.previewItem.provider || root.currentProvider) : "")
                color: root.colorAccent
                font.pixelSize: 12
                font.bold: true
              }

              Text {
                width: parent.width
                text: "Tags: " + (root.previewItem ? (root.previewItem.tags || "").replace(/_/g, " ") : "")
                color: root.colorTextMuted
                font.pixelSize: 10
                elide: Text.ElideRight
              }
            }

            // Action Buttons
            Row {
              spacing: 10
              anchors.verticalCenter: parent.verticalCenter

              // Set Active Wallpaper
              Rectangle {
                width: 170
                height: 38
                radius: 8
                color: "#284478"
                border.color: "#7aa2f7"
                border.width: 2

                Row {
                  anchors.centerIn: parent
                  spacing: 6
                  Text { text: "✨"; font.pixelSize: 13 }
                  Text {
                    text: "Set as Wallpaper"
                    color: "#ffffff"
                    font.bold: true
                    font.pixelSize: 12
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.applyWallpaper(root.previewItem)
                }
              }

              // Download Image Only
              Rectangle {
                width: 120
                height: 38
                radius: 8
                color: root.colorSelectedBg
                border.color: root.colorBorder
                border.width: 1

                Row {
                  anchors.centerIn: parent
                  spacing: 6
                  Text { text: "💾"; font.pixelSize: 12 }
                  Text {
                    text: "Save Image"
                    color: root.colorText
                    font.pixelSize: 11
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.downloadOnly(root.previewItem)
                }
              }

              // Source Link
              Rectangle {
                width: 100
                height: 38
                radius: 8
                color: "transparent"
                border.color: root.colorBorder
                border.width: 1

                Row {
                  anchors.centerIn: parent
                  spacing: 6
                  Text { text: "🔗"; font.pixelSize: 12 }
                  Text {
                    text: "Source"
                    color: root.colorText
                    font.pixelSize: 11
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.openSourceLink(root.previewItem ? root.previewItem.source : "")
                }
              }
            }
          }
        }
      }
    }
  }
}
