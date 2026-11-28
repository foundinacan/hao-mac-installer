import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow!
    private var statusField: NSTextField!
    private var startButton: NSButton!
    private let releasesURL = URL(string: "https://api.github.com/repos/lythka/hao-assets/releases?per_page=20")!

    func applicationDidFinishLaunching(_ notification: Notification) {
        let size = NSSize(width: 580, height: 470)
        window = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                          styleMask: [.titled, .closable, .miniaturizable],
                          backing: .buffered, defer: false)
        window.title = "HAO USB Installer"
        window.center()
        window.isReleasedWhenClosed = false

        let root = NSView(frame: NSRect(origin: .zero, size: size))
        window.contentView = root

        let heading = label("HAO USB Installer", size: 28, weight: .bold)
        heading.frame = NSRect(x: 34, y: 405, width: 510, height: 38)
        root.addSubview(heading)

        let subtitle = label("Prepare the official HAO bootable USB", size: 15, weight: .regular)
        subtitle.textColor = .secondaryLabelColor
        subtitle.frame = NSRect(x: 36, y: 377, width: 510, height: 22)
        root.addSubview(subtitle)

        let intro = label("This app checks the HAO project's published releases before downloading anything. It uses the official installer supplied by the HAO developers; it does not create or modify the macOS system image itself.", size: 14, weight: .regular)
        intro.frame = NSRect(x: 36, y: 290, width: 510, height: 76)
        intro.maximumNumberOfLines = 4
        root.addSubview(intro)

        let requirements = label("BEFORE YOU START\n• Mac running macOS 13 or newer\n• USB drive of at least 64 GB (it will be erased)\n• About 26 GB free space and a reliable internet connection\n• Allow 30–60 minutes for USB preparation", size: 13, weight: .regular)
        requirements.frame = NSRect(x: 36, y: 175, width: 510, height: 100)
        root.addSubview(requirements)

        let warning = label("IMPORTANT: Installing HAO later erases the target Mac's internal disk and uses reduced security settings. This is experimental software. Use a dedicated test Mac and keep a backup.", size: 13, weight: .semibold)
        warning.textColor = .systemRed
        warning.frame = NSRect(x: 36, y: 92, width: 510, height: 68)
        warning.maximumNumberOfLines = 4
        root.addSubview(warning)

        statusField = label("Ready. Click the button to check for an official release.", size: 12, weight: .regular)
        statusField.textColor = .secondaryLabelColor
        statusField.frame = NSRect(x: 36, y: 60, width: 510, height: 22)
        root.addSubview(statusField)

        startButton = NSButton(title: "Check for Official Installer", target: self, action: #selector(checkForRelease))
        startButton.bezelStyle = .rounded
        startButton.controlSize = .large
        startButton.keyEquivalent = "\r"
        startButton.frame = NSRect(x: 36, y: 20, width: 270, height: 32)
        root.addSubview(startButton)

        let cancel = NSButton(title: "Quit", target: self, action: #selector(quit))
        cancel.bezelStyle = .rounded
        cancel.frame = NSRect(x: 440, y: 20, width: 106, height: 32)
        root.addSubview(cancel)

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func label(_ text: String, size: CGFloat, weight: NSFont.Weight) -> NSTextField {
        let field = NSTextField(wrappingLabelWithString: text)
        field.font = .systemFont(ofSize: size, weight: weight)
        field.isEditable = false
        field.isSelectable = true
        field.isBordered = false
        field.drawsBackground = false
        return field
    }

    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func checkForRelease() {
        startButton.isEnabled = false
        statusField.stringValue = "Checking the official HAO release list…"

        var request = URLRequest(url: releasesURL)
        request.setValue("HAO-Mac-Installer/1.1.1", forHTTPHeaderField: "User-Agent")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                guard let self else { return }
                self.startButton.isEnabled = true

                if let error {
                    self.showProblem("Could not check HAO releases. Check your internet connection and try again.\n\n\(error.localizedDescription)")
                    return
                }
                guard let http = response as? HTTPURLResponse, http.statusCode == 200, let data else {
                    self.showProblem("GitHub did not return a valid release list. No installer was downloaded. You can check the official releases page.")
                    return
                }

                do {
                    guard let releases = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
                        throw NSError(domain: "HAORelease", code: 1)
                    }
                    let usableRelease = releases.first { release in
                        guard (release["draft"] as? Bool) == false,
                              let assets = release["assets"] as? [[String: Any]] else { return false }
                        let names = Set(assets.compactMap { $0["name"] as? String })
                        return names.contains("hao") && names.contains("release.json") && names.contains("SHA256SUMS")
                    }
                    let assets = usableRelease?["assets"] as? [[String: Any]] ?? []
                    let assetURL = assets.first { ($0["name"] as? String) == "hao" }
                        .flatMap { $0["browser_download_url"] as? String }
                    guard let rawURL = assetURL, let url = URL(string: rawURL),
                          url.scheme == "https",
                          url.host == "github.com",
                          url.path.hasPrefix("/lythka/hao-assets/releases/download/") else {
                        self.showProblem("There is no complete official HAO release available yet. A usable release must publish the hao launcher, release.json, and SHA256SUMS together. The official assets repository currently has no usable release, so the old download URL returns 404. I will not substitute an unverified file.\n\nCheck the developer's release page and try again after the complete release kit is published.")
                        return
                    }
                    self.statusField.stringValue = "Official release kit found. Opening Terminal…"
                    self.launchOfficialInstaller(url: url)
                } catch {
                    self.showProblem("The official release list could not be read. No installer was downloaded.")
                }
            }
        }.resume()
    }

    private func showProblem(_ message: String) {
        statusField.stringValue = "No installer was downloaded."
        let alert = NSAlert()
        alert.messageText = "Official HAO installer unavailable"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open HAO Releases")
        alert.addButton(withTitle: "Close")
        if alert.runModal() == .alertFirstButtonReturn,
           let url = URL(string: "https://github.com/lythka/hao-assets/releases") {
            NSWorkspace.shared.open(url)
        }
    }

    private func launchOfficialInstaller(url: URL) {
        let shellURL = "'" + url.absoluteString.replacingOccurrences(of: "'", with: "'\\''") + "'"
        let command = "mkdir -p \"$HOME/Library/Application Support/HAO Installer\" && cd \"$HOME/Library/Application Support/HAO Installer\" && curl -fL --retry 3 \(shellURL) -o hao && sh ./hao"
        let escaped = command.replacingOccurrences(of: "\\", with: "\\\\")
                              .replacingOccurrences(of: "\"", with: "\\\"")
        let script = "tell application \"Terminal\"\n activate\n do script \"\(escaped)\"\nend tell"
        var error: NSDictionary?
        if let appleScript = NSAppleScript(source: script) {
            appleScript.executeAndReturnError(&error)
        }
        if let error {
            let alert = NSAlert()
            alert.messageText = "Could not open Terminal"
            alert.informativeText = error.description
            alert.alertStyle = .critical
            alert.runModal()
            statusField.stringValue = "Could not open Terminal."
        } else {
            NSApp.hide(nil)
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
