@vs vs
layout(location = 0) in vec4 position;
void main() {
    gl_Position = position;
}
@end

@fs fs
out vec4 frag_color;
void main() {
    frag_color = vec4(1.0, 0.0, 0.0, 1.0);
}
@end

@program smoke vs fs
