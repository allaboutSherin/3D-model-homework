import javax.swing.JFileChooser;
import javax.swing.filechooser.FileNameExtensionFilter;

public Vector4 renderer_size;
static public float GH_FOV = 45.0f;
static public float GH_NEAR_MIN = 1e-3f;
static public float GH_NEAR_MAX = 1e-1f;
static public float GH_FAR = 1000.0f;

public boolean debug = true;

public float[] GH_DEPTH;
public PImage renderBuffer;

Engine engine;
Camera main_camera;
Vector3 cam_position;
Vector3 lookat;

void setup() {
    size(1000, 600);
    renderer_size = new Vector4(20, 50, 520, 550);
    cam_position = new Vector3(0, 0, -10);
    lookat = new Vector3(0, 0, 0);
    setDepthBuffer();
    main_camera = new Camera();
    engine = new Engine();

}

void setDepthBuffer(){
    renderBuffer = new PImage(int(renderer_size.z - renderer_size.x) , int(renderer_size.w - renderer_size.y));
    GH_DEPTH = new float[int(renderer_size.z - renderer_size.x) * int(renderer_size.w - renderer_size.y)];
    for(int i = 0 ; i < GH_DEPTH.length;i++){
        GH_DEPTH[i] = 1.0;
        renderBuffer.pixels[i] = color(1.0*250);
    }
}

void draw() {
    background(255);

    cameraControl();
    engine.run();
}

String selectFile() {
    JFileChooser fileChooser = new JFileChooser();
    fileChooser.setCurrentDirectory(new File("."));
    fileChooser.setFileSelectionMode(JFileChooser.FILES_ONLY);
    FileNameExtensionFilter filter = new FileNameExtensionFilter("Obj Files", "obj");
    fileChooser.setFileFilter(filter);

    int result = fileChooser.showOpenDialog(null);
    if (result == JFileChooser.APPROVE_OPTION) {
        String filePath = fileChooser.getSelectedFile().getAbsolutePath();
        return filePath;
    }
    return "";
}

float yaw = 0, pitch = 0, radius = 10;
boolean orbiting;

boolean overCanvas() {
    return mouseX >= renderer_size.x && mouseX < renderer_size.z &&
           mouseY >= renderer_size.y && mouseY < renderer_size.w;
}

void mousePressed() {
    orbiting = mouseButton == LEFT && overCanvas();
}

void mouseReleased() {
    orbiting = false;
}

void mouseDragged() {
    if (!orbiting) return;
    yaw += (mouseX - pmouseX) * 0.01;
    pitch = constrain(pitch + (mouseY - pmouseY) * 0.01, -1.55, 1.55);
}

void mouseWheel(processing.event.MouseEvent event) {
    if (overCanvas()) radius = constrain(radius * pow(1.12, event.getCount()), 0.2, GH_FAR);
}

void cameraControl() {
    if (keyPressed && (key == 'r' || key == 'R')) {
        yaw = pitch = 0;
        radius = 10;
    }
    Vector3 offset = new Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch));
    cam_position = lookat.add(offset.mult(radius));
    main_camera.setPositionOrientation(cam_position, lookat);
}
