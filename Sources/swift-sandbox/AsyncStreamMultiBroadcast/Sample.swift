import Foundation

actor Sample {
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

    func yield(_ value: Int) {
        self.continuation?.yield(value)
    }

    func finish() {
        task?.cancel()
        task = nil
    }
}

extension Sample {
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
}

