import AsyncAlgorithms

enum AsyncStreamMultiBroadcastEntry {
    case badCase1
    case badCase2
    case useUUID
    case useSet
    case useAsyncAlgorithms
    
    func run() async {
        switch self {
        case .badCase1:
            await badCase1()
        case .badCase2:
            await badCase2()
        case .useUUID:
            await useUUID()
        case .useSet:
            await useSet()
        case .useAsyncAlgorithms:
            await useAsyncAlgorithms()
        }
    }
    
    private func badCase1() async {
        let broadcast = AsyncStreamMultiBroadcastSampleBadCase(bufferingPolicy: .bufferingNewest(1))

        let stream1 = await broadcast.stream()
        let stream2 = await broadcast.stream()

        let task1 = Task {
            for await value in stream1 {
                print("stream1:", value)
            }
            
            print("stream1 finished")
        }

        let task2 = Task {
            for await value in stream2 {
                print("stream2:", value)
            }
            
            print("stream2 finished")
        }

        await broadcast.start()

        try? await Task.sleep(for: .seconds(3))

        print("cancel task1")
        task1.cancel()

        try? await Task.sleep(for: .seconds(3))

        let stream3 = await broadcast.stream()
        let task3 = Task {
            for await value in stream3 {
                print("stream3:", value)
            }
            
            print("stream3 finished")
        }

        try? await Task.sleep(for: .seconds(3))

        await broadcast.finish()

        _ = await task1.value
        _ = await task2.value
        _ = await task3.value
    }
    
    private func badCase2() async {
        let stream = AsyncStream<Int> { continuation in
            Task {
                var count = 1

                while !Task.isCancelled {
                    continuation.yield(count)
                    count += 1
                    
                    if count == 10 {
                        continuation.finish()
                        return
                    }

                    try? await Task.sleep(for: .seconds(1))
                }
            }
        }

        let taskA = Task {
            for await value in stream {
                print("Task A:", value)
            }
        }

        try? await Task.sleep(for: .seconds(3))

        let taskB = Task {
            for await value in stream {
                print("Task B:", value)
            }
        }

        try? await Task.sleep(for: .seconds(3))

        taskA.cancel()

        try? await Task.sleep(for: .seconds(3))
        
        _ = await taskA.value
        _ = await taskB.value
    }
    
    private func useUUID() async {
        let broadcast = AsyncStreamMultiBroadcastSampleUseUUID(bufferingPolicy: .bufferingNewest(1))

        let stream1 = await broadcast.stream()
        let stream2 = await broadcast.stream()

        let task1 = Task {
            for await value in stream1 {
                print("stream1:", value)
            }
            
            print("stream1 finished")
        }

        let task2 = Task {
            for await value in stream2 {
                print("stream2:", value)
            }
            
            print("stream2 finished")
        }

        await broadcast.start()

        try? await Task.sleep(for: .seconds(3))

        print("cancel task1")
        task1.cancel()

        try? await Task.sleep(for: .seconds(3))

        let stream3 = await broadcast.stream()
        let task3 = Task {
            for await value in stream3 {
                print("stream3:", value)
            }
            
            print("stream3 finished")
        }

        try? await Task.sleep(for: .seconds(3))

        await broadcast.finish()
        
        _ = await task1.value
        _ = await task2.value
        _ = await task3.value
    }
    
    private func useSet() async {
        let broadcast = AsyncStreamMultiBroadcastSampleUseSet(bufferingPolicy: .bufferingNewest(1))

        let stream1 = await broadcast.stream()
        let stream2 = await broadcast.stream()

        let task1 = Task {
            for await value in stream1 {
                print("stream1:", value)
            }
            
            print("stream1 finished")
        }

        let task2 = Task {
            for await value in stream2 {
                print("stream2:", value)
            }
            
            print("stream2 finished")
        }

        await broadcast.start()

        try? await Task.sleep(for: .seconds(3))

        print("cancel task1")
        task1.cancel()

        try? await Task.sleep(for: .seconds(3))

        let stream3 = await broadcast.stream()
        let task3 = Task {
            for await value in stream3 {
                print("stream3:", value)
            }
            
            print("stream3 finished")
        }

        try? await Task.sleep(for: .seconds(3))

        await broadcast.finish()
        
        _ = await task1.value
        _ = await task2.value
        _ = await task3.value
    }
    
    private func useAsyncAlgorithms() async {
        let stream = AsyncStream<Int> { continuation in
            Task {
                var count = 1

                while !Task.isCancelled {
                    continuation.yield(count)
                    count += 1
                    
                    if count == 10 {
                        continuation.finish()
                        return
                    }

                    try? await Task.sleep(for: .seconds(1))
                }
            }
        }.share()

        let taskA = Task {
            for await value in stream {
                print("Task A:", value)
            }
        }

        try? await Task.sleep(for: .seconds(3))

        let taskB = Task {
            for await value in stream {
                print("Task B:", value)
            }
        }

        try? await Task.sleep(for: .seconds(3))

        taskA.cancel()

        try? await Task.sleep(for: .seconds(3))
        
        _ = await taskA.value
        _ = await taskB.value
    }
}
