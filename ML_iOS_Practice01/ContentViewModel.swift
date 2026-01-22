import SwiftUI
import Observation
import PhotosUI
import Vision
import CoreML

enum ImageState {
    case empty
    case loading
    case success(Image, String)
    case failure(String)
}

enum ModelType: String, CaseIterable {
    case mobileNetV2 = "MobileNetV2"
    case catsDogs = "Cats vs Dogs"
    case myAwesomeModel = "MyAwesomeModel"
}

@MainActor
@Observable
final class ContentViewModel {
    
    // MARK: - Internal Properties
    
    var imageState: ImageState = .empty
    
    var selectedModel: ModelType = .mobileNetV2
    
    var imageSelection: PhotosPickerItem? = nil {
        didSet {
            guard let imageSelection else {
                imageState = .empty
                return
            }
            
            classificationTask?.cancel()
            imageState = .loading
            
            classificationTask = Task {
                do {
                    guard
                        let data = try await imageSelection.loadTransferable(type: Data.self),
                        let uiImage = UIImage(data: data),
                        let cgImage = uiImage.cgImage
                    else {
                        imageState = .empty
                        return
                    }
                    
                    let classification = try classifyImage(cgImage)
                    imageState = .success(Image(uiImage: uiImage), classification)
                } catch {
                    imageState = .failure(error.localizedDescription)
                }
            }
        }
    }
    
    // MARK: - Private Properties
    
    private var classificationTask: Task<Void, Never>?
    
    // MARK: - Private Methods
    
    private func classifyImage(_ cgImage: CGImage) throws -> String {
        let config = MLModelConfiguration()
        config.computeUnits = .all
        
        let mlModel: MLModel
        switch selectedModel {
        case .mobileNetV2:
            mlModel = try MobileNetV2(configuration: config).model
        case .catsDogs:
            mlModel = try ImageClassifier_1(configuration: config).model
        case .myAwesomeModel:
            mlModel = try MyAwesomeModel(configuration: config).model
        }
        
        let visionModel = try VNCoreMLModel(for: mlModel)
        
        let request = VNCoreMLRequest(model: visionModel)
        request.imageCropAndScaleOption = .centerCrop
        
        let handler = VNImageRequestHandler(cgImage: cgImage)
        try handler.perform([request])
        
        guard
            let results = request.results as? [VNClassificationObservation],
            let topResult = results.first
        else {
            return "Не удалось классифицировать"
        }
        
        let normalizedConfidence = min(max(topResult.confidence, 0), 1)
        let percentage = Int(normalizedConfidence * 100)
        
        return "\(topResult.identifier) (\(percentage)%)"
    }
}
