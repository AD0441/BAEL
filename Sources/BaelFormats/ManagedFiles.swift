import Foundation
import CryptoKit
import Darwin
import BaelCore

public enum ManagedFileState: String, Sendable { case available, changed, missing, inaccessible }

/// Pins a regular file and its parent directory, checks bytes and identity before unlinking.
/// Handles ordinary replacement; not an adversarial multi-process transaction.
public enum ManagedFiles {
    private final class OpenFile {
        let parent: Int32
        let file: Int32
        let name: String
        let url: URL
        let access: ScopedFileAccess
        init(_ input: URL, expectedPath: String? = nil) throws {
            access=ScopedFileAccess(input)
            let directory=input.deletingLastPathComponent().resolvingSymlinksInPath().standardizedFileURL
            url=directory.appendingPathComponent(input.lastPathComponent)
            name=input.lastPathComponent
            guard input.isFileURL, expectedPath == nil || url.path == expectedPath else {throw BaelError.invalid("El archivo cambió de ubicación. Vuelve a asociarlo antes de eliminarlo.")}
            parent=Darwin.open(directory.path,O_SEARCH | O_NOFOLLOW)
            guard parent >= 0 else {throw NSError(domain:NSPOSIXErrorDomain,code:Int(errno))}
            file=openat(parent,name,O_RDONLY | O_NOFOLLOW | O_NONBLOCK)
            guard file >= 0 else {let code=errno;Darwin.close(parent);throw NSError(domain:NSPOSIXErrorDomain,code:Int(code))}
        }
        deinit {Darwin.close(file);Darwin.close(parent)}
        func stamp() throws -> (Data, stat) {
            var before=stat(), after=stat()
            guard fstat(file,&before) == 0, (before.st_mode & S_IFMT) == S_IFREG,
                  before.st_size >= 0, before.st_size <= 128_000_000 else {throw BaelError.invalid("Solo se pueden asociar archivos normales de hasta 128 MB.")}
            guard lseek(file,0,SEEK_SET) >= 0 else {throw NSError(domain:NSPOSIXErrorDomain,code:Int(errno))}
            var hash=SHA256(), total=0, buffer=[UInt8](repeating:0,count:64*1024)
            while true {
                try Task.checkCancellation()
                let count=Darwin.read(file,&buffer,buffer.count)
                guard count >= 0 else {throw NSError(domain:NSPOSIXErrorDomain,code:Int(errno))}
                if count == 0 {break}
                total += count
                guard total <= 128_000_000 else {throw BaelError.invalid("Solo se pueden asociar archivos normales de hasta 128 MB.")}
                hash.update(data:Data(buffer.prefix(count)))
            }
            guard fstat(file,&after) == 0, before.st_ino == after.st_ino, before.st_dev == after.st_dev,
                  before.st_size == after.st_size, before.st_mtimespec.tv_sec == after.st_mtimespec.tv_sec, before.st_mtimespec.tv_nsec == after.st_mtimespec.tv_nsec,
                  total == after.st_size else {throw BaelError.invalid("El archivo cambió durante la comprobación. Vuelve a revisarlo.")}
            return (Data(hash.finalize()),after)
        }
        func remove(expected: ManagedArtifact) throws {
            let (hash, metadata)=try stamp()
            guard hash == expected.sha256, UInt64(metadata.st_ino) == expected.fileNumber,
                  UInt64(bitPattern:Int64(metadata.st_dev)) == expected.volume, Int(metadata.st_size) == expected.bytes else {throw BaelError.invalid("El archivo cambió desde que se registró. No se eliminó.")}
            var named=stat()
            guard fstatat(parent,name,&named,AT_SYMLINK_NOFOLLOW) == 0,
                  named.st_ino == metadata.st_ino, named.st_dev == metadata.st_dev,
                  (named.st_mode & S_IFMT) == S_IFREG else {throw BaelError.invalid("El archivo cambió desde que se registró. No se eliminó.")}
            guard unlinkat(parent,name,0) == 0 else {throw NSError(domain:NSPOSIXErrorDomain,code:Int(errno))}
        }
    }
    public static func reference(_ url: URL, kind: ArtifactKind) throws -> ManagedArtifact {
        let file=try OpenFile(url), (hash,metadata)=try file.stamp()
        let bookmark=try url.bookmarkData(options:.withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil)
        return ManagedArtifact(kind:kind,path:file.url.path,bookmark:bookmark,sha256:hash,fileNumber:UInt64(metadata.st_ino),volume:UInt64(bitPattern:Int64(metadata.st_dev)),bytes:Int(metadata.st_size))
    }
    public static func resolve(_ artifact: ManagedArtifact) throws -> URL {
        var stale=false
        return try URL(resolvingBookmarkData:artifact.bookmark,options:[.withSecurityScope,.withoutUI],relativeTo:nil,bookmarkDataIsStale:&stale)
    }
    public static func state(_ artifact: ManagedArtifact) -> ManagedFileState {
        do {
            let url=try resolve(artifact), file=try OpenFile(url,expectedPath:artifact.path)
            let (hash,metadata)=try file.stamp()
            return hash == artifact.sha256 && UInt64(metadata.st_ino) == artifact.fileNumber && UInt64(bitPattern:Int64(metadata.st_dev)) == artifact.volume && Int(metadata.st_size) == artifact.bytes ? .available : .changed
        } catch {
            let code=(error as NSError).code
            if (error as NSError).domain == NSPOSIXErrorDomain && code == Int(ENOENT) {return .missing}
            if error is BaelError {return .changed}
            return .inaccessible
        }
    }
    public static func remove(_ artifact: ManagedArtifact) throws {
        let file=try OpenFile(resolve(artifact),expectedPath:artifact.path)
        try file.remove(expected:artifact)
    }
}
