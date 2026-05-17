import Foundation

actor Broadcast<Element: Sendable> {
    typealias BufferingPolicy = AsyncStream<Element>.Continuation
        .BufferingPolicy

    private var continuations: [UUID: AsyncStream<Element>.Continuation] = [:]
    private let bufferingPolicy: BufferingPolicy

    private var task: Task<Void, Never>?

    init(bufferingPolicy: BufferingPolicy) {
        self.bufferingPolicy = bufferingPolicy
    }

    func stream() -> AsyncStream<Element> {
        let id = UUID()

        let (stream, continuation) = AsyncStream<Element>.makeStream(
            of: Element.self,
            bufferingPolicy: self.bufferingPolicy
        )
        
        continuations[id] = continuation
        
        continuation.onTermination = { [weak self] _ in
            Task {
                await self?.removeContinuation(id)
            }
        }
        
        return stream
    }
    
    func yielld(_ value: Element) {
        for continuation in continuations.values {
            continuation.yield(value)
        }
    }
    
    func finish() {
        task?.cancel()
        task = nil
        
        for continuation in continuations.values {
            continuation.finish()
        }
        
        continuations.removeAll()
    }
    
    private func removeContinuation(_ id: UUID) {
        continuations[id] = nil
    }
}

extension Broadcast where Element == Int {
    func start() {
        task?.cancel()
        
        task = Task { [weak self] in
            var count = 1
            
            while !Task.isCancelled {
                await self?.yielld(count)
                count += 1
                
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }
}
