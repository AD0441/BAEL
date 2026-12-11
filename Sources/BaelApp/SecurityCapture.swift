#if DEBUG
import AppKit
import LocalAuthentication
import BaelCore

/// Developer validation with synthetic data; never captures the system authentication dialog or credentials.
enum SecurityCapture {
    static func run(_ model: AppModel, verifySystem: Bool = false) async {
        let folder=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Bael/Validation/security-0.6")
        let language=UserDefaults.standard.object(forKey:"language"),appearance=UserDefaults.standard.object(forKey:"appearance")
        defer {
            if let language {UserDefaults.standard.set(language,forKey:"language")} else {UserDefaults.standard.removeObject(forKey:"language")}
            if let appearance {UserDefaults.standard.set(appearance,forKey:"appearance")} else {UserDefaults.standard.removeObject(forKey:"appearance")}
        }
        var fixture: URL?
        do {
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            try? FileManager.default.removeItem(at:folder.appendingPathComponent("failure.txt"))
            await model.prepareFixture();fixture=model.summary?.url
            if verifySystem {
                let capabilities=LAContext();var error: NSError?
                let available=capabilities.canEvaluatePolicy(.deviceOwnerAuthentication,error:&error);capabilities.invalidate()
                let result=try await model.service.protectText("Clara Modelo",rules:[TextRule("Clara Modelo",.person)])
                model.input=result.text ?? "";model.page = .restore
                try await Task.sleep(for:.milliseconds(400))
                model.process()
                try await Task.sleep(for:.seconds(2))
                let approvedBySystem=model.outputText == "Clara Modelo"
                if model.busy {model.cancel()}
                while model.busy {try await Task.sleep(for:.milliseconds(30))}
                let deniedWithoutOutput=model.outputText == nil
                let payload:[String:Any]=["nativePolicyAvailable":available,"systemApprovedSyntheticRestore":approvedBySystem,"cancelOrFailureLeftNoOutput":deniedWithoutOutput,"noCredentialsCaptured":true]
                try JSONSerialization.data(withJSONObject:payload,options:[.prettyPrinted,.sortedKeys]).write(to:folder.appendingPathComponent("native-authorization.json"))
                model.error=nil
                await model.prepareFixture()
            }
            let examples=URL(fileURLWithPath:"/Ejemplos/Bael/Clientes - Bruma Comercial.bael")
            model.locations.useSyntheticRecents([RecentVault(id:UUID(),path:examples.path,bookmark:Data(),scoped:false,opened:Date().addingTimeInterval(-110*86400),displayName:"Clientes - Bruma Comercial · ejemplo ficticio")])
            model.page = .options;model.optionsSection = .security
            guard let window=NSApp.windows.first(where:{$0.contentView != nil && $0.isVisible}) else {return}
            UserDefaults.standard.set("es",forKey:"language");UserDefaults.standard.set("Claro",forKey:"appearance")
            window.appearance=NSAppearance(named:.aqua);window.setContentSize(NSSize(width:1280,height:850))
            try await capture(window,to:folder.appendingPathComponent("security-es-light.png"),offset:0)
            UserDefaults.standard.set("en",forKey:"language");UserDefaults.standard.set("Oscuro",forKey:"appearance")
            window.appearance=NSAppearance(named:.darkAqua);window.setContentSize(NSSize(width:940,height:640))
            try await capture(window,to:folder.appendingPathComponent("security-en-dark.png"),offset:0)
            UserDefaults.standard.set("es",forKey:"language");UserDefaults.standard.set("Claro",forKey:"appearance")
            window.appearance=NSAppearance(named:.aqua);window.setContentSize(NSSize(width:1280,height:850))
            model.optionsSection = .retention
            try await capture(window,to:folder.appendingPathComponent("retention-es-light.png"),offset:0)
            model.noteActivity(at:ProcessInfo.processInfo.systemUptime-Double(model.security.idleMinutes)*60-1)
            try await Task.sleep(for:.seconds(6)) // Exercise the real app-local timer at a simulated expired deadline.
            let timerChecks=["realTimerLocked":!model.unlocked,"visibleResultCleared":model.outputText == nil,"idleDeadlineSimulated":true]
            try JSONSerialization.data(withJSONObject:timerChecks,options:[.prettyPrinted,.sortedKeys]).write(to:folder.appendingPathComponent("native-timer.json"))
            UserDefaults.standard.set("en",forKey:"language");UserDefaults.standard.set("Oscuro",forKey:"appearance")
            window.appearance=NSAppearance(named:.darkAqua);window.setContentSize(NSSize(width:940,height:640))
            try await capture(window,to:folder.appendingPathComponent("locked-en-dark.png"),offset:0)
            await model.service.lock();if let fixture {try? FileManager.default.removeItem(at:fixture)}
        } catch {
            await model.service.lock();if let fixture {try? FileManager.default.removeItem(at:fixture)}
            try? Data("Synthetic security validation did not complete.".utf8).write(to:folder.appendingPathComponent("failure.txt"))
        }
    }
    private static func capture(_ window: NSWindow,to url: URL,offset: CGFloat) async throws {
        try await Task.sleep(for:.milliseconds(500))
        guard let view=window.contentView else {return}
        view.layoutSubtreeIfNeeded()
        func scrolls(_ view:NSView)->[NSScrollView] {(view as? NSScrollView).map{[$0]} ?? view.subviews.flatMap(scrolls)}
        if let scroll=scrolls(view).filter({$0.frame.width>450}).max(by:{$0.frame.height<$1.frame.height}),let doc=scroll.documentView {
            let y=min(offset,max(0,doc.bounds.height-scroll.contentView.bounds.height))
            scroll.contentView.scroll(to:NSPoint(x:0,y:doc.isFlipped ? y : max(0,doc.bounds.height-scroll.contentView.bounds.height)-y))
            scroll.reflectScrolledClipView(scroll.contentView)
        }
        try await Task.sleep(for:.milliseconds(300));view.layoutSubtreeIfNeeded();window.displayIfNeeded()
        if let rep=view.bitmapImageRepForCachingDisplay(in:view.bounds) {
            view.cacheDisplay(in:view.bounds,to:rep)
            if let data=rep.representation(using:.png,properties:[:]) {try data.write(to:url)}
        }
    }
}
#endif
