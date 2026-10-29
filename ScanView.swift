import SwiftUI
import Combine
import AVFoundation
import Vision
import CoreML
import PhotosUI

// MARK: - الكاميرا
final class CameraService: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    @Published var ready = false
    @Published var denied = false

    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "camera.session")
    private var configured = false
    private var completion: ((UIImage?) -> Void)?

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            run()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in
                DispatchQueue.main.async {
                    if ok { self.run() } else { self.denied = true }
                }
            }
        default:
            DispatchQueue.main.async { self.denied = true }
        }
    }

    private func run() {
        queue.async {
            self.configureIfNeeded()
            if !self.session.isRunning { self.session.startRunning() }
            let running = self.session.isRunning
            DispatchQueue.main.async {
                self.denied = false
                self.ready = running
            }
        }
    }

    func stop() {
        queue.async {
            if self.session.isRunning { self.session.stopRunning() }
            DispatchQueue.main.async { self.ready = false }
        }
    }

    private func configureIfNeeded() {
        guard !configured else { return }
        session.beginConfiguration()
        session.sessionPreset = .photo
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
        }
        if session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()
        configured = true
    }

    func capture(_ done: @escaping (UIImage?) -> Void) {
        completion = done
        let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
        output.capturePhoto(with: settings, delegate: self)
    }

    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        let image = photo.fileDataRepresentation().flatMap { UIImage(data: $0) }
        DispatchQueue.main.async {
            self.completion?(image)
            self.completion = nil
        }
    }
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    func makeUIView(context: Context) -> PreviewView {
        let v = PreviewView()
        v.backgroundColor = .black
        v.previewLayer.session = session
        v.previewLayer.videoGravity = .resizeAspectFill
        return v
    }
    func updateUIView(_ uiView: PreviewView, context: Context) {}
}

// أركان الإطار
struct CornerBrackets: Shape {
    var length: CGFloat = 38
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.insetBy(dx: 18, dy: 18)
        p.move(to: CGPoint(x: r.minX, y: r.minY + length))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY))
        p.addLine(to: CGPoint(x: r.minX + length, y: r.minY))

        p.move(to: CGPoint(x: r.maxX - length, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + length))

        p.move(to: CGPoint(x: r.maxX, y: r.maxY - length))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.maxX - length, y: r.maxY))

        p.move(to: CGPoint(x: r.minX + length, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - length))
        return p
    }
}

struct CapturedPhoto: Identifiable, Hashable {
    let id = UUID()
    let image: UIImage
    static func == (a: CapturedPhoto, b: CapturedPhoto) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - شاشة Scan
struct ScanView: View {
    @StateObject private var camera = CameraService()
    @State private var captured: CapturedPhoto?
    @State private var pickerItem: PhotosPickerItem?
    @State private var capturing = false

    var body: some View {
        ZStack {
            Color.appBG.ignoresSafeArea()

            VStack(spacing: 22) {
                cameraCard

                VStack(spacing: 16) {
                    takeButton
                    orDivider
                    galleryButton
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .navigationTitle("Scan")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $captured) { PhotoResultView(image: $0.image) }
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    captured = CapturedPhoto(image: img.normalized())
                }
                pickerItem = nil
            }
        }
    }

    // الكرت اللي فيه الكاميرا
    private var cameraCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.cardBG)

            if camera.ready {
                CameraPreview(session: camera.session)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            } else if camera.denied {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill").font(.largeTitle).foregroundColor(.secondary)
                    Text("Camera access is off")
                        .font(.footnote.bold())
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(.footnote.bold()).foregroundColor(.appAccent)
                }
            } else {
                VStack(spacing: 10) {
                    ProgressView()
                    Text("Insert car dashboard photo")
                        .font(.caption).foregroundColor(.secondary)
                }
            }

            CornerBrackets()
                .stroke(camera.ready ? Color.white : Color.primary.opacity(0.45),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                .shadow(color: .black.opacity(camera.ready ? 0.35 : 0), radius: 3)

            if camera.ready {
                VStack {
                    Spacer()
                    Text("Align the warning light inside the frame")
                        .font(.caption.bold()).foregroundColor(.white)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.black.opacity(0.55))
                        .clipShape(Capsule())
                        .padding(.bottom, 26)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .shadow(color: .black.opacity(0.10), radius: 10, y: 4)
    }

    private var takeButton: some View {
        Button {
            guard camera.ready, !capturing else { return }
            capturing = true
            camera.capture { img in
                capturing = false
                if let img { captured = CapturedPhoto(image: img.normalized()) }
            }
        } label: {
            ZStack {
                if capturing {
                    ProgressView().tint(.white)
                } else {
                    Text("take a pic").font(.subheadline.bold())
                }
            }
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Color.appAccent)
            .foregroundColor(.white)
            .clipShape(Capsule())
            .opacity(camera.ready ? 1 : 0.5)
        }
        .disabled(!camera.ready)
    }

    private var orDivider: some View {
        HStack(spacing: 12) {
            Rectangle().frame(height: 1).opacity(0.18)
            Text("or").font(.caption).foregroundColor(.secondary)
            Rectangle().frame(height: 1).opacity(0.18)
        }
        .padding(.horizontal, 24)
    }

    private var galleryButton: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            HStack(spacing: 10) {
                Image(systemName: "photo.on.rectangle.angled")
                Text("Choose from Gallery")
            }
            .font(.subheadline.bold()).foregroundColor(.white)
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Color.rowBG)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

// MARK: - تحليل الصورة
struct ScanHit: Identifiable {
    let id: String
    let confidence: Float
    let box: CGRect          // إحداثيات Vision (من 0 إلى 1، الأصل أسفل اليسار)
    let info: WarningInfo
}

enum PhotoDetector {
    static func detectAll(_ image: UIImage,
                          minConfidence: Float = 0.4,
                          completion: @escaping ([ScanHit]) -> Void) {
        guard let cg = image.cgImage,
              let mlModel = try? best(configuration: MLModelConfiguration()).model,
              let model = try? VNCoreMLModel(for: mlModel) else {
            DispatchQueue.main.async { completion([]) }
            return
        }
        let request = VNCoreMLRequest(model: model)
        request.imageCropAndScaleOption = .scaleFill

        DispatchQueue.global(qos: .userInitiated).async {
            let handler = VNImageRequestHandler(cgImage: cg, orientation: .up)
            try? handler.perform([request])
            let obs = (request.results as? [VNRecognizedObjectObservation]) ?? []

            var bestPer: [String: VNRecognizedObjectObservation] = [:]
            for o in obs where o.confidence >= minConfidence {
                guard let id = o.labels.first?.identifier else { continue }
                if let old = bestPer[id], old.confidence >= o.confidence { continue }
                bestPer[id] = o
            }
            let hits = bestPer.compactMap { (id, o) -> ScanHit? in
                guard let info = WarningData.info(for: id) else { return nil }
                return ScanHit(id: id, confidence: o.confidence, box: o.boundingBox, info: info)
            }.sorted { $0.confidence > $1.confidence }

            DispatchQueue.main.async { completion(hits) }
        }
    }
}

// MARK: - شاشة النتيجة (صفحات: كل رمز بصفحة، وزر Scan Another ثابت تحت)
struct PhotoResultView: View {
    let image: UIImage
    @State private var hits: [ScanHit] = []
    @State private var analyzing = true
    @State private var page = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.appBG.ignoresSafeArea()

            VStack(spacing: 0) {
                if analyzing {
                    Spacer()
                    ProgressView("Analyzing...")
                    Spacer()
                } else if hits.isEmpty {
                    Spacer()
                    emptyState
                    Spacer()
                } else {
                    if hits.count > 1 { pagerHeader }

                    TabView(selection: $page) {
                        ForEach(Array(hits.enumerated()), id: \.element.id) { idx, hit in
                            ScrollView {
                                WarningDetailContent(info: hit.info)
                                    .padding(.horizontal, 20)
                                    .padding(.top, 8)
                                    .padding(.bottom, 24)
                            }
                            .tag(idx)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(maxHeight: .infinity)
                }

                bottomBar
            }
        }
        .navigationTitle("Result")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard analyzing else { return }
            PhotoDetector.detectAll(image) { found in
                hits = found
                analyzing = false
            }
        }
    }

    // رأس الصفحات: العدد + أيقونات تنقل بين الرموز
    private var pagerHeader: some View {
        VStack(spacing: 10) {
            Text("Light \(page + 1) of \(hits.count)")
                .font(.footnote.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(hits.enumerated()), id: \.element.id) { idx, hit in
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) { page = idx }
                        } label: {
                            WarningIcon(id: hit.id, size: 22)
                                .frame(width: 46, height: 46)
                                .background(Color.cardBG)
                                .clipShape(Circle())
                                .overlay(
                                    Circle().stroke(hit.info.severity.tint,
                                                    lineWidth: idx == page ? 3 : 1)
                                )
                                .opacity(idx == page ? 1 : 0.6)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            }
            Text("Swipe to see the next one")
                .font(.caption2).foregroundColor(.secondary)
        }
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "questionmark.circle")
                .font(.system(size: 44)).foregroundColor(.secondary)
            Text("No warning light found").font(.headline)
            Text("Try another photo with a clearer, closer view of the light.")
                .font(.footnote).foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    // زر ثابت تحت دايماً
    private var bottomBar: some View {
        Button { dismiss() } label: {
            Text("Scan Another").font(.subheadline.bold())
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(Color.appAccent).foregroundColor(.white)
                .clipShape(Capsule())
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .background(Color.appBG)
    }
}

// MARK: - تصغير الصورة وتعديل اتجاهها
extension UIImage {
    func normalized(maxSide: CGFloat = 1600) -> UIImage {
        let scale = min(1, maxSide / max(size.width, size.height))
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
