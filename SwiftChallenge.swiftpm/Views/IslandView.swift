//
// IslandView.swift
// Swift International Challenge P1
//
// Created by Neel Arora on 8/11/25.
//

import SwiftUI
import RealityKit
import RealmSwift

@available(iOS 18.0, *)
struct IslandView: View {
    @State private var isDragging = false
    @State private var draggedEntity: Entity?
    @State private var dragStartPosition: SIMD3<Float> = .zero
    @EnvironmentObject var coinController: CoinViewController
    @State private var isTouchingIsland = false
    @State private var temp: Double = 37.7778
    @State private var selectedModelName: String? = nil
    @State private var selectedModelScale: Float? = nil
    @State private var isPlacingModel = false
    @State private var tempDraggedEntity: Entity? = nil
    @State private var tempModelEntity: ModelEntity? = nil
    @State private var refreshID = UUID()
    @State private var entityScaleMap: [String: Float] = [:]
    @State private var showDebugMenu = false
    @State private var isNewPlacement = false
    
    let realm = try! Realm()
    @ObservedResults(ModelStorage.self) var storedModels

    var x = -1

    var body: some View {
        ZStack {
            // Background island frame
            ColorScheme()
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .frame(height: 650)
                        .padding(.bottom, 260)
                        .foregroundStyle(.brown)
                }
                .task {
                    while true {
                        try? await Task.sleep(nanoseconds: 30_000_000_000)
                        temp = updateLiveData(currentTemp: temp)
                    }
                }

            // RealityView
            RealityView { content in
                let anchor = AnchorEntity()
                content.add(anchor)

                let modelsToLoad = Array(storedModels)

                Task {
                    for storedModel in modelsToLoad {
    
                        do {
                            let model = try await ModelEntity(named: storedModel.modelName)
                            model.position = [storedModel.modelXAxis,
                                              storedModel.modelYAxis,
                                              storedModel.modelZAxis]
                            model.scale = [storedModel.modelScale,
                                           storedModel.modelScale,
                                           storedModel.modelScale]
                            model.generateCollisionShapes(recursive: true)
                            model.components.set(InputTargetComponent())

                            if !storedModel.uniqueID.isEmpty {
                                model.name = storedModel.uniqueID
                            } else {
                                let newID = UUID().uuidString
                                model.name = newID
                                do {
                                    try realm.write {
                                        storedModel.uniqueID = newID
                                    }
                                } catch {
                                    print("Error writing uniqueID: \(error.localizedDescription)")
                                }
                            }

                            entityScaleMap[model.name] = storedModel.modelScale
                            storeOriginalMaterials(entity: model)
                            anchor.addChild(model)
                        } catch {
                        }
                    }
                }
            } update: { content in
                if isPlacingModel,
                   isNewPlacement,
                   let model = tempModelEntity,
                   tempDraggedEntity == nil {
                    model.position = [0, 0, 0.2]
                    let useScale = selectedModelScale ?? 0.03
                    model.scale = [useScale, useScale, useScale]
                    model.generateCollisionShapes(recursive: true)
                    model.components.set(InputTargetComponent())

                    let uniqueID = UUID().uuidString
                    model.name = uniqueID
                    entityScaleMap[uniqueID] = useScale

                    storeOriginalMaterials(entity: model)
                    content.add(model)
                    tempDraggedEntity = model
                    draggedEntity = model
                    dragStartPosition = model.position
                }

                if isDragging, let entity = draggedEntity {
                    applyHolographicMaterial(to: entity, touching: isTouchingIsland)
                } else {
                    for entity in content.entities {
                        restoreOriginalMaterials(entity: entity)
                    }
                }
            }
            .id(refreshID)
            .gesture(
                DragGesture()
                    .targetedToAnyEntity()
                    .onChanged { value in
                        if !isDragging {
                            let entity = value.entity
                            draggedEntity = entity
                            tempDraggedEntity = entity
                            dragStartPosition = entity.position
                            isDragging = true
                            isPlacingModel = true

                            if storedModels.first(where: { $0.uniqueID == entity.name }) != nil {
                                isNewPlacement = false
                            }

                    
                            print(selectedModelName ?? "Not Found")
                            selectedModelScale = entityScaleMap[entity.name]
                        }

                        guard let entity = draggedEntity else { return }

                        let translation = value.translation
                        let xOffset = Float(translation.width) * 0.002
                        let yOffset = Float(-translation.height) * 0.002
                        let zOffset: Float = 0

                        entity.position = dragStartPosition + SIMD3(xOffset, yOffset, zOffset)
                    }
                    .onEnded { _ in
                        draggedEntity = nil
                        isDragging = false
                    }
            )

            .simultaneousGesture(
                SpatialTapGesture()
                    .targetedToAnyEntity()
                    .onEnded { value in
                        let tappedEntity = value.entity
                        tempDraggedEntity = tappedEntity
                        draggedEntity = tappedEntity
                        dragStartPosition = tappedEntity.position
                        isPlacingModel = true
                        isNewPlacement = false
                    }
            )

            .task(id: isPlacingModel ? selectedModelName : nil) {
                if isPlacingModel,
                   isNewPlacement,
                   let modelName = selectedModelName {
                    print("⏳ Preloading model: \(modelName)")
                    if let model = try? await ModelEntity(named: modelName) {
                        await MainActor.run {
                            tempModelEntity = model
                        }
                    } else {
                    }
                } else {
                    await MainActor.run {
                        tempModelEntity = nil
                    }
                }
            }
        }
        .onAppear {
 
        }
    }

    // MARK: - Helpers

    private func updateLiveData(currentTemp: Double) -> Double {
        return currentTemp
    }
    private func costOfEachModel(name: String) -> Int{
        switch name{
        case "HighPolyTree":
            return 10
        case "bush":
            return 10
        case "HighPolyTerrian":
            return 10
        case "DesertBranch":
            return 10
        case "HighPolyFernTree":
            return 10
        default:
            return 0
        }
    }
    private func listAllModels() {
        print("Total Model Count: \(storedModels.count)")
        for model in storedModels {
            print("Model UUID: \(model.uniqueID)")
            print("Model Name: \(model.modelName)")
            print("Position: (\(model.modelXAxis), \(model.modelYAxis), \(model.modelZAxis))")
            print("Scale: \(model.modelScale)")
        }
    }


    private func storeOriginalMaterials(entity: Entity) {
        traverseHierarchy(entity) { child in
            if var modelComponent = child.components[ModelComponent.self] {
                if child.components[OriginalMaterialsComponent.self] == nil {
                    let originalMaterials = modelComponent.materials
                    child.components.set(OriginalMaterialsComponent(materials: originalMaterials))
                }
            }
        }
    }

    private func applyHolographicMaterial(to entity: Entity, touching: Bool) {
        traverseHierarchy(entity) { child in
            if var modelComponent = child.components[ModelComponent.self] {
                var holographicMaterial = UnlitMaterial()
                holographicMaterial.color = .init(tint: .cyan.withAlphaComponent(0.05))
                modelComponent.materials = modelComponent.materials.map { _ in holographicMaterial }
                child.components.set(modelComponent)
            }
        }
    }

    private func restoreOriginalMaterials(entity: Entity) {
        traverseHierarchy(entity) { child in
            if var modelComponent = child.components[ModelComponent.self],
               let originalComponent = child.components[OriginalMaterialsComponent.self] {
                modelComponent.materials = originalComponent.materials
                child.components.set(modelComponent)
            }
        }
    }

    private func traverseHierarchy(_ entity: Entity, perform action: (Entity) -> Void) {
        action(entity)
        for child in entity.children {
            traverseHierarchy(child, perform: action)
        }
    }
}

struct OriginalMaterialsComponent: Component {
    var materials: [RealityKit.Material]
}

struct CardView: View {
    @State var cost: Int
    @State var name: String
    @State var image: String
    @State var modelName: String
    var modelScale: Float
    @Binding var selectedModelName: String?
    @Binding var selectedModelScale: Float?
    @Binding var isPlacingModel: Bool
    var isDisabled: Bool = false
    @EnvironmentObject var coinController: CoinViewController
    var onSelectNewModel: (() -> Void)?
  
    var body: some View {
        Rectangle()
            .frame(width: 150, height: 200)
            .cornerRadius(12)
            .foregroundStyle(.white.opacity(0.5))
            .overlay {
                VStack {
                    Image("\(image)")
                        .resizable()
                        .frame(width: 100, height: 100)
                  
                    Text("\(name)")
 
                    Button {
                        
                        if !isDisabled {
                            selectedModelName = modelName
                            selectedModelScale = modelScale
                            isPlacingModel = true
                            
                            onSelectNewModel?()
                        }
                    } label: {
                        HStack {
                            RoundedRectangle(cornerRadius: 12)
                                .frame(width: 100, height: 25)
                                .foregroundStyle(isDisabled ? Color.gray : Color.blue)
                                .overlay {
                                    HStack {
                                        Image("goat")
                                            .resizable()
                                            .frame(width: 15, height: 15)
                                        Text("\(cost)")
                                            .fontWeight(.medium)
                                            .font(.caption)
                                            .foregroundStyle(Color.white)
                                    }
                                }
                        }
                    }
                    .disabled(isDisabled)
                    .opacity(isDisabled ? 0.5 : 1.0)
                }
            }
    }
}

#Preview {
    if #available(iOS 18.0, *) {
        IslandView()
    } else {
        UnableToLoad()
    }
}
