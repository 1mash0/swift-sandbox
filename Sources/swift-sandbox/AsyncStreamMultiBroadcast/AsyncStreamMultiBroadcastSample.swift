import Foundation

actor AsyncStreamMultiBroadcastSampleBadCase {
    typealias BufferingPolicy = AsyncStream<Int>.Continuation
        .BufferingPolicy

    private var continuation: AsyncStream<Int>.Continuation?
    private let bufferingPolicy: BufferingPolicy

    private var task: Task<Void, Never>?

    init(bufferingPolicy: BufferingPolicy) {
        self.bufferingPolicy = bufferingPolicy
    }

    func stream() -> AsyncStream<Int> {
        let (stream, continuation) = AsyncStream<Int>.makeStream(
            of: Int.self,
            bufferingPolicy: bufferingPolicy
        )
        
        self.continuation = continuation

        continuation.onTermination = { _ in }

        return stream
    }
    
    func start() {
        task?.cancel()

        task = Task { [weak self] in
            var count = 1

            while !Task.isCancelled {
                await self?.yield(count)
                count += 1

                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    func yield(_ value: Int) {
        self.continuation?.yield(value)
    }

    func finish() {
        task?.cancel()
        task = nil
        
        self.continuation?.finish()
        self.continuation = nil
    }
}

actor AsyncStreamMultiBroadcastSampleUseUUID {
    typealias BufferingPolicy = AsyncStream<Int>.Continuation
        .BufferingPolicy

    private var continuations: [UUID: AsyncStream<Int>.Continuation] = [:]
    private let bufferingPolicy: BufferingPolicy

    private var task: Task<Void, Never>?

    init(bufferingPolicy: BufferingPolicy) {
        self.bufferingPolicy = bufferingPolicy
    }

    func stream() -> AsyncStream<Int> {
        let id = UUID()

        let (stream, continuation) = AsyncStream<Int>.makeStream(
            of: Int.self,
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
    
    func start() {
        task?.cancel()

        task = Task { [weak self] in
            var count = 1

            while !Task.isCancelled {
                await self?.yield(count)
                count += 1

                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    func yield(_ value: Int) {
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

actor AsyncStreamMultiBroadcastSampleUseSet {
    typealias BufferingPolicy = AsyncStream<Int>.Continuation
        .BufferingPolicy

    private var continuations: Set<AsyncStream<Int>.Continuation> = []
    private let bufferingPolicy: BufferingPolicy

    private var task: Task<Void, Never>?

    init(bufferingPolicy: BufferingPolicy) {
        self.bufferingPolicy = bufferingPolicy
    }

    func stream() -> AsyncStream<Int> {
        let (stream, continuation) = AsyncStream<Int>.makeStream(
            of: Int.self,
            bufferingPolicy: self.bufferingPolicy
        )
        
        continuations.insert(continuation)

        continuation.onTermination = { [weak self] _ in
            Task {
                await self?.removeContinuation(continuation)
            }
        }

        return stream
    }
    
    func start() {
        task?.cancel()

        task = Task { [weak self] in
            var count = 1

            while !Task.isCancelled {
                await self?.yield(count)
                count += 1

                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    func yield(_ value: Int) {
        for continuation in continuations {
            continuation.yield(value)
        }
    }

    func finish() {
        task?.cancel()
        task = nil

        for continuation in continuations {
            continuation.finish()
        }

        continuations.removeAll()
    }

    private func removeContinuation(_ continuation: AsyncStream<Int>.Continuation) {
        continuations.remove(continuation)
    }
}
