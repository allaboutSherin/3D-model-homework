public void CGLine(float x1, float y1, float x2, float y2) {
    stroke(0);
    line(x1, y1, x2, y2);
}

public boolean outOfBoundary(float x, float y) {
    if (x < 0 || x >= width || y < 0 || y >= height)
        return true;
    return false;
}

public void drawPoint(float x, float y, color c) {
    int index = (int) y * width + (int) x;
    if (outOfBoundary(x, y))
        return;
    pixels[index] = c;
}

public float distance(Vector3 a, Vector3 b) {
    Vector3 c = a.sub(b);
    return sqrt(Vector3.dot(c, c));
}

boolean pnpoly(float x, float y, Vector3[] vertexes) {
    // Count crossings of a horizontal ray, counting shared endpoints once.
    boolean inside = false;
    for (int i = 0, j = vertexes.length - 1; i < vertexes.length; j = i++) {
        Vector3 a = vertexes[j], b = vertexes[i];
        if ((a.y > y) != (b.y > y) && x < a.x + (y-a.y)*(b.x-a.x)/(b.y-a.y))
            inside = !inside;
    }
    return inside;
}

public Vector3[] findBoundBox(Vector3[] v) {
    Vector3 low = new Vector3(Float.POSITIVE_INFINITY);
    Vector3 high = new Vector3(Float.NEGATIVE_INFINITY);
    for (Vector3 p : v) {
        low.set(min(low.x, p.x), min(low.y, p.y), min(low.z, p.z));
        high.set(max(high.x, p.x), max(high.y, p.y), max(high.z, p.z));
    }
    return new Vector3[]{low, high};
}

float edgeSide(Vector3 a, Vector3 b, float x, float y) {
    return (b.x-a.x)*(y-a.y) - (b.y-a.y)*(x-a.x);
}

public Vector3[] Sutherland_Hodgman_algorithm(Vector3[] points, Vector3[] boundary) {
    // The signed area determines which side of each convex boundary edge is inside.
    float area = 0;
    for (int i = 0; i < boundary.length; i++)
        area += edgeSide(boundary[i], boundary[(i+1)%boundary.length], 0, 0);
    if (area == 0) return new Vector3[0];
    float sign = area > 0 ? 1 : -1;
    for (int i = 0; i < boundary.length && points.length > 0; i++) {
        Vector3 a = boundary[i], b = boundary[(i+1)%boundary.length];
        ArrayList<Vector3> output = new ArrayList<Vector3>();
        Vector3 prev = points[points.length-1];
        float d0 = sign * edgeSide(a, b, prev.x, prev.y);
        for (Vector3 curr : points) {
            float d1 = sign * edgeSide(a, b, curr.x, curr.y);
            if ((d0 < 0 && d1 > 0) || (d0 > 0 && d1 < 0))
                output.add(prev.add(curr.sub(prev).mult(d0 / (d0-d1))));
            if (d1 >= 0) output.add(curr);
            prev = curr;
            d0 = d1;
        }
        points = output.toArray(new Vector3[output.size()]);
    }
    return points;
}

public float getDepth(float x, float y, Vector3[] vertex) {
    Vector3 a = vertex[0], b = vertex[1], c = vertex[2];
    float area = edgeSide(a, b, c.x, c.y);
    if (area == 0) return Float.POSITIVE_INFINITY;
    // NDC depth varies linearly in screen space.
    float u = edgeSide(b, c, x, y) / area;
    float v = edgeSide(c, a, x, y) / area;
    return c.z + u * (a.z - c.z) + v * (b.z - c.z);
}

float[] barycentric(Vector3 P, Vector4[] verts) {

    Vector3 A = verts[0].homogenized();
    Vector3 B = verts[1].homogenized();
    Vector3 C = verts[2].homogenized();

    // TODO HW4
    // Calculate the barycentric coordinates of point P in the triangle verts using
    // the barycentric coordinate system.

    float[] result = { 0.0, 0.0, 0.0 };

    return result;
}
