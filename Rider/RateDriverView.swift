//
//  RateDriverView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [10 / 11]  —  Rate Driver
// AppScreen case:  .rateDriver
// ViewModel:       RateDriverViewModel
//
// PURPOSE
//   Post-payment rating screen. Rider rates the driver 1-5 stars, selects
//   feedback tags, and optionally writes a comment before submitting.
//
// FLOW
//   Entry : TripCompletedView "Pay Now" or "Rate Driver" button
//   Exit  :
//     • "Submit Rating"  → viewModel.submitRating(router:) → .wallet
//     • "Skip"           → viewModel.skip(router:)         → .wallet
//     • BackButton (top-left chevron) → viewModel.skip(router:) → .wallet
//
// UI LAYOUT  (VStack: backButton + tripCompletedBanner + ratingCard + Spacer + RyduuTabBar)
//   tripCompletedBanner  — yellow banner: "Trip Completed!" + driver name
//   ratingCard (white rounded card)
//     ├─ driverInfo      — avatar, vehicle name + description
//     ├─ ratingStars     — 5 tappable stars (yellow when selected, viewModel.rating)
//     ├─ feedbackTags    — horizontal scroll of tag chips (multi-select toggle)
//     ├─ feedbackBox     — TextEditor with placeholder "Your Feedback Helps Us Improve!"
//     ├─ submitButton    — green "Submit Rating"
//     └─ skipLink        — gray "Skip" text button
//
// FEEDBACK TAGS  (predefined)
//   "Safe Driving" (default selected), "Friendly", "On Time", "Clean", "Professional"
//
// DRIVER DATA (mock)
//   vehicleName:        "Yellow"
//   vehicleDescription: "Electric Scooter - TN 01 AB 1234"
//   driverName:         "Rajesh Kumar"
//
// FR COVERAGE:  FR-24, FR-25, FR-26
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct RateDriverView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = RateDriverViewModel()

    var body: some View {
        VStack(spacing: 0) {
            backButton
            tripCompletedBanner
            ratingCard
            Spacer()
            RyduuTabBar()
        }
        .background(Color.Ryduu.darkGreen.ignoresSafeArea())
    }

    // MARK: - Sub-views

    private var backButton: some View {
        HStack {
            Button {
                viewModel.skip(router: router)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.white)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 56)
        .padding(.bottom, 8)
    }

    private var tripCompletedBanner: some View {
        VStack(spacing: 4) {
            HStack {
                Text("Trip Completed!")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.black)
                Spacer()
                Image(systemName: "bell.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.black.opacity(0.6))
            }
            Text(viewModel.driverName)
                .font(.system(size: 14))
                .foregroundStyle(Color.black.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.Ryduu.yellow)
    }

    private var ratingCard: some View {
        VStack(spacing: 20) {
            driverInfo
            ratingStars
            feedbackTags
            feedbackBox
            submitButton
            skipLink
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 0)
    }

    private var driverInfo: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(hex: "E0E0E0"))
                    .frame(width: 56, height: 56)
                Image(systemName: "person.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.vehicleName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.primary)
                Text(viewModel.vehicleDescription)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            Spacer()
        }
    }

    private var ratingStars: some View {
        VStack(spacing: 16) {
            Text("Rate Your Experience")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.primary)

            HStack(spacing: 10) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= viewModel.rating ? "star.fill" : "star")
                        .font(.system(size: 36))
                        .foregroundStyle(star <= viewModel.rating ? Color.Ryduu.yellow : Color.gray.opacity(0.3))
                        .onTapGesture {
                            viewModel.rating = star
                        }
                }
            }
        }
    }

    private var feedbackTags: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.feedbackTags, id: \.self) { tag in
                    let isSelected = viewModel.selectedTags.contains(tag)
                    Button {
                        viewModel.toggleTag(tag)
                    } label: {
                        HStack(spacing: 4) {
                            Text(tag)
                                .font(.system(size: 13))
                                .foregroundStyle(isSelected ? Color.Ryduu.green : Color.primary)
                            Image(systemName: isSelected ? "checkmark.circle.fill" : "star")
                                .font(.system(size: 11))
                                .foregroundStyle(isSelected ? Color.Ryduu.green : Color.Ryduu.yellow)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(isSelected ? Color.Ryduu.green : Color.gray.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var feedbackBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Share Details Of Your Ride...")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.primary)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    .frame(height: 80)

                if viewModel.feedback.isEmpty {
                    Text("Your Feedback Helps Us Improve!")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.Ryduu.gray2)
                        .padding(12)
                }

                TextEditor(text: $viewModel.feedback)
                    .font(.system(size: 13))
                    .frame(height: 80)
                    .background(Color.clear)
                    .padding(8)
                    .opacity(viewModel.feedback.isEmpty ? 0.01 : 1)
            }
        }
    }

    private var submitButton: some View {
        Button("Submit Rating") {
            viewModel.submitRating(router: router)
        }
        .buttonStyle(RyduuPrimaryButtonStyle(background: Color.Ryduu.green))
    }

    private var skipLink: some View {
        Button("Skip") {
            viewModel.skip(router: router)
        }
        .font(.system(size: 14))
        .foregroundStyle(Color.Ryduu.gray1)
        .padding(.bottom, 4)
    }
}

#Preview {
    RateDriverView().environmentObject(AppRouter())
}
