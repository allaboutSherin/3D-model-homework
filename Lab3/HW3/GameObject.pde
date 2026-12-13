public class GameObject {
    Transform transform;
    Mesh mesh;
    String name;
    Shader shader;

    GameObject() {
        transform = new Transform();
    }

    GameObject(String fname) {
        transform = new Transform();
        setMesh(fname);
        String fileName = new File(fname).getName();
        name = fileName.substring(0, fileName.length() - 4);
        shader = new Shader(new DepthVertexShader(), new DepthFragmentShader());
    }

    void reset() {
        transform.position.setZero();
        transform.rotation.setZero();
        transform.scale.setOnes();
    }

    void setMesh(String fname) {
        mesh = new Mesh(fname);
    }

    // Inside the frustum every coordinate satisfies -w <= coordinate <= w.
    float planeDistance(Vector4 p, int plane) {
        float coord = plane < 2 ? p.x : (plane < 4 ? p.y : p.z);
        return plane % 2 == 0 ? p.w + coord : p.w - coord;
    }

    Vector4 interpolate(Vector4 a, Vector4 b, float t) {
        return new Vector4(lerp(a.x,b.x,t), lerp(a.y,b.y,t),
                           lerp(a.z,b.z,t), lerp(a.w,b.w,t));
    }

    Vector4[] clipPolygon(Vector4[] poly) {
        for (int plane = 0; plane < 6 && poly.length >= 3; plane++) {
            int outside = 0;
            for (Vector4 v : poly) if (planeDistance(v, plane) < 0) outside++;
            if (outside == 0) continue;
            if (outside == poly.length) return new Vector4[0];
            ArrayList<Vector4> out = new ArrayList<Vector4>();
            Vector4 a = poly[poly.length-1];
            float da = planeDistance(a, plane);
            for (Vector4 b : poly) {
                float db = planeDistance(b, plane);
                if ((da < 0 && db > 0) || (da > 0 && db < 0))
                    out.add(interpolate(a, b, da / (da-db)));
                if (db >= 0) out.add(b);
                a = b;
                da = db;
            }
            poly = out.toArray(new Vector4[out.size()]);
        }
        return poly;
    }

    void Draw() {
        Matrix4 MVP = main_camera.Matrix().mult(localToWorld());
        for (Triangle triangle : mesh.triangles) {
            Vector4[] poly = clipPolygon(shader.vertex.main(new Object[]{triangle.verts}, new Object[]{MVP}));
            if (poly.length < 3) continue;
            // Fan triangulation of the clipped convex polygon.
            Vector3 first = poly[0].homogenized(), prev = poly[1].homogenized();
            for (int i = 2; i < poly.length; i++) {
                Vector3 next = poly[i].homogenized();
                rasterize(new Vector3[]{first, prev, next});
                prev = next;
            }
        }
        update();
    }

    void rasterize(Vector3[] vertices) {
        Vector3[] bounds = findBoundBox(vertices);
        int w = renderBuffer.width, h = renderBuffer.height;
        int x0 = max(0, floor((bounds[0].x + 1) * w / 2));
        int y0 = max(0, floor((bounds[0].y + 1) * h / 2));
        int x1 = min(w, ceil((bounds[1].x + 1) * w / 2));
        int y1 = min(h, ceil((bounds[1].y + 1) * h / 2));
        for (int y = y0; y < y1; y++) {
            float ry = (2*y + 1.0) / h - 1;
            for (int x = x0; x < x1; x++) {
                float rx = (2*x + 1.0) / w - 1;
                if (!pnpoly(rx, ry, vertices)) continue;
                int index = y*w + x;
                float z = getDepth(rx, ry, vertices);
                if (z < GH_DEPTH[index]) {
                    GH_DEPTH[index] = z;
                    Vector4 c = shader.fragment.main(new Object[]{new Vector3(rx, ry, z)});
                    renderBuffer.pixels[index] = color(c.x*255, c.y*255, c.z*255);
                }
            }
        }
    }

    void update() {
    }

    void drawClippedEdge(Vector4 a, Vector4 b) {
        // Intersect the visible parameter intervals of the six half-spaces.
        float start = 0, end = 1;
        for (int plane = 0; plane < 6; plane++) {
            float da = planeDistance(a, plane), db = planeDistance(b, plane);
            if (da < 0 && db < 0) return;
            if (da < 0) start = max(start, da / (da-db));
            if (db < 0) end = min(end, da / (da-db));
            if (start > end) return;
        }
        Vector3 p = interpolate(a, b, start).homogenized();
        Vector3 q = interpolate(a, b, end).homogenized();
        CGLine(map(p.x,-1,1,renderer_size.x,renderer_size.z),
               map(p.y,-1,1,renderer_size.y,renderer_size.w),
               map(q.x,-1,1,renderer_size.x,renderer_size.z),
               map(q.y,-1,1,renderer_size.y,renderer_size.w));
    }

    void debugDraw() {
        Matrix4 viewModel = main_camera.worldView.mult(localToWorld());
        for (Triangle triangle : mesh.triangles) {
            Vector3 a = viewModel.MulPoint(triangle.verts[0]);
            Vector3 b = viewModel.MulPoint(triangle.verts[1]);
            Vector3 c = viewModel.MulPoint(triangle.verts[2]);
            // In eye space the camera is at the origin, so the eye vector is -a.
            Vector3 normal = Vector3.cross(b.sub(a), c.sub(a));
            if (Vector3.dot(normal, a) >= 0) continue;
            Vector4 p = main_camera.projection.mult(a.getVector4(1));
            Vector4 q = main_camera.projection.mult(b.getVector4(1));
            Vector4 r = main_camera.projection.mult(c.getVector4(1));
            drawClippedEdge(p, q);
            drawClippedEdge(q, r);
            drawClippedEdge(r, p);
        }
    }

    String getGameObjectName() {
        return name;
    }

    Matrix4 localToWorld() {
        return Matrix4.Trans(transform.position).mult(Matrix4.RotY(transform.rotation.y))
                .mult(Matrix4.RotX(transform.rotation.x)).mult(Matrix4.RotZ(transform.rotation.z))
                .mult(Matrix4.Scale(transform.scale));
    }

    Matrix4 worldToLocal() {
        return Matrix4.Scale(transform.scale.inv()).mult(Matrix4.RotZ(-transform.rotation.z))
                .mult(Matrix4.RotX(-transform.rotation.x)).mult(Matrix4.RotY(-transform.rotation.y))
                .mult(Matrix4.Trans(transform.position.mult(-1)));
    }

    Vector3 forward() {
        return (Matrix4.RotZ(transform.rotation.z).mult(Matrix4.RotX(transform.rotation.y))
                .mult(Matrix4.RotY(transform.rotation.x)).zAxis()).mult(-1);
    }
}
