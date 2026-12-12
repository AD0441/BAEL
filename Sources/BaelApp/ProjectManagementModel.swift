import SwiftUI
import AppKit
import UniformTypeIdentifiers
import BaelCore
import BaelFormats

extension AppModel {
    func refreshManagement(resetDraft: Bool = false) async throws {
        let expected=revision
        let snapshot=try await service.management()
        let states=await service.artifactStates()
        try Task.checkCancellation()
        guard revision == expected, unlocked else {throw CancellationError()}
        if projectManagement == nil || resetDraft {treatmentDraft=snapshot.treatment}
        projectManagement=snapshot
        summary?.reviewDue=snapshot.treatment.needsReview()
        artifactStates=states
    }
    func loadManagement() {
        guard unlocked else {return}
        run {try await self.refreshManagement();self.status="Gestión local del proyecto. Las decisiones corresponden a su responsable."}
    }
    func saveTreatment() {
        let draft=treatmentDraft
        run {
            let summary=try await self.service.updateTreatment(draft)
            try Task.checkCancellation();guard self.unlocked else {throw CancellationError()}
            self.summary=summary
            try await self.refreshManagement(resetDraft:true)
            self.status="Ficha cifrada guardada. No constituye una aprobación jurídica."
        }
    }
    func findData() {
        let query=dataQuery, expected=revision
        dataMatches=[];selectedMatch=nil;sharedUsesConfirmed=false
        run {
            try await self.authorizeSensitiveAction("Consultar los datos originales de este proyecto.",revision:expected)
            let matches=try await self.service.findData(query)
            try Task.checkCancellation();guard self.revision == expected, self.unlocked else {throw CancellationError()}
            self.dataMatches=matches
            self.status="Búsqueda exacta completada dentro de la bóveda abierta."
        }
    }
    func chooseMatch(_ match: DataMatch) {
        selectedMatch=match;correctedValue=match.value.display;sharedUsesConfirmed=false
    }
    func decideData(_ decision: DataDecision) {
        guard let match=selectedMatch else {return}
        let alert=NSAlert();alert.messageText=L10n.text("Aplicar decisión sobre los datos")
        alert.informativeText=L10n.text("Comprueba la selección y los registros afectados. Los archivos ya compartidos y los respaldos anteriores no se modifican. La supresión no se puede deshacer desde esta bóveda.")
        alert.alertStyle = .warning;alert.addButton(withTitle:L10n.text("Continuar"));alert.addButton(withTitle:L10n.text("Cancelar"))
        guard alert.runModal() == .alertFirstButtonReturn else {return}
        let expected=revision, confirmed=sharedUsesConfirmed
        run {
            self.summary=try await self.applyConfirmedDecision(decision,to:match,confirmingSharedUses:confirmed,expectedRevision:expected)
            self.invalidate();self.reportPlan=nil;self.reportResult=nil
            self.dataMatches=try await self.service.findData(self.dataQuery);self.selectedMatch=nil
            try await self.refreshManagement()
            self.status="Decisión guardada. Revisa también las copias y los informes externos."
        }
    }
    func exportDataMatch() {
        guard let match=selectedMatch else {return}
        let panel=NSSavePanel();panel.nameFieldStringValue="Bael-extracto.json";panel.allowedContentTypes=[.json]
        guard panel.runModal() == .OK, let url=panel.url else {return}
        let expected=revision
        run {
            try await self.authorizeSensitiveAction("Exportar un extracto de los datos originales seleccionados.",revision:expected)
            let access=ScopedFileAccess(url);defer {withExtendedLifetime(access) {}}
            try await self.service.exportMatch(match,to:url)
            try await self.refreshManagement()
            self.status="Extracto sensible guardado. Revisa su contenido antes de entregarlo."
        }
    }
    func exportProjectHistory() {
        let panel=NSSavePanel();panel.nameFieldStringValue="Bael-historial.json";panel.allowedContentTypes=[.json]
        guard panel.runModal() == .OK, let url=panel.url else {return}
        let expected=revision
        run {
            try await self.authorizeSensitiveAction("Exportar el historial técnico de este proyecto.",revision:expected)
            let access=ScopedFileAccess(url);defer {withExtendedLifetime(access) {}}
            try await self.service.exportHistory(to:url);try await self.refreshManagement()
            self.status="Historial exportado. Es un registro técnico local sin certificación."
        }
    }
    func associateArtifact() {
        let panel=NSOpenPanel();panel.canChooseDirectories=false;panel.allowsMultipleSelection=false
        panel.allowedContentTypes=[.plainText,.json,UTType(filenameExtension:"xlsx") ?? .data,UTType(filenameExtension:"docx") ?? .data,.pdf,UTType(filenameExtension:"baelbackup") ?? .data]
        guard panel.runModal() == .OK, let url=panel.url else {return}
        let alert=NSAlert();alert.messageText=L10n.text("Asociar una salida o un respaldo")
        alert.informativeText=L10n.text("Asocia únicamente una copia que puedas gestionar con este proyecto. No selecciones el documento original. Asociarla permitirá proponer su eliminación, siempre con otra confirmación.")
        alert.addButton(withTitle:L10n.text("Asociar archivo"));alert.addButton(withTitle:L10n.text("Cancelar"))
        guard alert.runModal() == .alertFirstButtonReturn else {return}
        let expected=revision
        run {
            try await self.authorizeSensitiveAction("Asociar un archivo al inventario del proyecto.",revision:expected)
            let access=ScopedFileAccess(url);defer {withExtendedLifetime(access) {}}
            try await self.service.registerArtifact(url,kind:url.pathExtension.lowercased() == "baelbackup" ? .backup : .restoredFile)
            try await self.refreshManagement();self.status="Archivo asociado. Su contenido e identidad se comprobarán antes de eliminarlo."
        }
    }
    func unlinkSelectedArtifacts() {
        let ids=selectedArtifacts,expected=revision
        guard !ids.isEmpty else {return}
        let alert=NSAlert();alert.messageText=L10n.text("Retirar referencias del inventario")
        alert.informativeText=L10n.text("Los archivos y sus copias permanecerán donde están. Solo se quitarán estas referencias del inventario; esto no equivale a eliminar datos.")
        alert.addButton(withTitle:L10n.text("Retirar referencias"));alert.addButton(withTitle:L10n.text("Cancelar"))
        guard alert.runModal() == .alertFirstButtonReturn else {return}
        run {
            try await self.authorizeSensitiveAction("Retirar referencias del inventario de este proyecto.",revision:expected)
            try await self.service.unlinkArtifacts(ids);self.selectedArtifacts=[]
            try await self.refreshManagement();self.status="Referencias retiradas. Los archivos no se eliminaron."
        }
    }
    func deleteManagedFiles() {
        let ids=selectedArtifacts, vault=deleteVault, revoke=revokeSharedKey, expected=revision
        run {
            let preview=try await self.service.previewDeletion(ids:ids,includingVault:vault,revokingSharedKey:revoke)
            let alert=NSAlert();alert.alertStyle = .critical
            alert.messageText=L10n.text("Revisar eliminación irreversible")
            let names=preview.artifacts.prefix(10).map {URL(fileURLWithPath:$0.path).lastPathComponent}.joined(separator:"\n")
            alert.informativeText=L10n.text("Archivos seleccionados: \(preview.artifacts.count). Bóveda: \(vault ? L10n.text("Sí") : L10n.text("No")). Revocar clave compartida: \(revoke ? L10n.text("Sí") : L10n.text("No")). El archivo y la clave son decisiones distintas. Una clave revocada deja de abrir todas las copias que dependan de ella. No se garantiza borrado físico.")+"\n\n"+names
            if revoke {alert.informativeText += "\n\n"+L10n.text("La clave es compartida: al eliminarla quedarán irrecuperables TODAS las bóvedas y copias que dependan de ella, incluidas copias no seleccionadas. Los respaldos portátiles con otra clave no se eliminan por esta acción.")}
            alert.addButton(withTitle:L10n.text("Eliminar selección"));alert.addButton(withTitle:L10n.text("Cancelar"))
            guard alert.runModal() == .alertFirstButtonReturn else {self.status="Eliminación cancelada. No se modificaron los archivos.";return}
            let result=try await self.performConfirmedDeletion(preview,expectedRevision:expected)
            self.selectedArtifacts=[];self.deleteVault=false;self.revokeSharedKey=false
            if result.vaultRemoved {
                if let url=self.summary?.url {self.locations.forget(url)}
                self.summary=nil;self.lockedURL=nil;self.clearSensitive()
            } else {try await self.refreshManagement()}
            self.deletionResult=result;self.page = .management
            self.status=result.complete ? "Eliminación completada para los elementos seleccionados. Otras copias pueden permanecer." : "Eliminación parcial. Revisa los archivos fallidos y el estado de la clave."
        }
    }
    func applyConfirmedDecision(_ decision: DataDecision, to match: DataMatch, confirmingSharedUses: Bool, expectedRevision: Int) async throws -> ProjectSummary {
        try await authorizeSensitiveAction("Aplicar una decisión a los datos originales del proyecto.",revision:expectedRevision)
        let summary=try await service.applyDecision(decision,to:match,confirmingSharedUses:confirmingSharedUses)
        try Task.checkCancellation();guard revision == expectedRevision, unlocked else {throw CancellationError()}
        return summary
    }
    func performConfirmedDeletion(_ preview: DeletionPreview, expectedRevision: Int) async throws -> DeletionResult {
        try await authorizeSensitiveAction("Eliminar los archivos seleccionados y, si lo elegiste, la bóveda y su clave.",revision:expectedRevision)
        return try await service.delete(preview)
    }
    func saveDeletionReceipt() {
        guard let result=deletionResult else {return}
        let panel=NSSavePanel();panel.nameFieldStringValue="Bael-eliminacion.json";panel.allowedContentTypes=[.json]
        guard panel.runModal() == .OK, let url=panel.url else {return}
        run {
            let access=ScopedFileAccess(url);defer {withExtendedLifetime(access) {}}
            try PrivateFiles.create(result.receipt(),to:url)
            self.status="Resumen de eliminación guardado sin nombres ni rutas."
        }
    }
}
