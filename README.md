# 3D-model-homework
正在做了TVT

# Computer Graphics - Lab 1

## Completed Tasks
- **`CGLine`**: Implemented Bresenham's line algorithm.
- **`CGCircle`**: Implemented Midpoint circle algorithm with 8-way symmetry.
- **`CGEllipse`**: Implemented Midpoint ellipse algorithm with Region 1/2 and 4-way symmetry.
- **`CGCurve`**: Implemented Cubic Bézier curve via parametric interpolation ($t \in [0, 1]$).
- **`CGEraser`**: Implemented rectangular area clearing to background color `color(250)`.

## Implementation Summary
- Used integer-based incremental error updates for lines and midpoint algorithms to ensure precision and performance.
- Leveraged symmetry properties for circles and ellipses to optimize pixel plotting.
- Evaluated $1,000$ discrete steps for smooth Bézier curve rendering.


# Computer Graphics - Lab 3

## Completed Tasks
- **`makeRotX / makeRotY / makeRotZ`**: Implemented rotation matrices for all three axes.
- **`localToWorld`**: Implemented the model matrix using translation, rotation, and scaling.
- **`setPositionOrientation`**: Implemented the view matrix using camera position and look-at direction.
- **`setSize`**: Implemented the perspective projection matrix using FOV, aspect ratio, and clipping planes.
- **`getDepth`**: Implemented depth interpolation using barycentric coordinates and Z-buffering.
- **`cameraControl`**: Implemented mouse-based camera rotation, zooming, and keyboard reset.
- **`debugDraw`**: Implemented back-face culling using cross and dot products.
- **`3D Clipping (Bonus)`**: Implemented homogeneous clipping against all six frustum planes.

## Implementation Summary
- Combined model, view, and projection matrices using $MVP = P \cdot V \cdot M$ to transform 3D vertices into clip space.
- Constructed the model matrix using $M = T \cdot R_y \cdot R_x \cdot R_z \cdot S$.
- Calculated barycentric coordinates to interpolate depth values and retained the nearest fragment for each pixel.
- Used spherical coordinates to control camera movement around the world origin.
- Calculated face normals using cross products and determined face visibility using dot products.
- Extended the Sutherland-Hodgman algorithm to 3D homogeneous clipping before perspective division.

## Camera Controls
- **Left Mouse Drag**: Rotate the camera around the origin.
- **Mouse Wheel**: Zoom in and out.
- **R**: Reset the camera to its initial position.

## Screenshots

### Model Transformation & Back-face Culling
![Cube](Lab3/HW3/screenshots/cube.png)

### 3D Model Rendering
![Suzanne](Lab3/HW3/screenshots/mesh.png)

### Depth Buffer
![Depth Buffer](Lab3/HW3/screenshots/depth.png)

### 3D Clipping (Bonus)
![3D Clipping](Lab3/HW3/screenshots/clip.png)

## AI Assistance
- Used OpenAI Codex to assist with algorithm implementation, matrix calculations, debugging, and rendering verification.
