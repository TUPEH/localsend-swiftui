import Foundation

enum TransferState: Equatable {
    case idle
    case preparing
    case waiting
    case transferring
    case completed
    case failed(String)
}