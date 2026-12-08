import SwiftUI
import PDFKit

struct PDFPreviewView: View {
    let tasks: [Task]
    @Environment(\.dismiss) private var dismiss

    @State private var pdfData: Data?
    @State private var showShareSheet = false

    var body: some View {
        ZStack {
            Color.neoBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.neoSecondary)
                            .frame(width: 36, height: 36)
                            .neoRaised(cornerRadius: 12)
                    }
                    Spacer()
                    Text("PDF Preview")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.neoText)
                    Spacer()
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.neoAccent)
                            .frame(width: 36, height: 36)
                            .neoRaised(cornerRadius: 12)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)

                // PDF view
                if let data = pdfData, let doc = PDFDocument(data: data) {
                    PDFKitView(document: doc)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(.horizontal, 16)
                        .shadow(color: Color.neoDark, radius: 8, x: 4, y: 4)
                        .shadow(color: Color.neoLight, radius: 8, x: -4, y: -4)
                } else {
                    ProgressView("Generating PDF…")
                        .foregroundStyle(Color.neoSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .onAppear {
            pdfData = PDFService.generate(tasks: tasks)
        }
        .sheet(isPresented: $showShareSheet) {
            if let data = pdfData {
                ShareSheet(items: [data])
            }
        }
    }
}

// MARK: - PDFKit wrapper
struct PDFKitView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = document
        view.autoScales = true
        view.displayMode = .singlePage
        view.backgroundColor = UIColor(Color.neoBackground)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        view.document = document
    }
}

// MARK: - Share sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
