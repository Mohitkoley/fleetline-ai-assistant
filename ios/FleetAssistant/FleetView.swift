import SwiftUI

private let paper = Color(red: 0.95, green: 0.95, blue: 0.91)
private let forest = Color(red: 0.09, green: 0.23, blue: 0.19)

struct FleetView: View {
    @StateObject private var store = FleetStore()
    @AppStorage("fleetDemoURL") private var demoURL = ""
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                switch store.state {
                case .loading:
                    ProgressView("Loading bundled trips…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .failed(let message):
                    ContentUnavailableView {
                        Label("Trip data unavailable", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Retry") { Task { await store.load() } }.buttonStyle(.borderedProminent)
                    }
                case .ready(let trips):
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("FLEET OPERATIONS LAB").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(.secondary)
                                Text("Every mile, in context.").font(.system(.largeTitle, design: .serif).weight(.bold)).foregroundStyle(forest)
                                Text("Fictional local snapshots available even offline. Your AI connection lives in the browser.")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Metric(value: "\(trips.count)", label: "Trips")
                                    Metric(value: "\(trips.filter { $0.status == "En route" }.count)", label: "In transit")
                                    Metric(value: "\(trips.filter { $0.status == "Delayed" }.count)", label: "Delayed")
                                }
                                .padding(16)
                                .background(forest, in: RoundedRectangle(cornerRadius: 20))
                                .foregroundStyle(.white)
                            }
                            Text("Trip manifest").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            ForEach(trips) { trip in
                                NavigationLink(value: trip) { TripCard(trip: trip) }
                                    .buttonStyle(.plain)
                            }
                            Text("Static demo data • no personal information").font(.caption).foregroundStyle(.secondary)
                        }
                        .padding()
                    }
                    .refreshable { await store.load() }
                }
            }
            .background(paper)
            .navigationTitle("Fleetline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel("Demo settings")
                }
            }
            .navigationDestination(for: Trip.self) { trip in
                TripDetail(trip: trip, demoURL: demoURL, configure: { showingSettings = true })
            }
            .sheet(isPresented: $showingSettings) { DemoSettings(demoURL: $demoURL) }
            .task { await store.load() }
            .tint(forest)
        }
        .preferredColorScheme(.light)
    }
}

private struct Metric: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value).font(.system(.title, design: .rounded).weight(.bold))
            Text(label).font(.caption)
        }.frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private struct StatusBadge: View {
    let status: String
    var body: some View {
        Text(status).font(.caption.weight(.semibold))
            .padding(.horizontal, 10).padding(.vertical, 6)
            .foregroundStyle(status == "Delayed" ? Color.brown : forest)
            .background(status == "Delayed" ? Color.orange.opacity(0.17) : Color.green.opacity(0.12), in: Capsule())
    }
}

private struct TripCard: View {
    let trip: Trip
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Text(trip.id).font(.subheadline.bold()); Spacer(); StatusBadge(status: trip.status) }
            Text("\(trip.origin) → \(trip.destination)").font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Label(trip.etaText, systemImage: "clock").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
        }.padding(16).background(.white, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}

private struct TripDetail: View {
    let trip: Trip
    let demoURL: String
    let configure: () -> Void
    @Environment(\.openURL) private var openURL
    @State private var failedToOpen = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                StatusBadge(status: trip.status)
                Text(trip.destination).font(.largeTitle.bold()).foregroundStyle(forest)
                Text("From \(trip.origin)").foregroundStyle(.secondary)
                HStack { Metric(value: trip.etaText, label: "ETA"); Metric(value: "\(trip.distanceKm.formatted()) km", label: "Remaining") }
                    .padding(16).background(forest, in: RoundedRectangle(cornerRadius: 18)).foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Latest checkpoint").font(.headline)
                    Text(trip.note).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16).background(.white, in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 10) {
                    Label("Ask your AI", systemImage: "sparkles").font(.title2.bold())
                    Text("Open the hosted AI Connect page in Safari or your configured browser. The page receives only this fictional trip ID.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    if let url = DemoLink.make(base: demoURL, tripID: trip.id) {
                        Button {
                            openURL(url) { accepted in failedToOpen = !accepted }
                        } label: {
                            Label("Open AI Connect", systemImage: "arrow.up.right.square").frame(maxWidth: .infinity)
                        }.buttonStyle(.borderedProminent).controlSize(.large)
                        ShareLink(item: url) { Label("Share demo link", systemImage: "square.and.arrow.up") }
                    } else {
                        Button("Configure hosted demo URL", action: configure).buttonStyle(.borderedProminent)
                    }
                }.padding(16).background(.white, in: RoundedRectangle(cornerRadius: 16))
                Text("This is not a live tracking service. No driver contact or trip changes are available.").font(.caption).foregroundStyle(.secondary)
            }.padding()
        }.background(paper)
        .navigationTitle(trip.id)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Couldn't open the browser", isPresented: $failedToOpen) {
            Button("OK", role: .cancel) {}
        } message: { Text("Check the demo URL and try opening it in Safari.") }
    }
}

private struct DemoSettings: View {
    @Binding var demoURL: String
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Hosted AI Connect page") {
                    TextField("https://your-demo.example", text: $draft)
                        .keyboardType(.URL).textContentType(.URL)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("Deploy the web folder to an HTTPS host you control. To use the wallet extension, open the URL in Safari or TensorPass. No provider keys belong in the app.").font(.footnote)
                }
            }.navigationTitle("Demo settings")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") { demoURL = draft.trimmingCharacters(in: .whitespacesAndNewlines); dismiss() }
                            .disabled(!draft.isEmpty && DemoLink.make(base: draft, tripID: "FL-2041") == nil)
                    }
                }.onAppear { draft = demoURL }
        }
    }
}
