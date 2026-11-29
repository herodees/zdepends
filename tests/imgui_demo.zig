const sokol = @import("sokol");
const ig = @import("imgui");
const sg = sokol.gfx;
const app = sokol.app;
const glue = sokol.glue;
const ui = sokol.imgui;

var show_demo = true;

export fn init() void {
    sg.setup(.{ .environment = glue.environment(), .logger = .{ .func = sokol.log.func } });
    ui.setup(.{ .logger = .{ .func = sokol.log.func } });
}

export fn frame() void {
    ui.newFrame(.{
        .width = app.width(),
        .height = app.height(),
        .delta_time = app.frameDuration(),
        .dpi_scale = app.dpiScale(),
    });
    if (ig.igBegin("zdepends", null, 0)) {
        ig.text("Sokol + Dear ImGui");
    }
    ig.igEnd();
    if (show_demo) ig.igShowDemoWindow(&show_demo);
    // Finalize ImGui and upload its draw data before opening the pass.
    ui.flush();

    sg.beginPass(.{ .swapchain = glue.swapchain() });
    ui.draw();
    sg.endPass();
    sg.commit();
}

export fn event(ev: [*c]const app.Event) void {
    _ = ui.handleEvent(ev.*);
}

export fn cleanup() void {
    ui.shutdown();
    sg.shutdown();
}

pub fn main() void {
    app.run(.{
        .init_cb = init,
        .frame_cb = frame,
        .event_cb = event,
        .cleanup_cb = cleanup,
        .window_title = "zdepends ImGui demo",
        .width = 1000,
        .height = 700,
        .logger = .{ .func = sokol.log.func },
    });
}
