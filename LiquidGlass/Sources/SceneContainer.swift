import SwiftUI
import SceneKit

struct SceneContainer: UIViewRepresentable {
    var shape: Int
    var hue: Double

    final class Coordinator {
        var shape = -1
        let node = SCNNode()
        let material = SCNMaterial()
    }
    func makeCoordinator() -> Coordinator { Coordinator() }

    private static let fresnel = """
    #pragma body
    float f = pow(1.0 - saturate(dot(normalize(_surface.normal), normalize(_surface.view))), 3.0);
    _surface.emission += float4(0.5, 0.8, 1.0, 1.0) * f * 1.5;
    """

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = true
        view.isPlaying = true

        let scene = SCNScene()
        scene.lightingEnvironment.contents = Self.envImage()
        scene.lightingEnvironment.intensity = 2.2

        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.camera?.wantsHDR = true
        cam.camera?.bloomIntensity = 0.9
        cam.camera?.bloomThreshold = 0.6
        cam.position = SCNVector3(0, 0, 6)
        scene.rootNode.addChildNode(cam)

        let c = context.coordinator
        let m = c.material
        m.lightingModel = .physicallyBased
        m.metalness.contents = 0.1
        m.roughness.contents = 0.04
        m.transparency = 0.65
        m.isDoubleSided = true
        m.shaderModifiers = [.surface: Self.fresnel]
        c.node.runAction(.repeatForever(.rotateBy(x: 0.4, y: 1.2, z: 0.2, duration: 5)))
        scene.rootNode.addChildNode(c.node)

        // orbiting glowing orbs
        let ring = SCNNode()
        for i in 0..<14 {
            let a = Float(i) / 14 * .pi * 2
            let orb = SCNNode(geometry: SCNSphere(radius: 0.07))
            orb.geometry?.firstMaterial?.emission.contents = UIColor.white
            orb.geometry?.firstMaterial?.diffuse.contents = UIColor.cyan
            orb.position = SCNVector3(cos(a) * 2.4, sin(a * 2) * 0.6, sin(a) * 2.4)
            ring.addChildNode(orb)
        }
        ring.runAction(.repeatForever(.rotateBy(x: 0.2, y: -1, z: 0, duration: 9)))
        scene.rootNode.addChildNode(ring)

        view.scene = scene
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        let c = context.coordinator
        c.material.diffuse.contents = UIColor(hue: hue, saturation: 0.55, brightness: 1, alpha: 1)
        guard c.shape != shape else { return }
        c.shape = shape
        let g: SCNGeometry = switch shape {
        case 0: SCNSphere(radius: 1.3)
        case 1: SCNTorus(ringRadius: 1.2, pipeRadius: 0.5)
        case 2: SCNBox(width: 2, height: 2, length: 2, chamferRadius: 0.3)
        default: SCNCapsule(capRadius: 0.7, height: 2.8)
        }
        g.materials = [c.material]
        c.node.geometry = g
        c.node.scale = SCNVector3(0.5, 0.5, 0.5)
        let pop = SCNAction.scale(to: 1, duration: 0.6)
        pop.timingMode = .easeOut
        c.node.runAction(pop)
    }

    private static func envImage() -> UIImage {
        let size = CGSize(width: 512, height: 256)
        return UIGraphicsImageRenderer(size: size).image { ctx in
            let cols = [UIColor.systemCyan, .systemPink, .white, .systemIndigo, .systemTeal, .systemPurple, .cyan]
                .map { $0.cgColor } as CFArray
            let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: nil)!
            ctx.cgContext.drawLinearGradient(g, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
        }
    }
}
