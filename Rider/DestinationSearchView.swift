import SwiftUI
import MapKit

struct DestinationSearchView: View {
    let onSelect: (MKMapItem) -> Void
    let onBack: () -> Void

    @StateObject private var viewModel = DestinationSearchViewModel()
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            searchField
            Divider()
            suggestionList
        }
        .background(Color.white)
        .ignoresSafeArea(edges: .top)
        .onAppear { isFieldFocused = true }
        .onChange(of: viewModel.searchText) { _ in
            viewModel.updateQuery()
        }
    }

    // MARK: - Header

    private var header: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.Ryduu.darkGreen
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(10)
                    }
                    Spacer()
                    Text("Where to?")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 38, height: 38)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
                .padding(.top, geo.safeAreaInsets.top)
            }
        }
        .frame(height: 100)
    }

    // MARK: - Search field

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color.Ryduu.gray2)
                .font(.system(size: 16))

            TextField("Search destination...", text: $viewModel.searchText)
                .focused($isFieldFocused)
                .font(.system(size: 15))
                .submitLabel(.search)

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.Ryduu.gray2)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.Ryduu.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Suggestions

    private var suggestionList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {
                if viewModel.suggestions.isEmpty && viewModel.searchText.isEmpty {
                    emptyPrompt
                } else if viewModel.suggestions.isEmpty {
                    Text("No results found")
                        .font(.system(size: 14))
                        .foregroundColor(Color.Ryduu.gray2)
                        .padding(.top, 32)
                } else {
                    ForEach(viewModel.suggestions, id: \.title) { suggestion in
                        suggestionRow(suggestion)
                        Divider().padding(.leading, 56)
                    }
                }
            }
        }
    }

    private var emptyPrompt: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 20)
            Image(systemName: "map.fill")
                .font(.system(size: 40))
                .foregroundColor(Color.Ryduu.green.opacity(0.5))
            Text("Type a destination above")
                .font(.system(size: 15))
                .foregroundColor(Color.Ryduu.gray2)
        }
    }

    private func suggestionRow(_ suggestion: MKLocalSearchCompletion) -> some View {
        Button {
            Task {
                guard let item = await viewModel.resolve(suggestion) else { return }
                onSelect(item)
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.Ryduu.gray2.opacity(0.1))
                        .frame(width: 36, height: 36)
                    Image(systemName: "mappin")
                        .font(.system(size: 16))
                        .foregroundColor(Color.Ryduu.gray1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(suggestion.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    if !suggestion.subtitle.isEmpty {
                        Text(suggestion.subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(Color.Ryduu.gray2)
                            .lineLimit(1)
                    }
                }
                Spacer()
                if viewModel.isResolving {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .disabled(viewModel.isResolving)
    }
}

#Preview {
    DestinationSearchView(onSelect: { _ in }, onBack: {})
}
