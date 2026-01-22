import SwiftUI
import PhotosUI

struct ContentView: View {
    
    // MARK: - Init
    
    init(viewModel: ContentViewModel) {
        self.viewModel = viewModel
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: .zero) {
            Picker("Model", selection: $viewModel.selectedModel) {
                ForEach(ModelType.allCases, id: \.self) { model in
                    Text(model.rawValue).tag(model)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20.0)
            .padding(.top, 16.0)
            
            Spacer()
            
            imageContentView
            
            Spacer()
            
            PhotosPicker(selection: $viewModel.imageSelection, matching: .images) {
                HStack {
                    Image(systemName: "photo.on.rectangle")
                    
                    Text("Выбрать изображение")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16.0)
                .background(Color.blue)
                .cornerRadius(12.0)
            }
            .padding(.horizontal, 20.0)
            .padding(.bottom, 32.0)
        }
    }
    
    // MARK: - Private Properties
    
    @Bindable
    private var viewModel: ContentViewModel
    
    // MARK: - Private Views
    
    @ViewBuilder
    private var imageContentView: some View {
        switch viewModel.imageState {
        case .empty:
            VStack(spacing: 16.0) {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 60.0))
                    .foregroundColor(.gray.opacity(0.5))
                
                Text("Выберите изображение для классификации")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(40.0)
            
        case .loading:
            VStack(spacing: 20.0) {
                ProgressView()
                    .scaleEffect(1.5)
                
                Text("Классификация...")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
        case .success(let image, let classification):
            VStack(spacing: 20.0) {
                image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300.0, maxHeight: 300.0)
                    .cornerRadius(16.0)
                    .shadow(radius: 8.0)
                
                Text(classification)
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
        case .failure(let errorText):
            VStack(spacing: 16.0) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40.0))
                    .foregroundColor(.red)
                
                Text(errorText)
                    .font(.subheadline)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
    }
}

#Preview {
    ContentView(viewModel: ContentViewModel())
}
