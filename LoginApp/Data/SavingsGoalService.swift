//
//  SavingsGoalService.swift
//  LoginApp
//
//  Created by Turno Mananas on 10/12/2026.
//
import Foundation
import FirebaseAuth
import FirebaseFirestore

final class SavingsGoalService{
    static let shared = SavingsGoalService()
    private let db = Firestore.firestore()
    private let collectionName = "SavingsGoal"  // asi se llama la tabla en el firestore
    private var currentUserId: String? {
            Auth.auth().currentUser?.uid
        }
    func readGoals(
        onChange: @escaping ([SavingsGoal]) -> Void,
        onError: ((Error) -> Void)? = nil) -> ListenerRegistration?{
            guard let userId = currentUserId else {return nil}
            return db.collection(collectionName).whereField("userId",isEqualTo: userId).addSnapshotListener{ querySnapshot, error in
                if let error = error {
                    onError?(error)
                    return
                }
                let documents = querySnapshot?.documents ?? []
                var items:[SavingsGoal] = []
                for document in documents {
                    do {
                        let item = try document.data(as: SavingsGoal.self)
                        items.append(item)
                        print("\(document.documentID) => \(document.data())")
                    } catch {
                        print("Error getting document \(document.documentID):", error)
                    }
                }
                onChange(items)
            }
        }
    func createGoal(title: String,objective: Double,saving: Double = 0,completion: @escaping (Error?) -> Void){
        guard let userId = currentUserId else {return}
        let docRef = db.collection(collectionName).document()
        let goal = SavingsGoal(id:docRef.documentID ,userId:userId ,title:title ,savings:max(saving,0) ,objective:objective ,creationDate: Date())
        do{
            try docRef.setData(from: goal,completion: completion)
        }catch{
            completion(error)
        }
    }
    func updateGoal(goal: SavingsGoal, title: String, objective: Double){
        let docRef = db.collection(collectionName).document(goal.id)
        var updateGoal = goal
        updateGoal.title = title
        updateGoal.objective = objective
        do{
            try docRef.setData(from: updateGoal)
        }catch{
            print("Error updating document: \(error)")
        }
    }
    func addSavings(goal:SavingsGoal,amount:Double){
        print("addSavings -> id: '\(goal.id)', amount: \(amount)")
        guard !goal.id.isEmpty, amount > 0 else {return
            print("Bloqueado por guard")}
        var updateGoal = goal
        updateGoal.savings += amount
        do {
            try db.collection(collectionName).document(updateGoal.id).setData(from: updateGoal)
        }catch{
            print("Error updating document: \(error)")
        }
    }
    func deleteGoal(goal: SavingsGoal){
        guard !goal.id.isEmpty else {return}
        Task{
            do{
                try await db.collection(collectionName).document(goal.id).delete()
                print("Document successfully removed!")
            }catch{
                print("Error removing document: \(error)")
            }
        }
    }
}
