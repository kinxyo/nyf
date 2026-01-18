const std = @import("std");
const g = @import("imports.zig").gtk;

const AppState = struct {
    counter: i32,
    label: *g.GtkWidget,
};

fn destroy_state(data: ?*anyopaque) callconv(.c) void {
    const state: *AppState = @ptrCast(@alignCast(data));
    std.heap.c_allocator.destroy(state);
}

fn on_button_clicked(widget: *g.GtkWidget, user_data: ?*anyopaque) callconv(.c) void {
    _ = widget;

    const state: *AppState = @ptrCast(@alignCast(user_data));
    state.counter += 1;

    var buf: [64]u8 = undefined;
    const text = std.fmt.bufPrintZ(&buf, "Clicked {d} times.", .{state.counter}) catch return;
    g.gtk_label_set_text(@ptrCast(state.label), text.ptr);
}

fn on_active(app: ?*g.GtkApplication, user_data: ?*anyopaque) callconv(.c) void {
    _ = user_data;

    // create a window
    const window = g.gtk_application_window_new(app);
    g.gtk_window_set_title(@ptrCast(window), "Lesson 1");
    g.gtk_window_set_default_size(@ptrCast(window), 400, 300);

    // create a vertical box container
    const vbox = g.gtk_box_new(g.GTK_ORIENTATION_VERTICAL, 10);
    g.gtk_widget_set_margin_start(vbox, 10);
    g.gtk_widget_set_margin_end(vbox, 10);
    g.gtk_widget_set_margin_top(vbox, 20);
    g.gtk_widget_set_margin_bottom(vbox, 20);

    // create a label (apparently label is also a widget)
    const label = g.gtk_label_new("Clicked 0 times.");
    g.gtk_box_append(@ptrCast(vbox), label);

    const allocator = std.heap.c_allocator;
    const state = allocator.create(AppState) catch unreachable;
    state.* = .{ .counter = 0, .label = label };

    // create a button
    const button = g.gtk_button_new_with_label("Click Me!");
    _ = g.g_signal_connect_data(
        button,
        "clicked",
        @ptrCast(&on_button_clicked),
        state,
        @ptrCast(&destroy_state),
        0,
    );
    g.gtk_box_append(@ptrCast(vbox), button);

    // add box to window
    g.gtk_window_set_child(@ptrCast(window), vbox);

    // show window
    g.gtk_window_present(@ptrCast(window));
}

pub fn run() void {
    const app = g.gtk_application_new(
        "com.example.lesson1",
        g.G_APPLICATION_DEFAULT_FLAGS,
    );
    defer g.g_object_unref(app);

    _ = g.g_signal_connect_data(
        app,
        "activate",
        @ptrCast(&on_active),
        null,
        null,
        0,
    );

    const status = g.g_application_run(@ptrCast(app), 0, null);
    std.process.exit(@intCast(status)); // TODO: map error and return error enum.
}
