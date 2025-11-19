import Foundation
import HealthKit
import Observation

@Observable
class HealthKitManager {
    static let shared = HealthKitManager()
    
    let healthStore = HKHealthStore()
    
    var isAuthorized = false
    var currentMonthSteps: [Date: Int] = [:]
    
    private init() {}
    
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false, NSError(domain: "com.dailywalk", code: 1, userInfo: [NSLocalizedDescriptionKey: "HealthKit not available"]))
            return
        }
        
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let typesToRead: Set<HKObjectType> = [stepType]
        
        healthStore.requestAuthorization(toShare: [], read: typesToRead) { success, error in
            DispatchQueue.main.async {
                self.isAuthorized = success
                completion(success, error)
            }
        }
    }
    
    func fetchStepCount(for date: Date, completion: @escaping (Int) -> Void) {
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            let steps = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
            DispatchQueue.main.async {
                completion(Int(steps))
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchMonthStepCounts(for date: Date) {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: date) else { return }
        
        let components = calendar.dateComponents([.year, .month], from: date)
        guard let startOfMonth = calendar.date(from: components) else { return }
        
        let group = DispatchGroup()
        var newSteps: [Date: Int] = [:]
        let lock = NSLock()
        
        for day in range {
            guard let dayDate = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) else { continue }
            
            group.enter()
            fetchStepCount(for: dayDate) { steps in
                lock.lock()
                newSteps[dayDate] = steps
                lock.unlock()
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.currentMonthSteps = newSteps
        }
    }
}
