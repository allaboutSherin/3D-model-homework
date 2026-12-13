public class Camera {
    Matrix4 projection = new Matrix4();
    Matrix4 worldView = new Matrix4();
    int wid;
    int hei;
    float near;
    float far;
    Transform transform;

    Camera() {
        wid = 256;
        hei = 256;
        worldView.makeIdentity();
        projection.makeIdentity();
        transform = new Transform();
    }

    Matrix4 inverseProjection() {
        Matrix4 invProjection = Matrix4.Zero();
        float a = projection.m[0];
        float b = projection.m[5];
        float c = projection.m[10];
        float d = projection.m[11];
        float e = projection.m[14];
        invProjection.m[0] = 1.0f / a;
        invProjection.m[5] = 1.0f / b;
        invProjection.m[11] = 1.0f / e;
        invProjection.m[14] = 1.0f / d;
        invProjection.m[15] = -c / (d * e);
        return invProjection;
    }

    Matrix4 Matrix() {
        return projection.mult(worldView);
    }

    void setSize(int w, int h, float n, float f) {
        wid = w;
        hei = h;
        near = n;
        far = f;
        
        // Camera looks along +Z. Processing screen Y increases downwards.
        float focal = 1.0 / tan(radians(GH_FOV) / 2);
        projection = Matrix4.Zero();
        projection.m[0] = focal * h / w;
        projection.m[5] = -focal;
        // w = eye.z, with near and far mapped to -1 and +1.
        projection.m[10] = (f + n) / (f - n);
        projection.m[11] = -2 * f * n / (f - n);
        projection.m[14] = 1;
    }

    void setPositionOrientation(Vector3 pos, float rotX, float rotY) {
        Vector3 direction = Matrix4.RotY(rotY).mult(Matrix4.RotX(rotX)).zAxis();
        setPositionOrientation(pos, pos.add(direction));
    }

    void setPositionOrientation(Vector3 pos, Vector3 lookat) {
        Vector3 forward = lookat.sub(pos);
        if (forward.length_squared() < 1e-12f) return;
        forward.normalize();
        Vector3 right = Vector3.cross(Vector3.UnitY(), forward);
        if (right.length_squared() < 1e-12f) right = Vector3.UnitX();
        right.normalize();
        Vector3 up = Vector3.cross(forward, right);
        worldView = new Matrix4(right, up, forward);
        worldView.m[15] = 1;
        worldView.setTranslation(new Vector3(-Vector3.dot(right, pos),
            -Vector3.dot(up, pos), -Vector3.dot(forward, pos)));
        transform.position = pos;
    }
}
