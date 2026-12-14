if (mouse_wheel_down()) scroll = min(scroll + 3, max(0, array_length(results) - 50));
if (mouse_wheel_up()) scroll = max(scroll - 3, 0);
if (keyboard_check_pressed(ord("R"))) event_perform(ev_create, 0);
