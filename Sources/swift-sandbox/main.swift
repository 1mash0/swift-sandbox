// 最新1件だけ取得する
let broadcast = Broadcast<Int>(bufferingPolicy: .bufferingNewest(1))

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
